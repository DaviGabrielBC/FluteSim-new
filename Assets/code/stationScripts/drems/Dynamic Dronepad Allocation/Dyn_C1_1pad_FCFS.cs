using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.XR;

public class Dyn_C1_1pad_FCFS : MonoBehaviour, IStationController
{
    // public Image icon;
    private Communication air;
    private const float SafetyTime = 18.7f; //time between schedules for takeoff
    private float presentTime;
    private const float timeTolerance = 0.2f;
    private float previousTimeScheduled;
    private bool waitingResponse = false;
    private float timeInitWaitingResponse;
    private float timeoutDroneToLand = 26f; //Tempo normalmente é 22s. 
    private int numberDronesToLand = 0;
    private const int maxNumberOfDronesToland = 6;
    private int numberOfDronesThatlanded = 0;
    private int numberOfDronesThatTakenOff = 0;

    Timer timerToSaveSchedulingList;


    SphereCollider testSphereCollider = new SphereCollider();

    //Stream debugStream;
    //StreamWriter debugStreamWrite;
    Stream schedulingStream;
    StreamWriter schedulingStreamWrite;

    //Dynamic Array to handle drones scheduling
    private List<Schedule> schedulingList;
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

    // Use this for initialization
    void Start()
    {
        schedulingList = new List<Schedule>();
        previousTimeScheduled = 0f;
        air = FindObjectOfType<Communication>();
        //debugStream = File.Open("station - " + this + ".csv", FileMode.OpenOrCreate);
        //debugStreamWrite = new StreamWriter(debugStream);
        //debugStreamWrite.WriteLine("time,velocity");
        //this.name = "Station";
        timeInitWaitingResponse = 0f;
        waitingResponse = false;
        numberDronesToLand = 0;

        //GameObject dronepadObject = Instantiate(Resources.Load("prefab/" + "Dronepad"), this.transform.position, Quaternion.identity) as GameObject;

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
        debugString += "," + schedulingList.Count;
        debugString += ",0";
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
            debugString += "," + schedulingList.Count;
            debugString += ",0";
            debugString += "," + numberOfDronesThatTakenOff;
            debugString += "," + numberOfDronesThatlanded;
            //Debug.Log(debugString);
            DataLogger.saveDataIntoFile(debugString, "schedulingList" + this.ToString(), "txt");

            timerToSaveSchedulingList.Duration = 10;
            timerToSaveSchedulingList.Run();
        }

        if (schedulingList.Count > 0 && !waitingResponse && presentTime - previousTimeScheduled > SafetyTime)
        {
            if (schedulingList[0].type == 'L')
            {
                if (schedulingList[0].droneToLand != null)
                {
                    schedulingList[0].droneToLand.GetComponent<droneWithPid>().setHoldPosition(false);
                    waitingResponse = true;
                    timeInitWaitingResponse = presentTime;
                }
                else
                {
                    schedulingList.RemoveAt(0); //Drone collided and it's not on the queue anymore
                    waitingResponse = false;
                }
                numberDronesToLand--;
            }
            else if (schedulingList[0].type == 'T')
            {
                GameObject drone = schedulingList[0].droneToTakeoff.createGameObject();
                drone.GetComponent<droneWithPid>().detourOn = true;
                drone.GetComponent<droneWithPid>().stationControlerAssociated = this;
                schedulingList.RemoveAt(0);
                previousTimeScheduled = presentTime;
                numberOfDronesThatTakenOff++;
            }
        }

        if (waitingResponse && presentTime - timeInitWaitingResponse > timeoutDroneToLand)
        {
            if (schedulingList.Count > 0)
                schedulingList.RemoveAt(0); //Drone timed out to land and probably collided
            waitingResponse = false;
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

        schedulingList.Add(new Schedule('T', 1, null, Time.timeSinceLevelLoad, state));
    }

    public void readMessageFromUav(object msg, UAV uav)
    {
        if (msg.ToString().Contains("landed"))
        {
            previousTimeScheduled = Time.timeSinceLevelLoad;
            waitingResponse = false;
            if (schedulingList.Count > 0)
                schedulingList.RemoveAt(0);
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
                if (numberDronesToLand >= maxNumberOfDronesToland)
                {
                    Vector3 Point = new Vector3(this.transform.position.x, droneDetected.transform.position.y, this.transform.position.z);
                    droneDetected.target = 2 * (droneDetected.transform.position) - Point;
                    droneDetected.UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();
                    //Debug.Log("Station saturated. Sending drone away");
                }
                else
                {
                    //TODO: colocar essas declaracoes em uma funcao dentro de droneWithPid
                    droneDetected.landingIntention = true;
                    droneDetected.setHoldPosition(true);
                    droneDetected.stationControlerAssociated = this;

                    //Debug.Log("Drone to land: " + droneDetected);

                    schedulingList.Add(new Schedule('L', 2, droneDetected, Time.timeSinceLevelLoad, null));
                    numberDronesToLand++;
                }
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
