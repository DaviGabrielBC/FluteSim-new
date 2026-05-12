using System.Collections.Generic;
using System.Globalization;
using System.IO;
using UnityEngine;
using UnityEngine.SceneManagement;

// to use with command line
#if UNITY_EDITOR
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
        float[] averageArrivalRate = { /*2/ 114.5824f, 5/ 114.5824f, 10/ 114.5824f, 2/60f, 4/60f,*/ 6 / 60f, 12 / 60f }; // based on the average total travel time of DoNothing
        int[] droneNumbers = { 2000, 2000 }; //{ 2, 5, 10, 20, 50, 100, 200 /*100, 2, 5, 10, 20, 50, 100 /*, 100, 100, 200, 200 /*500*/ }; //{1, 10, 100, 200};
        int numberOfCases = 1;
        int rangexz = 450, rangey = 1;
        int numberOfExecutions = 30;
        int minimumFlightHeight = 30;

        /* Collision avoidance approach: 0 - DoNothing, 1 - Random detour, 2 - Rightward detour, 3 - Seo et al. / SeoKimKimTsourdos, 
         * 4 - SingleDrone, 5 - MultiDrone, 6 - GeoDrone / SpeedDrone, 7 - Vector Sharing Resolution (VSR) - ParkOhTahk (POT) */
        int collisionAvoidanceApproach = 4;

        /* Adaptive multialgorithm configuration (for each simulation):
         * Base avoidance approach: this is configured by collisionAvoidanceApproach above.
         * Conservative avoidance approach: fallback strategy used when measured latency exceeds threshold.
         * Adaptive latency threshold (ms): trigger to switch from base to conservative strategy.
         * returnAvoidanceApproach:
         *   true  - if latency goes back below threshold, return to base strategy.
         *   false - once switched to conservative, keep conservative until end of simulation.
         */
        int conservativeAvoidanceApproach = 7; // Example: 4 = SingleDrone
        float adaptiveLatencyThresholdMs = 60.0f;
        bool returnAvoidanceApproach = true;

        /* Communication profile (1-8):
         * 1 - 5G SA Urbano denso (8-35 ms, Gaussian sigma 3 ms, sem burst, sem reordenação)
         * 2 - Wi-Fi 5/6 carregado (15-70 ms, Gaussian sigma 10 ms, com burst, sem reordenação)
         * 3 - 5G NSA Urbano denso (20-70 ms, Gaussian sigma 5 ms, sem burst, sem reordenação)
         * 4 - 4G/LTE Suburbano (45-160 ms, Gaussian sigma 15 ms, sem burst, com reordenação)
         * 5 - Mesh/Ad-hoc (60-250 ms, Pareto shape 2.5, sem burst, com reordenação)
         * 6 - Fixed 500 ms
         * 7 - Satélite GEO (550-800 ms, Gaussian sigma 5 ms, sem burst, sem reordenação)
         * 8 - Fixed 1000 ms */
        int communicationProfile = 8;

        /* Number Of Stations Scenario : 0 - Default Scenario, with 100 dronepads distributed along the delivery area
                                         1 - With 1 DREMS controlled base station, in (0, 1, -700) 
                                         2 - With 2 DREMS controlled base station, in (0, 1, -700), (0, 1, 700) 
                                         3 - With 3 DREMS controlled base station, in (0, 1, -700), (0, 1, 700), (700, 1, 0)
                                         4 - With 4 DREMS controlled base station, in (0, 1, -700), (0, 1, 700), (700, 1, 0), (-700, 1, 0) */
        int numberOfStationsScenario = 1;

        float droneMaxInitialSpeed = 20;
        int simulationTimeInMinutes = 50;
        int maximumStableTime = 2800;
        int minimumStableTime = 1000;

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
        void Start()
        {
            // set dot/point as decimal symbol instead of system's (comma in Portuguese)
            System.Threading.Thread.CurrentThread.CurrentCulture = CultureInfo.InvariantCulture;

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
                // Base strategy used by adaptive controller.
                PlayerPrefs.SetInt("collisionAvoidanceApproach", collisionAvoidanceApproach);
                PlayerPrefs.SetInt("adaptiveConservativeAvoidanceApproach", conservativeAvoidanceApproach);
                PlayerPrefs.SetFloat("adaptiveLatencyThresholdMs", adaptiveLatencyThresholdMs);
                PlayerPrefs.SetInt("returnAvoidanceApproach", returnAvoidanceApproach ? 1 : 0);
                PlayerPrefs.SetFloat("droneMaxInitialSpeed", droneMaxInitialSpeed);
                PlayerPrefs.SetFloat("averageArrivalRate", averageArrivalRate[numberOfDronesIndex]);
                PlayerPrefs.SetInt("maximumStableTime", maximumStableTime);
                PlayerPrefs.SetInt("minimumStableTime", minimumStableTime);
                PlayerPrefs.SetInt("executionNumber", numberOfDronesIndex % numberOfExecutions);
                PlayerPrefs.SetInt("numberOfStationsScenario", numberOfStationsScenario);

                // Network/jitter configuration by explicit communication profile
                float profileCommunicationDelayMin = 0.008f;
                float profileCommunicationDelayMax = 0.035f;
                int profileLatencyJitterEnabled = 1;
                string profileLatencyJitterDistribution = "Gaussian";
                float profileLatencyJitterSigmaMs = 3.0f;
                float profileLatencyJitterParetoShape = 2.5f;
                int profileLatencyBurstModeEnabled = 0;
                int profileLatencyPacketReorderingEnabled = 0;

                switch (communicationProfile)
                {
                    case 1: // 5G SA Urbano denso
                        profileCommunicationDelayMin = 0.008f;
                        profileCommunicationDelayMax = 0.035f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 3.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    case 2: // Wi-Fi 5/6 carregado
                        profileCommunicationDelayMin = 0.015f;
                        profileCommunicationDelayMax = 0.070f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 10.0f;
                        profileLatencyBurstModeEnabled = 1;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    case 3: // 5G NSA Urbano denso
                        profileCommunicationDelayMin = 0.020f;
                        profileCommunicationDelayMax = 0.070f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 5.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    case 4: // 4G/LTE Suburbano
                        profileCommunicationDelayMin = 0.045f;
                        profileCommunicationDelayMax = 0.160f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 15.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 1;
                        break;

                    case 5: // Mesh/Ad-hoc
                        profileCommunicationDelayMin = 0.060f;
                        profileCommunicationDelayMax = 0.250f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Pareto";
                        profileLatencyJitterSigmaMs = 50.0f;
                        profileLatencyJitterParetoShape = 2.5f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 1;
                        break;

                    case 6: // Fixed 500 ms
                        profileCommunicationDelayMin = 0.500f;
                        profileCommunicationDelayMax = 0.500f;
                        profileLatencyJitterEnabled = 0;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 0.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    case 7: // Satélite GEO
                        profileCommunicationDelayMin = 0.550f;
                        profileCommunicationDelayMax = 0.800f;
                        profileLatencyJitterEnabled = 1;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 5.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    case 8: // Fixed 1000 ms
                        profileCommunicationDelayMin = 1.000f;
                        profileCommunicationDelayMax = 1.000f;
                        profileLatencyJitterEnabled = 0;
                        profileLatencyJitterDistribution = "Gaussian";
                        profileLatencyJitterSigmaMs = 0.0f;
                        profileLatencyBurstModeEnabled = 0;
                        profileLatencyPacketReorderingEnabled = 0;
                        break;

                    default:
                        Debug.LogWarning("communicationProfile fora do intervalo 1..8. Usando Perfil 1 (5G SA Urbano denso).");
                        break;
                }

                PlayerPrefs.SetInt("communicationProfile", communicationProfile);
                PlayerPrefs.SetFloat("communicationDelayMin", profileCommunicationDelayMin);
                PlayerPrefs.SetFloat("communicationDelayMax", profileCommunicationDelayMax);
                PlayerPrefs.SetInt("latencyJitterEnabled", profileLatencyJitterEnabled);
                PlayerPrefs.SetString("latencyJitterDistribution", profileLatencyJitterDistribution);
                PlayerPrefs.SetFloat("latencyJitterSigmaMs", profileLatencyJitterSigmaMs);
                PlayerPrefs.SetFloat("latencyJitterParetoShape", profileLatencyJitterParetoShape);

                // Chaves antigas e novas (compatibilidade)
                PlayerPrefs.SetInt("latencyBurstModeEnabled", profileLatencyBurstModeEnabled);
                PlayerPrefs.SetInt("latencyPacketReorderingEnabled", profileLatencyPacketReorderingEnabled);
                PlayerPrefs.SetInt("burstModeEnabled", profileLatencyBurstModeEnabled);
                PlayerPrefs.SetInt("packetReorderingEnabled", profileLatencyPacketReorderingEnabled);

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
