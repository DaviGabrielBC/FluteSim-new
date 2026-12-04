using System.Globalization;
using System.IO;
using UnityEngine;

/// <summary>
/// Debugging aid, switched on with "-trace 1" on a standalone build (SimulationManager adds this component). Twice a
/// second of simulated time it writes one row per powered drone to SimulationResults/trace-{run}.csv: position,
/// velocity, commanded speed, trip state, the avoidance switches and the current target. Meant for short runs.
/// </summary>
public class DroneTracer : MonoBehaviour
{
    const float interval = 0.5f;
    StreamWriter writer;
    float nextTime;

    static string Num(float value)
    {
        return value.ToString("0.##", CultureInfo.InvariantCulture);
    }

    void Start()
    {
        Directory.CreateDirectory("SimulationResults");
        string path = Path.Combine("SimulationResults", "trace-" + PlayerPrefs.GetInt("executionNumber", 0) + ".csv");
        writer = new StreamWriter(path, false);
        writer.WriteLine("t,drone,x,y,z,vx,vy,vz,speed,tripState,detourOn,deviating,landingIntention,holdPosition," +
            "targetX,targetY,targetZ,deviations,cmdIndex,avoiding");
    }

    void FixedUpdate()
    {
        float now = Time.timeSinceLevelLoad;
        if (writer == null || now < nextTime)
            return;
        nextTime = now + interval;
        foreach (droneWithPid drone in FindObjectsOfType<droneWithPid>())
        {
            if (!drone.PoweredOn)
                continue;
            Vector3 p = drone.transform.position;
            Rigidbody rb = drone.GetComponent<Rigidbody>();
            Vector3 v = rb != null ? rb.velocity : Vector3.zero;
            writer.WriteLine(string.Join(",", new[] {
                Num(now), drone.name.Replace("drone ", ""), Num(p.x), Num(p.y), Num(p.z), Num(v.x), Num(v.y), Num(v.z),
                Num(drone.speed), drone.TripState.ToString(CultureInfo.InvariantCulture), drone.detourOn ? "1" : "0",
                drone.Deviating ? "1" : "0", drone.landingIntention ? "1" : "0", drone.holdPosition ? "1" : "0",
                Num(drone.target.x), Num(drone.target.y), Num(drone.target.z),
                drone.TotalNumberOfDeviations.ToString(CultureInfo.InvariantCulture),
                drone.currentCmdIndex.ToString(CultureInfo.InvariantCulture), drone.AvoidedDrone.Replace("drone ", "") }));
        }
    }

    void OnDestroy()
    {
        Debug.Log("DroneTracer: station waypoints dropped so far: " + droneWithPid.NumberOfDroppedStationWaypoints +
            ", detours ended in a station area: " + droneWithPid.NumberOfDetoursEndedInStationArea +
            ", highest holding slot: " + droneWithPid.MaximumHoldSlot +
            ", detours replanned: " + droneWithPid.NumberOfReplannedDetours +
            ", detours corrected: " + droneWithPid.NumberOfCorrectedDetours +
            ", detours ended past the closest point: " + droneWithPid.NumberOfDetoursEndedPastClosestPoint);
        if (writer != null)
        {
            writer.Flush();
            writer.Close();
            writer = null;
        }
    }
}
