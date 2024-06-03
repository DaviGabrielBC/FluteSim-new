using System.Collections.Generic;
using UnityEngine;
using System.Xml.Serialization;
using System;
using System.IO;

public class droneWithPid : UAV
{

    protected float weight = 3;//not used yet
                               //	protected float lenght;//not used yet
                               //	protected float width;//not used yet
    protected float max_speed = float.PositiveInfinity;//if target speed is less than max the max is used
                                                       //	protected float min_speed;//not used yet
                                                       //variables for the recharge command
    float chrg;
    float waitTime = 1;
    float updateMsgPeriod = 10;
    float updateMsgTimer = 0;
    //end
    //variables for setSpeed command
    float setspeed;
    //end
    //variables defined by amr
    public float speed { set; get; }
    public Vector3 target;
    //****************************************************
    // public float speed; i defined speed in the UAV class
    //****************************************************
    public PID speedContX, speedContY, speedContZ;
    public float speedLoopRadius;

    public PID posX, posY, posZ;
    //float speedSetPoint;
    private string curCmd;
    private Vector3 curMoveCmd;
    protected float charge;
    //protected float chargePercentage;
    //end of vriables defined by amr
    // Use this for initialization
    public struct droneCollisionData
    {
        public Vector3 position;
        public Vector3 direction;
        public float speed;
        public float distance;
        public bool exit;
        public string name;
    }
    public struct collisionData
    {
        public droneCollisionData myCollisionData;
        public List<droneCollisionData> otherDronesCollisionData;
    };
    public collisionData collisionDataSample;
    List<string> dronesAlreadyTriggered = new List<string>();
    List<string> dronesAlreadyExited = new List<string>();

    float startTime;

    string DroneDataDirectory;

    // future deletion
    Stream timeUntilCollisionStream;
    StreamWriter timeUntilCollisionStreamWriter;

    Stream collisionDistanceToTheBaseStream;
    StreamWriter collisionDistanceToTheBaseStreamWriter;

    Stream collisionPositionStream;
    StreamWriter collisionPositionStreamWriter;
    Stream collisionTripStepStream;
    StreamWriter collisionTripStepStreamWriter;
    Stream whichPairOfDronesCollidedStream;
    StreamWriter whichPairOfDronesCollidedStreamWriter;
    Stream whichPairOfDronesCollidedForRealStream;
    StreamWriter whichPairOfDronesCollidedForRealStreamWriter;
    Stream whichDronesCollidedStream;
    StreamWriter whichDronesCollidedStreamWriter;
    Stream hasCollidedAfterDeviationAndHowManyDeviationsStream;
    StreamWriter hasCollidedAfterDeviationAndHowManyDeviationsStreamWriter;
    Stream collidedDroneWasTheFirstDetectedDroneStream;
    StreamWriter collidedDroneWasTheFirstDetectedDroneStreamWriter;
    Stream totalDetectedDronesStream;
    StreamWriter totalDetectedDronesStreamWriter;
    StreamWriter totalDetectedDronesAndCollisionTripStepStreamWriter;
    Stream totalDetectedDronesAndCollisionTripStepStream;
    Stream droneDirectionOnCollisionStream;
    StreamWriter droneDirectionOnCollisionStreamWriter;
    Stream numberOfDeviationsStream;
    StreamWriter numberOfDeviationsStreamWriter;
    Stream deviationStateAtCollisionStream;
    StreamWriter deviationStateAtCollisionStreamWriter;
    // end of future deletion

    Stream totalTravelTimeStream;
    StreamWriter totalTravelTimeStreamWriter;
    Stream totalTravelTimeStableStream;
    StreamWriter totalTravelTimeStableStreamWriter; 

    int minimumFlightHeight;
    Stream takeoffTimeStream;
    StreamWriter takeoffTimeStreamWriter;
    Stream outwardJourneyTimeStream;
    StreamWriter outwardJourneyTimeStreamWriter;
    Stream deliveryLandingTimeStream;
    StreamWriter deliveryLandingTimeStreamWriter;
    Stream deliveryTakeoffTimeStream;
    StreamWriter deliveryTakeoffTimeStreamWriter;
    Stream returnTripTimeStream;
    StreamWriter returnTripTimeStreamWriter;
    Stream landingTimeStream;
    StreamWriter landingTimeStreamWriter;
    float travelledDistance = 0;
    Vector3 wayPoint;
    float minimumAchievedAltitude, maximumAchievedAltitude;
    // future deletion
    Stream maximumDistanceStream;
    StreamWriter maximumDistanceStreamWriter;
    Stream travelledDistanceStream;
    StreamWriter travelledDistanceStreamWriter;
    Stream achievedAltitudesStream;
    StreamWriter achievedAltitudesStreamWriter;
    Stream percentageOfFlightOutOfControlVolumeStream;
    StreamWriter percentageOfFlightOutOfControlVolumeStreamWriter;
    // end of future deletion
    Stream generalDroneDataStream;
    StreamWriter generalDroneDataStreamWriter;
    Stream droneCollisionDataStream;
    StreamWriter droneCollisionDataStreamWriter;

    float targetToleranceDistance = 0.2f;
    uint collisionAvoidanceCmdIndex = 0;
    int collisionAvoidanceApproach = 0;
    Vector3 startLocation;

    float targetHeight;
    bool targetHeightSet = false;

    bool hasStartedDeviation = false;
    int numberOfDeviations = 0;
    int totalNumberOfDeviations = 0;
    int outwardJourneyNumberOfDeviations = 0;
    int returnTripNumberOfDeviations = 0;
    int deliveryNumberOfDeviations = 0; 
    int takeoffNumberOfDeviations = 0;
    int landingNumberOfDeviations = 0;
    List<int> numberOfDeviationsPerEvent = new List<int>();
    bool collided = false;
    int currentCmdIndexWhenDeviationStarted;
    int collisionTripStep = 0;
    int deviationStateAtCollision = -1;

    List<Collider> totalDetectedDrones = new List<Collider>();
    string firstDetectedDrone;

    float safetyRadius = 30;
    bool deviating = false;

    public struct obstacleData
    {
        public string obstacleName;
        public Vector3 myPosition;
        public float timeStamp;
        public Vector3 obstacleRelativePosition;
        public bool willCollide;
        public Vector3 relativeVelocity;
        public Vector3 lineOfSightVector;
        public double obstacleDistance;
        public double collisionDetectionAngle;
        public double positiveBeta;
        public bool deadlock;
    };
    List<obstacleData> obstaclesData = new List<obstacleData>();
    SphereCollider testSphereCollider = new SphereCollider();
    double angularRateLimit = 150 * Math.PI / 180;

    float initialSpeed;

    int numberOfTimeSteps = 0;
    int numberOfTimeStepsOutOfControlVolume = 0;

    bool singleDroneDeviationChoice = false;

    int maximumStableTime;
    int minimumStableTime;

    bool deadlock = false;
    Stream deadlockStream;
    StreamWriter deadlockStreamWriter;

    int tripState = 0;

    double targetXDelivery, targetZDelivery;

    int executionNumber = -1;

    #region Properties

    public int CollisionTripStep { get { return collisionTripStep; } }
    public int TripState { get { return tripState; } }

    #endregion

    public int GetTripState()
    {
        return tripState;
    }

    void GetPlayerPrefs()
    {
        // create a file to write simulation time until collision
        // check the number of drones to save data in the appropriate folder
        int numberOfDrones;
        if (PlayerPrefs.HasKey("numberOfDrones"))
            numberOfDrones = PlayerPrefs.GetInt("numberOfDrones");
        else
            numberOfDrones = 0;

        // indicate directory path to save drone data
        int numberOfDronesIndex, numberOfExecutions;
        if (PlayerPrefs.HasKey("numberOfDronesIndex"))
            numberOfDronesIndex = PlayerPrefs.GetInt("numberOfDronesIndex") - 1;
        else
            numberOfDronesIndex = 0;
        if (PlayerPrefs.HasKey("numberOfExecutions"))
            numberOfExecutions = PlayerPrefs.GetInt("numberOfExecutions");
        else
            numberOfExecutions = 0;
        int numberOfCases;
        if (PlayerPrefs.HasKey("numberOfCases"))
            numberOfCases = PlayerPrefs.GetInt("numberOfCases");
        else
            numberOfCases = 0;
        DroneDataDirectory = "SimulationResults/" + numberOfDrones + "-" + numberOfDronesIndex /
            (numberOfExecutions * numberOfCases);

        // variables needed to measure time in different parts of the trip
        if (PlayerPrefs.HasKey("minimumFlightHeight"))
            minimumFlightHeight = PlayerPrefs.GetInt("minimumFlightHeight");
        else
            minimumFlightHeight = 10;

        /* check the index of the number of drones to choose appropriate collision avoidance approach:
         * 0 - do nothing, 1 - random deviation, 2 - deviation to right, 3 - Seo et al. deviation, 4 - Single Drone deviation,
         * 5 - Multiple Drone deviation, 6 - GeoDrone */
        if (PlayerPrefs.HasKey("collisionAvoidanceApproach"))
            collisionAvoidanceApproach = PlayerPrefs.GetInt("collisionAvoidanceApproach");
        else
            collisionAvoidanceApproach = 0;

        if (collisionAvoidanceApproach == 4)
        {
            singleDroneDeviationChoice = true;
        }

        // variables needed to measure time in different parts of the trip
        if (PlayerPrefs.HasKey("maximumStableTime"))
            maximumStableTime = PlayerPrefs.GetInt("maximumStableTime");
        else
            maximumStableTime = 10;

        if (PlayerPrefs.HasKey("minimumStableTime"))
            minimumStableTime = PlayerPrefs.GetInt("minimumStableTime");
        else
            minimumStableTime = 10;

        executionNumber = (PlayerPrefs.GetInt("numberOfDronesIndex") - 1) % numberOfExecutions;
    }

    public new void Start()
    {
        //target = new Vector3(100,200,300);

        (this as UAV).Start();
        rb = this.GetComponent<Rigidbody>();
        //cmdList = new string[2];
        //cmdList[1] = "move  x500";
        //cmdList[0] = "setSpeed 10";

        startTime = Time.timeSinceLevelLoad;

        GetPlayerPrefs();

        wayPoint = transform.position;

        startLocation = transform.position;

        // To execute multiple collision avoidance approaches in sequence
        //collisionAvoidanceApproach = numberOfDronesIndex / (numberOfExecutions * numberOfCases);

        collisionDataSample.otherDronesCollisionData = new List<droneCollisionData>();

        // Measure minimum and maximum altitude achieved during flight
        minimumAchievedAltitude = transform.position.y;
        maximumAchievedAltitude = transform.position.y;

        tripState = 1;
        GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
        simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(0);
        simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(0);
        simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(1);
    }

    // Update is called once per frame
    void decode()
    {
        curCmd = fetchCmad();
        // Debug.Log("decodeing :" + curCmd);

        if (curCmd.Contains("goToObject"))
        {
            string[] temp = curCmd.Split(' ');
            string targtBaseName = temp[1];
            GameObject go = GameObject.Find(targtBaseName);
            if (go != null)
            {

                target = go.transform.position;

            }
            else
            {
                Debug.Log("the object dose not existes");
            }
            curCmd = "move";

        }
        else
        if (curCmd.Contains("move"))
        {
            string[] subCmd = curCmd.Split(' ');
            bool isRletive = false;
            bool x = false, y = false, z = false;
            for (int subCmdIndex = 0; subCmdIndex < subCmd.Length; subCmdIndex++)
            {//generlized the synticx of the move cmd ex: "move x1 y2" = "move y2 x1"
                if (subCmd[subCmdIndex].Contains("x")) { x = true; target.x = float.Parse(subCmd[subCmdIndex].Substring(1)); }

                if (subCmd[subCmdIndex].Contains("y"))
                {
                    y = true;
                    target.y = float.Parse(subCmd[subCmdIndex].Substring(1));
                    if (target.y >= minimumFlightHeight)
                    {
                        targetHeight = target.y;
                        targetHeightSet = true;
                    }
                }

                if (subCmd[subCmdIndex].Contains("z")) { z = true; target.z = float.Parse(subCmd[subCmdIndex].Substring(1)); }

                if (subCmd[subCmdIndex].Contains("r")) isRletive = true;
                //                Debug.Log(subCmd[subCmdIndex]);

            }
            if (!x)
                target.x = transform.position.x;
            if (!y)
            {
                target.y = transform.position.y;
                if (target.y >= minimumFlightHeight)
                {
                    targetHeight = target.y;
                    targetHeightSet = true;
                }
            }
            if (!z)
                target.z = transform.position.z;
            if (isRletive)
                target += this.transform.position;
            curCmd = "move";
            curMoveCmd = target;
        }
        if (curCmd.Contains("wait"))
        {
            if (curCmd.Contains("s"))
            {
                string temp = curCmd.Substring(curCmd.IndexOf('s') + 1);
                waitTime = float.Parse(temp);
            }
            else
                waitTime = float.PositiveInfinity;
            target = transform.position;
            curCmd = "wait";
        }
        if (curCmd.Contains("powerON"))
            powerON = true;
        if (curCmd.Contains("powerOFF"))
            powerON = false;

        //change position orders drone to move certain displacement while move command
        //orders drone to go to a new position at x,y,z


        // recharge goes here it wiil be set later when we agree on a certain power conumption scenario
        if (curCmd.Contains("recharge"))
        {
            string[] subCmd = curCmd.Split(' ');
            chrg = float.Parse(subCmd[1]);
            curCmd = "recharge";

            /// code to change the charge persentage goes here also
        }
        // set speed goes here
        if (curCmd.Contains("setSpeed"))
        {
            string[] subCmd = curCmd.Split(' ');
            setspeed = float.Parse(subCmd[1]);
            //     Debug.Log("speed:"+setspeed.ToString());
            curCmd = "setSpeed";
        }
               
        cmdDone = false;

    }

    void saveDataIntoFile(Stream stream, StreamWriter streamWriter, string data, string fileName, string extension)
    {
        // numberOfDronesIndex was already updated in testSenaroGentrater1 at this point
        int numberOfExecutions = PlayerPrefs.GetInt("numberOfExecutions");
        int ExecutionNumber = 0;
        if (numberOfExecutions != 0)
        {
            ExecutionNumber = (PlayerPrefs.GetInt("numberOfDronesIndex") - 1) % numberOfExecutions;
        }

        string FilePath = DroneDataDirectory + "/" + fileName + "-" + ExecutionNumber + "-" + name + "." + extension;
        stream = File.Open(FilePath, FileMode.OpenOrCreate);
        streamWriter = new StreamWriter(stream);

        streamWriter.WriteLine(data);
        streamWriter.Flush();
        streamWriter.Close();
    }

    Rigidbody rb;
    float takeoffTime;
    bool takeoff = true;
    float outwardJourneyTime;
    bool outwardJourney = true;
    float deliveryLandingTime;
    bool deliveryLanding = true;
    float deliveryTakeoffTime;
    bool deliveryTakeoff = true;
    float returnTripTime;
    bool returnTrip = true;
    float landingTime;
    bool landing = true;
    float intermediateTime;
    //float flightHeight;

    float maximumDistance = 0;

    void updateTravelledDistance(Vector3 currentPosition)
    {
        travelledDistance += Vector3.Distance(currentPosition, wayPoint);
        wayPoint = transform.position;
    }

    void UpdateTripStepData()
    {
        // measure time in different parts of the trip and travelled distance
        if (targetHeightSet)
        {
            GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
            // First part: take-off
            // when drone leaves the drone pad volume, takeoff has finished
            if (takeoff == true && transform.position.y >= targetHeight - targetToleranceDistance)
            /*(transform.position.x > -500 || transform.position.x < -500) && 
            (transform.position.z > 500 || transform.position.z < -500))*/
            {
                takeoff = false;
                takeoffTime = Time.timeSinceLevelLoad - startTime;
                // future deletion
                saveDataIntoFile(takeoffTimeStream, takeoffTimeStreamWriter, takeoffTime.ToString(), "takeoffTime", "txt");
                // end of future deletion
                //flightHeight = transform.position.y;
                intermediateTime = Time.timeSinceLevelLoad;
                collisionTripStep = 1;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(2);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(2);
                tripState = 2;
            }
            else if (outwardJourney == true && takeoff == false && transform.position.y < targetHeight -
              targetToleranceDistance)
            {
                // when drone starts delivering, outward Journey time has finished
                outwardJourney = false;
                outwardJourneyTime = Time.timeSinceLevelLoad - intermediateTime;
                // future deletion
                saveDataIntoFile(outwardJourneyTimeStream, outwardJourneyTimeStreamWriter, outwardJourneyTime.ToString(),
                    "outwardJourneyTime", "txt");
                // end of future deletion
                intermediateTime = Time.timeSinceLevelLoad;
                collisionTripStep = 2;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(14);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(5);
                tripState = 5;
            }
            else if (deliveryLanding == true && outwardJourney == false && transform.position.y < (1f + targetToleranceDistance))
            {
                // when drone finishes delivery landing
                deliveryLanding = false;
                deliveryLandingTime = Time.timeSinceLevelLoad - intermediateTime;
                // future deletion
                saveDataIntoFile(deliveryLandingTimeStream, deliveryLandingTimeStreamWriter, deliveryLandingTime.ToString(),
                    "deliveryLandingTime", "txt");
                // end of future deletion
                intermediateTime = Time.timeSinceLevelLoad;
                collisionTripStep = 3;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(17);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(19);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(6);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(7);
                tripState = 6;
                tripState = 7;
            }
            else if (deliveryTakeoff == true && deliveryLanding == false && transform.position.y >= targetHeight -
              targetToleranceDistance)
            {
                // when drone finishes delivery takeoff
                deliveryTakeoff = false;
                deliveryTakeoffTime = Time.timeSinceLevelLoad - intermediateTime;
                // future deletion
                saveDataIntoFile(deliveryTakeoffTimeStream, deliveryTakeoffTimeStreamWriter, deliveryTakeoffTime.ToString(),
                    "deliveryTakeoffTime", "txt");
                // end of future deletion
                intermediateTime = Time.timeSinceLevelLoad;
                collisionTripStep = 4;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(21);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(8);
                tripState = 8;
            }
            else if (returnTrip == true && deliveryTakeoff == false && transform.position.y < targetHeight -
              targetToleranceDistance)
            {
                // when drone starts landing, return trip has finished
                returnTrip = false;
                returnTripTime = Time.timeSinceLevelLoad - intermediateTime;
                // future deletion
                saveDataIntoFile(returnTripTimeStream, returnTripTimeStreamWriter, returnTripTime.ToString(),
                    "returnTripTime", "txt");
                // end of future deletion
                intermediateTime = Time.timeSinceLevelLoad;
                collisionTripStep = 5;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(33);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(11);
                tripState = 11;
            }
            else if (landing == true && returnTrip == false && transform.position.y < (1f + targetToleranceDistance))
            {
                // when drone finishes landing
                landing = false;
                landingTime = Time.timeSinceLevelLoad - intermediateTime;
                // future deletion
                saveDataIntoFile(landingTimeStream, landingTimeStreamWriter, landingTime.ToString(), "landingTime", "txt");
                // end of future deletion
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(36);
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(13);
                tripState = 13;
            }
        }
    }

    void FixedUpdate()
    {
        //  Debug.Log(name + " inRageObjects " + inRageObjects.Count);

        float currentDistance = Vector3.Distance(transform.position, new Vector3(0, 1, 0));
        if (currentDistance > maximumDistance)
        {
            maximumDistance = currentDistance;
        }

        //decode and execute commands
        if (cmdDone == true)
        {
            if (currentCmdIndexWhenDeviationStarted < currentCmdIndex)
            {
                hasStartedDeviation = false;
                if (numberOfDeviations != 0)
                {
                    numberOfDeviationsPerEvent.Add(numberOfDeviations);
                }
                numberOfDeviations = 0;
                deviationStateAtCollision = -1;

                /*initialPositionAtDeviation = Vector3.zero;
                firstDeviation = Vector3.zero;
                secondDeviation = Vector3.zero;*/
            }
            deviating = false;
            speed = initialSpeed;
            decode();
        }
        if (finishedCmds == true)
        {
            // future deletion
            float totalTravelTime = Time.timeSinceLevelLoad - startTime;
            // if 2, 3, 4) the drone finishes in the stable time, we must consider the metrics about the trip
            if (Time.timeSinceLevelLoad > minimumStableTime && Time.timeSinceLevelLoad < maximumStableTime)
            {
                // create a file to write the total travel time
                saveDataIntoFile(totalTravelTimeStableStream, totalTravelTimeStableStreamWriter, totalTravelTime.ToString() /*+ " seconds"*/,
                    "totalTravelTimeStable", "txt");
            }
            else if (Time.timeSinceLevelLoad < maximumStableTime)
            {
                // but also consider this metric before the stable table
                saveDataIntoFile(totalTravelTimeStream, totalTravelTimeStreamWriter, totalTravelTime.ToString() /*+ " seconds"*/,
                    "totalTravelTime", "txt");
            }
            // end of future deletion

            // save number of successful trips per interval to plot time series
            GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseNumberOfSuccessfulTripsPerInterval();

            OnApplicationQuit();
            Destroy(this.gameObject);
        }
        //no need for eles strat exexuting the new cmd on the smae time unit it's decoded
        {
            // Debug.Log(name+" exeuting " + curCmd);

            /////change position
            if (curCmd == "move" || curCmd == "wait")
            {
                //Debug.Log ("target "+target);
                Vector3 err = target - transform.position;
    
                // float remaningTime = dir.magnitude / speed;

                Vector3 dir = err.normalized;
                //Debug.Log ("dir" + dir);
                //dir = new Vector3(1, 0, 0);

                //  Debug.Log(rb.velocity.magnitude);
                //  Debug.Log(target);

                float driveX, driveY, driveZ;
                if (err.magnitude > speedLoopRadius)
                {
                    driveX = speedContX.Update(dir.x * speed, rb.velocity.x, Time.deltaTime);
                    driveY = speedContY.Update(dir.y * speed, rb.velocity.y, Time.deltaTime);
                    driveZ = speedContZ.Update(dir.z * speed, rb.velocity.z, Time.deltaTime);
                }
                else
                {
                    driveX = posX.Update(target.x, transform.position.x, Time.deltaTime);
                    driveY = posY.Update(target.y, transform.position.y, Time.deltaTime);
                    driveZ = posZ.Update(target.z, transform.position.z, Time.deltaTime);
                }
                if (powerON == true)
                    rb.AddForce(new Vector3(driveX, driveY, driveZ));

                //Debug.Log(rb.velocity);
                // this.transform.Translate(dir * Time.deltaTime * speed, Space.World);
                if ((target - transform.position).magnitude < targetToleranceDistance && curCmd.Contains("move"))
                {
                    cmdDone = true;
                    updateTravelledDistance(transform.position);
                }
            }
            else if (curCmd == "recharge")
            {
                this.charge += chrg;
                cmdDone = true;

            }
            else if (curCmd == "setSpeed")
            {
                if (setspeed >= 0)
                    this.speed = (setspeed < max_speed) ? setspeed : max_speed;
                else
                {
                    Debug.Log("not vallid negtive speed no chagange ouccers");
                }
                cmdDone = true;
                initialSpeed = speed;
            }
            else
                cmdDone = true;
            if (curCmd == "wait")
            {
                // Debug.Log("remanig time to wait " + waitTime);
                if (waitTime > 0)
                    waitTime -= Time.deltaTime;
                else
                    cmdDone = true;
            }

        }
        // Debug.Log(waitTime);
        if (powerON)
        {
            if (updateMsgTimer >= updateMsgPeriod)
            {
                sendPeriodicMsgs();
                updateMsgTimer = 0;
            }
            updateMsgTimer += Time.deltaTime;
        }
        /*outputStreamWriter.WriteLine(Time.timeSinceLevelLoad.ToString() + ","
            + transform.position.x + ","
            + transform.position.y + ","
            + transform.position.z + ","
            + transform.rotation.eulerAngles.x + ","
            + transform.rotation.eulerAngles.y + ","
            + transform.rotation.eulerAngles.z);*/

        UpdateTripStepData();

        // Measure minimum and maximum altitude achieved during flight
        if (transform.position.y < minimumAchievedAltitude)
        {
            minimumAchievedAltitude = transform.position.y;
        }
        if (transform.position.y > maximumAchievedAltitude)
        {
            maximumAchievedAltitude = transform.position.y;
        }

        // Measure the percentage of the travel that the drone flew out of the control volume of 1 km x 1 km x 60 m
        numberOfTimeSteps++;
        if (transform.position.x > 500 + targetToleranceDistance || transform.position.x < -500 - targetToleranceDistance || 
            transform.position.z > 500 + targetToleranceDistance || transform.position.z < -500 - targetToleranceDistance ||
            transform.position.y > 60 + targetToleranceDistance || transform.position.y < 1 - targetToleranceDistance)
        {
            numberOfTimeStepsOutOfControlVolume++;
        }
    }
    void sendPeriodicMsgs()
    {
        sendMessage("update", null);
    }

    int selectDirection(Vector3 direction)
    {
        int droneDirectionOnCollision = -1;
        // going up: 0
        if (direction.y > targetToleranceDistance)
        {
            droneDirectionOnCollision = 0;
        }
        else if (direction.y < -targetToleranceDistance) // going down: 1
        {
            droneDirectionOnCollision = 1;
        }
        else if (direction.x > targetToleranceDistance && (direction.z < targetToleranceDistance && direction.z > -targetToleranceDistance)) // going east: 2
        {
            // going east: 2
            droneDirectionOnCollision = 2;
        }
        else if (direction.x < -targetToleranceDistance && (direction.z < targetToleranceDistance && direction.z > -targetToleranceDistance)) // going west: 6 
        {
            // going west: 6 
            droneDirectionOnCollision = 6;
        }
        else if ((direction.x < targetToleranceDistance && direction.x > -targetToleranceDistance) && direction.z > targetToleranceDistance) // going north: 8
        {
            // going north: 8
            droneDirectionOnCollision = 8;
        }
        else if ((direction.x < targetToleranceDistance && direction.x > -targetToleranceDistance) && direction.z < -targetToleranceDistance) // going south: 4
        {
            // going south: 4
            droneDirectionOnCollision = 4;
        }
        else if (direction.x > targetToleranceDistance && direction.z > targetToleranceDistance) // northeast: 9
        {
            droneDirectionOnCollision = 9;
        }
        else if (direction.x > targetToleranceDistance && direction.z < -targetToleranceDistance) // southeast: 3
        {
            droneDirectionOnCollision = 3;
        }
        else if (direction.x < -targetToleranceDistance && direction.z > targetToleranceDistance) // northwest: 7
        {
            droneDirectionOnCollision = 7;
        }
        else if (direction.x < -targetToleranceDistance && direction.z < -targetToleranceDistance) // southwest: 5
        {
            droneDirectionOnCollision = 5;
        }

        return droneDirectionOnCollision;
    }

    void SaveCollisionData(UAV otherUAV, Collision collision)
    {
        // if 2, 3, 4) the drone collides in the stable time, we must increase the number of collisions (it is a valid collision) and include the 
        // other metrics about the collision
        if (Time.timeSinceLevelLoad > minimumStableTime && Time.timeSinceLevelLoad < maximumStableTime)
        {
            // save simulation time until collision
            float timeUntilCollision = Time.timeSinceLevelLoad - startTime;

            // save the distance of the collision to the base (start location)
            float collisionDistanceToTheBase = Vector3.Distance(transform.position, startLocation);

            // save the position of the collision
            Vector3 collisionPosition = transform.position;

            // create a string to save all the drones that collided
            Collider[] colliders;
            BoxCollider collider = GetComponent<BoxCollider>();
            colliders = Physics.OverlapBox(transform.position, collider.size / 2);
            string collisionTripStepOfWhichDronesCollided = collisionTripStep.ToString();
            foreach (Collider detectedObject in colliders)
            {
                if (detectedObject.name != name && detectedObject.name != "Plane" && detectedObject.GetType() == collider.GetType())
                {
                    droneWithPid detectedDrones = detectedObject.gameObject.GetComponent<droneWithPid>();
                    collisionTripStepOfWhichDronesCollided = collisionTripStepOfWhichDronesCollided + "," + detectedDrones.CollisionTripStep;
                }
                else if (detectedObject.name == "Plane")
                {
                    collisionTripStepOfWhichDronesCollided = collisionTripStepOfWhichDronesCollided  + ",Plane!";
                    print("\n Plane collision! " + name);
                }
            }

            // save if drones collided after deviation or not
            int hasCollidedAfterDeviation = 0;
            if (hasStartedDeviation == true)
            {
                hasCollidedAfterDeviation = 1;
            }
            else
            {
                hasCollidedAfterDeviation = 0;
            }

            // save if drone that collided with this was the first detected drone
            int collidedDroneWasTheFirstDetectedDrone = -1;
            if (otherUAV != null)
            {
                if (otherUAV.name == firstDetectedDrone)
                {
                    collidedDroneWasTheFirstDetectedDrone = 1;
                }
                else
                {
                    collidedDroneWasTheFirstDetectedDrone = 0;
                }

            }

            // save all the drones that this drone detected (and tried to avoid)
            // remove the string "drone " from the drone name
            int extractDroneIndex = name.IndexOf("drone ");
            string totalDetectedDronesNames = null;
            List<Collider> addOnce = new List<Collider>();
            for (int i = 0; i < totalDetectedDrones.Count; i++)
            {
                if (totalDetectedDrones[i] != null)
                {
                    if (!addOnce.Contains(totalDetectedDrones[i]))
                    {
                        totalDetectedDronesNames = totalDetectedDronesNames + "," + totalDetectedDrones[i].name.Substring(extractDroneIndex + 6);
                        addOnce.Add(totalDetectedDrones[i]);
                    }
                }
            }

            // save the drones direction on collision
            Vector3 myDirection = target - transform.position;
            int droneDirectionOnCollision = -1;
            if (target.x != 0 || target.y != 0 || target.z != 0)
            {
                droneDirectionOnCollision = selectDirection(myDirection);
            }

            /* save the total number of deviations, outward journey number of deviations, return trip number of deviations, and 
             * mean number of deviations per event of deviation depending on collisionTripStep*/
            double meanNumberOfDeviations = 0;
            if (numberOfDeviationsPerEvent.Count > 0)
            {
                for (int i = 0; i < numberOfDeviationsPerEvent.Count; i++)
                {
                    meanNumberOfDeviations += numberOfDeviationsPerEvent[i];
                }
                meanNumberOfDeviations /= numberOfDeviationsPerEvent.Count;
            }

            // future deletion
            // create a file to write simulation time until collision
            saveDataIntoFile(timeUntilCollisionStream, timeUntilCollisionStreamWriter, timeUntilCollision.ToString() /*+ 
                " seconds"*/, "timeUntilCollision", "txt");

            // create a file to write distance of the collision to the base (start location)
            saveDataIntoFile(collisionDistanceToTheBaseStream, collisionDistanceToTheBaseStreamWriter,
                collisionDistanceToTheBase.ToString(), "collisionDistanceToTheBase", "txt");

            // create a file to write the position of the collision
            saveDataIntoFile(collisionPositionStream, collisionPositionStreamWriter, collisionPosition.ToString(),
                "collisionPosition", "txt");

            /* find out which step of the trip the drone was (takeoff = 0, outwardJourney = 1, deliveryLanding = 2, 
             * deliveryTakeoff = 3, returnTrip = 4, landing = 5) and save it into a file */
            saveDataIntoFile(collisionTripStepStream, collisionTripStepStreamWriter, collisionTripStep.ToString(), "collisionTripStep", "txt");

            saveDataIntoFile(whichDronesCollidedStream, whichDronesCollidedStreamWriter, collisionTripStepOfWhichDronesCollided, "whichDronesCollided", "txt");

            saveDataIntoFile(hasCollidedAfterDeviationAndHowManyDeviationsStream, hasCollidedAfterDeviationAndHowManyDeviationsStreamWriter,
                    hasCollidedAfterDeviation.ToString() + " " + numberOfDeviations.ToString(),
                    "hasCollidedAfterDeviationAndHowManyDeviations", "txt");

            saveDataIntoFile(collidedDroneWasTheFirstDetectedDroneStream, collidedDroneWasTheFirstDetectedDroneStreamWriter,
                    collidedDroneWasTheFirstDetectedDrone.ToString(), "collidedDroneWasTheFirstDetectedDrone", "txt");

            saveDataIntoFile(totalDetectedDronesStream, totalDetectedDronesStreamWriter, totalDetectedDronesNames,
                    "totalDetectedDronesAtCollision", "txt");

            // create a file to save all the drones that this drone detected (and tried to avoid) and the collisionTripStep
            saveDataIntoFile(totalDetectedDronesAndCollisionTripStepStream, totalDetectedDronesAndCollisionTripStepStreamWriter,
                totalDetectedDronesNames + "," + collisionTripStep.ToString(), "totalDetectedDronesAtCollisionAndCollisionTripStep", "txt");
            // end of future deletion

            string droneCollisionData = executionNumber + "," + name.Substring(6) + "," + collisionDistanceToTheBase.ToString() + "," + timeUntilCollision.ToString() /*+ " seconds"*/ + "," +  
                collisionPosition.x.ToString() + "," + collisionPosition.y.ToString() + "," + collisionPosition.z.ToString() + "," + 
                collisionTripStep.ToString();

            droneWithPid otherDrone = collision.gameObject.GetComponent<droneWithPid>();
            if (otherDrone != null)
            {
                // string to save the collisionTripStep of the drones that collided
                string collisionTripStepOfPairsThatCollided = collisionTripStep + "," + otherDrone.CollisionTripStep;

                //string to save which drones collided
                string whichPairOfDronesCollided = name.Substring(extractDroneIndex + 6) + "," + otherDrone.name.Substring(extractDroneIndex + 6);

                // save the direction of the drones on collision
                Vector3 otherDirection = otherDrone.target - otherDrone.transform.position;
                int otherDroneDirectionOnCollision = -1;
                if (otherDrone.target.x != 0 || otherDrone.target.y != 0 || otherDrone.target.z != 0)
                {
                    otherDroneDirectionOnCollision = selectDirection(otherDirection);
                }

                // future deletion
                // create a file to save the collisionTripStep of the drones that collided
                saveDataIntoFile(whichPairOfDronesCollidedStream, whichPairOfDronesCollidedStreamWriter, collisionTripStepOfPairsThatCollided,
                    "whichPairOfDronesCollided", "txt");

                // create a file to save which drones collided
                saveDataIntoFile(whichPairOfDronesCollidedForRealStream, whichPairOfDronesCollidedForRealStreamWriter,
                    whichPairOfDronesCollided, "whichPairOfDronesCollidedForReal", "txt");

                saveDataIntoFile(droneDirectionOnCollisionStream, droneDirectionOnCollisionStreamWriter, droneDirectionOnCollision.ToString() + ", " +
                    otherDroneDirectionOnCollision.ToString(), "dronesDirectionOnCollision", "txt");

                // create a file to write the deviation state at collision
                saveDataIntoFile(deviationStateAtCollisionStream, deviationStateAtCollisionStreamWriter,
                    "deviationStateAtCollision,other.deviationStateAtCollision\n" + deviationStateAtCollision.ToString() +
                    "," + otherDrone.deviationStateAtCollision.ToString(), "deviationStateAtCollision", "txt");
                // end of future deletion

                droneCollisionData = droneCollisionData + "," + collisionTripStepOfPairsThatCollided + "," + whichPairOfDronesCollided + "," + 
                    droneDirectionOnCollision.ToString() + "," + otherDroneDirectionOnCollision.ToString() + "," + deviationStateAtCollision.ToString() + 
                    "," + otherDrone.deviationStateAtCollision.ToString();
            } else
            {
                // future deletion
                // create a file to write the deviation state at collision
                saveDataIntoFile(deviationStateAtCollisionStream, deviationStateAtCollisionStreamWriter,
                    "deviationStateAtCollision\n" + deviationStateAtCollision.ToString(), "deviationStateAtCollision", "txt");
                // end of future deletion

                droneCollisionData = droneCollisionData + ",,," + droneDirectionOnCollision.ToString() + ",," + deviationStateAtCollision.ToString() + ",";
            }

            droneCollisionData = droneCollisionData + "," + hasCollidedAfterDeviation.ToString() + "," + numberOfDeviations.ToString() + "," + 
                collidedDroneWasTheFirstDetectedDrone.ToString() + "," + totalDetectedDrones.Count.ToString();

            if (collisionTripStep > 4)
            {
                droneCollisionData = droneCollisionData + "," + totalNumberOfDeviations.ToString() + "," + takeoffNumberOfDeviations.ToString() + "," + 
                    outwardJourneyNumberOfDeviations.ToString() + "," + deliveryNumberOfDeviations.ToString() + "," + returnTripNumberOfDeviations.ToString() + 
                    "," + landingNumberOfDeviations.ToString() + "," + meanNumberOfDeviations.ToString();

                // future deletion
                // create a file to write the total number of deviations
                saveDataIntoFile(numberOfDeviationsStream, numberOfDeviationsStreamWriter, totalNumberOfDeviations.ToString() + "," +
                    takeoffNumberOfDeviations.ToString() + "," + outwardJourneyNumberOfDeviations.ToString() + "," +
                    deliveryNumberOfDeviations.ToString() + "," + returnTripNumberOfDeviations.ToString() + ",," +
                    meanNumberOfDeviations.ToString(), "numberOfDeviations", "txt");
                // end of future deletion
            }
            else if (collisionTripStep > 3)
            {
                droneCollisionData = droneCollisionData + "," + totalNumberOfDeviations.ToString() + "," + takeoffNumberOfDeviations.ToString() + "," +
                    outwardJourneyNumberOfDeviations.ToString() + "," + deliveryNumberOfDeviations.ToString() + "," + returnTripNumberOfDeviations.ToString() +
                    ",," + meanNumberOfDeviations.ToString();
                
                // future deletion
                // create a file to write the total number of deviations
                saveDataIntoFile(numberOfDeviationsStream, numberOfDeviationsStreamWriter, totalNumberOfDeviations.ToString() + "," +
                    takeoffNumberOfDeviations.ToString() + "," + outwardJourneyNumberOfDeviations.ToString() + "," +
                    deliveryNumberOfDeviations.ToString() + ",,," + meanNumberOfDeviations.ToString(), "numberOfDeviations", "txt");
                // end of future deletion
            }
            else if (collisionTripStep > 1)
            {
                droneCollisionData = droneCollisionData + "," + totalNumberOfDeviations.ToString() + "," + takeoffNumberOfDeviations.ToString() + "," + 
                    outwardJourneyNumberOfDeviations.ToString() + "," + deliveryNumberOfDeviations.ToString() + ",,," + meanNumberOfDeviations.ToString();

                // future deletion
                // create a file to write the total number of deviations
                saveDataIntoFile(numberOfDeviationsStream, numberOfDeviationsStreamWriter, totalNumberOfDeviations.ToString() + "," +
                    takeoffNumberOfDeviations.ToString() + "," + outwardJourneyNumberOfDeviations.ToString() + ",,,," +
                    meanNumberOfDeviations.ToString(), "numberOfDeviations", "txt");
                // end of future deletion
            }
            else if (collisionTripStep > 0)
            {
                droneCollisionData = droneCollisionData + "," + totalNumberOfDeviations.ToString() + "," + takeoffNumberOfDeviations.ToString() + "," +
                    outwardJourneyNumberOfDeviations.ToString() + ",,,," + meanNumberOfDeviations.ToString();

                // future deletion
                // create a file to write the total number of deviations
                saveDataIntoFile(numberOfDeviationsStream, numberOfDeviationsStreamWriter, totalNumberOfDeviations.ToString() + ",,,,,," +
                    meanNumberOfDeviations.ToString(), "numberOfDeviations", "txt");
                // end of future deletion
            } else
            {
                droneCollisionData = droneCollisionData + "," + totalNumberOfDeviations.ToString() + "," + takeoffNumberOfDeviations.ToString() + ",,,,," + 
                    meanNumberOfDeviations.ToString();
            }

            // collisionTripStepOfWhichDronesCollided and totalDetectedDronesNames may produce different number of cells; be careful
            //droneCollisionData = droneCollisionData + "," + collisionTripStepOfWhichDronesCollided + totalDetectedDronesNames;

            collided = true;

            // create a csv to write all the drone collision data
            saveDataIntoFile(droneCollisionDataStream, droneCollisionDataStreamWriter, droneCollisionData, "droneCollisionData", "csv");
        }
    }

    void UpdateTripStateAndStateTransitionsForCollision(GameObject simulationRoot)
    {
        switch (tripState)
        {
            case 1:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(1);
                break;
            case 2:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(13);
                break;
            case 3:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(8);
                break;
            case 4:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(12);
                break;
            case 5:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(16);
                break;
            case 7:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(20);
                break;
            case 8:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(32);
                break;
            case 9:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(27);
                break;
            case 10:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(31);
                break;
            case 11:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(35);
                break;
        }
        simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(12);
        tripState = 12;
    }

    void OnCollisionEnter(Collision collision)
    {

        //Debug.Log("collision");
        //eventsOutputStreamWriter.WriteLine("collisionData");
        //eventsOutputStreamWriter.WriteLine("time = " +  Time.timeSinceLevelLoad);
        //eventsOutputStreamWriter.WriteLine("object = "+collision.transform.name);
        //eventsOutputStreamWriter.WriteLine("EndcollisionData\n");
        droneEventLogEntry entry = new droneEventLogEntry();
        entry.cmd = lastFetchedCmd;
        entry.entryType = "collision";
        entry.position = this.transform.position;
        entry.rotation = this.transform.rotation.eulerAngles;
        if (rb != null)
        {
            entry.velocity = rb.velocity;
        }
        entry.time = Time.timeSinceLevelLoad;

        entry.relativeVelocity = collision.relativeVelocity;
        entry.otherName = collision.gameObject.name;
        UAV otherUAV = collision.gameObject.GetComponent<UAV>();
        if (otherUAV != null)
        {
            entry.otherCmd = otherUAV.lastFetchedCmd;
            // This original function from UTSim generates errors when timeScale is increased (accelerated)
            /*if (entry != null)
            {
                eventLogger.logs.Add(entry);
            }*/
        }

        // simulationRoot is used to increase the total number of collisions and the number of collisions during the stable time
        GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");

        // if 2, 3, 4) the drone collides in the stable time, we must increase the number of collisions (it is a valid collision) and include the 
        // other metrics about the collision
        if (Time.timeSinceLevelLoad > minimumStableTime && Time.timeSinceLevelLoad < maximumStableTime)
        {
            SaveCollisionData(otherUAV, collision);

            simulationRoot.gameObject.GetComponent<loadEnv>().increaseNumberOfCollisions();
        }

        simulationRoot.gameObject.GetComponent<loadEnv>().increaseTotalNumberOfCollisions();

        // For Markov Chains
        UpdateTripStateAndStateTransitionsForCollision(simulationRoot);

        OnApplicationQuit(); 

        //cmdList = new string[2];
        //cmdList[0] = "move y0 x"+transform.position.x.ToString()+" z"+ transform.position.z.ToString();
        //cmdList[1] = "wait";
        //currentCmdIndex = 0;
        //cmdDone = true;
        if (powerON)
            Destroy(this.gameObject);
        // Debug.Log(name + " cs LogSize:" + eventLogger.logs.Count);
    }

    public override void setupFromDictionary(Dictionary<string, string> src)
    {
        // read poprties and setupData
        if (src.ContainsKey("weight"))
            weight = float.Parse(src["weight"]);
        else Debug.Log("weight is missing in " + base.name);
               

        if (src.ContainsKey("speed"))
            speed = float.Parse(src["speed"]);
        else Debug.Log("speed is missing in " + base.name);

        
        if (src.ContainsKey("max_speed"))
            max_speed = float.Parse(src["max_speed"]);
        else Debug.Log("max_speed is missing in " + base.name);


        if (src.ContainsKey("chrg"))
            chrg = float.Parse(src["chrg"]);
        else Debug.Log("chrg is missing in " + base.name);
    }
    public override Dictionary<string, string> makeDictionary()
    {
        Dictionary<string, string> UAVData = new Dictionary<string, string>();
        UAVData["weight"] = weight.ToString();
        UAVData["speed"] = speed.ToString();
        UAVData["max_speed"] = max_speed.ToString();
        UAVData["chrg"] = chrg.ToString();
        return UAVData;
    }
    //Vector3 saveTarget;
    void AddDroneCollisionData(Collider other)
    {
        droneWithPid otherDrone = other.GetComponent<droneWithPid>();
        collisionData newCollisionData;

        newCollisionData.myCollisionData.position = transform.position;

        Vector3 myDirection = target - transform.position;
        myDirection.Normalize();
        newCollisionData.myCollisionData.direction = myDirection;

        newCollisionData.myCollisionData.speed = speed;
        newCollisionData.myCollisionData.distance = (transform.position - other.transform.position).magnitude;
        newCollisionData.myCollisionData.exit = false;
        newCollisionData.myCollisionData.name = name;

        droneCollisionData newDroneCollisionData;

        newDroneCollisionData.position = other.transform.position;

        Vector3 otherDirection = otherDrone.target - otherDrone.transform.position;
        otherDirection.Normalize();
        newDroneCollisionData.direction = otherDirection;

        newDroneCollisionData.speed = otherDrone.speed;
        newDroneCollisionData.distance = (transform.position - other.transform.position).magnitude;
        newDroneCollisionData.exit = false;
        newDroneCollisionData.name = other.name;

        newCollisionData.otherDronesCollisionData = new List<droneCollisionData>();
        newCollisionData.otherDronesCollisionData.Add(newDroneCollisionData);

        if (collisionDataSample.otherDronesCollisionData.Count == 0)
        {
            collisionDataSample = newCollisionData;
        }
        else
        {
            collisionDataSample.myCollisionData = newCollisionData.myCollisionData;
            collisionDataSample.otherDronesCollisionData.Add(newDroneCollisionData);
        }
    }
    bool WillThereBeACollision(Vector3 position, Vector3 direction, Vector3 otherPosition, Vector3 otherDirection, string otherName)
    {
        bool willThereBeACollision = false;
        Vector3 collisionPoint = Vector3.zero;
        float radiusOfSphereCollider;

        // check if the drone directions are parallel not parallel or coincident
        if (Vector3.Angle(direction, otherDirection) != 0)
        {
            // check if the line equation formed by the direction and position of each drone are coincident
            if ((direction.x * otherDirection.y - direction.y * otherDirection.x) == 0)
            {
                if ((direction.y * otherDirection.z - direction.z * otherDirection.y) == 0)
                {
                    if (((Math.Sign(direction.x) != Math.Sign(otherDirection.x)) && (otherPosition.x > position.x) &&
                        (target.x > otherDirection.x) && (otherDirection.x < 0)) || ((Math.Sign(direction.x) != Math.Sign(otherDirection.x))
                        ))
                    {
                        return true;
                    }
                }
            }
        }

        collisionPoint.x = ((position.y - otherPosition.y) * otherDirection.x * direction.x +
            direction.x * otherDirection.y * otherPosition.x -
            otherDirection.x * direction.y * position.x) / (direction.x * otherDirection.y - otherDirection.x * direction.y);

        collisionPoint.y = position.y + direction.y * (collisionPoint.x - position.x) / direction.x;

        collisionPoint.z = position.z + direction.z * (collisionPoint.x - position.x) / direction.x;

        radiusOfSphereCollider = GetComponent<SphereCollider>().radius;

        float distance = Vector3.Distance(position, collisionPoint);
        if (Vector3.Distance(position, collisionPoint) < radiusOfSphereCollider)
        {
            willThereBeACollision = true;
            print("Collision! " + this.name + " " + otherName);
        }

        return willThereBeACollision;
    }
    /// <summary>
    /// Update cmdList to include a new waypoint to avoid collision or replace current waypoint. Update travelled distance.
    /// </summary>
    void UpdateCmdListAndTravelledDistanceAndNumberOfDeviations()
    {
        if (collisionAvoidanceCmdIndex != currentCmdIndex /*&& getCmdListStrength(currentCmdIndex) == true*/)
        {
            collisionAvoidanceCmdIndex = currentCmdIndex;

            /* Add temporary destination (new waypoint to avoid collision) so that, after reaching this destination,
             * drones go to the original waypoint. If the drone reaches this temporary destination and, during the move 
             * to the original waypoint, the drone needs to take another detour, this code add this next detour to the
             * cmdList. */
            string[] tempCmdList = new string[cmdList.Length];
            tempCmdList = cmdList;
            cmdList = new string[tempCmdList.Length + 1];
            for (int i = 0; i < tempCmdList.Length + 1; i++)
            {
                if (i < currentCmdIndex - 1)
                {
                    cmdList[i] = tempCmdList[i];
                }
                else if (i == currentCmdIndex - 1)
                {
                    cmdList[i] = "move x" + target.x + " y" + target.y + " z" + target.z;
                }
                else
                {
                    cmdList[i] = tempCmdList[i - 1];
                }
            }
        }
        else
        {
            // replace temporary destination in case drone was already deviating to avoid collision
            cmdList[currentCmdIndex - 1] = "move x" + target.x + " y" + target.y + " z" + target.z;
        }

        updateTravelledDistance(transform.position);

        hasStartedDeviation = true;
        numberOfDeviations++;
        totalNumberOfDeviations++;
        if (collisionTripStep == 0)
        {
            takeoffNumberOfDeviations++;
        } else if (collisionTripStep == 1)
        {
            outwardJourneyNumberOfDeviations++;
        } else if (collisionTripStep == 2 || collisionTripStep == 3)
        {
            deliveryNumberOfDeviations++;
        } else if (collisionTripStep == 4)
        {
            returnTripNumberOfDeviations++;
        } else
        {
            landingNumberOfDeviations++;
        }
        currentCmdIndexWhenDeviationStarted = (int)currentCmdIndex;
    }
    /// <summary>
    /// Avoid collision: goes to a random point so that the drone exits the collisionSphere of the other drone. 
    /// Do not change height.
    /// </summary>
    void RandomDeviation()
    {
        float rangexz = 40; // PlayerPrefs.GetInt("rangexz");
        //float rangey = 1; // PlayerPrefs.GetInt("rangey");

        target.x = transform.position.x + UnityEngine.Random.Range(-1f, 1f) * rangexz; //-otherDrone.target.x;
        //target.y = transform.position.y + UnityEngine.Random.Range(0, rangey);
        target.z = transform.position.z + UnityEngine.Random.Range(-1f, 1f) * rangexz;

        UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();
    }
    /// <summary>
    /// avoid collision: deviation to right (keep height)
    /// </summary>
    void DeviationToRight(float collisionRadius)
    {
        //float collisionRadius = 20;// safetyRadius; // GetComponent<SphereCollider>().radius;
        Vector3 myDirection = target - transform.position;

        int collisionRadiusSignx, collisionRadiusSignz;
        if (Math.Sign(myDirection.x) > 0 && Math.Sign(myDirection.z) >= 0)
        {
            collisionRadiusSignx = 1;
            collisionRadiusSignz = -1;
        } else if (Math.Sign(myDirection.x) > 0 && Math.Sign(myDirection.z) < 0)
        {
            collisionRadiusSignx = -1;
            collisionRadiusSignz = -1;
        } else if (Math.Sign(myDirection.x) < 0 && Math.Sign(myDirection.z) > 0)
        {
            collisionRadiusSignx = 1;
            collisionRadiusSignz = 1;
        } else
        {
            collisionRadiusSignx = -1;
            collisionRadiusSignz = 1;
        }

        target.x = transform.position.x + collisionRadius * collisionRadiusSignx;
        target.z = transform.position.z + collisionRadius * collisionRadiusSignz;

        UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();
    }
    /// <summary>
    /// avoid collision: deviation to left (keep height)
    /// </summary>
    void DeviationToLeft(float collisionRadius)
    {
        //float collisionRadius = 20; // safetyRadius; // GetComponent<SphereCollider>().radius;
        Vector3 myDirection = target - transform.position;

        int collisionRadiusSignx, collisionRadiusSignz;
        if (Math.Sign(myDirection.x) > 0 && Math.Sign(myDirection.z) >= 0)
        {
            collisionRadiusSignx = -1;
            collisionRadiusSignz =  1;
        }
        else if (Math.Sign(myDirection.x) > 0 && Math.Sign(myDirection.z) < 0)
        {
            collisionRadiusSignx =  1;
            collisionRadiusSignz =  1;
        }
        else if (Math.Sign(myDirection.x) < 0 && Math.Sign(myDirection.z) > 0)
        {
            collisionRadiusSignx = -1;
            collisionRadiusSignz = -1;
        }
        else
        {
            collisionRadiusSignx =  1;
            collisionRadiusSignz = -1;
        }

        target.x = transform.position.x + collisionRadius * collisionRadiusSignx;
        target.z = transform.position.z + collisionRadius * collisionRadiusSignz;

        UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();
    }
    void OnTriggerEnter(Collider other)
    {
        if (other.GetType() != testSphereCollider.GetType())
        {
            //Debug.Log(other.name+" is in range");
            //eventsOutputStreamWriter.WriteLine("newObjectInRange");
            //eventsOutputStreamWriter.WriteLine("time = " +   Time.timeSinceLevelLoad);
            //eventsOutputStreamWriter.WriteLine("object = " + other.name);
            //eventsOutputStreamWriter.WriteLine("endnewObjectInRange\n");
            droneWithPid otherDrone = other.GetComponent<droneWithPid>();

            // to avoid repeated calls to OnTriggerEnter in sphere colliders (apparently it is not necessary)
            int colliderAlreadyTriggered = 0;
            for (int i = 0; i < dronesAlreadyTriggered.Count; i++)
            {
                if (dronesAlreadyTriggered[i] == other.name)
                {
                    colliderAlreadyTriggered = 1;
                    break;
                }
            }

            if (/*colliderAlreadyTriggered == 0 &&*/ otherDrone != null)
            {
                dronesAlreadyTriggered.Add(other.name);
                if (dronesAlreadyExited.Count > 0)
                {
                    dronesAlreadyExited.Remove(other.name);
                }
                if (otherDrone.powerON && powerON)
                {
                    int otherDronesCollisionDataCount = collisionDataSample.otherDronesCollisionData.Count;
                    if (otherDronesCollisionDataCount == 0)
                    {
                        AddDroneCollisionData(other);
                    }
                    else if (other.name != collisionDataSample.otherDronesCollisionData[otherDronesCollisionDataCount - 1].name)
                    {
                        droneCollisionData updateDroneCollisionData;
                        GameObject updateDroneGameObject;
                        droneWithPid updateDroneWithPID;
                        for (int i = 0; i < otherDronesCollisionDataCount; i++)
                        {
                            updateDroneCollisionData = collisionDataSample.otherDronesCollisionData[i];
                            updateDroneGameObject = GameObject.Find(updateDroneCollisionData.name);
                            if (updateDroneGameObject != null)
                            {
                                updateDroneWithPID = updateDroneGameObject.GetComponent<droneWithPid>();

                                updateDroneCollisionData.position = updateDroneWithPID.transform.position;

                                Vector3 updateDirection = updateDroneWithPID.target - updateDroneCollisionData.position;
                                updateDirection.Normalize();
                                updateDroneCollisionData.direction = updateDirection;
                                updateDroneCollisionData.speed = updateDroneWithPID.speed;
                                updateDroneCollisionData.distance = (transform.position - updateDroneWithPID.transform.position).magnitude;
                                collisionDataSample.otherDronesCollisionData[i] = updateDroneCollisionData;
                            }
                        }
                        AddDroneCollisionData(other);
                    }

                    obstacleData startObstacleData;
                    startObstacleData.obstacleName = other.name;
                    startObstacleData.myPosition = transform.position;
                    startObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
                    startObstacleData.timeStamp = Time.timeSinceLevelLoad;
                    startObstacleData.willCollide = false;
                    startObstacleData.relativeVelocity = Vector3.zero;
                    startObstacleData.lineOfSightVector = Vector3.zero;
                    startObstacleData.obstacleDistance = 0;
                    startObstacleData.collisionDetectionAngle = 0;
                    startObstacleData.positiveBeta = 0;
                    startObstacleData.deadlock = false;
                    obstaclesData.Add(startObstacleData);

                    if (collisionAvoidanceApproach == 1)
                    {
                        /* avoid collision: goes to a random point so that the drone exits the collisionSphere of the other drone
                         * Do not change height */
                        RandomDeviation();
                    }
                    else if (collisionAvoidanceApproach == 2)
                    {
                        // avoid collision: deviation to right (keep height)
                        DeviationToRight(20);
                    }
                }

                Collider[] colliders;
                SphereCollider collider = GetComponent<SphereCollider>();
                colliders = Physics.OverlapSphere(transform.position, collider.radius);
                if (totalDetectedDrones.Count == 0)
                {
                    firstDetectedDrone = other.name;
                }
                foreach (Collider detectedObject in colliders)
                {
                    if (detectedObject.name != name && detectedObject.name != "Plane" &&
                        detectedObject.GetType() != collider.GetType())
                    {
                        totalDetectedDrones.Add(detectedObject);
                    }
                }


                if (inRageObjects.Contains(other.gameObject))
                    return;
                inRageObjects.Add(other.gameObject);
                droneEventLogEntry entry = new droneEventLogEntry();
                entry.cmd = lastFetchedCmd;
                entry.entryType = "object Detected";
                entry.position = this.transform.position;
                entry.rotation = this.transform.rotation.eulerAngles;
                if (rb != null)
                    entry.velocity = rb.velocity;
                entry.time = Time.timeSinceLevelLoad;
                //  entry.relativeVelocity = collision.relativeVelocity;

                entry.otherName = other.name;
                UAV otherUAV = other.gameObject.GetComponent<UAV>();
                if (otherUAV != null)
                    entry.otherCmd = otherUAV.lastFetchedCmd;

                if (eventLogger != null)
                    eventLogger.logs.Add(entry);
                if (otherUAV != null)
                    sendMessage(lastFetchedCmd, otherUAV);
            }

            /* needs filtering? or when the simulation will consider objects different from drones, this funcion should be here instead of above */
            /*Collider[] colliders2;
            SphereCollider collider2 = GetComponent<SphereCollider>();
            colliders2 = Physics.OverlapSphere(transform.position, collider2.radius);
            foreach (Collider detectedObject in colliders2)
            {
                if (detectedObject.name != name && detectedObject.name != "Plane" &&
                    detectedObject.GetType() != collider2.GetType())
                {
                    totalDetectedDrones.Add(detectedObject);
                }
            }*/
        }
    }
    private void PopulateObstaclesData(Collider other)
    {
        obstacleData startObstacleData;
        startObstacleData.obstacleName = other.name;
        startObstacleData.myPosition = transform.position;
        startObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
        startObstacleData.timeStamp = Time.timeSinceLevelLoad;
        startObstacleData.willCollide = false;
        startObstacleData.relativeVelocity = Vector3.zero;
        startObstacleData.lineOfSightVector = Vector3.zero;
        startObstacleData.obstacleDistance = 0;
        startObstacleData.collisionDetectionAngle = 0;
        startObstacleData.positiveBeta = 0;
        startObstacleData.deadlock = false;
        obstaclesData.Add(startObstacleData);
    }
    private double ChoosePositiveBeta()
    {
        // Choose Beta
        double positiveBeta = 0;
        for (int i = 0; i < obstaclesData.Count; i++)
        {
            if (/*Time.timeSinceLevelLoad > obstaclesData[i].timeStamp &&*/ obstaclesData[i].willCollide)
            {
                if (positiveBeta < obstaclesData[i].positiveBeta)
                {
                    positiveBeta = obstaclesData[i].positiveBeta;
                }
            }
        }

        return positiveBeta;
    }
    private int ChooseSigma()
    {
        /* Choose the variables to deviate or stop deviating considering multiple obstacles (loops through all obstacles in obstaclesData) */

        // Calculate left and right sigmas
        double[] leftSigma = new double[obstaclesData.Count];
        double[] rightSigma = new double[obstaclesData.Count];
        double[] chosenSigma = new double[obstaclesData.Count];

        for (int i = 0; i < obstaclesData.Count; i++)
        {
            if (/*Time.timeSinceLevelLoad > obstaclesData[i].timeStamp &&*/ obstaclesData[i].willCollide)
            {
                leftSigma[i] = obstaclesData[i].positiveBeta - obstaclesData[i].collisionDetectionAngle;
                rightSigma[i] = -Math.Abs(obstaclesData[i].positiveBeta) - obstaclesData[i].collisionDetectionAngle;
                double absLeftSigma = Math.Abs(leftSigma[i]);
                double absRightSigma = Math.Abs(rightSigma[i]);
                if (absLeftSigma <= absRightSigma)
                {
                    chosenSigma[i] = absLeftSigma;
                }
                else
                {
                    chosenSigma[i] = -absRightSigma;
                }
            }
        }

        // Choose sigma
        double chosenFinalSigma = 0;
        if (chosenSigma.Length > 0)
        {
            chosenFinalSigma = chosenSigma[0];
        }
        int sigmaIndex = 0;
        for (int i = 0; i < obstaclesData.Count; i++)
        {
            if (/*Time.timeSinceLevelLoad > obstaclesData[i].timeStamp &&*/ obstaclesData[i].willCollide)
            {
                if (chosenFinalSigma < Math.Abs(chosenSigma[i]))
                {
                    chosenFinalSigma = Math.Abs(chosenSigma[i]);
                    sigmaIndex = i;
                }
            }
        }

        return sigmaIndex;
    }
    int sigmaIndex;
    double positiveBeta;
    private void SingleOrMultipleDroneDeviation(/*float obstacleDistance,*/ double collisionDetectionAngle, Collider other)
    {
        if (singleDroneDeviationChoice == false)
        {
            sigmaIndex = ChooseSigma();
            positiveBeta = ChoosePositiveBeta();
        }
        else
        {
            // Deviate using angle sigma
            for (int i = 0; i < obstaclesData.Count; i++)
            {
                if (obstaclesData[i].obstacleName == other.name)
                {
                    sigmaIndex = i;
                }
            }

            double positiveBeta, negativeBeta;
            double leftSigma, rightSigma, chosenSigma, absLeftSigma, absRightSigma;

            positiveBeta = obstaclesData[sigmaIndex].positiveBeta; // (float)Math.Asin(safetyRadius / obstacleDistance);
            negativeBeta = -obstaclesData[sigmaIndex].positiveBeta; // (float)Math.Asin(-safetyRadius / obstacleDistance);

            leftSigma = positiveBeta - collisionDetectionAngle;
            rightSigma = negativeBeta - collisionDetectionAngle;

            absLeftSigma = Math.Abs(leftSigma);
            absRightSigma = Math.Abs(rightSigma);

            if (absLeftSigma <= absRightSigma)
            {
                // left turn
                chosenSigma = absLeftSigma;
                this.positiveBeta = positiveBeta;
            }
            /*else if (absLeftSigma == absRightSigma)
            {
                float p = UnityEngine.Random.Range(0f, 1f);
                while (p == 0.5f)
                {
                    p = UnityEngine.Random.Range(0f, 1f);
                }
                if (p < 0.5f)
                {
                    chosenSigma = absLeftSigma;
                    this.positiveBeta = positiveBeta;
                } else
                {
                    chosenSigma = -absRightSigma;
                    this.positiveBeta = negativeBeta;
                }
            }*/
            else
            {
                // right turn
                chosenSigma = -absRightSigma;
                this.positiveBeta = negativeBeta;
            }
        }
    }
    private void ReduceVelocityAtPossibleCollision(Collider other)
    {
        // Reduce the velocity of one of the drones by half
        if (collisionAvoidanceApproach == 4)
        {
            if (transform.position.x > other.transform.position.x)
            {
                speed = initialSpeed / 2;
            }
        }

        /* Geometric strategy proposal (GeoDrone): reduces the velocity of both drones to a random value between 
         * half and the total value (no reduction) */
        if (collisionAvoidanceApproach == 6)
        {
            speed = initialSpeed * UnityEngine.Random.Range(0.5f, 1f);
        }

        // Randomly chooses between reducing drone velocity by half or not reducing at all
        //speed = initialSpeed - UnityEngine.Random.Range(0, 2) * initialSpeed/ 2;
    }
    void MeasureDeadlocks(int i)
    {
        float currentTime = Time.timeSinceLevelLoad - obstaclesData[i].timeStamp;
        if (currentTime > 720)
        {
            deadlock = true;

            GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
            switch (tripState)
            {
                case 3:
                    simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(9);
                    break;
                case 4:
                    simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(10);
                    break;
                case 9:
                    simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(28);
                    break;
                case 10:
                    simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(29);
                    break;
            }

            if (takeoff == true || (outwardJourney == true && takeoff == false) ||
                (deliveryLanding == true && outwardJourney == false))
            {
                // deadlock in the outward journey (takeoff, cruise, or delivery landing)
                tripState = 4;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(4);
            }
            else if ((deliveryTakeoff == true && deliveryLanding == false) ||
              (returnTrip == true && deliveryTakeoff == false) || (landing == true && returnTrip == false))
            {
                // deadlock in the return trip (delivery takeoff, cruise, or landing)
                tripState = 10;
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(10);
            }
        }
    }

    void UpdateTripStateAndStateTransitionsForInitialDetour()
    {
        GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
        switch (tripState)
        {
            case 1:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(3);
                break;
            case 2:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(15);
                break;
            case 3:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(4);
                break;
            case 4:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(11);
                break;
            case 5:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(18);
                break;
            case 7:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(22);
                break;
            case 8:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(34);
                break;
            case 9:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(23);
                break;
            case 10:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(30);
                break;
            case 11:
                simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(37);
                break;
        }
        if (tripState >= 1 && tripState <= 5)
        {
            tripState = 3;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(3);
        }
        else if (tripState >= 7 && tripState <= 11)
        {
            tripState = 9;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(9);
        }
        // Equivalent way of determining tripState (maybe it is bad to have two ways of determining the same thing? (tripState and collisionTripState)
        /*if (takeoff == true || (outwardJourney == true && takeoff == false) || (deliveryLanding == true && outwardJourney == false))
        {
            // detour in the outward journey (takeoff, cruise, or delivery landing)
            tripState = 3;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(3);
        }
        else if ((deliveryTakeoff == true && deliveryLanding == false) || (returnTrip == true && deliveryTakeoff == false) || 
        (landing == true && returnTrip == false))
        {
            // detour in the return trip (delivery takeoff, cruise, or landing)
            tripState = 9;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(9);
        }*/
    }

    // Detour (deviate)
    void Detour(double collisionDetectionAngle, Collider other, Vector3 relativeVelocity, droneWithPid otherDrone, 
        double rres, Vector3 rm, double timeToCPA, Vector3 lineOfSightVector)
    {
        deviating = true;

        SingleOrMultipleDroneDeviation(collisionDetectionAngle, other);

        UpdateTripStateAndStateTransitionsForInitialDetour();

        if (collisionAvoidanceApproach == 7)
        {
            Vector3 Va = Vector3.Normalize(target - transform.position) * speed;
            Vector3 Vb = -relativeVelocity + Va; // - otherDrone.speed *
                                                 //Vector3.Normalize(otherDrone.target - otherDrone.transform.position));

            double coef = Vector3.Magnitude(Vb) * rres /
                ((Vector3.Magnitude(Va) + Vector3.Magnitude(Vb)) * Vector3.Magnitude(rm));
            Vector3 rvsa = new Vector3(-(float)coef * rm.x, -(float)coef * rm.y,
                    -(float)coef * rm.z);

            Vector3 UA;
            if (rm == new Vector3(0, 0, 0))
            {
                if (Vector3.Magnitude(Va + 0.01f * Vector3.Cross(new Vector3(0, 1, 0), Va)) == 0)
                {
                    UA = (Va + 0.01f * Vector3.Cross(new Vector3(0, 1, 0), Va)) / 0.001f;
                } else
                {
                    UA = (Va + 0.01f * Vector3.Cross(new Vector3(0, 1, 0), Va)) /
                        Vector3.Magnitude(Va + 0.01f * Vector3.Cross(new Vector3(0, 1, 0), Va));
                }
            } else
            {
                UA = ((new Vector3(Va.x * (float)timeToCPA, Va.y * (float)timeToCPA,
                    Va.z * (float)timeToCPA)) + rvsa) / Vector3.Magnitude(new Vector3(Va.x *
                    (float)timeToCPA, Va.y * (float)timeToCPA, Va.z * (float)timeToCPA) + rvsa);
            }

            double lambda;
            if (Vector3.Magnitude(new Vector3(Va.x, 0, Va.z)) == 0)
            {
                lambda = Math.Sign(Vector3.Cross(new Vector3(Va.x, 0, Va.z), new Vector3(UA.x, 0, UA.z)).y)
                * Math.Acos(Math.Min(Math.Max(Vector3.Dot(new Vector3(Va.x, 0, Va.z), new Vector3(UA.x, 0, UA.z)
                / 0.001f), -1.0), 1.0));
            } else
            {
                lambda = Math.Sign(Vector3.Cross(new Vector3(Va.x, 0, Va.z), new Vector3(UA.x, 0, UA.z)).y)
                * Math.Acos(Math.Min(Math.Max(Vector3.Dot(new Vector3(Va.x, 0, Va.z), new Vector3(UA.x, 0, UA.z)
                / Vector3.Magnitude(new Vector3(Va.x, 0, Va.z))), -1.0), 1.0));
            }

            double gammaMax = Vector3.Magnitude(Physics.gravity) /
                Vector3.Magnitude(new Vector3(Va.x, 0, Va.z));

            double x = 0, y, z = 0;

            if (lambda < -gammaMax)
            {
                // phi = -45º
                DeviationToLeft(Vector3.Magnitude(lineOfSightVector));
            }
            else if (lambda >= -gammaMax && lambda <= gammaMax)
            {
                // phi = lambda * 45º / gamma_max
                x = Vector3.Magnitude(lineOfSightVector) * Math.Cos(lambda * Math.PI / 4 / gammaMax);
                z = Vector3.Magnitude(lineOfSightVector) * Math.Sin(lambda * Math.PI / 4 / gammaMax);
            }
            else if (lambda > gammaMax)
            {
                // phi = 45º
                DeviationToRight(Vector3.Magnitude(lineOfSightVector));
            }

            // vertical detour
            double thetaReq = Math.Atan(UA.y / Vector3.Magnitude(new
                Vector3(UA.x, 0, UA.z)));

            y = Vector3.Magnitude(lineOfSightVector) * Math.Cos(thetaReq);

            int superiorLimit = 80;
            if ((transform.position.y + (float)y) > superiorLimit)
            {
                target.y = superiorLimit;          
            } else if ((transform.position.y + (float)y) < 1)
            {
                target.y = 1;
            } else
            {
                target.y = transform.position.y + (float)y;
            }

            target.x = transform.position.x + (float)x;
            target.z = transform.position.z + (float)z;

            UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();

            deviationStateAtCollision = 1;
        } else
        {

            // used in the deviation determination
            double theta0 = Math.PI * Vector3.Angle(obstaclesData[sigmaIndex].lineOfSightVector,
                new Vector3(1, 0, 0)) / 180;

            /* Calculate envelope for collision avoidance to know if it is possible to deviate in the horizontal plane */
            double S = obstaclesData[sigmaIndex].obstacleDistance *
                Math.Cos(obstaclesData[sigmaIndex].collisionDetectionAngle) -
                Math.Sqrt(Math.Pow(safetyRadius, 2) - Math.Pow(obstaclesData[sigmaIndex].obstacleDistance, 2) *
                Math.Pow(Math.Sin(obstaclesData[sigmaIndex].collisionDetectionAngle), 2)) -
                obstaclesData[sigmaIndex].relativeVelocity.magnitude *
                (positiveBeta - Math.Abs(obstaclesData[sigmaIndex].collisionDetectionAngle)) / angularRateLimit;

            // If S > 0, collision avoidance in the horizontal plane is possible, do it
            if (S > 0)
            {
                // choose deviation temporary destination according to chosenSigma
                double length = obstaclesData[sigmaIndex].obstacleDistance * Math.Cos(positiveBeta);

                double z = length * Math.Sin(theta0 + positiveBeta);

                // our x (GeoDrone and approaches 4 and 5)
                double x = z / Math.Tan(angularRateLimit);
                // formation flight x (Seo et al.)
                if (collisionAvoidanceApproach == 3)
                {
                    x = length * Math.Cos(theta0 + positiveBeta);
                }

                target.x = transform.position.x + (float)x;
                target.z = transform.position.z + (float)z;

                UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();

                // measure deviation condition in the case of collision
                deviationStateAtCollision = 0;
            }
            else
            {
                // vertical maneuver
                // choose deviation temporary destination according to chosenSigma
                double length = obstaclesData[sigmaIndex].obstacleDistance * Math.Cos(positiveBeta);

                double y = length * Math.Sin(theta0 + positiveBeta);

                // our x (GeoDrone and approaches 4 and 5)
                double x = x = y / Math.Tan(angularRateLimit);
                // formation flight x (Seo et al.)
                if (collisionAvoidanceApproach == 3)
                {
                    x = length * Math.Cos(theta0 + positiveBeta);
                }

                target.x = transform.position.x + (float)x;
                target.y = transform.position.y + (float)y;

                // To avoid plane collision
                /*if (transform.position.y + (float)y < 10)
                {
                    target.y = transform.position.y - 2 * (float)y;
                    target.y = UnityEngine.Random.Range(10, minimumFlightHeight);
                } else
                {
                    target.y = transform.position.y + (float)y;
                }*/

                UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();

                // measure deviation condition in the case of collision
                deviationStateAtCollision = 1;
            }

            // Attempt to model deadlocks precisely and eliminate them
            /*if (numberOfDeviations == 1)
            {
                firstDeviation = target;
                initialPositionAtDeviation = target;
            } else if (numberOfDeviations == 2) {
                secondDeviation = target;
                initialPositionAtDeviation = target;
            }*/
            /*if ((Vector3.Distance(target, initialPositionAtDeviation) > 2000) /*|| (numberOfDeviations > 50 && 
                Vector3.Distance(target, firstDeviation) < 5 || Vector3.Distance(target, secondDeviation) < 5)*///)
                                                                                                                /*{
                                                                                                                    RandomDeviation();
                                                                                                                }*/
        }
    }

    void DetectCollisionAndDetour(droneWithPid otherDrone, Collider other)
    {
        // Detect collision: Calculate or update relative velocity and possibility of collision
        for (int i = 0; i < obstaclesData.Count; i++)
        {
            if (obstaclesData[i].obstacleName == other.name && Time.timeSinceLevelLoad > obstaclesData[i].timeStamp)
            {
                // Calculate relative velocity
                Vector3 relativeVelocity = ((transform.position - other.transform.position) -
                    obstaclesData[i].obstacleRelativePosition) / (Time.timeSinceLevelLoad - obstaclesData[i].timeStamp);

                /* You can calculate the velocity vector using target and speed, however, if the drone is stopped, because of the 
                 * position tolerance of the controller, the velocity vector may not be null when it should be. */
                //Vector3 obstacleVelocity;
                //Vector3 myVelocity = speed * (target - transform.position).normalized;

                // Detect collision
                // Is the obstacle located within the range +- pi/2 ?
                Vector3 lineOfSightVector = otherDrone.transform.position - transform.position;
                double range;

                // POT algorithm
                if (collisionAvoidanceApproach == 7)
                {
                    Vector3 rm = Vector3.Cross(Vector3.Normalize(-relativeVelocity), 
                        Vector3.Cross(lineOfSightVector, Vector3.Normalize(-relativeVelocity)));

                    double timeToCPA = -Vector3.Dot(lineOfSightVector, -relativeVelocity) /
                        Vector3.Dot(-relativeVelocity, -relativeVelocity);

                    double rres = safetyRadius - Vector3.Magnitude(rm);

                    if (timeToCPA > 0)
                    {
                        if (Vector3.Magnitude(rm) < safetyRadius)
                        {
                            obstacleData auxObstacleData = obstaclesData[i];
                            auxObstacleData.myPosition = transform.position;
                            auxObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
                            auxObstacleData.timeStamp = Time.timeSinceLevelLoad;
                            auxObstacleData.willCollide = true;
                            auxObstacleData.relativeVelocity = relativeVelocity;
                            auxObstacleData.lineOfSightVector = lineOfSightVector;
                            auxObstacleData.deadlock = deadlock;
                            obstaclesData[i] = auxObstacleData;

                            if (!deviating)
                            {
                                // conflict condition
                                Detour(0, other, relativeVelocity, otherDrone, rres, rm, timeToCPA, lineOfSightVector);
                            }
                        }
                    }
                }
                // end of POT algorithm
                else
                {
                    range = Vector3.Dot(lineOfSightVector, relativeVelocity);
                    if (range >= 0)
                    {
                        MeasureDeadlocks(i);

                        /* If the obstacle is located within the range +- pi/2, is the Closest Point of Approach (CPA) inside the collision
                            * radius (d_C), i.e., does the CPA enter the obstacle safety radius? This is equivalent to check if the distance 
                            * between the drone and the obstacle multiplied by the sine of the collision detection angle is less than d_C. */
                        float obstacleDistance = Vector3.Distance(transform.position, other.transform.position);
                        double collisionDetectionAngle;
                        if (lineOfSightVector == new Vector3(0, 0, 0) && relativeVelocity == new Vector3(0, 0, 0))
                        {
                            collisionDetectionAngle = Math.PI / 2;
                        }
                        else
                        {
                            collisionDetectionAngle = Math.Acos(Math.Min(Math.Max(range / (lineOfSightVector.magnitude *
                                relativeVelocity.magnitude), -1.0), 1.0));
                        }
                        if (obstacleDistance * Math.Sin(collisionDetectionAngle) < safetyRadius /*&& !deviating*/)
                        {
                            // Possible collision, deviate! (But before calculate the necessary variables) 

                            /* Choose a method to reduce or maintain velocity */
                            ReduceVelocityAtPossibleCollision(other);

                            obstacleData auxObstacleData = obstaclesData[i];
                            auxObstacleData.myPosition = transform.position;
                            auxObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
                            auxObstacleData.timeStamp = Time.timeSinceLevelLoad;
                            auxObstacleData.willCollide = true;
                            auxObstacleData.relativeVelocity = relativeVelocity;
                            auxObstacleData.lineOfSightVector = lineOfSightVector;
                            auxObstacleData.obstacleDistance = obstacleDistance;
                            auxObstacleData.collisionDetectionAngle = collisionDetectionAngle;
                            auxObstacleData.deadlock = deadlock;
                            if (obstacleDistance < safetyRadius)
                            {
                                auxObstacleData.positiveBeta = Math.PI;
                            }
                            else
                            {
                                auxObstacleData.positiveBeta = Math.Asin(Math.Min(Math.Max(safetyRadius / obstacleDistance, -1.0),
                                    1.0));
                            }
                            obstaclesData[i] = auxObstacleData;

                            if (!deviating)
                            {
                                // Detour (deviate)
                                Detour(collisionDetectionAngle, other, new Vector3(0, 0, 0), otherDrone, 0, new Vector3(0, 0, 0), 0, new Vector3(0, 0, 0));
                            }
                        }
                        else
                        {
                            obstacleData auxObstacleData = obstaclesData[i];
                            auxObstacleData.myPosition = transform.position;
                            auxObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
                            auxObstacleData.timeStamp = Time.timeSinceLevelLoad;
                            auxObstacleData.willCollide = false;
                            auxObstacleData.relativeVelocity = relativeVelocity;
                            auxObstacleData.lineOfSightVector = lineOfSightVector;
                            auxObstacleData.obstacleDistance = obstacleDistance;
                            auxObstacleData.collisionDetectionAngle = collisionDetectionAngle;
                            auxObstacleData.deadlock = deadlock;
                            obstaclesData[i] = auxObstacleData;
                        }
                    }
                    else
                    {
                        obstacleData auxObstacleData = obstaclesData[i];
                        auxObstacleData.myPosition = transform.position;
                        auxObstacleData.obstacleRelativePosition = transform.position - other.transform.position;
                        auxObstacleData.timeStamp = Time.timeSinceLevelLoad;
                        //auxObstacleData.willCollide = false;
                        auxObstacleData.relativeVelocity = relativeVelocity;
                        auxObstacleData.lineOfSightVector = lineOfSightVector;
                        auxObstacleData.obstacleDistance = 0;
                        auxObstacleData.collisionDetectionAngle = 0;
                        auxObstacleData.positiveBeta = 0;
                        obstaclesData[i] = auxObstacleData;
                    }
                    break;
                }
            }
        }
    }

    void UpdateTripStateAndStateTransitionsForDetourTermination()
    {
        GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");

        if (takeoff == true)
        {
            // go back to takeoff 
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(5);
            tripState = 1;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(1);
        }
        else if (outwardJourney == true && takeoff == false)
        {
            // go back to outward journey
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(6);
            tripState = 2;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(2);
        }
        else if (deliveryLanding == true && outwardJourney == false)
        {
            // go back to delivery landing
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(7);
            tripState = 5;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(5);
        }
        else if (deliveryTakeoff == true && deliveryLanding == false)
        {
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(24);
            tripState = 7;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(7);
        }
        else if (returnTrip == true && deliveryTakeoff == false)
        {
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(25);
            tripState = 8;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(8);
        }
        else if (landing == true && returnTrip == false)
        {
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatTransittedToState(26);
            tripState = 11;
            simulationRoot.gameObject.GetComponent<loadEnv>().increaseDroneThatReachedState(11);
        }
    }

    Vector3 initialPositionAtDeviation = Vector3.zero;
    Vector3 firstDeviation = Vector3.zero, secondDeviation = Vector3.zero;
    private void OnTriggerStay(Collider other)
    {
        if (other.GetType() != testSphereCollider.GetType())
        {
            if (other.name != "ground" /*&& other.name != "Plane"*/)
                Debug.DrawLine(this.transform.position, other.transform.position, Color.black);

            droneWithPid otherDrone = other.GetComponent<droneWithPid>();

            if (otherDrone != null && collisionAvoidanceApproach >= 3)
            {
                /* "Drone-independent" actions (executed only for each "other" drone, opposed to the deviation, which considers all drones
                 * within drone detection radius (sphere collider radius). */
                // Check if obstaclesData is empty, which means that OnTriggerEnter was not called or appropriate code was not executed
                if (obstaclesData.Count == 0)
                {
                    PopulateObstaclesData(other);
                } else
                {
                    // If obstaclesData is not empty, check if there is data for "other"
                    bool isOtherPresentInObstaclesData = false;
                    for (int i = 0; i < obstaclesData.Count; i++)
                    {
                        if (other.name == obstaclesData[i].obstacleName)
                        {
                            isOtherPresentInObstaclesData = true;
                            break;
                        }
                    }
                    if (isOtherPresentInObstaclesData == false)
                    {
                        PopulateObstaclesData(other);
                    }

                    // Detect collision and detour: Calculate or update relative velocity, the possibility of collision, and detour in the case of collision
                    DetectCollisionAndDetour(otherDrone, other);
                    // End of drone-independent actions

                    if (deviating)
                    {
                        int sigmaIndex = ChooseSigma();
                        Vector3 projection = Vector3.Project(obstaclesData[sigmaIndex].lineOfSightVector,
                            -obstaclesData[sigmaIndex].relativeVelocity);
                        /*projection = obstacleDistance * relativeVelocity.magnitude * (float)Math.Cos(collisionDetectionAngle) /
                            Vector3.SqrMagnitude(relativeVelocity) * relativeVelocity;*/
                        if (projection.magnitude < 0.12f)
                        {
                            target = transform.position;
                            deviating = false;

                            speed = initialSpeed;

                            // measure deviation condition in the case of collision
                            deviationStateAtCollision = 2;

                            UpdateTripStateAndStateTransitionsForDetourTermination();
                        }
                    }
                }
            }
        }
    }

    // Disconsider drone/obstacle that exited the drone detection radius
    void DisconsiderExittingObject(UAV otherUAV, droneWithPid otherDrone, Collider other)
    {
        if (otherUAV != null && otherDrone.powerON && powerON)
        {
            List<obstacleData> copyObstacleDistances = new List<obstacleData>();
            foreach (obstacleData copy in obstaclesData)
            {
                copyObstacleDistances.Add(copy);
            }
            foreach (obstacleData test in copyObstacleDistances)
            {
                if (test.obstacleName == other.name)
                {
                    obstaclesData.Remove(test);

                    bool otherDeadlock = false;
                    if (test.deadlock == true)
                    {
                        foreach (obstacleData testDeadlock in copyObstacleDistances)
                        {
                            if (testDeadlock.deadlock == true)
                            {
                                otherDeadlock = true;
                                break;
                            }
                        }
                        if (otherDeadlock == false)
                        {
                            deadlock = false;
                        }
                    }
                    break;
                }
            }
        }
    }
    private void OnTriggerExit(Collider other)
    {
        if (inRageObjects.Contains(other.gameObject))
            inRageObjects.Remove(other.gameObject);
        else
            return;
        droneEventLogEntry entry = new droneEventLogEntry();
        entry.cmd = lastFetchedCmd;
        entry.entryType = "object out of range";
        entry.position = this.transform.position;
        entry.rotation = this.transform.rotation.eulerAngles;
        entry.velocity = rb.velocity;
        entry.time = Time.timeSinceLevelLoad;
        //  entry.relativeVelocity = collision.relativeVelocity;

        entry.otherName = other.name;
        UAV otherUAV = other.gameObject.GetComponent<UAV>();
        if (otherUAV != null)
            entry.otherCmd = otherUAV.lastFetchedCmd;
        if (eventLogger != null)
            eventLogger.logs.Add(entry);

        // to avoid repeated calls to OnTriggerEnter in sphere colliders
        int colliderAlreadyTriggered = 0;
        for (int i = 0; i < dronesAlreadyExited.Count; i++)
        {
            if (dronesAlreadyExited[i] == other.name)
            {
                colliderAlreadyTriggered = 1;
                break;
            }
        }

        if (colliderAlreadyTriggered == 0)
        {
            dronesAlreadyTriggered.Remove(other.name);
            dronesAlreadyExited.Add(other.name);

            droneCollisionData droneCollisionDataTemp;
            int otherDronesCollisionDataCount = collisionDataSample.otherDronesCollisionData.Count;
            for (int j = 0; j < otherDronesCollisionDataCount; j++)
            {
                if (collisionDataSample.otherDronesCollisionData[j].name == other.name)
                {
                    droneCollisionDataTemp = collisionDataSample.otherDronesCollisionData[j];
                    droneCollisionDataTemp.exit = true;
                    collisionDataSample.otherDronesCollisionData[j] = droneCollisionDataTemp;
                }
            }
            int allExited = 1;
            for (int j = 0; j < otherDronesCollisionDataCount; j++)
            {
                if (collisionDataSample.otherDronesCollisionData[j].exit == false)
                {
                    allExited = 0;
                    break;
                }
            }
            if (allExited == 1)
            {
                outputCollisionDataStreamWriter.Write(collisionDataSample.myCollisionData.position.x + ","
                    + collisionDataSample.myCollisionData.position.y + ","
                    + collisionDataSample.myCollisionData.position.z + ","
                    + collisionDataSample.myCollisionData.direction.x + ","
                    + collisionDataSample.myCollisionData.direction.y + ","
                    + collisionDataSample.myCollisionData.direction.z + ","
                    + collisionDataSample.myCollisionData.speed + ",");
                //+ collisionDataSample.myCollisionData.distance + ",");
                for (int i = 0; i < collisionDataSample.otherDronesCollisionData.Count; i++)
                {
                    outputCollisionDataStreamWriter.Write(collisionDataSample.otherDronesCollisionData[i].position.x + ","
                        + collisionDataSample.otherDronesCollisionData[i].position.y + ","
                        + collisionDataSample.otherDronesCollisionData[i].position.z + ","
                        + collisionDataSample.otherDronesCollisionData[i].direction.x + ","
                        + collisionDataSample.otherDronesCollisionData[i].direction.y + ","
                        + collisionDataSample.otherDronesCollisionData[i].direction.z + ","
                        + collisionDataSample.otherDronesCollisionData[i].speed + ","
                        + collisionDataSample.otherDronesCollisionData[i].distance + ","
                        + collisionDataSample.otherDronesCollisionData[i].name + ",");
                }
                outputCollisionDataStreamWriter.Write("no\n");
                collisionDataSample.otherDronesCollisionData = new List<droneCollisionData>();
            }

            droneWithPid otherDrone = other.gameObject.GetComponent<droneWithPid>();

            // Disconsider drone/obstacle that exited the drone detection radius
            DisconsiderExittingObject(otherUAV, otherDrone, other);

            // to save a file with the detected drones in the case of collision
            Collider[] colliders;
            SphereCollider collider = GetComponent<SphereCollider>();
            colliders = Physics.OverlapSphere(transform.position, collider.radius);
            //if (colliders == null)
            bool noObjectsDetected = true;
            foreach (Collider detectedObject in colliders)
            {
                if (detectedObject.name != name && detectedObject.name != "Plane")
                {
                    noObjectsDetected = false;
                    break;
                }
            }
            if (noObjectsDetected == true)
            {
                totalDetectedDrones = new List<Collider>();
                firstDetectedDrone = null;
            }
        }
    }
    public void checkDeadlock()
    {
        // create a file to save drones in deadlock
        if (deadlock == true)
        {
            saveDataIntoFile(deadlockStream, deadlockStreamWriter, 1.ToString(), "deadlock", "txt");
        }
    }
    void OnApplicationQuit()
    {
        XmlSerializer eventsLogSerializer = new XmlSerializer(typeof(droneEventsLogger));
        //eventsLogSerializer.Serialize(eventsOutputStream, eventLogger);

        // if 2, 3, 4) the drone finishes in the stable time, we must consider the metrics about the trip
        if (Time.timeSinceLevelLoad > minimumStableTime && Time.timeSinceLevelLoad < maximumStableTime)
        {
            float percentageOfFlightOutOfControlVolume = (float)numberOfTimeStepsOutOfControlVolume / numberOfTimeSteps;

            string generalDroneData = executionNumber + "," + name.Substring(6) + "," + maximumDistance.ToString() + "," + travelledDistance.ToString();

            if (!landing)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + "," + outwardJourneyTime.ToString() + "," + deliveryLandingTime.ToString()
                    + "," + deliveryTakeoffTime.ToString() + "," + returnTripTime.ToString() + "," + landingTime.ToString();
            }
            else if (!returnTrip)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + "," + outwardJourneyTime.ToString() + "," + deliveryLandingTime.ToString()
                    + "," + deliveryTakeoffTime.ToString() + "," + returnTripTime.ToString() + ",";
            }
            else if (!deliveryTakeoff)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + "," + outwardJourneyTime.ToString() + "," + deliveryLandingTime.ToString()
                    + "," + deliveryTakeoffTime.ToString() + ",,";
            }
            else if (!deliveryLanding)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + "," + outwardJourneyTime.ToString() + "," + deliveryLandingTime.ToString() 
                    + ",,,";
            }
            else if (!outwardJourney)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + "," + outwardJourneyTime.ToString() + ",,,,";
            }
            else if (!takeoff)
            {
                generalDroneData = generalDroneData + "," + takeoffTime.ToString() + ",,,,,";
            } else
            {
                generalDroneData = generalDroneData + ",,,,,,";
            }

            /* create a file to write the total number of deviations, outward journey number of deviations, return trip number of deviations, and 
             * mean number of deviations per event of deviation */
            if (collided == false)
            {
                double meanNumberOfDeviations = 0;
                if (numberOfDeviationsPerEvent.Count > 0)
                {
                    for (int i = 0; i < numberOfDeviationsPerEvent.Count; i++)
                    {
                        meanNumberOfDeviations += numberOfDeviationsPerEvent[i];
                    }
                    meanNumberOfDeviations /= numberOfDeviationsPerEvent.Count;
                }

                // future deletion
                saveDataIntoFile(numberOfDeviationsStream, numberOfDeviationsStreamWriter, totalNumberOfDeviations.ToString() + "," +
                    takeoffNumberOfDeviations.ToString() + "," + outwardJourneyNumberOfDeviations.ToString() + "," +
                    deliveryNumberOfDeviations.ToString() + "," + returnTripNumberOfDeviations.ToString() + "," + landingNumberOfDeviations.ToString()
                    + "," + meanNumberOfDeviations.ToString(), "numberOfDeviations", "txt");
                // end of future deletion

                // create a csv to write all the drone general data, whether it collided or not
                generalDroneData = generalDroneData + "," + totalNumberOfDeviations.ToString() + "," + 
                    takeoffNumberOfDeviations.ToString() + "," + outwardJourneyNumberOfDeviations.ToString() + "," + deliveryNumberOfDeviations.ToString() + "," 
                    + returnTripNumberOfDeviations.ToString() + "," + landingNumberOfDeviations.ToString() + "," + meanNumberOfDeviations.ToString() + "," + 
                    minimumAchievedAltitude.ToString() + "," + maximumAchievedAltitude.ToString() + "," + percentageOfFlightOutOfControlVolume.ToString();
            } else
            {
                // create a csv to write all the drone general data, whether it collided or not
                generalDroneData = generalDroneData + ",,,,,,,," + minimumAchievedAltitude.ToString() + "," + maximumAchievedAltitude.ToString() + "," +
                    percentageOfFlightOutOfControlVolume.ToString();
            }

            if (finishedCmds == true)
            {
                float totalTravelTime = Time.timeSinceLevelLoad - startTime;

                // save total travel time for drones in the stable time
                generalDroneData = generalDroneData + "," + totalTravelTime.ToString() + ",";
            }

            saveDataIntoFile(generalDroneDataStream, generalDroneDataStreamWriter, generalDroneData, "generalDroneData", "csv");

            // future deletion
            // create a file to write the maximum distance to the base achieved by the drone
            saveDataIntoFile(maximumDistanceStream, maximumDistanceStreamWriter, maximumDistance.ToString(),
            "maximumDistance", "txt");

            // create a file to write the travelled distance
            saveDataIntoFile(travelledDistanceStream, travelledDistanceStreamWriter, travelledDistance.ToString(),
                "travelledDistance", "txt");

            // create a file to write the measured minimum and maximum altitude achieved during flight
            saveDataIntoFile(achievedAltitudesStream, achievedAltitudesStreamWriter,
                "minimumAchievedAltitude,maximumAchievedAltitude\n" + minimumAchievedAltitude.ToString() +
                "," + maximumAchievedAltitude.ToString(), "achievedAltitudes", "txt");

            // create a file to write the percentage of flight that occurred out of the control volume
            saveDataIntoFile(percentageOfFlightOutOfControlVolumeStream, percentageOfFlightOutOfControlVolumeStreamWriter,
                percentageOfFlightOutOfControlVolume.ToString(), "percentageOfFlightOutOfControlVolume", "txt");
            // end of future deletion
        }
        else if (Time.timeSinceLevelLoad < maximumStableTime)
        {
            if (finishedCmds == true)
            {
                float totalTravelTime = Time.timeSinceLevelLoad - startTime;

                // but also consider this metric before the stable table
                saveDataIntoFile(generalDroneDataStream, generalDroneDataStreamWriter, executionNumber + "," + name.Substring(6) + "," + ",,,,,,,,,,,,,,,,,,," 
                    + totalTravelTime.ToString(), "generalDroneData", "csv");
            }
        }

        // if 1) the drone finishes before the stable time, or 7) it starts before the stable time and finishes after the stable time, or
        // 5) it starts in the stable time but finishes after the stable time, we must decrease the number of launched drones
        /*if (Time.timeSinceLevelLoad < minimumStableTime || (Time.timeSinceLevelLoad > maximumStableTime && startTime < minimumStableTime) ||
            (startTime > minimumStableTime && startTime < maximumStableTime && Time.timeSinceLevelLoad > maximumStableTime))
        {
            GameObject simulationRoot = GameObject.FindWithTag("SimulationRoot");
            simulationRoot.gameObject.GetComponent<loadEnv>().decreaseNumberOfLaunchedDrones();
        }*/

        outputStreamWriter.Flush();
        outputStream.Close();

        eventsOutputStreamWriter.Flush();
        eventsOutputStream.Close();

        outputCollisionDataStreamWriter.Flush();
        outputCollisionDataStream.Close();
    }

}
