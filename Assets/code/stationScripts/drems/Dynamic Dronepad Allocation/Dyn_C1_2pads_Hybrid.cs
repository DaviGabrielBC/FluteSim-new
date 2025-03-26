using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

public class Dyn_C1_2pads_Hybrid : MonoBehaviour, IStationController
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
    //private float takeoffAltitude = 40.0f;
    private Dronepad dronepad1;
    private Dronepad dronepad2;
    private float separationTime = 5.0f;

    private float timeAtLastQueueChange = 0.0f;
    private bool QueueFCFSNow = false;
    private float timeBetweenQueueChanges = 60.0f; //60s 

    Timer timerToSaveSchedulingList;


    SphereCollider testSphereCollider = new SphereCollider();

    //Stream debugStream;
    //StreamWriter debugStreamWrite;
    Stream schedulingStream;
    StreamWriter schedulingStreamWrite;

    //Dynamic Array to handle drones scheduling
    private List<Schedule> landSchedulingList;
    private List<Schedule> takeoffSchedulingList;
    private List<Schedule> FCFSSchedulingList;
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
        public float timeAtPreviousUse;
        public UAV lastDroneToLand;

        public Dronepad(Vector3 position, bool isAvaliable, Char type, float timeAtPreviousUse, UAV lastDroneToLand)
        {
            this.position = position;
            this.isAvailable = isAvaliable;
            this.type = type;
            this.timeAtPreviousUse = timeAtPreviousUse;
            this.lastDroneToLand = lastDroneToLand;

        }
    }

    // Use this for initialization
    void Start()
    {
        takeoffSchedulingList = new List<Schedule>();
        landSchedulingList = new List<Schedule>();
        FCFSSchedulingList = new List<Schedule>();

        minimumFlightHeight = PlayerPrefs.GetInt("minimumFlightHeight");

        //Different configurations for numberOfDronepads
        if (numberOfDronepads == 2)
        {
            //Here 1.5f is the half length of the dronepad itself
            Vector3 dronepadPosition = new Vector3(this.transform.position.x + safetyDistanceBetweenDronepads / 2.0f + 1.5f, this.transform.position.y, this.transform.position.z);
            dronepad1 = new Dronepad(dronepadPosition, true, 'D', 0f, null);
            GameObject dronepadForTakeoff = Instantiate(Resources.Load("prefab/" + "Dronepad"), dronepadPosition, Quaternion.identity) as GameObject;

            dronepadPosition = new Vector3(this.transform.position.x - safetyDistanceBetweenDronepads / 2.0f - 1.5f, this.transform.position.y, this.transform.position.z);
            dronepad2 = new Dronepad(dronepadPosition, true, 'D', 0f, null);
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
        debugString += "," + FCFSSchedulingList.Count;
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

        if (presentTime - timeAtLastQueueChange > timeBetweenQueueChanges)
        {
            if (QueueFCFSNow)
            {
                SplitSchedules();
                QueueFCFSNow = false;
                //Debug.Log("LandingFirst Now");
            }
            else
            {
                CombineSchedules();
                QueueFCFSNow = true;
                //Debug.Log("FCFS Now");
            }
            timeAtLastQueueChange = presentTime;
        }

        if (timerToSaveSchedulingList.Finished)
        {
            string debugString = presentTime.ToString();
            /*debugString += ",";
            foreach (Schedule element in schedulingList)
            {
                debugString += (element.type + " ");
            }*/
            debugString += "," + FCFSSchedulingList.Count;
            debugString += "," + takeoffSchedulingList.Count;
            debugString += "," + landSchedulingList.Count;
            debugString += "," + numberOfDronesThatTakenOff;
            debugString += "," + numberOfDronesThatlanded;
            //Debug.Log(debugString);
            DataLogger.saveDataIntoFile(debugString, "schedulingList" + this.ToString(), "txt");

            timerToSaveSchedulingList.Duration = 10;
            timerToSaveSchedulingList.Run();
        }

        if (QueueFCFSNow)
        {
            if (presentTime - dronepad1.timeAtPreviousUse > separationTime)
            {
                if (FCFSSchedulingList.Count > 0 && dronepad1.lastDroneToLand == null)
                {
                    if (FCFSSchedulingList[0].type == 'L')
                    {
                        if (FCFSSchedulingList[0].droneToLand != null)
                        {
                            droneWithPid droneToLand = FCFSSchedulingList[0].droneToLand.GetComponent<droneWithPid>();
                            //Update path of the landing position
                            droneToLand.target.x = dronepad1.position.x;
                            droneToLand.target.y = 10.0f;
                            droneToLand.target.z = dronepad1.position.z;
                            updateLandingSite(droneToLand, dronepad1.position);

                            //Clears for Landing
                            FCFSSchedulingList[0].droneToLand.GetComponent<droneWithPid>().setHoldPosition(false);
                            dronepad1.lastDroneToLand = droneToLand;
                            dronepad1.timeAtPreviousUse = presentTime;
                            FCFSSchedulingList.RemoveAt(0);
                        }
                        else
                        {
                            FCFSSchedulingList.RemoveAt(0); //Drone collided 
                        }
                    }
                    else if (dronepad1.lastDroneToLand == null)
                    {
                        //change the dronepad for takeoff
                        FCFSSchedulingList[0].droneToTakeoff.position = dronepad1.position;

                        //Create points O (above dronepad with height H), O'(at the frontier of DMS pointing to delivery), and Q (d meters away from DMS)
                        //Vector3 O = new Vector3(dronepad1.position.x, takeoffAltitude, dronepad1.position.z); //Point O
                        //Vector3 P = extractWaypointFromMoveCmd(takeoffSchedulingList[0].droneToTakeoff.cmdList[3]); // Point P
                        //Vector3 P_ = new Vector3(P.x, takeoffAltitude, P.z); // Point P'
                        //Vector3 O_ = O + 200.0f * ((P_ - O).normalized); //Point O' //TODO: alterar tamanho da DMS (hardcoded agora) 
                        Vector3 F = new Vector3(dronepad1.position.x, minimumFlightHeight, dronepad1.position.z); // Point F
                                                                                                                  //Vector3 Q = F + ((P - F).normalized) * 230.0f; //Point Q //TODO: alterar tamanho da DMS e d (hardcoded agora)

                        Vector3[] waypoints = new Vector3[1];
                        waypoints[0] = F;
                        //waypoints[0] = O;
                        //waypoints[1] = O_;
                        //waypoints[2] = Q;

                        FCFSSchedulingList[0].droneToTakeoff.cmdList = updateTakeoffRoute(FCFSSchedulingList[0].droneToTakeoff.cmdList, waypoints);
                        GameObject drone = FCFSSchedulingList[0].droneToTakeoff.createGameObject();
                        drone.GetComponent<droneWithPid>().detourOn = false; // DMS controlling the drone
                        drone.GetComponent<droneWithPid>().stationControlerAssociated = this;

                        //Debug.Log(drone.name + " taking off");
                        FCFSSchedulingList.RemoveAt(0);
                        numberOfDronesThatTakenOff++;
                        dronepad1.timeAtPreviousUse = presentTime;
                    }
                }
            }

            if (presentTime - dronepad2.timeAtPreviousUse > separationTime)
            {
                if (FCFSSchedulingList.Count > 0 && dronepad2.lastDroneToLand == null)
                {
                    if (FCFSSchedulingList[0].type == 'L')
                    {
                        if (FCFSSchedulingList[0].droneToLand != null)
                        {
                            droneWithPid droneToLand = FCFSSchedulingList[0].droneToLand.GetComponent<droneWithPid>();
                            //Update path of the landing position
                            droneToLand.target.x = dronepad2.position.x;
                            droneToLand.target.y = 10.0f;
                            droneToLand.target.z = dronepad2.position.z;
                            updateLandingSite(droneToLand, dronepad2.position);

                            //Clears for Landing
                            FCFSSchedulingList[0].droneToLand.GetComponent<droneWithPid>().setHoldPosition(false);
                            dronepad2.lastDroneToLand = droneToLand;
                            dronepad2.timeAtPreviousUse = presentTime;
                            FCFSSchedulingList.RemoveAt(0);
                        }
                        else
                        {
                            FCFSSchedulingList.RemoveAt(0); //Drone collided 
                        }
                    }
                    else if (dronepad2.lastDroneToLand == null)
                    {
                        //change the dronepad for takeoff
                        FCFSSchedulingList[0].droneToTakeoff.position = dronepad2.position;

                        //Create points O (above dronepad with height H), O'(at the frontier of DMS pointing to delivery), and Q (d meters away from DMS)
                        //Vector3 O = new Vector3(dronepad1.position.x, takeoffAltitude, dronepad1.position.z); //Point O
                        //Vector3 P = extractWaypointFromMoveCmd(takeoffSchedulingList[0].droneToTakeoff.cmdList[3]); // Point P
                        //Vector3 P_ = new Vector3(P.x, takeoffAltitude, P.z); // Point P'
                        //Vector3 O_ = O + 200.0f * ((P_ - O).normalized); //Point O' //TODO: alterar tamanho da DMS (hardcoded agora) 
                        Vector3 F = new Vector3(dronepad2.position.x, minimumFlightHeight, dronepad2.position.z); // Point F
                                                                                                                  //Vector3 Q = F + ((P - F).normalized) * 230.0f; //Point Q //TODO: alterar tamanho da DMS e d (hardcoded agora)

                        Vector3[] waypoints = new Vector3[1];
                        waypoints[0] = F;
                        //waypoints[0] = O;
                        //waypoints[1] = O_;
                        //waypoints[2] = Q;

                        FCFSSchedulingList[0].droneToTakeoff.cmdList = updateTakeoffRoute(FCFSSchedulingList[0].droneToTakeoff.cmdList, waypoints);
                        GameObject drone = FCFSSchedulingList[0].droneToTakeoff.createGameObject();
                        drone.GetComponent<droneWithPid>().detourOn = false; // DMS controlling the drone
                        drone.GetComponent<droneWithPid>().stationControlerAssociated = this;

                        //Debug.Log(drone.name + " taking off");
                        FCFSSchedulingList.RemoveAt(0);
                        numberOfDronesThatTakenOff++;
                        dronepad2.timeAtPreviousUse = presentTime;
                    }
                }
            }
        }
        else
        {
            if (presentTime - dronepad1.timeAtPreviousUse > separationTime)
            {
                if (landSchedulingList.Count > 0)
                {
                    if (landSchedulingList[0].droneToLand != null)
                    {
                        droneWithPid droneToLand = landSchedulingList[0].droneToLand.GetComponent<droneWithPid>();
                        //Update path of the landing position
                        droneToLand.target.x = dronepad1.position.x;
                        droneToLand.target.y = 10.0f;
                        droneToLand.target.z = dronepad1.position.z;
                        updateLandingSite(droneToLand, dronepad1.position);

                        //Clears for Landing
                        landSchedulingList[0].droneToLand.GetComponent<droneWithPid>().setHoldPosition(false);
                        dronepad1.lastDroneToLand = droneToLand;
                        dronepad1.timeAtPreviousUse = presentTime;
                        landSchedulingList.RemoveAt(0);
                    }
                    else
                    {
                        landSchedulingList.RemoveAt(0); //Drone collided 
                    }
                }
                else if (takeoffSchedulingList.Count > 0 && dronepad1.lastDroneToLand == null)
                {
                    //change the dronepad for takeoff
                    takeoffSchedulingList[0].droneToTakeoff.position = dronepad1.position;

                    //Create points O (above dronepad with height H), O'(at the frontier of DMS pointing to delivery), and Q (d meters away from DMS)
                    //Vector3 O = new Vector3(dronepad1.position.x, takeoffAltitude, dronepad1.position.z); //Point O
                    //Vector3 P = extractWaypointFromMoveCmd(takeoffSchedulingList[0].droneToTakeoff.cmdList[3]); // Point P
                    //Vector3 P_ = new Vector3(P.x, takeoffAltitude, P.z); // Point P'
                    //Vector3 O_ = O + 200.0f * ((P_ - O).normalized); //Point O' //TODO: alterar tamanho da DMS (hardcoded agora) 
                    Vector3 F = new Vector3(dronepad1.position.x, minimumFlightHeight, dronepad1.position.z); // Point F
                                                                                                              //Vector3 Q = F + ((P - F).normalized) * 230.0f; //Point Q //TODO: alterar tamanho da DMS e d (hardcoded agora)

                    Vector3[] waypoints = new Vector3[1];
                    waypoints[0] = F;
                    //waypoints[0] = O;
                    //waypoints[1] = O_;
                    //waypoints[2] = Q;

                    takeoffSchedulingList[0].droneToTakeoff.cmdList = updateTakeoffRoute(takeoffSchedulingList[0].droneToTakeoff.cmdList, waypoints);
                    GameObject drone = takeoffSchedulingList[0].droneToTakeoff.createGameObject();
                    drone.GetComponent<droneWithPid>().detourOn = false; // DMS controlling the drone
                    drone.GetComponent<droneWithPid>().stationControlerAssociated = this;
                    //Debug.Log(drone.name + " taking off");
                    takeoffSchedulingList.RemoveAt(0);
                    numberOfDronesThatTakenOff++;
                    dronepad1.timeAtPreviousUse = presentTime;
                }
            }

            if (presentTime - dronepad2.timeAtPreviousUse > separationTime)
            {
                if (landSchedulingList.Count > 0)
                {
                    if (landSchedulingList[0].droneToLand != null)
                    {
                        droneWithPid droneToLand = landSchedulingList[0].droneToLand.GetComponent<droneWithPid>();
                        //Update path of the landing position
                        droneToLand.target.x = dronepad2.position.x;
                        droneToLand.target.y = 10.0f;
                        droneToLand.target.z = dronepad2.position.z;
                        updateLandingSite(droneToLand, dronepad2.position);

                        //Clears for Landing
                        landSchedulingList[0].droneToLand.GetComponent<droneWithPid>().setHoldPosition(false);
                        dronepad2.lastDroneToLand = droneToLand;
                        dronepad2.timeAtPreviousUse = presentTime;
                        landSchedulingList.RemoveAt(0);
                    }
                    else
                    {
                        landSchedulingList.RemoveAt(0); //Drone collided 
                    }
                }
                else if (takeoffSchedulingList.Count > 0 && dronepad2.lastDroneToLand == null)
                {
                    //change the dronepad for takeoff
                    takeoffSchedulingList[0].droneToTakeoff.position = dronepad2.position;

                    //Create points O (above dronepad with height H), O'(at the frontier of DMS pointing to delivery), and Q (d meters away from DMS)
                    //Vector3 O = new Vector3(dronepad1.position.x, takeoffAltitude, dronepad1.position.z); //Point O
                    //Vector3 P = extractWaypointFromMoveCmd(takeoffSchedulingList[0].droneToTakeoff.cmdList[3]); // Point P
                    //Vector3 P_ = new Vector3(P.x, takeoffAltitude, P.z); // Point P'
                    //Vector3 O_ = O + 200.0f * ((P_ - O).normalized); //Point O' //TODO: alterar tamanho da DMS (hardcoded agora) 
                    Vector3 F = new Vector3(dronepad2.position.x, minimumFlightHeight, dronepad2.position.z); // Point F
                                                                                                              //Vector3 Q = F + ((P - F).normalized) * 230.0f; //Point Q //TODO: alterar tamanho da DMS e d (hardcoded agora)

                    Vector3[] waypoints = new Vector3[1];
                    waypoints[0] = F;
                    //waypoints[0] = O;
                    //waypoints[1] = O_;
                    //waypoints[2] = Q;

                    takeoffSchedulingList[0].droneToTakeoff.cmdList = updateTakeoffRoute(takeoffSchedulingList[0].droneToTakeoff.cmdList, waypoints);
                    GameObject drone = takeoffSchedulingList[0].droneToTakeoff.createGameObject();
                    drone.GetComponent<droneWithPid>().detourOn = false; // DMS controlling the drone
                    drone.GetComponent<droneWithPid>().stationControlerAssociated = this;

                    //Debug.Log(drone.name + " taking off");
                    takeoffSchedulingList.RemoveAt(0);
                    numberOfDronesThatTakenOff++;
                    dronepad2.timeAtPreviousUse = presentTime;
                }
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

        if (QueueFCFSNow)
        {
            FCFSSchedulingList.Add(new Schedule('T', 1, null, Time.timeSinceLevelLoad, state));
        }
        else
        {
            takeoffSchedulingList.Add(new Schedule('T', 1, null, Time.timeSinceLevelLoad, state));
        }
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


        //DAC-2 Total DMS control code below
        //if (other.GetType() != testSphereCollider.GetType() && other.name.Contains("drone"))
        //{
        //    //Debug.DrawLine(this.transform.position, other.transform.position, Color.blue);
        //    droneWithPid droneDetected = other.GetComponent<droneWithPid>();
        //    droneDetected.detourOn = true;
        //    //Debug.Log(droneDetected.name + " detourOn true");
        //}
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

                //Debug.Log("Drone to land: " + droneDetected);

                if (QueueFCFSNow)
                {
                    FCFSSchedulingList.Add(new Schedule('L', 2, droneDetected, Time.timeSinceLevelLoad, null));
                }
                else
                {
                    landSchedulingList.Add(new Schedule('L', 2, droneDetected, Time.timeSinceLevelLoad, null));
                }

            }

            if (!droneDetected.landingIntention && target.x != this.transform.position.x && target.z != this.transform.position.z)
            {
                droneDetected.detourOn = true;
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

    public void CombineSchedules()
    {
        // Clear the existing FCFSSchedulingList if needed
        FCFSSchedulingList.Clear();

        // Add all elements from landSchedulingList to FCFSSchedulingList
        FCFSSchedulingList.AddRange(landSchedulingList);

        // Add all elements from takeoffSchedulingList to FCFSSchedulingList
        FCFSSchedulingList.AddRange(takeoffSchedulingList);

        // Sort the list in descending order of entryTime
        FCFSSchedulingList.Sort((a, b) => b.entryTime.CompareTo(a.entryTime));

        landSchedulingList.Clear();
        takeoffSchedulingList.Clear();
    }

    public void SplitSchedules()
    {
        // We assume that the two queues is sorted
        // Clear the existing landSchedulingList and takeoffSchedulingList
        landSchedulingList.Clear();
        takeoffSchedulingList.Clear();

        // Iterate through the FCFSSchedulingList and separate the schedules
        foreach (var schedule in FCFSSchedulingList)
        {
            if (schedule.type == 'L')
            {
                landSchedulingList.Add(schedule);
            }
            else if (schedule.type == 'T')
            {
                takeoffSchedulingList.Add(schedule);
            }
        }

        FCFSSchedulingList.Clear();
    }

}
