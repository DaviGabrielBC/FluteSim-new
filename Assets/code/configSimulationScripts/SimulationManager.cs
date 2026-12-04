using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System.Xml.Serialization;
using System;
using System.IO;
using UnityEngine.SceneManagement;
using System.Threading;

/// <summary>
/// This script is called by emptyPlane scene and after simTime period calls the test scene so that next case is loaded
/// and executed. This script reads data from config.xml file and saves number of alive drones (drones that did not 
/// collide) in the summary output file. 
/// </summary>
public class SimulationManager : MonoBehaviour
{
    public static string folderName;
    // Use this for initialization
    //double startTime;
    //Stream outputStream;
    //StreamWriter outputStreamWriter;
    Stream summaryStream;
    StreamWriter summaryStremWrite;

    Timer droneSpawnTimer;
    int numberOfDrones;
    int numberOfSpawnedDrones = 0;
    int rangexz, rangey;
    int numberOfMoveCmds;
    int minimumFlightHeight;
    int collisionAvoidanceApproach;
    float droneMaxInitialSpeed;
    float averageArrivalRate;

    string successfulDroneNumberDirectory;
    int numberOfSuccessfulDrones = 0;
    int numberOfLaunchedStableTimeDrones = 0;
    bool endOutput = false;
    double startRealTime;
    //Stream numberOfCollidedDronesStream;
    //StreamWriter numberOfCollidedDronesStreamWrite;
    int maximumStableTime;
    int minimumStableTime;
    int numberOfCollisions = 0;                                           // only collisions during the stable time
    Timer timerToDefineTheStableTime;
    List<int> accumulatedNumberOfCollisionsPerInterval = new List<int>(); // accumulated number of Collisions per interval
    bool startedTimerToDefineTheStableTime = false;
    List<int> numberOfCollisionsPerInterval = new List<int>(); // number of Collisions per interval
    int numberOfSuccessfulTrips = 0;
    int totalNumberOfCollisions = 0;                                       // including collisions before the stable time
    /*Stream numberOfSuccessfulTripsStream;
    StreamWriter numberOfSuccessfulTripsStreamWrite;*/
    List<int> numberOfSuccessfulTripsPerInterval = new List<int>(); // number of successful trips per interval

    int[] numberOfDronesThatTransittedToState = new int[38];
    int[] numberOfDronesThatReachedState = new int[14];
    double[] probabilityOfDronesTransitToState = new double[38];

    //int targetFrameRate = 60;
    GameObject startStation;

    /* Airspace structure switches for standalone builds (off by default, and always off in the Editor):
     * "-nearestStation 1": a drone departs from and returns to the station nearest to its delivery point, instead of a
     * station drawn at random (with stations on opposite sides of the delivery area, random stations send the two
     * stations' flows across each other).
     * "-splitAltitudes 1": the outbound cruise is splitAltitudeOffset above the return cruise (60 m and 30 m by
     * default), so that outbound and returning drones on the same line never meet head-on; the stations also send
     * departing drones out at the outbound altitude (Stat_C2_2pads). The offset is one safety radius, so drones on
     * different layers are not in conflict for the avoidance approaches either. */
    static readonly bool nearestStation = CommandLineArgs.GetInt("-nearestStation", 0) == 1;
    public static readonly bool splitAltitudes = CommandLineArgs.GetInt("-splitAltitudes", 0) == 1;
    public const int splitAltitudeOffset = 30;
    /* "-speedSpread S": each drone's cruise speed is drawn uniformly in [1 - S, 1 + S] times the usual speed (mixed
     * drone types and payloads), so faster drones catch up with slower ones on the same route. */
    static readonly float speedSpread = CommandLineArgs.GetFloat("-speedSpread", 0);
    static readonly System.Random speedRandom = new System.Random(20261129);
    Vector3 startLocation;

    int executionNumber = -1;

    // -encounterTest 1 (builds only): controlled pairs of drones instead of Poisson arrivals (see EncounterTest.cs)
    bool encounterTestMode = false;

    #region Properties
    public int Rangexz
    {
        get
        {
            return rangexz;
        }
    }

    public Vector3 StartLocation
    {
        get
        {
            return startLocation;
        }
    }
    #endregion

    List<GameObject> stationsList = new List<GameObject>();
    void setStationsLocations()
    {
        int numberOfStations = PlayerPrefs.GetInt("numberOfStationsScenario");

        // Predefined positions for up to 4 stations
        Vector3[] stationPositions = {
        new Vector3(0, 1, -700),
        new Vector3(0, 1, 700),
        new Vector3(700, 1, 0),
        new Vector3(-700, 1, 0)
         };

        // Ensure numberOfStations does not exceed available positions
        numberOfStations = Mathf.Clamp(numberOfStations, 1, stationPositions.Length);

        for (int i = 0; i < numberOfStations; i++)
        {
            GameObject station = Instantiate(Resources.Load<GameObject>("prefab/baseStation"), stationPositions[i], Quaternion.identity);
            station.name = $"Station{i + 1}"; // Assign unique name
            station.AddComponent<Stat_C2_2pads>();
            stationsList.Add(station);
        }
   
    }

    public void increaseNumberOfSuccessfulDrones()
    {
        Interlocked.Increment(ref numberOfSuccessfulDrones);
    }

    List<Vector3> startLocations = new List<Vector3>();
    void setStartLocations()
    {
        //int numberOfStartLocations = 100;

        /*if (numberOfDrones < 50)
        {
            numberOfStartLocations = numberOfDrones;
        }
        else
        {
            numberOfStartLocations = 30;
        }*/

        /* Put dronepads along the edges of a square so that each dronepad can contain the drone (~2m) + 1m for 
         * safety = 3 m */
        int numberOfDronepadsPerEdge = 25;
        int safetyLength = 40;
        float squareVertexLocation = (safetyLength * numberOfDronepadsPerEdge /*- safetyLength*/) / 2f;
        // top of the square
        for (int i = 0; i < numberOfDronepadsPerEdge /*- 1*/; i++)
        {
            startLocations.Add(new Vector3(-squareVertexLocation + safetyLength * i, 1, squareVertexLocation));
        }
        // right of the square
        for (int i = 0; i < numberOfDronepadsPerEdge /*- 1*/; i++)
        {
            startLocations.Add(new Vector3(squareVertexLocation, 1, squareVertexLocation - safetyLength * i));
        }
        // bottom of the square
        for (int i = 0; i < numberOfDronepadsPerEdge /*- 1*/; i++)
        {
            startLocations.Add(new Vector3(squareVertexLocation - safetyLength * i, 1, -squareVertexLocation));
        }
        // left of the square
        for (int i = 0; i < numberOfDronepadsPerEdge /*- 1*/; i++)
        {
            startLocations.Add(new Vector3(-squareVertexLocation, 1, -squareVertexLocation + safetyLength * i));
        }
    }
    // Increase number of collisions happened during the stable time
    public void increaseNumberOfCollisions()
    {
        Interlocked.Increment(ref numberOfCollisions);
    }
    public void increaseTotalNumberOfCollisions()
    {
        Interlocked.Increment(ref totalNumberOfCollisions);
    }
    public void increaseNumberOfSuccessfulTripsPerInterval()
    {
        Interlocked.Increment(ref numberOfSuccessfulTrips);
    }
    /*public void decreaseNumberOfLaunchedDrones()
    {
        numberOfLaunchedDrones--;
    }*/
    //int droneStartLocationIndex = 0;
    //int testI = 0;
    void spawnDroneDrems()
    {
        if (numberOfSpawnedDrones < numberOfDrones)
        {
            // startLocation = startLocations[UnityEngine.Random.Range(0, 100)];
            int numberOfStations = PlayerPrefs.GetInt("numberOfStationsScenario");
            startStation = stationsList[UnityEngine.Random.Range(0, numberOfStations)];
            //startLocation = new Vector3(0, 1, -700);
            /*if (testI == 0)
            {
                startLocation = new Vector3(0, 1, 0);// startLocations[UnityEngine.Random.Range(0, 100)];
            }
            else if (testI == 1)
            {
                startLocation = new Vector3(200, 1, 0);
            }
            else if (testI == 3)
            {
                startLocation = new Vector3(0, 1, 0);
            } else if (testI == 4)
            {
                startLocation = new Vector3(0, 1, 100);
            } else
            {
                startLocation = new Vector3(100, 1, 100);
            }*/
            /*if (droneStartLocationIndex == startLocations.Count - 1)
            {
                droneStartLocationIndex = 0;
            }
            else
            {
                droneStartLocationIndex++;
            }*/

            bool canAdd = false;
            int trys = 0;
            int maxNumberOfTrys = 1000;

            // check if there is already an object in startLocation 
            while (!canAdd)
            {
                canAdd = true;
                trys++;

                /*if (there is already an object in startLocation)
                {
                    canAdd = false;
                    break;
                }*/

                if (trys >= maxNumberOfTrys)
                {
                    Debug.Log("satruation");
                    break;
                }
            }
            if (canAdd)
            {
                Dictionary<string, string> uavData = new Dictionary<string, string>();
                uavData["weight"] = "6";
                uavData["speed"] = "0";
                uavData["max_speed"] = "1000";
                uavData["chrg"] = "0";

                int numberOfCmds = numberOfMoveCmds + 9;
                string[] cmdList = new string[numberOfCmds];
                bool[] cmdListStrength = new bool[numberOfCmds];

                cmdList[0] = "powerON";
                cmdListStrength[0] = true;

                double speed;
                if (collisionAvoidanceApproach == 6)
                {
                    // Geometric strategy proposal (GeoDrone): choose a random value between half and maximum drone velocity
                    speed = UnityEngine.Random.Range(droneMaxInitialSpeed / 2, droneMaxInitialSpeed);
                } else
                {
                    // Literature geometric strategy (formation flight): does not vary velocity between drones
                    speed = droneMaxInitialSpeed;
                    // -speedSpread: each drone gets its own cruise speed (separate random stream, so the arrivals and
                    // delivery points are drawn as without the switch)
                    if (speedSpread > 0)
                        speed = droneMaxInitialSpeed * (1 + speedSpread * (2 * speedRandom.NextDouble() - 1));
                }

                cmdList[1] = "setSpeed " + speed.ToString();
                cmdListStrength[1] = true;
                /*if (testI == 3)
                {
                    cmdList[1] = "setSpeed " + 15.ToString();
                } else if (testI == 4)
                {
                    cmdList[1] = "setSpeed " + Vector3.Magnitude(new Vector3(15, 0, -14.5f)).ToString();
                }*/
                // take off
                int takeOffHeight = minimumFlightHeight + UnityEngine.Random.Range(0, rangey) * 10;
                cmdList[2] = "move x" + startStation.transform.position.x + " y" + (takeOffHeight) + " z" +
                    startStation.transform.position.z;
                //cmdList[2] = "move x" + startLocation.x + " y" + (takeOffHeight) + " z" +
                //    startLocation.z;

                cmdListStrength[2] = false;
                //cmdList[3] = "move " + " y" + (10) + " r";
                // go to one or more destinations
                Vector3 firstDeliveryPoint = Vector3.zero;
                for (int k = 3; k < 3 + numberOfMoveCmds; k++)
                {
                    Vector3 endLocation = new Vector3(UnityEngine.Random.Range(-rangexz, rangexz),
                        takeOffHeight, UnityEngine.Random.Range(-rangexz, rangexz)); // getRandomVector();
                    if (splitAltitudes)
                        endLocation.y = takeOffHeight + splitAltitudeOffset;
                    if (k == 3)
                        firstDeliveryPoint = endLocation;
                    /*if (testI == 0)
                    {
                        endLocation = new Vector3(200, takeOffHeight, 0);
                        testI++;
                    }
                    else if (testI == 1)
                    {
                        endLocation = new Vector3(0, takeOffHeight, 0);
                        testI++;
                    }
                    else if (testI == 3)
                    {
                        endLocation = new Vector3(100, takeOffHeight, 100);
                        testI++;
                    }
                    else if (testI == 4)
                    {
                        endLocation = new Vector3(0, takeOffHeight, 100);
                        testI++;
                    }
                    else
                    {
                        endLocation = new Vector3(100, takeOffHeight, -100);
                    }*/
                    cmdList[k] = "move  x" + endLocation.x.ToString() + "  y" + endLocation.y.ToString() + " z" +
                        endLocation.z.ToString();
                    cmdListStrength[k] = true;
                }
                if (nearestStation)
                {
                    // the station drawn above is replaced by the one nearest to the delivery point (horizontally)
                    float nearest = float.MaxValue;
                    foreach (GameObject station in stationsList)
                    {
                        Vector3 offset = station.transform.position - firstDeliveryPoint;
                        offset.y = 0;
                        if (offset.magnitude < nearest)
                        {
                            nearest = offset.magnitude;
                            startStation = station;
                        }
                    }
                    cmdList[2] = "move x" + startStation.transform.position.x + " y" + (takeOffHeight) + " z" +
                        startStation.transform.position.z;
                }
                // land, wait for some time to deliver parcel, and takeoff again
                cmdList[3 + numberOfMoveCmds] = "move y" + 1;
                cmdListStrength[3 + numberOfMoveCmds] = true;
                cmdList[4 + numberOfMoveCmds] = "wait s10";
                cmdListStrength[4 + numberOfMoveCmds] = true;
                cmdList[5 + numberOfMoveCmds] = "move y" + (takeOffHeight);
                cmdListStrength[5 + numberOfMoveCmds] = false;
                // go back to start location, land, and power off
                cmdList[6 + numberOfMoveCmds] = "move x" + startStation.transform.position.x + " y" + (takeOffHeight) +
                    " z" + startStation.transform.position.z;
                //cmdList[6 + numberOfMoveCmds] = "move x" + startLocation.x + " y" + (takeOffHeight) +
                //    " z" + startLocation.z;
                cmdListStrength[6 + numberOfMoveCmds] = true;
                cmdList[7 + numberOfMoveCmds] = "move x" + startStation.transform.position.x + " y" + (1) + " z" + startStation.transform.position.z;
                //cmdList[7 + numberOfMoveCmds] = "move x" + startLocation.x + " y" + (1) + " z" + startLocation.z;
                cmdListStrength[7 + numberOfMoveCmds] = true;
                cmdList[8 + numberOfMoveCmds] = "powerOFF";
                cmdListStrength[8 + numberOfMoveCmds] = true;

                IStationController startStationScript = startStation.GetComponent<IStationController>();
                if (startStationScript != null)
                {
                    startStationScript.queueDroneToTakeOff(numberOfSpawnedDrones, uavData, cmdList);
                }
            }
            numberOfSpawnedDrones++;
            droneSpawnTimer.Duration = - (float)Math.Log(1 - UnityEngine.Random.Range(0f, 1f)) / averageArrivalRate; //10; // 0.01f;
            if (numberOfSpawnedDrones < numberOfDrones)
                droneSpawnTimer.Run();

            if (Time.timeSinceLevelLoad > minimumStableTime)
            {
                numberOfLaunchedStableTimeDrones++;
            }
        }
    }

    void spawnDrone()
    {
        if (numberOfSpawnedDrones < numberOfDrones)
        {
            startLocation = startLocations[UnityEngine.Random.Range(0, 100)];
            /*if (testI == 0)
            {
                startLocation = new Vector3(0, 1, 0);// startLocations[UnityEngine.Random.Range(0, 100)];
            }
            else if (testI == 1)
            {
                startLocation = new Vector3(200, 1, 0);
            }
            else if (testI == 3)
            {
                startLocation = new Vector3(0, 1, 0);
            } else if (testI == 4)
            {
                startLocation = new Vector3(0, 1, 100);
            } else
            {
                startLocation = new Vector3(100, 1, 100);
            }*/
            /*if (droneStartLocationIndex == startLocations.Count - 1)
            {
                droneStartLocationIndex = 0;
            }
            else
            {
                droneStartLocationIndex++;
            }*/

            bool canAdd = false;
            int trys = 0;
            int maxNumberOfTrys = 1000;

            // check if there is already an object in startLocation 
            while (!canAdd)
            {
                canAdd = true;
                trys++;

                /*if (there is already an object in startLocation)
                {
                    canAdd = false;
                    break;
                }*/

                if (trys >= maxNumberOfTrys)
                {
                    Debug.Log("satruation");
                    break;
                }
            }
            if (canAdd)
            {
                Dictionary<string, string> uavData = new Dictionary<string, string>();
                uavData["weight"] = "6";
                uavData["speed"] = "0";
                uavData["max_speed"] = "1000";
                uavData["chrg"] = "0";

                int numberOfCmds = numberOfMoveCmds + 9;
                string[] cmdList = new string[numberOfCmds];
                bool[] cmdListStrength = new bool[numberOfCmds];

                cmdList[0] = "powerON";
                cmdListStrength[0] = true;

                double speed;
                if (collisionAvoidanceApproach == 6)
                {
                    // Geometric strategy proposal (GeoDrone): choose a random value between half and maximum drone velocity
                    speed = UnityEngine.Random.Range(droneMaxInitialSpeed / 2, droneMaxInitialSpeed);
                }
                else
                {
                    // Literature geometric strategy (formation flight): does not vary velocity between drones
                    speed = droneMaxInitialSpeed;
                }

                cmdList[1] = "setSpeed " + speed.ToString();
                cmdListStrength[1] = true;
                /*if (testI == 3)
                {
                    cmdList[1] = "setSpeed " + 15.ToString();
                } else if (testI == 4)
                {
                    cmdList[1] = "setSpeed " + Vector3.Magnitude(new Vector3(15, 0, -14.5f)).ToString();
                }*/
                // take off
                int takeOffHeight = minimumFlightHeight + UnityEngine.Random.Range(0, rangey) * 10;
                cmdList[2] = "move x" + startLocation.x + " y" + (takeOffHeight) + " z" +
                    startLocation.z;
                cmdListStrength[2] = false;
                //cmdList[3] = "move " + " y" + (10) + " r";
                // go to one or more destinations
                for (int k = 3; k < 3 + numberOfMoveCmds; k++)
                {
                    Vector3 endLocation = new Vector3(UnityEngine.Random.Range(-rangexz, rangexz),
                        takeOffHeight, UnityEngine.Random.Range(-rangexz, rangexz)); // getRandomVector();
                    /*if (testI == 0)
                    {
                        endLocation = new Vector3(200, takeOffHeight, 0);
                        testI++;
                    }
                    else if (testI == 1)
                    {
                        endLocation = new Vector3(0, takeOffHeight, 0);
                        testI++;
                    }
                    else if (testI == 3)
                    {
                        endLocation = new Vector3(100, takeOffHeight, 100);
                        testI++;
                    }
                    else if (testI == 4)
                    {
                        endLocation = new Vector3(0, takeOffHeight, 100);
                        testI++;
                    }
                    else
                    {
                        endLocation = new Vector3(100, takeOffHeight, -100);
                    }*/
                    cmdList[k] = "move  x" + endLocation.x.ToString() + "  y" + endLocation.y.ToString() + " z" +
                        endLocation.z.ToString();
                    cmdListStrength[k] = true;
                }
                // land, wait for some time to deliver parcel, and takeoff again
                cmdList[3 + numberOfMoveCmds] = "move y" + 1;
                cmdListStrength[3 + numberOfMoveCmds] = true;
                cmdList[4 + numberOfMoveCmds] = "wait s10";
                cmdListStrength[4 + numberOfMoveCmds] = true;
                cmdList[5 + numberOfMoveCmds] = "move y" + (takeOffHeight);
                cmdListStrength[5 + numberOfMoveCmds] = false;
                // go back to start location, land, and power off
                cmdList[6 + numberOfMoveCmds] = "move x" + startLocation.x + " y" + (takeOffHeight) + " z" +
                    startLocation.z;
                cmdListStrength[6 + numberOfMoveCmds] = true;
                cmdList[7 + numberOfMoveCmds] = "move x" + startLocation.x + " y" + (1) + " z" + startLocation.z;
                cmdListStrength[7 + numberOfMoveCmds] = true;
                cmdList[8 + numberOfMoveCmds] = "powerOFF";
                cmdListStrength[8 + numberOfMoveCmds] = true;

                // save new drone data
                uavObjectState state = new uavObjectState("drone " + numberOfSpawnedDrones.ToString(), "basicDrone");
                state.position = startLocation;
                state.uavData = uavObjectState.makeListFromDictionary(uavData);
                state.cmdList = cmdList;
                state.cmdListStrength = cmdListStrength;

                // create new drone
                GameObject drone = state.createGameObject();
                drone.GetComponent<droneWithPid>().detourOn = true;
            }
            numberOfSpawnedDrones++;
            droneSpawnTimer.Duration = -(float)Math.Log(1 - UnityEngine.Random.Range(0f, 1f)) / averageArrivalRate; //10; // 0.01f;
            if (numberOfSpawnedDrones < numberOfDrones)
                droneSpawnTimer.Run();

            if (Time.timeSinceLevelLoad > minimumStableTime)
            {
                numberOfLaunchedStableTimeDrones++;
            }
        }
    }

    void Start()
    {
        // check what is the case to run
        if (PlayerPrefs.HasKey("numberOfDrones"))
            numberOfDrones = PlayerPrefs.GetInt("numberOfDrones");
        else
            numberOfDrones = 0;

        // Speedup simulation
        //if (numberOfDrones < 50)
        //{
        //    Time.timeScale = 9;
        //}
        //else if (numberOfDrones == 50)
        //{
        //    Time.timeScale = 7; // when executing together with another instance, use 6
        //}
        //else
        //{
        //    Time.timeScale = 3; // 3; when executing together with another instance, use 2.5f;
        //                        // when executing with other two instances, use 1
        //}
        // -timeScale (command line, builds only) sets how fast the simulation tries to run
        Time.timeScale = CommandLineArgs.GetFloat("-timeScale", 3);
        // If you multiply fixedDeltaTime in relation to timeScale, you will perform fewer simulation steps per second
        //Time.fixedDeltaTime = 0.02f * Time.timeScale;
        // Physics step fixed at 1/150 s of simulated time (the value timeScale 3 gave), so -timeScale does not change it
        Time.fixedDeltaTime = 0.02f / 3;

        // Set the target framerate
        //QualitySettings.vSyncCount = 0;
        ////Application.targetFrameRate = 20;

        /* To measure elapsedTime and check if elapsedTime is smaller than total simTime "required by the user";
         * This measure should be divided by timeScale. */
        //startTime = Time.timeSinceLevelLoad;
        // this measure is not changed by timeScale
        startRealTime = Time.realtimeSinceStartup;

        // read conf.xml file to build gameObjects
        /*XmlSerializer serializer = new XmlSerializer(typeof(List<objectState>), new[] { typeof(visibleObjectState),
            typeof(uavObjectState), typeof(List<KeyValuePair<string, string>>) });*/
        string path = "conf.xml";
        if (PlayerPrefs.HasKey("configPath"))
            path = PlayerPrefs.GetString("configPath");
        folderName = System.DateTime.Now.ToFileTimeUtc().ToString();
        if (PlayerPrefs.HasKey("outputFolder"))
            folderName = PlayerPrefs.GetString("outputFolder");
        if (Directory.Exists(folderName))
            Directory.Delete(folderName);

        Directory.CreateDirectory(folderName);
        //Stream file = File.Open(path,FileMode.Open);
        //List<objectState> list =  serializer.Deserialize(file) as List<objectState>;

        // Create gameobjects read in the conf.xml file
        /*foreach (var i in list)
        {
            i.createGameObject();
            // Debug.Log(i.name);
        }*/

        // create a directory to write data
        int numberOfExecutions = PlayerPrefs.GetInt("numberOfExecutions");
        int numberOfDronesIndex = (PlayerPrefs.GetInt("numberOfDronesIndex") - 1);
        int numberOfCases = PlayerPrefs.GetInt("numberOfCases");
        successfulDroneNumberDirectory = "SimulationResults/" + numberOfDrones + "-" +
                numberOfDronesIndex / (numberOfExecutions * numberOfCases);
        Directory.CreateDirectory(successfulDroneNumberDirectory);

        // create a file to write the number of drones at each time step in file summary
        executionNumber = PlayerPrefs.GetInt("executionNumber");
        string summrayFilePath = PlayerPrefs.GetString("successfulDroneNumberDirectory") + "/" + "summary" + "-" + 
            PlayerPrefs.GetInt("executionNumber") + ".txt";
        summaryStream = File.Open(summrayFilePath, FileMode.OpenOrCreate);
        summaryStremWrite = new StreamWriter(summaryStream);

        // start timer droneSpawnTimer to spawn drones
        droneSpawnTimer = gameObject.AddComponent<Timer>();
        droneSpawnTimer.Duration = 0.01f;
        droneSpawnTimer.Run();

        // retrieve simulation data from testSenaroGentrater1
        rangexz = PlayerPrefs.GetInt("rangexz");
        rangey = PlayerPrefs.GetInt("rangey");
        numberOfMoveCmds = PlayerPrefs.GetInt("numberOfMoveCmds");
        minimumFlightHeight = PlayerPrefs.GetInt("minimumFlightHeight");
        collisionAvoidanceApproach = PlayerPrefs.GetInt("collisionAvoidanceApproach");
        droneMaxInitialSpeed = PlayerPrefs.GetFloat("droneMaxInitialSpeed");
        averageArrivalRate = PlayerPrefs.GetFloat("averageArrivalRate");
        maximumStableTime = PlayerPrefs.GetInt("maximumStableTime");
        minimumStableTime = PlayerPrefs.GetInt("minimumStableTime");

        if (PlayerPrefs.GetInt("numberOfStationsScenario") > 0)
        {
            setStationsLocations();
        }
        else
        {
            setStartLocations();
        }

        // start timer timerToDefineTheStableTime to measure the number of collisions per interval and define the stable time
        timerToDefineTheStableTime = gameObject.AddComponent<Timer>();
        timerToDefineTheStableTime.Duration = 10;

        Array.Clear(numberOfDronesThatTransittedToState, 0, numberOfDronesThatTransittedToState.Length);
        Array.Clear(numberOfDronesThatReachedState, 0, numberOfDronesThatReachedState.Length);

        encounterTestMode = CommandLineArgs.GetInt("-encounterTest", 0) == 1;
        if (encounterTestMode)
            gameObject.AddComponent<EncounterTest>();
        // "-trace 1": write every drone's state twice a second, for debugging (DroneTracer)
        if (CommandLineArgs.GetInt("-trace", 0) == 1)
            gameObject.AddComponent<DroneTracer>();
    }
    public void increaseDroneThatTransittedToState(int state)
    {
        Interlocked.Increment(ref numberOfDronesThatTransittedToState[state]);
    }
    public void increaseDroneThatReachedState(int state)
    {
        Interlocked.Increment(ref numberOfDronesThatReachedState[state]);
    }

    int maximumNumberOfSimultaneousDrones = 0;
    string createStringOfValues(IList<int> values)
    {
        if (values.Count > 0)
        {
            string stringOfValues = values[0].ToString();
            for (int i = 1; i < values.Count; i++)
            {
                stringOfValues = string.Concat(stringOfValues, string.Concat(",", values[i].ToString()));
            }
            return stringOfValues;
        }
        else
        {
            return string.Empty;
        }
    }
    string createStringOfFloatValues(IList<double> values)
    {
        if (values.Count > 0)
        {
            string stringOfValues = values[0].ToString();
            for (int i = 1; i < values.Count; i++)
            {
                stringOfValues = string.Concat(stringOfValues, string.Concat(",", values[i].ToString()));
            }
            return stringOfValues;
        }
        else
        {
            return string.Empty;
        }
    }
    void convertNumberIntoProbabilityOfDroneTransitsToState()
    {
        for (int i = 0; i < 38; i++)
        {
            if (i >= 1 && i <= 3 && (numberOfDronesThatTransittedToState[1] + numberOfDronesThatTransittedToState[2] + 
                numberOfDronesThatTransittedToState[3]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[1] + numberOfDronesThatTransittedToState[2] + numberOfDronesThatTransittedToState[3]);
            } else if (i >= 4 && i <= 9 && (numberOfDronesThatTransittedToState[4] + numberOfDronesThatTransittedToState[5] + 
                numberOfDronesThatTransittedToState[6] + numberOfDronesThatTransittedToState[7] + numberOfDronesThatTransittedToState[8] + 
                numberOfDronesThatTransittedToState[9]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[4] + numberOfDronesThatTransittedToState[5] + numberOfDronesThatTransittedToState[6] + 
                    numberOfDronesThatTransittedToState[7] + numberOfDronesThatTransittedToState[8] + numberOfDronesThatTransittedToState[9]);
            } else if (i >= 10 && i <= 12 && (numberOfDronesThatTransittedToState[10] + numberOfDronesThatTransittedToState[11] + 
                numberOfDronesThatTransittedToState[12]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[10] + numberOfDronesThatTransittedToState[11] + numberOfDronesThatTransittedToState[12]);
            } else if (i >= 13 && i <= 15 && (numberOfDronesThatTransittedToState[13] + numberOfDronesThatTransittedToState[14] + 
                numberOfDronesThatTransittedToState[15]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[13] + numberOfDronesThatTransittedToState[14] + numberOfDronesThatTransittedToState[15]);
            } else if (i >= 16 && i <= 18 && (numberOfDronesThatTransittedToState[16] + numberOfDronesThatTransittedToState[17] + 
                numberOfDronesThatTransittedToState[18]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[16] + numberOfDronesThatTransittedToState[17] + numberOfDronesThatTransittedToState[18]);
            } else if (i == 19 && numberOfDronesThatTransittedToState[19] != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / numberOfDronesThatTransittedToState[19];
            } else if (i >= 20 && i <= 22 && (numberOfDronesThatTransittedToState[20] + numberOfDronesThatTransittedToState[21] + 
                numberOfDronesThatTransittedToState[22]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[20] + numberOfDronesThatTransittedToState[21] + numberOfDronesThatTransittedToState[22]);
            } else if (i >= 23 && i <= 28 && (numberOfDronesThatTransittedToState[23] + numberOfDronesThatTransittedToState[24] + 
                numberOfDronesThatTransittedToState[25] + numberOfDronesThatTransittedToState[26] + numberOfDronesThatTransittedToState[27] + 
                numberOfDronesThatTransittedToState[28]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[23] + numberOfDronesThatTransittedToState[24] + numberOfDronesThatTransittedToState[25] + 
                    numberOfDronesThatTransittedToState[26] + numberOfDronesThatTransittedToState[27] + numberOfDronesThatTransittedToState[28]);
            } else if (i >= 29 && i <= 31 && (numberOfDronesThatTransittedToState[29] + numberOfDronesThatTransittedToState[30] + 
                numberOfDronesThatTransittedToState[31]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[29] + numberOfDronesThatTransittedToState[30] + numberOfDronesThatTransittedToState[31]);
            } else if (i >= 32 && i <= 34 && (numberOfDronesThatTransittedToState[32] + numberOfDronesThatTransittedToState[33] + 
                numberOfDronesThatTransittedToState[34]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[32] + numberOfDronesThatTransittedToState[33] + numberOfDronesThatTransittedToState[34]);
            } else if (i >= 35 && i <= 37 && (numberOfDronesThatTransittedToState[35] + numberOfDronesThatTransittedToState[36] + 
                numberOfDronesThatTransittedToState[37]) != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / 
                    (numberOfDronesThatTransittedToState[35] + numberOfDronesThatTransittedToState[36] + numberOfDronesThatTransittedToState[37]);
            } else if (i == 0 && numberOfDronesThatTransittedToState[0] != 0)
            {
                probabilityOfDronesTransitToState[i] = (double) numberOfDronesThatTransittedToState[i] / numberOfDronesThatTransittedToState[0];
            }
        }
    }
    private void FixedUpdate()
    {
        if (droneSpawnTimer.Finished && !encounterTestMode)
        {
            if(PlayerPrefs.GetInt("numberOfStationsScenario") > 0)
            {
                spawnDroneDrems();
            }
            else
            {
                spawnDrone();
            }
        }

        if (startedTimerToDefineTheStableTime == false /*&& Time.timeSinceLevelLoad > minimumStableTime*/)
        {
            timerToDefineTheStableTime.Run();
            startedTimerToDefineTheStableTime = true;
        }

        if (/*Time.timeSinceLevelLoad > minimumStableTime &&*/ Time.timeSinceLevelLoad < maximumStableTime)
        {
            if (timerToDefineTheStableTime.Finished)
            {
                // Collect the number of collisions and accumulated number of collisions per interval
                accumulatedNumberOfCollisionsPerInterval.Add(totalNumberOfCollisions);
                if (numberOfCollisionsPerInterval.Count == 0)
                {
                    numberOfCollisionsPerInterval.Add(totalNumberOfCollisions);
                } else
                {
                    numberOfCollisionsPerInterval.Add(totalNumberOfCollisions -
                        accumulatedNumberOfCollisionsPerInterval[accumulatedNumberOfCollisionsPerInterval.Count - 2]);
                }

                // Collect the number of successul trips per interval
                numberOfSuccessfulTripsPerInterval.Add(numberOfSuccessfulTrips);
                numberOfSuccessfulTrips = 0;

                timerToDefineTheStableTime.Duration = 10;
                timerToDefineTheStableTime.Run();
            }
        }

        // check timeScale
        //print("\n real time: " + (Time.realtimeSinceStartup - startRealTime));

        // Check how many drones are currently in the simulation since last fixedDeltaTime / FixedUpdate
        GameObject[] droneList = GameObject.FindGameObjectsWithTag("Drone");
        int numberOfCurrentDrones = droneList.Length;
        summaryStremWrite.WriteLine(Time.timeSinceLevelLoad.ToString() + "," + numberOfCurrentDrones);

        // Check the maximum number of simultaneous drones in the simulation
        if (maximumNumberOfSimultaneousDrones < numberOfCurrentDrones)
        {
            maximumNumberOfSimultaneousDrones = numberOfCurrentDrones;
        }

        // Check if all the drones finished their command list (to then finish simulation)
        bool allDronesFinishedCmds = false;
        if (numberOfSpawnedDrones == numberOfDrones)
        {
            allDronesFinishedCmds = true;
            UAV uav;
            foreach (var drone in droneList)
            {
                uav = drone.GetComponent<UAV>();
                if (uav.finishedCmds == false)
                {
                    allDronesFinishedCmds = false;
                    break;
                }
            }
        }

        /* if simulation has reached simTime elapsed time or all the drones have finished their command lists, then 
         * finish simulation */
        //Debug.Log("time " +   Time.timeSinceLevelLoad);
        if (PlayerPrefs.HasKey("simTime") || allDronesFinishedCmds == true)
        {
            double elapsedRealTime = Time.realtimeSinceStartup - startRealTime;
            if ((Time.timeSinceLevelLoad >= maximumStableTime || allDronesFinishedCmds == true) &&
                endOutput == false)
            {
                // Convert List of int into a string
                string accumulatedNumberOfCollisionsPerIntervalString = createStringOfValues(accumulatedNumberOfCollisionsPerInterval);

                // Convert List of int into a string
                string numberOfCollisionsPerIntervalString = createStringOfValues(numberOfCollisionsPerInterval);

                // check deadlocks
                GameObject[] lastDrones = GameObject.FindGameObjectsWithTag("Drone");
                foreach (GameObject drone in lastDrones)
                {
                    drone.gameObject.GetComponent<droneWithPid>().checkDeadlock();
                }

                // TODO: write the numberOfSuccessfulTrips into numberOfSuccessfulTrips.txt
                /*saveDataIntoFile(numberOfSuccessfulTripsStream, numberOfSuccessfulTripsStreamWrite, numberOfSuccessfulTrips.ToString(),
                    "numberOfSuccessfulTrips");*/

                // Convert List of int into a string
                string numberOfSuccessfulTripsPerIntervalString = createStringOfValues(numberOfSuccessfulTripsPerInterval);

                // Convert List of int into a string
                convertNumberIntoProbabilityOfDroneTransitsToState();
                string probabilityOfDronesTransitToStateString = createStringOfFloatValues(probabilityOfDronesTransitToState);

                // write the accumulatedNumberOfCollisionsPerInterval into accumulatedNumberOfCollisionsPerInterval.txt
                DataLogger.saveDataIntoFile(accumulatedNumberOfCollisionsPerIntervalString, "accumulatedNumberOfCollisionsPerInterval", "txt");

                // write the numberOfCollisionsPerInterval into numberOfCollisionsPerInterval.txt
                DataLogger.saveDataIntoFile(numberOfCollisionsPerIntervalString, "numberOfCollisionsPerInterval", "txt");

                // write the numberOfSuccessfulTripsPerInterval into numberOfSuccessfulTripsPerInterval.txt
                DataLogger.saveDataIntoFile(numberOfSuccessfulTripsPerIntervalString, "numberOfSuccessfulTripsPerInterval", "txt");


                // write the percentageOfCollisions into percentageOfCollisions.txt
                /*float percentageOfCollisions = numberOfCollisions / numberOfLaunchedStableTimeDrones;
                saveDataIntoFile(percentageOfCollisionsStream, percentageOfCollisionsStreamWrite,
                    percentageOfCollisions.ToString(), "percentageOfCollisions");*/

                // Write general simulation data into generalSimulationData.csv
                DataLogger.saveDataIntoFile(executionNumber.ToString() + "," +
                    numberOfSuccessfulDrones.ToString() + "," + elapsedRealTime.ToString() + "," + maximumNumberOfSimultaneousDrones.ToString() +
                    "," + numberOfCollisions.ToString() + "," + probabilityOfDronesTransitToStateString + "," +
                    totalNumberOfCollisions.ToString() + "," + numberOfSpawnedDrones.ToString() + "," +
                    numberOfLaunchedStableTimeDrones.ToString() + "," + (numberOfLaunchedStableTimeDrones - numberOfCurrentDrones).ToString(),
                    "generalSimulationData", "csv");

                // to write number of successful drones and elapsed time (and other final data) only once
                endOutput = true;
                // go back to testSenaroGentrater1 to run the next simulation
                SceneManager.LoadScene("startSimulation");
                //Application.LoadLevel("test"); (deprecated)
            }
        }
    }
    private void OnDestroy()
    {
        summaryStremWrite.Flush();
        summaryStremWrite.Close();
    }
    private void OnApplicationQuit()
    {
        PlayerPrefs.DeleteAll();
    }
    // Update is called once per frame
    void Update()
    {
        // Set the targetFrameRate at each frame update
        /*if (targetFrameRate < Application.targetFrameRate)
        {
            Application.targetFrameRate = targetFrameRate;
        }*/
    }
}
