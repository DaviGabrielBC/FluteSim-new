Summary (Documentation in Portuguese in the file README_pt)

1. Basic tools
2. Installation instructions
3. Simulator versions and papers
4. Application logic
5. How to change simulation parameters
6. How to run simulations
	6a. Simultaneous executions
7. New Result Collection (Current)
	7a. Results Dashboard
	7b. OLD Result Collection
8. How to debug the simulation
9. Test mode
______________________________________________________________________________________________________
1. Basic tools

    1. Programming language: C# 
    2. Unity game engine 
        1. Four courses on Unity: https://www.coursera.org/specializations/programming-unity-game-development 
           It is not necessary to watch all the classes, but it may help at some specific point. This course was free, you just have to sign up for each course individually. It seems that now it is paid, so you can look for other free materials about Unity and C#.
        2. This video may help begin with Unity: https://www.youtube.com/watch?v=lgUIx75fJ_E.
        3. Book: CHAMILLARD, A.T. Beginning Programming in C# with Unity. 1st ed. Colorado Springs, Colorado, USA: Burning Teddy, 2017. Available at: https://github.com/shannonasmith/C_Sharp_books/blob/main/Beginning%20C%23%20Programming%20with%20Unity%20-%20Visual%20Studio%20Edition%20(2017).pdf. 
______________________________________________________________________________________________________
2. Installation requirements

    1. Install Unity 2022.3.22f1 (64-bit) (original UTSim simulator version: 2017.3.1f1)
        1. This process will install Visual Studio as well
    2. I'm using it on Windows, but there are versions for Mac (tested) and Linux
______________________________________________________________________________________________________
3. Simulator versions

    1. Original UTSim: https://github.com/AmrBarghouthi/PSUT_Drones_Simuation 
       The paper "UTSim: A framework and simulator for UAV air traffic integration, control, and communication" gives a good overview of it. 
    2. Our papers: 
        1. CoUrb 2021 (Portuguese): https://sol.sbc.org.br/index.php/courb/article/view/17113 
        2. CoUrb 2022 (Portuguese): https://sol.sbc.org.br/index.php/courb/article/view/21446 
        3. IEEE T-ITS 2024: https://ieeexplore.ieee.org/document/10318074 
            1. Results in Paper Results/IEEE T-ITS Drones in the Big City Results.xlsx
        4. FiCloud 2023: https://ieeexplore.ieee.org/document/10410805
        5. SBRC 2024 - Takeoffs and Landings (Portuguese): https://sol.sbc.org.br/index.php/sbrc/article/view/29808 
        6. SBRC 2024 - Communication Delay (Portuguese): https://sol.sbc.org.br/index.php/sbrc/article/view/29813 
______________________________________________________________________________________________________
4. Application logic

To follow the code, you must open the FluteSim.sln project in the root folder and the project in Unity through UnityHub, opening the project from the root folder.

The simulation starts with the Assets/startSimulation.unity scene. This scene contains an object named startSimulationRoot. When a scene is loaded, the Start() functions of all scripts attached to all objects are called. In the startSimulationRoot object, there is the Simulation Parameters script, basically responsible for the simulation parameters and simulation management (Assets\code\configSimulationScripts\SimulationParameters.cs file).

The most important function in this file (SimulationParameters.cs) is Start(). It manages the simulations, being responsible for

    1. finishing the entire execution (after all simulations), 
    2. defining some PlayerPrefs (parameters that will be used in the next simulation, lines 212-262), 
    3. defining paths and creating folders for the results of each simulation (makeCase()), 
    4. loading the scene for the next simulation (emptySpace), and 
    5. starting it (in the same line). 


This scene (emptySpace) contains three objects (simulationRoot, Directional Light and Camera). In simulationRoot, the Simulation Manager and Communication scripts (files Assets\code\configSimulationScripts\SimulationManager.cs and Assets\code\communicationScripts\Communication.cs) are responsible for the current simulation and communication, respectively.

SimulationManager in Start() sets the simulation time scale (currently 3x faster than clock time), creates subfolders, CSV files with general simulation results (such as elapsed time, number of collisions, number of drones in the simulation per time step, and the maximum number of drones in the simulation), receives the PlayerPrefs from SimulationParameters, sets the locations of the starting dronepads, and creates and sets a timer for creating drones.

Another important function in SimulationManager is FixedUpdate(), which is called at each simulation time step. It generates new drones (creates the drones with an initial flight plan), collects some results per simulation step, such as number of collisions per interval (numberOfCollisionsPerInterval), and checks if all drones in the simulation have finished. If so, or if the time is equal to or greater than maximumStableTime, it saves several general simulation results into the CSV file generalSimulationData.csv and loads the initial scene (startSimulation).

The startSimulation scene calls SimulationParameters.Start(), which updates the necessary PlayerPrefs and then goes to the next simulation, calling emptySpace again. This loop occurs at each simulation (30 runs, different arrival rates, etc.) until it finishes.

General drones are of the type droneWithPid (Assets\code\droneScripts\droneWithPid.cs). It contains all the detour approaches, results collected by the drone, and (almost) all the logic for the drone to work.

![FluteSimDiagram](Images/fluteSimDiagram.png)
______________________________________________________________________________________________________
5. Where to change the simulation parameters

The parameters of the simulation are basically in SimulationParameters (Assets\code\configSimulationScripts\SimulationParameters.cs).

Important variables in this file (lines 32 to 44):
- averageArrivalRate: contains the drone arrival rates in the simulation. This rate follows a Poisson distribution (for example, 2/60f generates a rate of 2 drones/min). The definition of when the next drone is generated occurs according to a randomly generated number and this rate in SimulationManager.
- droneNumbers: maximum number of drones in each simulation. The size of this vector must be equal to the size of the averageArrivalRate vector (this variable makes more sense for the constant rate simulations, where you give enough time and wait for all drones to finish; for the Poisson rate (the current one), use a guaranteed large number for both simulation time and rate, such as 2000).
- rangexz: defines the delivery area (currently from -450 to 450 on the x- and z-axes (y-axis is the vertical axis))
- rangey: defines the number of different flight altitudes for the cruise flight (currently, we use 1 to get a denser scenario and higher probability of collisions)
- numberOfExecutions: number of executions for each arrival rate to measure statistical variations between simulations (currently 30)
- minimumFlightHeight: minimum flight altitude (currently 30)
- collisionAvoidanceApproach: avoidance approach (0: DoNothing, 1: Random, 2: Right, 3: Seo et al. / SeoKimKimTsourdos (SKKT), 4: SingleDrone, 5: MultiDrone or 6: GeoDrone / SpeedDrone, 7: Vector Sharing Resolution (VSR) / ParkOhTahk (POT))
- droneMaxInitialSpeed: maximum initial speed of the drones in meters per second (currently 20 m/s)
- simulationTimeInMinutes: maximum simulation time in minutes (currently not used)
- minimumStableTime: minimum simulation time until reaching the stable time in seconds (must be defined empirically with some simulations for each scenario)
- maximumStableTime: maximum simulation time in seconds = minimumStableTime + simulation time at stable time in seconds (must be defined empirically with some simulations for each scenario) (example: 3600 in maximumStableTime takes 20 min of clock time to execute and simulates 1h)

Other variables:
- numberOfCases influences the name of the results folders (the folder name is "numberOfDrones-numberOfCases"). It can be used to simulate several approaches automatically, by adjusting the implementation. It does not change anything if you run each approach separately and simultaneously. 
_____________________________________________________________________________________________________ 
6. How to run simulations 

    1. Open UnityHub, add the project (selecting the root folder), and open it. 
    2. In Unity, in the Project tab (usually in the bottom left), go to Assets, open the "startSimulation" scene, and press play! 
    3. The simulation ends automatically. 

You do not need to open Visual Studio and click "attach to Unity" to run the code; this procedure is only necessary to debug the code. 

The Unity "Game" tab shows and tracks the active object, that is, the last drone created. The name of the last object created (drone x) is shown in the upper left corner of the simulation in this tab. The simulation time (currently accelerated by 3x related to the clock time) is shown below. This time goes up to maximumStableTime seconds (see section 5. Simulation parameters). 

The "Scene" tab shows the simulation scenario with all drones. You can press CTRL + select all drones you want to see in the scene. Whenever a drone detects an object, a line appears connecting the drone to the object, to make it easier to see them.
_____________________________________________________________________________________________________
6a. Simultaneous executions

To run simultaneous simulations on the same machine, copy the project to another folder. After changing the project as desired and opening it in Unity, each simultaneous simulation must have a different Project name before starting the simulation. To do this, in the Unity editor, go to Edit -> Project Settings -> Player. The Inspector tab will open on the right side. In it, change the Product Name (for example, DroneSimulation2, DroneSimulation3, etc.), ensuring that all simultaneous simulations have different names. After that, start running each simulation. It is interesting to check how much processing the simulations are using to know the number of possible simultaneous simulations (type CTRL + ALT + DEL and open the task manager, go to the processes tab, and see CPU). It may also be interesting to monitor the temperature of the components with some software such as HWMonitor. It may not work for Unity 2022 but with Unity 2017 works.
_____________________________________________________________________________________________________
7. New Results Collection (Current)

All simulations generate a SimulationResults folder in the project root folder. If there is already a subfolder with the same name as the current simulation, the simulation will generate an error so as not to overwrite results from previous simulations. Within this folder, some files with the simulation results are generated.

To transfer the collected results from one machine to another, I recommend compressing the files in a zip or rar and transferring only one file. This recommendation is valid for large amounts of files or very large files.

The scripts for collecting results are in the folder "scripts for collecting results/Graphics of the new version of the simulator". All scripts contain local paths to my computer at their beginning. You should change these paths to the location where you are saving the results. To run the scripts, you can install git via https://git-scm.com/downloads (it installs a terminal together). The bash script "1-collectResults-v2.sh" preprocesses the results (it merges \
    1. the CSVs per simulation into a single CSV for all simulations, 
    2. the CSVs for general drone data of each drone into a single CSV for all drones, and 
    3. the CSVs for drone collision data of each drone into a single CSV for all drones, in addition to placing the labels in each final CSV file). 

Details and steps for collecting results are as follows:

1. First, copy 1-collectResults-v2.sh to the same folder as SimulationResults and run it (if necessary, change the folder names in the script). Example: using Git Bash, run "bash 1-collectResults-v2.sh". This script generates the files "generalSimulationData.csv", "droneGeneralData.csv", and "droneCollisionData.csv" with the appropriate labels.

2. If you want to use a spreadsheet editor, import the generated files into the editor. The attached spreadsheet "Desvio GeoDrone - 2, 5, 10, 20, 50, 100 and 200 drones" contains the spreadsheets (Averages*), which calculate the average of averages and confidence interval for some collected results (old format; you should adapt it to the new format following the same idea). The attached spreadsheets from 3 to 7 contain some graphics.

3. To generate graphs in MATLAB, open the script to generate the desired graphic, change the paths, and run it (it can be in any folder). The scripts in this folder (Graphics of the new version of the simulator) have already been converted to the new version of the simulator (they read the current CSVs). The scripts in the folder above (for collecting results) still need to be converted to read the current CSVs. This will be done on demand (if you convert a script or create new ones, share it in your project branch)

4. Some files are still saved separately (but much fewer files than before):

    1. Per drone: drones in deadlock at the end of the simulation (rare case) 
    2. Per simulation (because they have variable sizes according to the simulation time but can be merged into a single CSV in the future): 
        1. Accumulated number of collisions per time interval 
        2. Number of collisions per time interval 
        3. Number of successful trips per time interval 
_____________________________________________________________________________________________________
7a. Results Dashboard

Israel S. Barros (UFABC master's student) implemented a results dashboard in Python, which accepts as input the three results files compiled by the file "1-collectResults-v2.sh" and plots the main graphs. This dashboard can help beginners in the simulator and give a quick look at the results. Its repository is stored at: https://github.com/raelbarros/Streamlit_FluteSim.
_____________________________________________________________________________________________________
7b. OLD Results Collection

All simulations generate a SimulationResults folder in the project root folder. If there is already a subfolder with the same name that the current simulation will use, the simulation will generate an error so as not to overwrite results from previous simulations. Within this folder, several files with the simulation results are generated.

To transfer the collected results from one machine to another, I recommend compressing the files into a zip or rar file and transferring only one file.

The scripts for collecting results are in the folder "scripts for collecting results". All scripts contain local paths to my computer at the beginning. You should change these paths to the location where you are saving the results. The bash script "collectResults.sh" preprocesses the results, and the MATLAB script "collectResults.m" generates a kind of CSV with all the results. 

Details and steps for collecting results are as follows:

1. First, copy collectResults.sh to the same folder as SimulationResults and run it (if necessary, change the folder names in the script). Example: using Git Bash (install via https://git-scm.com/downloads), run "bash collectResults.sh".
2. Open collectResults.m in MATLAB, change the necessary paths and the number of runs (if different from 30), and run (it can be in any folder).
   collectResults.m generates a file "finalSimulationData.txt" in the folder of each experiment (Example: SimulationResults/2000-0/finalSimulationData.txt). This file is a CSV file without the header with the labels.
3. If you want to use a spreadsheet editor, import the file "finalSimulationData.txt" into the editor. The spreadsheet "Desvio GeoDrone" Drone - 2, 5, 10, 20, 50, 100 and 200 drones" contains examples of the contents of finalSimulationData and the labels (it is in the results collection scripts). It also contains the spreadsheets (Averages*), which calculate average of averages and confidence intervals for some collected results. Spreadsheets 3 to 7 contain some graphics.
4. To continue in MATLAB, open the script to generate the desired graphic, change the paths and run it (it can be in any folder).

The file "rotulos_csv.txt" contains the labels for the file "finalSimulationData.txt" and their respective indexes (in Portuguese, ask me if you need any help with that).
- When a label occupies only one column, this result comprises 30 lines referring to the 30 simulations (for example, the number of collisions: each line contains the number of collisions at each of the 30 simulations).
- When a label occupies 30 columns, each column contains the result of each simulation (for example, distance from the collision to the base: 30 columns for the 30 simulations, each column contains several rows equivalent to the number of drones that collided in that simulation and the value of the "cell" is the distance from the collision to the base in meters of that drone in that simulation.
- When a label occupies 60 columns, every 2 columns form the results of each simulation. In this case, the result is pairwise (for example, the stage of the trip of the pairs of drones that collided: column 1 contains the stage of the trip of the drone that collided with the drone in the same row in column 2).
- The idea of ​​containing data per simulation is to calculate the average of averages for correct statistical analysis.
- MATLAB works with full matrices, so when there are no results, the cells are filled with NaN (this is not necessarily an error, but it can be) (for example, number of collisions occupies only 30 rows, so the remaining rows are filled with NaN).
______________________________________________________________________________________________________
8. How to debug the simulation

To debug the simulation, click on Attach to Unity in Visual Studio with both the project and Unity open, and start the simulation. You can set breakpoints, run the simulation line by line, and see variable values.

______________________________________________________________________________________________________
9. Test mode

You can run tests with just two drones to test new approaches. To do this, you must modify two files, SimulationManager.cs and SimulationParameters.cs. In SimulationManager, uncomment the lines:

- 156 (int testI = 0;)
- 162-179
- 239-245
- 257-280 and
- change the assignment on line 312 to 0.01f (this value is commented out at the end of the line).

In SimulationParameters.cs, change droneNumbers from 2000 to 2.

I recommend changing Time.timeScale to 1 (line 345 in Start() in SimulationManager) in tests to make it easier to see. timeScale can speed up (> 1) or slow down the simulation (< 1) if the computer has enough resources (processing).

testI = 0 tests two drones flying towards each other at 180º (head-on collision). They have the same flight plan: take off, fly to the destination, land, wait, take off, return, and land. They start at positions (0,1,0) and (200,1,0) and go to (200,1,0) and (0,1,0).

testI = 3 tests two drones flying so their trajectories cross at 90º (side collision). Also, in the same flight plan, they start at (0,1,0) and (0,1,100) and go to (100,1,100) and (0,1,100).

TODO: Implement a test mode function.
