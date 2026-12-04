using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using UnityEngine;

/// <summary>
/// Controlled encounter test, switched on with "-encounterTest 1" on a standalone build (SimulationManager adds this
/// component and stops the Poisson arrivals). Instead of random deliveries, it places pairs of drones at cruise altitude
/// on collision courses: several geometries, each in eight world orientations, with the second drone either running the
/// same avoidance approach (cooperative) or not avoiding at all (non-cooperative). Pairs are 3 km apart, so each pair
/// only meets its own partner. The run uses the drones' real avoidance code and Unity physics, and writes one row per
/// pair to SimulationResults/encounterTest-approach{N}.csv when the run reaches maximumStableTime - 1 s.
///
/// Example: FluteSimTest.exe -batchmode -nographics -executions 1 -stations 0 -minStable 0 -maxStable 36
///          -approach 8 -encounterTest 1
/// </summary>
public class EncounterTest : MonoBehaviour
{
    // name, heading of drone B relative to drone A (degrees, counterclockwise seen from above), speeds (m/s),
    // seconds until the two would meet at full speed, sideways offset of B's path (m), extra distance of B ahead of A (m)
    struct Geometry
    {
        public string name;
        public float relativeHeading, speedA, speedB, timeToMeet, offset, lead;
        public Geometry(string name, float relativeHeading, float speedA, float speedB, float timeToMeet, float offset,
            float lead = 0)
        {
            this.name = name; this.relativeHeading = relativeHeading; this.speedA = speedA; this.speedB = speedB;
            this.timeToMeet = timeToMeet; this.offset = offset; this.lead = lead;
        }
    }

    static readonly Geometry[] geometries =
    {
        new Geometry("head-on", 180, 20, 20, 12, 0),
        new Geometry("head-on-offset-10m", 180, 20, 20, 12, 10),
        new Geometry("crossing-from-right", 90, 20, 20, 12, 0),
        new Geometry("crossing-from-left", -90, 20, 20, 12, 0),
        new Geometry("crossing-45", 45, 20, 20, 18, 0),
        new Geometry("oblique-135", 135, 20, 20, 12, 0),
        new Geometry("overtaking", 0, 20, 10, 18, 0),
        // starts inside the 30 m safety radius (about 23 m apart) on converging paths: exercises the emergency detour
        new Geometry("emergency-crossing", 90, 20, 20, 0.8f, 0),
        // streams, as drones leave a station's 200 m boundary: same heading, already inside the safety radius
        new Geometry("stream-in-line-20m", 0, 20, 20, 12, 0, 20),       // same speed, B 20 m ahead: no collision course
        new Geometry("stream-side-by-side-15m", 0, 20, 20, 12, 15),     // same speed, 15 m apart sideways
        new Geometry("stream-catching-up", 0, 20, 18, 10, 0),           // B starts 20 m ahead and 2 m/s slower
    };

    class Pair
    {
        public string geometry;
        public int orientation;
        public bool cooperative;
        public GameObject a, b;
        public droneWithPid pa, pb;
        public Vector3 startA, startB, dirA, dirB;
        public float minDistance = float.MaxValue, minDistanceTime, collisionTime = -1, maxAltitude, minAltitude = float.MaxValue;
        public float maxLateralA, maxLateralB, progressA, progressB;
        public int detoursA, detoursB;
        public bool collided;
    }

    readonly List<Pair> pairs = new List<Pair>();
    int approach;
    float duration;
    bool written;
    int nextDroneNumber = 100000;

    static Vector3 Rotate(Vector3 v, float degrees)
    {
        // counterclockwise seen from above, in the x-z plane (same convention as approach 8)
        float r = degrees * Mathf.Deg2Rad, c = Mathf.Cos(r), s = Mathf.Sin(r);
        return new Vector3(v.x * c - v.z * s, 0, v.x * s + v.z * c);
    }

    static string Num(float value)
    {
        return value.ToString("0.###", CultureInfo.InvariantCulture);
    }

    void Start()
    {
        approach = PlayerPrefs.GetInt("collisionAvoidanceApproach");
        duration = PlayerPrefs.GetInt("maximumStableTime") - 1;
        float altitude = PlayerPrefs.GetInt("minimumFlightHeight");
        if (altitude <= 0)
            altitude = 30;

        // pairs 3 km apart: in 35 s a drone ends at most about 1.1 km from its meeting point, so pairs never meet
        int index = 0;
        const float spacing = 3000;
        foreach (bool cooperative in new[] { true, false })
            foreach (Geometry g in geometries)
                for (int orientation = 0; orientation < 360; orientation += 45)
                {
                    Vector3 meetingPoint = new Vector3((index % 12 - 5.5f) * spacing, altitude, (index / 12 - 7f) * spacing);
                    index++;

                    Pair p = new Pair { geometry = g.name, orientation = orientation, cooperative = cooperative };
                    p.dirA = Rotate(Vector3.forward, orientation);
                    p.dirB = Rotate(p.dirA, g.relativeHeading);
                    Vector3 sideways = Rotate(p.dirB, -90) * g.offset;
                    p.startA = meetingPoint - p.dirA * g.speedA * g.timeToMeet;
                    p.startB = meetingPoint - p.dirB * g.speedB * g.timeToMeet + sideways + p.dirA * g.lead;
                    p.startA.y = p.startB.y = altitude;

                    p.a = SpawnDrone(p.startA, p.dirA, g.speedA, altitude);
                    p.b = SpawnDrone(p.startB, p.dirB, g.speedB, altitude);
                    p.pa = p.a.GetComponent<droneWithPid>();
                    p.pb = p.b.GetComponent<droneWithPid>();
                    p.pa.detourOn = true;
                    p.pb.detourOn = cooperative;
                    pairs.Add(p);
                }
        Debug.Log("EncounterTest: " + pairs.Count + " pairs, approach " + approach + ", " + duration + " s");
    }

    GameObject SpawnDrone(Vector3 start, Vector3 direction, float speed, float altitude)
    {
        // same command list layout as SimulationManager.spawnDrone; the destination is 3 km ahead, out of reach in the test
        int numberOfMoveCmds = Mathf.Max(1, PlayerPrefs.GetInt("numberOfMoveCmds"));
        Vector3 destination = start + direction * 3000;
        string[] cmdList = new string[numberOfMoveCmds + 9];
        bool[] strength = new bool[numberOfMoveCmds + 9];
        string startXYZ = "x" + Num(start.x) + " y" + Num(altitude) + " z" + Num(start.z);
        cmdList[0] = "powerON"; strength[0] = true;
        cmdList[1] = "setSpeed " + Num(speed); strength[1] = true;
        cmdList[2] = "move " + startXYZ; strength[2] = false;
        for (int k = 3; k < 3 + numberOfMoveCmds; k++)
        {
            cmdList[k] = "move x" + Num(destination.x) + " y" + Num(altitude) + " z" + Num(destination.z);
            strength[k] = true;
        }
        cmdList[3 + numberOfMoveCmds] = "move y1"; strength[3 + numberOfMoveCmds] = true;
        cmdList[4 + numberOfMoveCmds] = "wait s10"; strength[4 + numberOfMoveCmds] = true;
        cmdList[5 + numberOfMoveCmds] = "move y" + Num(altitude); strength[5 + numberOfMoveCmds] = false;
        cmdList[6 + numberOfMoveCmds] = "move " + startXYZ; strength[6 + numberOfMoveCmds] = true;
        cmdList[7 + numberOfMoveCmds] = "move x" + Num(start.x) + " y1 z" + Num(start.z); strength[7 + numberOfMoveCmds] = true;
        cmdList[8 + numberOfMoveCmds] = "powerOFF"; strength[8 + numberOfMoveCmds] = true;

        Dictionary<string, string> uavData = new Dictionary<string, string>();
        uavData["weight"] = "6";
        uavData["speed"] = "0";
        uavData["max_speed"] = "1000";
        uavData["chrg"] = "0";

        uavObjectState state = new uavObjectState("drone " + nextDroneNumber++, "basicDrone");
        state.position = start;
        state.uavData = uavObjectState.makeListFromDictionary(uavData);
        state.cmdList = cmdList;
        state.cmdListStrength = strength;
        return state.createGameObject();
    }

    static float Lateral(Vector3 position, Vector3 start, Vector3 direction)
    {
        Vector3 d = position - start;
        d.y = 0;
        return (d - direction * Vector3.Dot(d, direction)).magnitude;
    }

    void FixedUpdate()
    {
        if (written)
            return;
        float now = Time.timeSinceLevelLoad;
        foreach (Pair p in pairs)
        {
            if (p.collided)
                continue;
            // in this test a drone only disappears by colliding: its destination is out of reach
            if (p.a == null || p.b == null)
            {
                p.collided = true;
                p.collisionTime = now;
                continue;
            }
            Vector3 posA = p.a.transform.position, posB = p.b.transform.position;
            float distance = Vector3.Distance(posA, posB);
            if (distance < p.minDistance)
            {
                p.minDistance = distance;
                p.minDistanceTime = now;
            }
            p.maxAltitude = Mathf.Max(p.maxAltitude, Mathf.Max(posA.y, posB.y));
            p.minAltitude = Mathf.Min(p.minAltitude, Mathf.Min(posA.y, posB.y));
            p.maxLateralA = Mathf.Max(p.maxLateralA, Lateral(posA, p.startA, p.dirA));
            p.maxLateralB = Mathf.Max(p.maxLateralB, Lateral(posB, p.startB, p.dirB));
            p.progressA = Vector3.Dot(posA - p.startA, p.dirA);
            p.progressB = Vector3.Dot(posB - p.startB, p.dirB);
            p.detoursA = p.pa.TotalNumberOfDeviations;
            p.detoursB = p.pb.TotalNumberOfDeviations;
        }
        if (now >= duration)
            Write();
    }

    void OnDestroy()
    {
        Write();
    }

    void Write()
    {
        if (written)
            return;
        written = true;
        StringBuilder csv = new StringBuilder();
        csv.AppendLine("approach,geometry,orientation,cooperative,minDistance,minDistanceTime,collided,collisionTime," +
            "detoursA,detoursB,maxAltitude,minAltitude,maxLateralA,maxLateralB,progressA,progressB,duration");
        foreach (Pair p in pairs)
        {
            csv.AppendLine(string.Join(",", new[] {
                approach.ToString(CultureInfo.InvariantCulture), p.geometry, p.orientation.ToString(CultureInfo.InvariantCulture),
                p.cooperative ? "1" : "0", Num(p.minDistance), Num(p.minDistanceTime), p.collided ? "1" : "0", Num(p.collisionTime),
                p.detoursA.ToString(CultureInfo.InvariantCulture), p.detoursB.ToString(CultureInfo.InvariantCulture),
                Num(p.maxAltitude), Num(p.minAltitude), Num(p.maxLateralA), Num(p.maxLateralB), Num(p.progressA),
                Num(p.progressB), Num(Time.timeSinceLevelLoad) }));
        }
        Directory.CreateDirectory("SimulationResults");
        File.WriteAllText(Path.Combine("SimulationResults", "encounterTest-approach" + approach + ".csv"), csv.ToString());
        Debug.Log("EncounterTest: results written for approach " + approach);
    }
}
