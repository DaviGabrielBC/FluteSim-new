using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

public class Stat_C2_2pads: MonoBehaviour, IStationController
{
    // public Image icon;
    private Communication air;
    private float presentTime;
    //private float previousTimeScheduled;
    //private float timeout = 120f; //Tempo normalmente é 22s. 
    //private const int maxNumberOfDronesToland = 6;
    private int numberOfDronesThatlanded = 0;
    private int numberOfDronesThatTakenOff = 0;
    private int numberOfDronepads = 2;
    private float safetyDistanceBetweenDronepads = 15.0f;
    private int minimumFlightHeight;
    // 40 m above the 30 m cruise; with -splitAltitudes, the outbound cruise altitude (see SimulationManager)
    private float takeoffAltitude = SimulationManager.splitAltitudes ? 30.0f + SimulationManager.splitAltitudeOffset : 40.0f;
    private Dronepad dronepadToLand;
    private Dronepad dronepadToTakeoff;
    private float separationTime = 5.0f;

    /* "-speedAwareSequencing 1" on a standalone build (off by default, and always off in the Editor).
     * The station spaces landings and takeoffs only in time (separationTime between releases), which assumes every
     * drone flies at the same speed. With a mixed fleet (-speedSpread), a fast drone released after a slow one catches
     * it: above the landing pad (both descend to the same approach point) or near the area boundary (departures share
     * point O and fly out on nearby bearings). With the switch, the station also orders the drones by predicted time,
     * like approach control: a landing is cleared only if, at its own speed, the drone reaches the pad approach point
     * at least separationTime after the drone cleared before it, and a takeoff only if the drone crosses the area
     * boundary at least separationTime after the previous departure. */
    static readonly bool speedAwareSequencing = CommandLineArgs.GetInt("-speedAwareSequencing", 0) == 1;
    const float stationAreaRadius = 200.0f;
    private float lastLandingArrival = float.MinValue, lastTakeoffExit = float.MinValue;

    float PredictedLandingArrival(droneWithPid drone)
    {
        Vector3 approach = new Vector3(dronepadToLand.position.x, 10.0f, dronepadToLand.position.z);
        return presentTime + Vector3.Distance(drone.transform.position, approach) / Mathf.Max(drone.speed, 1.0f);
    }

    float PredictedTakeoffExit(string[] cmdList)
    {
        // cruise speed from the drone's "setSpeed" command; climb to point O, then fly out to the boundary
        float speed = 0;
        foreach (string cmd in cmdList)
        {
            if (cmd != null && cmd.StartsWith("setSpeed "))
            {
                float.TryParse(cmd.Substring(9), System.Globalization.NumberStyles.Float,
                    System.Globalization.CultureInfo.InvariantCulture, out speed);
                break;
            }
        }
        return presentTime + (takeoffAltitude + stationAreaRadius) / Mathf.Max(speed, 1.0f);
    }

    Timer timerToSaveSchedulingList;


    SphereCollider testSphereCollider = new SphereCollider();

    //Stream debugStream;
    //StreamWriter debugStreamWrite;
    Stream schedulingStream;
    StreamWriter schedulingStreamWrite;

    //Dynamic Array to handle drones scheduling
    private List<Schedule> landSchedulingList;
    private List<Schedule> takeoffSchedulingList;
    public struct Schedule
    {
        public Char type; //'L' Land or 'T' for Takeoff
        public int priority;
        public UAV droneToLand;
        public float entryTime;
        public uavObjectState droneToTakeoff;

        public Schedule(Char type, int priority, UAV droneToLand, float entryTime, uavObjectState droneToTakeoff)
        {
            this.type = type;
            this.priority = priority;
            this.droneToLand = droneToLand;
            this.entryTime = entryTime;
            this.droneToTakeoff = droneToTakeoff;
        }
    }

    public struct Dronepad
    {
        public Vector3 position;
        public bool isAvailable;
        public Char type; //'L' for Landing or 'T' for Takeoff;
        public float timeInitWaitingResponse;
        public GameObject droneAssociated;

        public Dronepad(Vector3 position, bool isAvaliable, Char type, float timeInitWaitingResponse, GameObject droneAssociated)
        {
            this.position = position;
            this.isAvailable = isAvaliable;
            this.type = type;
            this.timeInitWaitingResponse = timeInitWaitingResponse;
            this.droneAssociated = droneAssociated;
        }
    }

    // Use this for initialization
    void Start()
    {
        takeoffSchedulingList = new List<Schedule>();
        landSchedulingList = new List<Schedule>();

        minimumFlightHeight = PlayerPrefs.GetInt("minimumFlightHeight");

        //Different configurations for numberOfDronepads
        if (numberOfDronepads == 2)
        {
            //Here 1.5f is the half length of the dronepad itself
            Vector3 dronepadPosition = new Vector3(this.transform.position.x + safetyDistanceBetweenDronepads / 2.0f + 1.5f, this.transform.position.y, this.transform.position.z);
            dronepadToTakeoff = new Dronepad(dronepadPosition, true, 'T', 0f, null);
            GameObject dronepadForTakeoff = Instantiate(Resources.Load("prefab/" + "Dronepad"), dronepadPosition, Quaternion.identity) as GameObject;

            dronepadPosition = new Vector3(this.transform.position.x - safetyDistanceBetweenDronepads / 2.0f - 1.5f, this.transform.position.y, this.transform.position.z);
            dronepadToLand = new Dronepad(dronepadPosition, true, 'L', 0f, null);
            GameObject dronepadForLanding = Instantiate(Resources.Load("prefab/" + "Dronepad"), dronepadPosition, Quaternion.identity) as GameObject;

        }

        //previousTimeScheduled = 0f;
        air = FindObjectOfType<Communication>();
        //debugStream = File.Open("station - " + this + ".csv", FileMode.OpenOrCreate);
        //debugStreamWrite = new StreamWriter(debugStream);
        //debugStreamWrite.WriteLine("time,velocity");
        //this.name = "Station";

        // start timer
        timerToSaveSchedulingList = gameObject.AddComponent<Timer>();
        timerToSaveSchedulingList.Duration = 10;
        timerToSaveSchedulingList.Run();

        string debugString = Time.timeSinceLevelLoad.ToString();
        //debugString += ",";
        /*foreach (Schedule element in landSchedulingList)
        {
            debugString += (element.type + " ");
        }*/
        debugString += "," + takeoffSchedulingList.Count;
        debugString += "," + landSchedulingList.Count;
        debugString += "," + numberOfDronesThatTakenOff;
        debugString += "," + numberOfDronesThatlanded;
        DataLogger.saveDataIntoFile(debugString, "schedulingList" + this.ToString(), "txt");
        //  MiniMapController.RegisterMapObject(this.gameObject, icon);
    }
    // Update is called once per frame
    void Update()
    {

    }

    void FixedUpdate()
    {
        presentTime = Time.timeSinceLevelLoad;

        if (timerToSaveSchedulingList.Finished)
        {
            string debugString = presentTime.ToString();
            /*debugString += ",";
            foreach (Schedule element in schedulingList)
            {
                debugString += (element.type + " ");
            }*/
            debugString += "," + takeoffSchedulingList.Count;
            debugString += "," + landSchedulingList.Count;
            debugString += "," + numberOfDronesThatTakenOff;
            debugString += "," + numberOfDronesThatlanded;
            //Debug.Log(debugString);
            DataLogger.saveDataIntoFile(debugString, "schedulingList" + this.ToString(), "txt");

            timerToSaveSchedulingList.Duration = 10;
            timerToSaveSchedulingList.Run();
        }

        if (presentTime - dronepadToLand.timeInitWaitingResponse > separationTime)
        {
            if (landSchedulingList.Count > 0)
            {
                if (landSchedulingList[0].droneToLand != null)
                {
                    droneWithPid droneToClear = landSchedulingList[0].droneToLand.GetComponent<droneWithPid>();
                    float arrival = PredictedLandingArrival(droneToClear);
                    if (!speedAwareSequencing || arrival >= lastLandingArrival + separationTime)
                    {
                        //Clears for Landing
                        droneToClear.setHoldPosition(false);
                        dronepadToLand.timeInitWaitingResponse = presentTime;
                        landSchedulingList.RemoveAt(0);
                        lastLandingArrival = arrival;
                    }
                }
                else
                {
                    landSchedulingList.RemoveAt(0); //Drone collided 
                }
            }
        }
        if (presentTime - dronepadToTakeoff.timeInitWaitingResponse > separationTime)
        {
            if (takeoffSchedulingList.Count > 0 && (!speedAwareSequencing ||
                PredictedTakeoffExit(takeoffSchedulingList[0].droneToTakeoff.cmdList) >= lastTakeoffExit + separationTime))
            {
                if (speedAwareSequencing)
                    lastTakeoffExit = PredictedTakeoffExit(takeoffSchedulingList[0].droneToTakeoff.cmdList);
                //change the dronepad for takeoff
                takeoffSchedulingList[0].droneToTakeoff.position = dronepadToTakeoff.position;

                //Create points O (above dronepad with height H), O'(at the frontier of DMS pointing to delivery), and Q (d meters away from DMS)
                Vector3 O = new Vector3(dronepadToTakeoff.position.x, takeoffAltitude, dronepadToTakeoff.position.z); //Point O
                Vector3 P = extractWaypointFromMoveCmd(takeoffSchedulingList[0].droneToTakeoff.cmdList[3]); // Point P
                Vector3 P_ = new Vector3(P.x, takeoffAltitude, P.z); // Point P'
                Vector3 O_ = O + 200.0f * ((P_ - O).normalized); //Point O' //TODO: alterar tamanho da DMS (hardcoded agora) 
                //Vector3 F = new Vector3(dronepadToTakeoff.position.x, minimumFlightHeight, dronepadToTakeoff.position.z); // Point F
                //Vector3 Q = F + ((P - F).normalized) * 230.0f; //Point Q //TODO: alterar tamanho da DMS e d (hardcoded agora)

                Vector3[] waypoints = new Vector3[2];
                waypoints[0] = O;
                waypoints[1] = O_;
                //waypoints[2] = Q;

                takeoffSchedulingList[0].droneToTakeoff.cmdList = updateTakeoffRoute(takeoffSchedulingList[0].droneToTakeoff.cmdList, waypoints);
                GameObject drone = takeoffSchedulingList[0].droneToTakeoff.createGameObject();
                drone.GetComponent<droneWithPid>().detourOn = false; // DMS controlling the drone
                drone.GetComponent<droneWithPid>().stationControlerAssociated = this;
                dronepadToTakeoff.droneAssociated = drone;
                //Debug.Log(drone.name + " taking off");
                takeoffSchedulingList.RemoveAt(0);
                numberOfDronesThatTakenOff++;
                dronepadToTakeoff.timeInitWaitingResponse = presentTime;
            }
        }
    }

    void OnDestroy()
    {
        //debugStreamWrite.Flush();
        //debugStreamWrite.Close();
        // MiniMapController.RemoveMapObject(this.gameObject);
    }

    public void queueDroneToTakeOff(int numberOfSpawnedDrones, Dictionary<string, string> uavData, string[] cmdList)
    {
        // save new drone data
        uavObjectState state = new uavObjectState("drone " + numberOfSpawnedDrones.ToString(), "basicDrone");
        state.position = this.transform.position;
        state.uavData = uavObjectState.makeListFromDictionary(uavData);
        state.cmdList = cmdList;

        takeoffSchedulingList.Add(new Schedule('T', 1, null, Time.timeSinceLevelLoad, state));
    }

    public void readMessageFromUav(object msg, UAV uav)
    {
        if (msg.ToString().Contains("landed"))
        {
            numberOfDronesThatlanded++;
            //Debug.Log(uav + " landed.");
        }
    }

    internal void sendMessageToUav(object msg, UAV uav)
    {
        //air.routeMsgStationToUav(this, uav, msg);
    }

    private void OnTriggerEnter(Collider other)
    {
    }


    private void OnTriggerExit(Collider other)
    {
        //Debug.Log("OnTriggerExit: " + other.gameObject);
        if (other.GetType() != testSphereCollider.GetType() && other.name.Contains("drone"))
        {
            //Debug.DrawLine(this.transform.position, other.transform.position, Color.blue);
            droneWithPid droneDetected = other.GetComponent<droneWithPid>();
            droneDetected.detourOn = true;
            //Debug.Log(droneDetected.name + " detourOn true");
        }
    }

    private void OnTriggerStay(Collider other)
    {
        if (other.GetType() != testSphereCollider.GetType() && other.name.Contains("drone"))
        {
            Debug.DrawLine(this.transform.position, other.transform.position, Color.red);
            droneWithPid droneDetected = other.GetComponent<droneWithPid>();
            Vector3 target = droneDetected.target;
            if (target.x == this.transform.position.x && target.z == this.transform.position.z && !droneDetected.deliveryLanding && !droneDetected.landingIntention)
            {
                //TODO: colocar essas declaracoes em uma funcao dentro de droneWithPid
                droneDetected.landingIntention = true;
                droneDetected.detourOn = false;
                droneDetected.setHoldPosition(true);
                droneDetected.stationControlerAssociated = this;

                //Update path of the landing position
                droneDetected.target.x = dronepadToLand.position.x;
                droneDetected.target.y = 10.0f;
                droneDetected.target.z = dronepadToLand.position.z;
                updateLandingSite(droneDetected, dronepadToLand.position);

                //Debug.Log("Drone to land: " + droneDetected);

                landSchedulingList.Add(new Schedule('L', 2, droneDetected, Time.timeSinceLevelLoad, null));
            }

            //debugStreamWrite.WriteLine(Time.timeSinceLevelLoad.ToString() + "," + droneDetected.GetComponent<Rigidbody>().velocity.magnitude);
        }
    }

    internal Vector3 extractWaypointFromMoveCmd(String moveCmd)
    {
        Vector3 waypoint = new Vector3(0, 0, 0);
        string[] subCmd = moveCmd.Split(' ');
        for (int subCmdIndex = 0; subCmdIndex < subCmd.Length; subCmdIndex++)
        {
            if (subCmd[subCmdIndex].Contains("x"))
                waypoint.x = float.Parse(subCmd[subCmdIndex].Substring(1));

            if (subCmd[subCmdIndex].Contains("y"))
                waypoint.y = float.Parse(subCmd[subCmdIndex].Substring(1));

            if (subCmd[subCmdIndex].Contains("z"))
                waypoint.z = float.Parse(subCmd[subCmdIndex].Substring(1));
        }

        return waypoint;
    }
    /// <summary>
    /// Return new cmdList with new waypoints. It inserts new elements from position 2 on the cmdList. Substitutes position 2.
    /// </summary>
    internal string[] updateTakeoffRoute(string[] cmdList, Vector3[] waypoints)
    {
        int i = 0, j = 0, k = 0, L = cmdList.Length;
        int numberOfWaypoints = waypoints.Length;
        string[] tempCmdList = new string[L];
        tempCmdList = cmdList;
        cmdList = new string[L + numberOfWaypoints - 1];

        //Debug.Log("tempCmdList:");
        //for (int m = 0; m < tempCmdList.Length; m++)
        //{
        //    Debug.Log(tempCmdList[m]);
        //}
        //Debug.Log("tempCmdList: fim");

        while (k < L + numberOfWaypoints - 1)
        {
            if (k < 2 + numberOfWaypoints && k >= 2)
            {
                cmdList[k] = "move x" + waypoints[j].x + " y" + waypoints[j].y + " z" + waypoints[j].z;
                j++;
            }
            else
            {
                if (i != 2)
                {
                    cmdList[k] = tempCmdList[i];
                }
                else
                {
                    i++;
                    continue;
                }
                i++;
            }
            k++;
        }

        //Debug.Log("cmdList:");
        //for(int m = 0; m < cmdList.Length; m++)
        //{
        //    Debug.Log(cmdList[m]);
        //}
        //Debug.Log("cmdList: fim");

        return cmdList;
    }

    internal void updateLandingSite(droneWithPid drone, Vector3 landingSite)
    {
        int n = drone.cmdList.Length;
        if (n > 3)
        {
            drone.cmdList[n - 3] = "move x" + landingSite.x + " y" + 10.0f +
                    " z" + landingSite.z;
            drone.cmdList[n - 2] = "move x" + landingSite.x + " y" + (1) + " z" + landingSite.z;
        }
        else
        {
            Debug.Log("cmdList too short");
        }
    }

}
