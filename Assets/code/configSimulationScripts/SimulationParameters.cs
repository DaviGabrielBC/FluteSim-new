using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System.IO;
using System.Xml.Serialization;
using System;
using UnityEngine.SceneManagement;
using System.Globalization;

// to use with command line
#if UNITY_EDITOR
using UnityEditor.SceneManagement;
#endif

namespace teste
{
    /// <summary>
    /// This script sets the scene with the drones and the simulations with simulation time, number of executions, and number
    /// of drones (cases). It is called in the test scene and at the end calls the emptyPlane scene.
    /// </summary>
    public class SimulationParameters : MonoBehaviour
    {
        public float AreaWidth;
        float minX, minZ, maxX, maxZ;
        public int numberOfDrones;
        // Use this for initialization
        public float droneRaduis;
        public float Y;
        int maxNumberOfTrys = 1000;
        int numberOfMoveCmds = 1;
        List<Vector3> currentStartLocations;
        int numberOfDronesIndex;
        float[] averageArrivalRate = { /*2/ 114.5824f, 5/ 114.5824f, 10/ 114.5824f, 2/60f,*/ 4/60f, 8/60f /* 12/60f */}; // based on the average total travel time of DoNothing
        int[] droneNumbers = { 2000, 2000 }; //{ 2, 5, 10, 20, 50, 100, 200 /*100, 2, 5, 10, 20, 50, 100 /*, 100, 100, 200, 200 /*500*/ }; //{1, 10, 100, 200};
        int numberOfCases = 1;
        int rangexz = 450, rangey = 1;
        int numberOfExecutions = 10; // 20
        int minimumFlightHeight = 30;

        /* Collision avoidance approach: 0 - DoNothing, 1 - Random detour, 2 - Rightward detour, 3 - Seo et al. / SeoKimKimTsourdos, 
         * 4 - SingleDrone, 5 - MultiDrone, 6 - GeoDrone / SpeedDrone, 7 - Vector Sharing Resolution (VSR) - ParkOhTahk (POT),
         * 8 - SingleDrone with corrected turn direction (see CorrectedSingleDroneDetour in droneWithPid.cs) */
        int collisionAvoidanceApproach = 4;

        /* Number Of Stations Scenario : 0 - Default Scenario, with 100 dronepads distributed along the delivery area
                                         1 - With 1 DREMS controlled base station, in (0, 1, -700) 
                                         2 - With 2 DREMS controlled base station, in (0, 1, -700), (0, 1, 700) 
                                         3 - With 3 DREMS controlled base station, in (0, 1, -700), (0, 1, 700), (700, 1, 0)
                                         4 - With 4 DREMS controlled base station, in (0, 1, -700), (0, 1, 700), (700, 1, 0), (-700, 1, 0) */
        int numberOfStationsScenario = 1;

        float droneMaxInitialSpeed = 20;
        int simulationTimeInMinutes = 50;
        int maximumStableTime = 2800; // 3000
        int minimumStableTime = 0; // 1000

        // Open test scene by command line
        static void PerformBuild()
        {
            //EditorSceneManager.LoadSceneInPlayMode("Assets/test.unity", SceneManagement.LoadSceneParameters.LoadSceneMode);
            //EditorSceneManager.OpenScene("Assets/test.unity");
            // Build the simulator (not working yet)
            /*string[] scenes = { "Assets/test.unity" };
            #if UNITY_EDITOR
                 BuildPipeline.BuildPlayer(scenes, "teste", BuildTarget.StandaloneWindows64, BuildOptions.None);
            #endif*/
        }

        // set initial locations and the list of commands for each drone
        void makeCase()
        {
            // not using now
            /*minX = -AreaWidth / 2;
            maxX = -minX;
            maxZ = maxX;
            minZ = minX;

            // check what is the case to run
            if (PlayerPrefs.HasKey("numberOfDronesIndex"))
                numberOfDronesIndex = PlayerPrefs.GetInt("numberOfDronesIndex");
            else
                numberOfDronesIndex = 0;
            numberOfDrones = droneNumbers[numberOfDronesIndex];

            // to create drones at the same position (in loadEnv)
            numberOfDrones = 1;

            currentStartLocations = new List<Vector3>();
            for (int i = 0; i < numberOfDrones; i++)
            {
                bool canAdd = false;
                Vector3 point = new Vector3(0, 1, 0); // Vector3.zero;
                int trys = 0;
                // for 10 drones, range -15, 15 ok
                // for 100 drones, range -30, 30 ok
                //int startRangexz = 3;

                while (!canAdd)
                {
                    /*point = new Vector3(UnityEngine.Random.Range(-startRangexz, startRangexz), 1,
                        UnityEngine.Random.Range(-startRangexz, startRangexz));*/
                    /*canAdd = true;
                    trys++;
                    for (int j = 0; j < currentStartLocations.Count; j++)
                    {
                        if ((currentStartLocations[j] - point).magnitude < droneRaduis * 2)
                        {
                            canAdd = false;
                            break;
                        }
                    }
                    if (trys >= maxNumberOfTrys)
                    {
                        Debug.Log("satruation");
                        break;
                    }


                }
                if (canAdd)
                {
                    currentStartLocations.Add(point);
                    //	Debug.Log (point);
                }
            }

            //Debug.Log("points Gnareted");
            List<objectState> stateList = new List<objectState>();
            int count = 0;

            foreach (var x in currentStartLocations)
            {

                Dictionary<string, string> uavData = new Dictionary<string, string>();
                uavData["weight"] = "4";
                int numberOfCmds = numberOfMoveCmds + 9;
                string[] cmdList = new string[numberOfCmds];
                //cmdList[0] = "wait s" + (Math.Abs(x.x) * 5); //(takeoffs at different times)
                cmdList[0] = "powerON";
                cmdList[1] = "setSpeed 7";
                // take off
                int takeOffHeight = UnityEngine.Random.Range(minimumFlightHeight, minimumFlightHeight + rangey);
                cmdList[2] = "move x" + x.x + " y" + (x.y + takeOffHeight) + " z" + x.z;
                //cmdList[3] = "move " + " y" + (10) + " r";
                // go to one or more destinations
                for (int k = 3; k < 3 + numberOfMoveCmds; k++)
                {
                    Vector3 endLocation = new Vector3(UnityEngine.Random.Range(-rangexz, rangexz), x.y + takeOffHeight,
                        UnityEngine.Random.Range(-rangexz, rangexz)); // getRandomVector();
                    cmdList[k] = "move  x" + endLocation.x.ToString() + "  y" + endLocation.y.ToString() + " z" + endLocation.z.ToString();

                }
                // land, wait for some time to deliver parcel, and takeoff again
                cmdList[3 + numberOfMoveCmds] = "move y" + 1 + "r";
                cmdList[4 + numberOfMoveCmds] = "wait s10";
                cmdList[5 + numberOfMoveCmds] = "move y" + (1 + takeOffHeight) + "r";
                // go back to start location, land, and power off
                cmdList[6 + numberOfMoveCmds] = "move x" + x.x + " y" + (x.y + takeOffHeight) + " z" + x.z;
                cmdList[7 + numberOfMoveCmds] = "move x" + x.x + " y" + (1) + " z" + x.z;
                cmdList[8 + numberOfMoveCmds] = "powerOFF";

                uavObjectState state = new uavObjectState("drone " + count.ToString(), "basicDrone");
                state.position = x;
                state.uavData = uavObjectState.makeListFromDictionary(uavData);
                state.cmdList = cmdList;

                stateList.Add(state);

                count++;
            }*/
            string prepath = "SimulationResults/" + droneNumbers[numberOfDronesIndex] + "-" + 
                numberOfDronesIndex / (numberOfExecutions * numberOfCases) + "/" +
                droneNumbers[numberOfDronesIndex] + "-" + (numberOfDronesIndex % numberOfExecutions);
            string path = prepath + "/conf.xml";
            Directory.CreateDirectory(prepath);
            PlayerPrefs.SetString("configPath", path);
            PlayerPrefs.SetString("outputFolder", prepath + "/output");

            /*Stream fileStream = File.Open(path, FileMode.OpenOrCreate, FileAccess.Write);

            XmlSerializer serializer = new XmlSerializer(typeof(List<objectState>), new[] { typeof(visibleObjectState), typeof(uavObjectState), typeof(List<KeyValuePair<string, string>>) });
            var sw = new StreamWriter(fileStream);
            serializer.Serialize(sw, stateList);
            sw.Flush();
            sw.Close();*/
        }
        double lastSenceStartTime = 0;

        // -startIndex is applied only once per process, since Start runs again before every execution
        static bool startIndexApplied = false;

        /* Optional command line arguments for standalone builds (ignored in the Editor), e.g.
         * FluteSimA.exe -batchmode -nographics -rates 4,8 -executions 10 -approach 4 -stations 1 -minStable 0 -maxStable 2800
         * -rates is in drones per minute. -startIndex N starts at position N of the whole sequence of executions
         * (0 = from scratch); without it, a build that was killed continues after the interrupted execution. */
        void applyCommandLineArguments()
        {
            float[] ratesPerMinute = CommandLineArgs.GetFloats("-rates");
            if (ratesPerMinute != null)
            {
                int maximumNumberOfDrones = droneNumbers[0];
                averageArrivalRate = new float[ratesPerMinute.Length];
                droneNumbers = new int[ratesPerMinute.Length];
                for (int i = 0; i < ratesPerMinute.Length; i++)
                {
                    averageArrivalRate[i] = ratesPerMinute[i] / 60f;
                    droneNumbers[i] = maximumNumberOfDrones;
                }
            }
            numberOfExecutions = CommandLineArgs.GetInt("-executions", numberOfExecutions);
            collisionAvoidanceApproach = CommandLineArgs.GetInt("-approach", collisionAvoidanceApproach);
            numberOfStationsScenario = CommandLineArgs.GetInt("-stations", numberOfStationsScenario);
            minimumStableTime = CommandLineArgs.GetInt("-minStable", minimumStableTime);
            maximumStableTime = CommandLineArgs.GetInt("-maxStable", maximumStableTime);

            if (!startIndexApplied)
            {
                startIndexApplied = true;
                int startIndex = CommandLineArgs.GetInt("-startIndex", -1);
                if (startIndex >= 0)
                    PlayerPrefs.SetInt("numberOfDronesIndex", startIndex);
            }
        }

        void Start()
        {
            // set dot/point as decimal symbol instead of system's (comma in Portuguese)
            System.Threading.Thread.CurrentThread.CurrentCulture = CultureInfo.InvariantCulture;

            applyCommandLineArguments();

            // transform the size of the array droneNumbers by multiplying each slot by the number of executions
            int[] droneNumbersCopy = new int[droneNumbers.Length];
            droneNumbersCopy = droneNumbers;
            droneNumbers = new int[droneNumbers.Length * numberOfExecutions];
            for (int j = 0; j < droneNumbersCopy.Length; j++)
            {
                for (int i = 0; i < numberOfExecutions; i++)
                {
                    droneNumbers[j * numberOfExecutions + i] = droneNumbersCopy[j];
                }
            }

            // transform the size of the array averageArrivalRate by multiplying each slot by the number of executions
            float[] averageArrivalRateCopy = new float[averageArrivalRate.Length];
            averageArrivalRateCopy = averageArrivalRate;
            averageArrivalRate = new float[averageArrivalRate.Length * numberOfExecutions];
            for (int j = 0; j < averageArrivalRateCopy.Length; j++)
            {
                for (int i = 0; i < numberOfExecutions; i++)
                {
                    averageArrivalRate[j * numberOfExecutions + i] = averageArrivalRateCopy[j];
                }
            }

            // Application: Access to application run-time data.
            // Application.runInBackground:	Should the player be running when the application is in the background?
            // Default is false (application pauses when it is in the background).
            Application.runInBackground = true;

            /* `PlayerPrefs` is a class that stores Player preferences between game sessions. It can store string, float and 
             * integer values into the user’s platform registry. */
            /* PlayerPrefs.SetFloat	Sets the float value of the preference identified by the given key. You can use 
             * PlayerPrefs.GetFloat to retrieve this value. */
            // Give the PlayerPrefs some values (simTime) to send over to the next Scene
            PlayerPrefs.SetFloat("simTime", 60 * /*60 **/ simulationTimeInMinutes);
            // PlayerPrefs.HasKey(): Returns true if the given key exists in PlayerPrefs, otherwise returns false.
            if (PlayerPrefs.HasKey("numberOfDronesIndex"))
                // If there exists a numberOfDronesIndex key, we want to know what is the next case to run
                numberOfDronesIndex = PlayerPrefs.GetInt("numberOfDronesIndex");
            else
                // if there is not a numberOfDronesIndex key, simulation is beginning and the first case is set
                numberOfDronesIndex = 0;

            if (numberOfDronesIndex == droneNumbers.Length)
            {
                // PlayerPrefs.DeleteAll(): Removes all keys and values from the preferences. Use with caution.
                PlayerPrefs.DeleteAll();
                Application.Quit();
            }
            // Is some level being loaded? (Read Only) (Obsolete).
            else if (!Application.isLoadingLevel)
            {
                /* PlayerPrefs.SetInt: Sets a single integer value for the preference identified by the given key. You can 
                 * use PlayerPrefs.GetInt to retrieve this value. */
                PlayerPrefs.SetInt("numberOfDronesIndex", numberOfDronesIndex);
                // Set some prefs to be used in loadEnv; it is used to create drones at the same position in loadEnv
                PlayerPrefs.SetInt("numberOfDrones", droneNumbers[numberOfDronesIndex]);
                PlayerPrefs.SetInt("rangexz", rangexz);
                PlayerPrefs.SetInt("rangey", rangey);
                // Data to improve infrastructure and automate tests
                PlayerPrefs.SetInt("numberOfMoveCmds", numberOfMoveCmds);
                PlayerPrefs.SetInt("minimumFlightHeight", minimumFlightHeight);
                PlayerPrefs.SetInt("numberOfExecutions", numberOfExecutions);
                PlayerPrefs.SetInt("numberOfCases", numberOfCases);
                PlayerPrefs.SetInt("collisionAvoidanceApproach", collisionAvoidanceApproach);
                PlayerPrefs.SetFloat("droneMaxInitialSpeed", droneMaxInitialSpeed);
                PlayerPrefs.SetFloat("averageArrivalRate", averageArrivalRate[numberOfDronesIndex]);
                PlayerPrefs.SetInt("maximumStableTime", maximumStableTime);
                PlayerPrefs.SetInt("minimumStableTime", minimumStableTime);
                PlayerPrefs.SetInt("executionNumber", numberOfDronesIndex % numberOfExecutions);
                PlayerPrefs.SetInt("numberOfStationsScenario", numberOfStationsScenario);

                string successfulDroneNumberDirectory = "SimulationResults/" + droneNumbers[numberOfDronesIndex] + "-" +
                numberOfDronesIndex / (numberOfExecutions * numberOfCases);
                PlayerPrefs.SetString("successfulDroneNumberDirectory", successfulDroneNumberDirectory);
                Directory.CreateDirectory(successfulDroneNumberDirectory);
                // set initial locations and the list of commands for each drone (not anymore): 
                // only creates and sets paths to folders where data will be saved
                makeCase();
                // Application is obsolete, use: SceneManager.LoadScene("Scene2");
                // emptyPlane contains LoadEnv.cs and comminaction.cs as scripts
                //Application.LoadLevel("emptyPlane");
                SceneManager.LoadScene("emptySpace");
            }
            // Set PlayerPrefs to the next case
            numberOfDronesIndex++;
            PlayerPrefs.SetInt("numberOfDronesIndex", numberOfDronesIndex);
        }

        Vector3 getRandomVector()
        {
            return new Vector3(UnityEngine.Random.Range(minX, maxX), Y, UnityEngine.Random.Range(minZ, maxZ));
        }

        private void OnApplicationQuit()
        {
            // again?
            PlayerPrefs.DeleteAll();
        }
        public void FixedUpdate()
        {
            //   Debug.Log("time = " +   Time.timeSinceLevelLoad.ToString());
            //if(  Time.timeSinceLevelLoad-lastSenceStartTime>60f)
            //{

            //    Application.UnloadLevel("emptyPlane");
            //    numberOfDrones = PlayerPrefs.GetInt("numOfdrone");
            //    numberOfDrones += 5;
            //    if (numberOfDrones > 50) Application.Quit();
            //    makeCase();
            //    lastSenceStartTime =   Time.timeSinceLevelLoad;
            //    PlayerPrefs.SetInt("numOfdrone", numberOfDrones);
            //    Application.LoadLevel("emptyPlane");
            //}
        }
        // Update is called once per frame
        void Update()
        {

        }
    }
}
