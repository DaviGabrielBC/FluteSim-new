# FluteSim study guide: Drones in the Big City + Edge4Drone

Sources: the two attached papers and the FluteSim repo (`Assets/code/...`). Everything under "FluteSim" below was read from the code, not assumed; places where I infer or where code and paper disagree are marked **[note]**.

---

## 1. The two papers and their algorithms

### 1.1 The problem each one attacks

| | **Drones in the Big City** (IEEE T-ITS 2024) | **Edge4Drone** (INFOCOM WKSHPS 2025) |
|---|---|---|
| Question | How should *each drone alone* avoid collisions, with no communication, in a dense city delivery service? | How should a *distribution center* sequence landings/takeoffs on its dronepads so drones don't collide there? |
| Where in the flight | Everywhere: takeoff, cruise, landing; focus on cruise | Around the Drone Management Station (DMS, radius 200 m) |
| Who decides | The drone (autonomous, sensor-only) | The edge node (DEM) at the DMS, plus the drone's own detour algorithm outside/inside it |
| Contribution | 3 geometric detour algorithms: SingleDrone, MultiDrone, SpeedDrone (aka GeoDrone) | A DREMS classification (static/dynamic pads x control levels C0/C1/C2) and 8 new sequencing strategies |
| Evaluation | UTSim/FluteSim + Markov chain model | FluteSim only |
| Anti-collision used | Compares 8 approaches | Fixes **SingleDrone** for all strategies |

They are layers of one system: Big City gives the in-flight avoidance (the "C-0 brain" in every drone); Edge4Drone adds a ground-side scheduler on top of it.

### 1.2 Drones in the Big City: the avoidance algorithms

All the geometric ones share one pipeline, inherited from Seo et al. (SeoKimKimTsourdos, "SKKT").

**Detection.** An obstacle counts when it is inside the detection radius `dr` (100 m) and the angle between the relative-velocity vector and the line-of-sight vector is within +-90 deg. A collision is *predicted* when the closest point of approach enters the obstacle's safety sphere `sr` (30 m): `|v_los| * sin(alpha) < sr`.

**Detour.** The drone computes the collision cone around the obstacle and turns to one of its two tangent lines (left/right), picking the smaller angle. Detour is a *temporary waypoint* inserted into the flight plan, not a steering angle. If a horizontal detour is infeasible given the angular-rate limit (150 deg/s), it detours *vertically*. If the obstacle is already inside the safety sphere, it does an emergency 180 deg turn. The detour ends when the projection of relative velocity on the line of sight drops below 0.12.

**What differs between approaches:**

| Approach | Obstacles considered | Speed policy | Notes |
|---|---|---|---|
| DoNothing | n/a | constant | baseline (it turned out *better* than Random/Rightward) |
| Random | n/a | constant | random +-40 m jump; worse than DoNothing |
| Rightward | n/a | constant | 20 m to the right (aviation rule); worse than DoNothing at density |
| SKKT (Seo et al.) | multiple | constant, equal for all | no emergency detour, no angular-rate scaling; deadlock-prone |
| VSR / POT (Park et al.) | pairwise | constant | always vertical, escapes upward; only simulated for the multi-altitude test |
| **SingleDrone** | first obstacle that gets on a collision course | start at max, **halve** on possible collision | simplest |
| **MultiDrone** | all colliding obstacles (largest of the per-obstacle minimum angles) | start at max, never reduce | |
| **SpeedDrone / GeoDrone** | all colliding obstacles | start random in [max/2, max]; on detection random in [current, max/2] | breaks drone synchrony, fewest deadlocks |

### 1.3 Drones in the Big City: headline results

- Collision rate (constant arrival, 2..200 drones): SingleDrone/MultiDrone/SpeedDrone 0 to 2.03%, vs DoNothing/SKKT up to ~9%; Random and Rightward are *worse* than DoNothing (up to 21-25%).
- Poisson 2/4/6/12 drones/min: the three proposals cut collisions 1.87x to 8.99x vs DoNothing. SKKT is statistically no better than DoNothing at low rates and 1.27x to 1.44x *worse* at 6 and 12/min.
- Cost: successful trips are 1.01x to 1.45x longer (constant rate) and up to ~3x longer (Poisson, SpeedDrone). Fewer collisions but drones stay in the air longer, so density grows.
- At 12 drones/min the proposals no longer reach a stationary state (drones accumulate, ~65-120 airborne at the end), so 12/min is the practical density limit.
- More cruise altitudes (2 or 5) cut collisions 1.2x to 2.5x but do not eliminate them (takeoff, landing and vertical detours still collide).
- Markov chain (14 states S0..S13): predicts that avoidance algorithms trade collisions for time-in-flight; they reach the same stationary success state but via more transitions.
- Authors' bottom line: 5-10% collisions is still unacceptable for real deployment.

### 1.4 Edge4Drone: DREMS classification and the 8 strategies

Two axes:

- **Dronepad allocation**: *static* (one pad only lands, one only takes off) vs *dynamic* (any pad does either; the scheduler decides).
- **Control level**: **C0** = drones fully autonomous, DMS does nothing (just SingleDrone); **C1** = DMS authorizes landing/takeoff and routes the drone inside the DMS, but the drone detours on its own (SingleDrone) outside; **C2** = DMS controls everything inside its area, and separates inflow/outflow by altitude via waypoints F, O, O'.

| Strategy | Pads | Control | Policy |
|---|---|---|---|
| Stat-C0-2pads-Unmanaged | 2 static | C0 | none |
| Stat-C1-2pads | 2 static | C1 | independent land/takeoff queues, 5 s separation |
| Stat-C2-2pads | 2 static | C2 | as above + altitude-split waypoints F, O, O' |
| Dyn-C0-1pad-Unmanaged | 1 | C0 | none |
| Dyn-C1-1pad-FCFS | 1 | C1 | one shared queue, first come first served (prior work, [9]) |
| Dyn-C1-1pad-LandingFirst | 1 | C1 | two queues, landings strictly first |
| Dyn-C2-1pad-LandingFirst | 1 | C2 | as above + altitude split |
| Dyn-C1-2pads-LandingFirst / -Hybrid | 2 dynamic | C1 | LandingFirst, or alternate 1-min FCFS/LandingFirst windows |
| Dyn-C2-2pads-LandingFirst / -Hybrid | 2 dynamic | C2 | same, with altitude split |

All use a 5 s minimum gap between consecutive landings or takeoffs on a pad, 15 m between pad centers.

### 1.5 Edge4Drone: results

Setup: 0.81 km2 delivery area, DMS radius 200 m, cruise 30 m at 20 m/s, Poisson 1/2/4/8 drones/min, 50 min per run, 30 runs, 95% CI.

- **Sequencing matters**: the Unmanaged strategies (C0) have by far the highest collision rates (tens of %), and only a few drones land. SingleDrone alone cannot cope with a crowded pad.
- **One pad caps at about 4 drones/min** (pad is locked while the drone flies from the holding point to the pad). Best single-pad: Dyn-C2-1pad-LandingFirst, then Dyn-C1-1pad-LandingFirst.
- **FCFS is poor**: can't keep landing rate up (about 3 drones/min limit from ~20 s per schedule; **[note]** the code constant is `timeoutDroneToLand = 26f` in `Dyn_C1_1pad_FCFS.cs`) and collides more than landing-priority strategies.
- **Landing priority helps both safety and pad efficiency.**
- **Hybrid is worse than pure LandingFirst** (higher collisions, only slightly smaller takeoff queue, oscillating queue).
- **Best overall: Stat-C2-2pads.** Collision and landing rates statistically similar to Dyn-C2-2pads-LandingFirst, but no takeoff-queue buildup.
- A second pad did *not* reduce the collision rate in C2 (Dyn-C2-1pad-LandingFirst at 4/min about equal to Stat-C2-2pads): the shared DMS area and C2 routing complexity may cancel the benefit.

### 1.6 How the two papers compare

| Dimension | Big City | Edge4Drone |
|---|---|---|
| Layer | in-flight, per drone | ground-side, per station |
| Needs communication | no | yes (5G/6G edge) |
| Safety lever | geometry (cone, angle, speed) | scheduling + airspace partition (altitudes) |
| Failure mode | density: detouring drones stay airborne and pile up | pad throughput: ~4 drones/min per pad |
| Collision-prone spots | cruise, vertical detours | final approach and departure at the pad |
| Fixed knobs | 1 altitude, 100 DCs spread over 1 km2 | 1 DMS, SingleDrone everywhere |
| Rate range | 2-12 drones/min | 1-8 drones/min |
| Main lesson | simple geometry beats naive and some sophisticated methods, but costs trip time | control + landing priority + altitude split beat autonomy alone |
| Open problem | collision-free avoidance | collision-free sequencing, adaptive strategy switching |

Edge4Drone's own scenario (one DMS, centralized takeoffs) is exactly the "crowded hotspot" that Big City deliberately *excluded* ("collisions that could be avoided with a centralized sequencing strategy"). Big City isolates cruise collisions; Edge4Drone isolates pad-area collisions.

---

## 2. The FluteSim simulator

### 2.1 What it is

A **Unity (C#) 3D discrete-time physics simulator**, derived from UTSim, with a PID-controlled rigid-body drone model. Each simulated drone is a Unity `GameObject` with a `Rigidbody`, a trigger `SphereCollider` (its detection radius) and a `droneWithPid` script. Unity's physics does collision detection; the scripts do the control, avoidance, scheduling and logging. Time is accelerated 3x (`Time.timeScale = 3`, `fixedDeltaTime = 0.02/3`).

### 2.2 Layout of the repo

```
FluteSim/
  Assets/
    startSimulation.unity      <- scene you press Play on
    emptySpace.unity           <- scene of one simulation run
    code/
      configSimulationScripts/
        SimulationParameters.cs  <- all experiment knobs; loops over runs
        SimulationManager.cs     <- spawns drones, collects results, ends a run
      droneScripts/
        UAV.cs                   <- base drone: command list, logs, messaging
        droneWithPid.cs          <- the drone: motion, avoidance, state counters (2.3k lines)
      stationScripts/
        stationControler.cs      <- IStationController interface
        drems/Static Dronepad Allocation/   Stat_C0|C1|C2_2pads.cs
        drems/Dynamic Dronepad Allocation/  Dyn_C0|C1|C2_*.cs (7 files)
      communicationScripts/      <- message routing UAV<->UAV, UAV<->station
      utilScripts/               <- PID, Timer, DataLogger, objectState...
      legacyCode/               <- ignore
    Resources/prefab/            <- basicDrone, baseStation, Dronepad
    RandomFromDistributions/     <- third-party random distributions
  README.md / README_en.md       <- official docs (the English one is accurate)
  scripts de coletas de resultados/   <- bash + MATLAB/Python plotting
  Paper Results/                 <- spreadsheet with T-ITS paper results
```

### 2.3 How one execution flows

```
startSimulation scene
  SimulationParameters.Start()
     expands arrays (rates x numberOfExecutions), writes PlayerPrefs, makes folders
     SceneManager.LoadScene("emptySpace")
          |
emptySpace scene (one run)
  SimulationManager.Start()
     reads PlayerPrefs, timeScale=3, creates station(s) (or 100 pads if scenario 0)
     starts a Timer for the first spawn
  every FixedUpdate():
     if spawn timer done  -> spawnDroneDrems()  (next gap ~ Exponential(rate) => Poisson)
        builds cmdList -> station.queueDroneToTakeOff(...)
     station FixedUpdate decides when to create the drone GameObject
     every 10 s: record collisions / successful trips
     if all drones done  OR  time >= maximumStableTime:
         write generalSimulationData-<run>.csv etc.
         LoadScene("startSimulation")  -> next run (numberOfDronesIndex++)
```

`PlayerPrefs` is how settings and the run counter cross scene loads (the scenes are destroyed and recreated each run).

**The drone's life** (`droneWithPid`):
1. `cmdList` is an array of strings: `powerON`, `setSpeed 20`, `move x.. y.. z..`, `wait s10`, ..., `powerOFF`.
2. `FixedUpdate`: when `cmdDone`, `decode()` parses the next command into `target` / `speed`.
3. PID controllers turn `(target - position)` into forces: `rb.AddForce(...)`.
4. The command is done when within 0.2 m of target.
5. `OnTriggerEnter/Stay/Exit` (detection sphere) feed `obstaclesData`; `DetectCollisionAndDetour` runs the geometry; `Detour` writes a temporary waypoint into `cmdList` (`UpdateCmdListAndTravelledDistanceAndNumberOfDeviations`).
6. `OnCollisionEnter` (physical contact) logs the collision and the state.
7. When commands run out: reports "landed" to the station, bumps the successful-trip counter, `Destroy`.

**The station** (`Stat_C2_2pads.cs`, representative):
- Creates two `Dronepad` prefabs (one 'T' at +x, one 'L' at -x of the station).
- `queueDroneToTakeOff`: called by SimulationManager; adds a `Schedule('T', ...)` holding the future drone's `uavObjectState` (the drone does not exist yet).
- `FixedUpdate`: if 5 s passed since the last takeoff and the queue is non-empty, rewrites the cmdList (inserts O and O' waypoints), `createGameObject()`, sets `detourOn = false`.
- `OnTriggerStay`: a returning drone entering the DMS sphere is detected, put on hold (`setHoldPosition(true)`), its landing site rewritten and added to the landing queue; released when the 5 s separation allows.
- `OnTriggerExit`: the drone leaves the DMS, `detourOn = true`, autonomous avoidance resumes.

### 2.4 How to run

Prerequisites: **Unity 2022.3.22f1** (via Unity Hub), Windows/Mac/Linux.

1. Unity Hub -> *Add project from disk* -> select the `FluteSim` root folder -> open (first import takes a while).
2. In the *Project* tab: `Assets/startSimulation.unity` -> double-click.
3. Press **Play**. It runs all configured runs and quits by itself.
4. *Game* tab shows the last drone created and simulation time; *Scene* tab shows all drones (a line is drawn from a drone to detected objects).
5. Results land in `FluteSim/SimulationResults/<droneNumbers>-<case>/` (if the folder already exists the run errors rather than overwriting, so rename or delete it between experiments).
6. Post-process: copy `scripts de coletas de resultados/Graficos da nova versao do simulador/1-collectResults-v2.sh` next to `SimulationResults`, run in Git Bash. It merges per-run CSVs into `generalSimulationData.csv`, `droneGeneralData.csv`, `droneCollisionData.csv`. Plot with the MATLAB scripts in that folder, or the Streamlit dashboard (github.com/raelbarros/Streamlit_FluteSim).
7. To debug: Visual Studio -> *Attach to Unity*, set breakpoints, Play.
8. Parallel runs: copy the project to another folder and give each a different *Product Name* (Edit -> Project Settings -> Player).
9. Quick 2-drone sandbox: README section 9 "Test mode" (uncomment the marked lines in `SimulationManager.cs`, set `droneNumbers = {2}`).

**Current defaults in the repo** (so you know what Play actually does today):
- 1 station at (0,1,-700), strategy **`Stat_C2_2pads`** (hardcoded at `SimulationManager.cs:103`)
- avoidance approach **4** (SingleDrone)
- arrival rate **12/60** drones/s = 12 drones/min, 30 runs, `droneNumbers = {2000}`
- `minimumStableTime = 1000`, `maximumStableTime = 2800` (simulated seconds)

For Edge4Drone figures you want rates {1,2,4,8}/min.

### 2.5 Output files per run

| File | Content |
|---|---|
| `generalSimulationData-<run>.csv` | run index, successful drones, wall time, max simultaneous drones, collisions during stable time, 38 Markov transition probabilities, total collisions, spawned drones, launched in stable time, ... |
| `summary-<run>.txt` | `time,numberOfDronesInSimulation` every physics step |
| `numberOfCollisionsPerInterval-<run>.txt`, `accumulated...`, `numberOfSuccessfulTripsPerInterval-<run>.txt` | 10 s bins |
| `schedulingList<station>-<run>.txt` | every 10 s: `time, takeoffQueue, landQueue, takenOff, landed` (this is the data behind Edge4Drone's queue and landing-rate figures) |
| per drone `*_collisionData.txt`, `deadlock-*.txt` | positions, directions and speeds at a collision; deadlocked drones |

Edge4Drone metrics: **landing rate** = landed / simulated minutes (from the scheduling log); **collision rate** = total collisions / drones that took off; **queue size** = takeoff column over time.

---

## 3. C# crash course for reading FluteSim

You know C-like languages, so only what shows up in this repo.

### 3.1 Basics

```csharp
using UnityEngine;                // imports a namespace (like #include + namespace)
namespace teste { ... }           // optional grouping

public class droneWithPid : UAV   // class inheriting from UAV
{
    float speedLimit = 20f;       // field; private by default; f suffix = float
    public Vector3 target;        // public field: visible to other classes + Unity Inspector
    public int Count { get; set; } // property = field + auto getters/setters
    public float speed { set; get; }

    void Start() { }              // no return value
    private bool IsOk(int x) => x > 0;   // expression-bodied method
}
```

- Types: `int float double bool string char`, arrays `int[] a = new int[5]`, `string[] cmdList`.
- `var x = ...` infers the type.
- `foreach (var d in list)`, `for`, `while`, `switch/case` (needs `break`).
- `null`, `==` on strings compares content.
- Strings: `"a" + 3`, `$"Station{i+1}"`, `s.Split(' ')`, `s.Contains("x")`, `s.Substring(1)`, `float.Parse("2.5")`.
- Math: `Math.Sqrt`, `Math.Acos` (`using System;`, works on `double`) and Unity's `Mathf.Clamp`/`Mathf.Min` (works on `float`).

### 3.2 Collections

```csharp
List<Schedule> q = new List<Schedule>();   // dynamic array
q.Add(item); q.RemoveAt(0); q.Count; q[0];
q.Sort((a, b) => b.entryTime.CompareTo(a.entryTime));  // lambda comparator

Dictionary<string,string> uavData = new Dictionary<string,string>();
uavData["weight"] = "6";
```

### 3.3 struct vs class

`struct Schedule { ... }` (value type: copied on assignment). Because it's copied, `list[i].field = x` does not compile; the code does `var tmp = list[i]; tmp.field = x; list[i] = tmp;` (you'll see this pattern in `obstaclesData`).

### 3.4 Interfaces

```csharp
public interface IStationController {
    void readMessageFromUav(object msg, UAV uav);
    void queueDroneToTakeOff(int n, Dictionary<string,string> uavData, string[] cmdList);
}
public class Stat_C2_2pads : MonoBehaviour, IStationController { ... }
```

A class lists the interface after its base class; it must implement every member. `SimulationManager` talks to any station through `IStationController`; this is what makes strategies swappable.

### 3.5 Unity concepts used everywhere

| Concept | Meaning | Where in repo |
|---|---|---|
| `GameObject` | an entity in the scene | each drone, station, pad |
| `MonoBehaviour` | base class for scripts attached to a GameObject | `droneWithPid` (via `UAV`), stations, `SimulationManager` |
| `Start()` | runs once when the object is created | init |
| `Update()` | every rendered frame | mostly empty here |
| `FixedUpdate()` | every physics step (0.02/3 s of sim time here) | the real "tick" of the simulator |
| `OnTriggerEnter/Stay/Exit(Collider other)` | something entered/stayed/left a trigger volume | detection sphere, DMS sphere |
| `OnCollisionEnter(Collision c)` | solid contact (a crash) | collision logging |
| `transform.position` | the object's `Vector3` | everywhere |
| `GetComponent<T>()` | find a script/component on an object | `other.GetComponent<droneWithPid>()` |
| `gameObject.AddComponent<T>()` | attach a script at runtime | `station.AddComponent<Stat_C2_2pads>()` |
| `Instantiate(prefab, pos, rot)` | clone a prefab | stations, pads |
| `Resources.Load<GameObject>("prefab/baseStation")` | load from `Assets/Resources` | `SimulationManager` |
| `FindObjectOfType<T>()`, `GameObject.FindWithTag("Drone")` | search the scene | counting drones |
| `PlayerPrefs.SetInt/GetInt/...` | key-value store that survives scene loads | `SimulationParameters` -> `SimulationManager` -> drone |
| `SceneManager.LoadScene("name")` | switch scene (destroys the old objects) | the run loop |
| `Time.timeSinceLevelLoad` | simulated seconds since this run began | timestamps |
| `Time.timeScale` | speed-up factor | 3 |
| `Rigidbody`, `rb.AddForce(v)`, `rb.velocity` | physics body | PID motion |

`Vector3` is (x, y, z) with **y up**. Useful: `a - b`, `.magnitude`, `.normalized`, `Vector3.Distance(a,b)`, `Vector3.Dot`, `Vector3.Cross`, `Vector3.Angle`, `Vector3.Project`.

### 3.6 Reading the PID motion

`PID.Update(setpoint, actual, dt)` returns `P*err + I*integral + D*derivative`. The drone runs one PID per axis on velocity (`speedContX/Y/Z`) when far from the target and one on position (`posX/Y/Z`) within `speedLoopRadius`. Output is a force, not a velocity; that is why detour geometry assumes a finite angular rate.

### 3.7 Gotchas you will meet

- `Interlocked.Increment(ref x)`: atomic `x++` (a leftover; the sim is single-threaded).
- `#region ... #endregion` is just folding.
- `/// <summary>` is doc comment.
- Trigger overlaps fire `OnTrigger*` on *both* objects, so the DMS sphere and each drone's 100 m sphere both receive events (the code filters by `other.name.Contains("drone")` and by `GetType() != SphereCollider`).
- `double` vs `float`: Unity vectors are `float`, `Math.*` is `double`; the code casts `(float)x` often.
- Parsing commands relies on letters: any token containing `x`, `y`, `z` or `r` is interpreted. Don't name new command words with those letters.

---

## 4. Coding additional routes

"Route" can mean three different things here, so here are all three, from simplest to deepest.

### 4.1 A new flight route (waypoints) for each drone

Routes are built in `SimulationManager.spawnDroneDrems()` (DMS mode) as the `cmdList` string array. The structure the station scripts depend on:

```
[0] powerON
[1] setSpeed <v>
[2] move x<station.x> y<takeOffHeight> z<station.z>       <- climb; station REPLACES this with O, O'
[3] move x<dx> y<h> z<dz>                                 <- first waypoint "P" (station reads index 3)
 ...  (numberOfMoveCmds waypoints in total)
[3+n] move y1                                             <- land at delivery point
[4+n] wait s10
[5+n] move y<h>                                           <- re-climb
[6+n] move x<station.x> y<h> z<station.z>                 <- return, high
[7+n] move x<station.x> y1  z<station.z>                  <- landing; station REPLACES [n-3],[n-2]
[8+n] powerOFF
```

Keep this skeleton and the station scripts keep working (`extractWaypointFromMoveCmd(cmdList[3])`, `updateLandingSite` edits the last entries).

Command grammar (parsed in `droneWithPid.decode()`): `move x.. y.. z..` (omitted axes keep current value, trailing `r` makes it relative), `wait s<seconds>`, `setSpeed <v>`, `powerON`, `powerOFF`, `recharge <n>`.

**Example A: multi-stop route (two waypoints before landing).** Easiest: set `numberOfMoveCmds = 2` in `SimulationParameters.cs`. The loop at `SimulationManager.cs:275-306` already generates 2 random cruise waypoints.

**Example B: custom waypoints, e.g. an L-shaped (Manhattan) route.** Replace the single-destination loop body with:

```csharp
// destination
Vector3 dest = new Vector3(UnityEngine.Random.Range(-rangexz, rangexz), takeOffHeight,
                           UnityEngine.Random.Range(-rangexz, rangexz));
// corner: first fly along x, then along z
Vector3 corner = new Vector3(dest.x, takeOffHeight, startStation.transform.position.z);

// needs numberOfMoveCmds == 2 so the array has room for both
cmdList[3] = "move x" + corner.x + " y" + corner.y + " z" + corner.z;
cmdList[4] = "move x" + dest.x   + " y" + dest.y   + " z" + dest.z;
```

(then everything after index `3 + numberOfMoveCmds` stays as is).

**Example C: altitude layers by direction (a classic anti-collision airway rule).**

```csharp
// before computing takeOffHeight, choose the destination first, then:
bool eastbound = dest.x >= startStation.transform.position.x;
int takeOffHeight = minimumFlightHeight + (eastbound ? 0 : 10);
```

**Example D: non-uniform destinations (hotspots).** `Assets/RandomFromDistributions` is already in the project (`RandomFromDistribution.cs`); replace `UnityEngine.Random.Range(-rangexz, rangexz)` with its normal/exponential samplers to cluster deliveries.

**Caveats:** (1) `cmdListStrength` is not forwarded in DMS mode (`queueDroneToTakeOff` does not take it); (2) for scenario 0 (100 DCs) the same logic is duplicated in `spawnDrone()`; (3) detours insert extra `move` entries into the live `cmdList`, so don't index it by absolute position after takeoff.

### 4.2 A new station sequencing policy (a new DREMS strategy)

1. Copy the closest existing file, e.g. `Dyn_C1_1pad_LandingFirst.cs`, to `Dyn_C1_1pad_LandingFirstAging.cs`, and rename the class.
2. Keep `: MonoBehaviour, IStationController` and the two interface methods.
3. Change the scheduling decision in `FixedUpdate`. Everything you need is on the `Schedule` struct (`type`, `priority`, `entryTime`, `droneToLand`, `droneToTakeoff`).

   Example idea (the paper's "adaptive control" future work): *LandingFirst with a starvation guard*: release a takeoff when `landSchedulingList.Count == 0` **or** `presentTime - takeoffSchedulingList[0].entryTime > maxTakeoffWait`.
4. Register it: `SimulationManager.cs:103`

   ```csharp
   station.AddComponent<Dyn_C1_1pad_LandingFirstAging>();   // was Stat_C2_2pads
   ```

   There is no config switch today; this line *is* the strategy selector. For automated sweeps you could read an int from `PlayerPrefs` (set from `SimulationParameters`) and `switch` over strategies.
5. Do not forget what C0/C1/C2 mean in code: C2 stations set `detourOn = false` on drones they release and add waypoints O/O'; C1 only inserts F; C0 does neither.

### 4.3 A new collision-avoidance (detour) algorithm

All approaches are an integer `collisionAvoidanceApproach`, flowing `SimulationParameters` -> `PlayerPrefs` -> `droneWithPid`. Touch points in `droneWithPid.cs`:

| Where | What to do |
|---|---|
| `SimulationParameters.cs` | add id (e.g. `8`) to the comment, set `collisionAvoidanceApproach = 8` |
| `GetPlayerPrefs()` (~line 181) | set flags for your algorithm if needed |
| `OnTriggerEnter` (~1280) | for purely reactive algorithms like Random/Rightward (ids 1, 2) |
| `OnTriggerStay` (~2008) | gate is `collisionAvoidanceApproach >= 3`, so any id >= 3 uses the geometric detection/termination pipeline |
| `ReduceVelocityAtPossibleCollision` (~1493) | your speed policy |
| `Detour(...)` (~1618) | the maneuver itself: set `target`, then call `UpdateCmdListAndTravelledDistanceAndNumberOfDeviations()` |

Minimal example, approach 8 = "same detection as SingleDrone, always climb 15 m":

```csharp
// in Detour(), right after UpdateTripStateAndStateTransitionsForInitialDetour();
if (collisionAvoidanceApproach == 8)
{
    target.y = Mathf.Min(transform.position.y + 15f, 120f);   // regulatory 120 m cap
    UpdateCmdListAndTravelledDistanceAndNumberOfDeviations();
    deviationStateAtCollision = 1;                            // 1 = vertical, 0 = horizontal
    return;
}
```

Why this works: `UpdateCmdListAndTravelledDistanceAndNumberOfDeviations` inserts the temporary waypoint before the original one, so the drone resumes its route afterwards; the termination test in `OnTriggerStay` (projection < 0.12) ends the detour and bumps the right Markov counters.

Also remember `SimulationManager.spawnDroneDrems` special-cases approach 6 for initial speed; add your id there if you need per-drone speeds.

---

## 5. Parameters to tweak, and what each one teaches you

### 5.1 Experiment parameters (`SimulationParameters.cs`)

| Parameter | Now | Effect / what to study |
|---|---|---|
| `averageArrivalRate` | `{12/60f}` | **Primary load knob** (drones/s; Poisson). Sweep `{1,2,4,8}/60f` for Edge4Drone, `{2,4,6,12}/60f` for Big City. Find the knee where collisions/queues blow up |
| `collisionAvoidanceApproach` | 4 | 0 DoNothing, 1 Random, 2 Rightward, 3 SKKT, 4 Single, 5 Multi, 6 Speed/Geo, 7 VSR. Cross with each station strategy |
| `numberOfStationsScenario` | 1 | 0 = legacy 100 DCs; 1-4 = DMS count at (0,1,-700), (0,1,700), (700,1,0), (-700,1,0). More stations spread the load |
| `numberOfExecutions` | 30 | Replications for confidence intervals. Use 5 for quick experiments |
| `droneNumbers` | `{2000}` | Cap on spawned drones per run; keep it large for Poisson (time ends the run) |
| `rangexz` | 450 | Half-width of delivery area (m). Smaller area = higher density at same rate; longer trips otherwise |
| `rangey` | 1 | Number of cruise altitudes (10 m apart from `minimumFlightHeight`). Big City showed 2 or 5 cuts collisions 1.2x-2.5x |
| `minimumFlightHeight` | 30 | Lowest cruise altitude (m) |
| `droneMaxInitialSpeed` | 20 | Faster drones = shorter exposure but less reaction time |
| `numberOfMoveCmds` | 1 | Waypoints per trip (see 4.1) |
| `minimumStableTime` / `maximumStableTime` | 1000 / 2800 | Warm-up and end of the measured window (s of sim time). Must be found empirically: check `summary-*.txt` flattens |

### 5.2 Hard-coded constants worth promoting to parameters

| Constant | File | Meaning / what it reveals |
|---|---|---|
| `Time.timeScale = 3` | `SimulationManager.cs:534` | Sim speed; lower it to watch, but results shouldn't change |
| `stationPositions` (+-700) | `SimulationManager.cs:89` | DMS distance from center; set so gap to delivery area is ~50 m |
| `separationTime = 5f` | `Stat_*`, `Dyn_*LandingFirst/Hybrid` | **Pad service time**; sets the theoretical throughput (5 s => ~12/min). Sweeping it shows when the pad vs. the sequencer is the bottleneck |
| `timeoutDroneToLand = 26f` | `Dyn_C1_1pad_FCFS.cs:17` | FCFS lock time per landing |
| `timeBetweenQueueChanges` | `Dyn_*_2pads_Hybrid.cs` | Hybrid window (paper: 1 min). Short windows = more oscillation |
| `safetyDistanceBetweenDronepads = 15f` | stations | Pad spacing |
| `takeoffAltitude = 40f`, `200f` in `O_` | `Stat_C2_2pads.cs`, `Dyn_C2_*` | C2 altitude split and DMS exit distance; **[note]** the 200 m is tagged `TODO` as not tied to the DMS radius |
| `numberOfDronepads` | stations | 1 vs 2 pads (affects `Dronepad` creation) |
| `safetyRadius = 30` | `droneWithPid.cs:95` | Avoidance sphere `sr`. Larger = earlier/larger detours, more airborne time |
| Detection `SphereCollider.radius` | `basicDrone.prefab` (Inspector) | Detection radius `dr` (paper: 100 m). Smaller = later reaction |
| `angularRateLimit = 150 deg/s` | `droneWithPid.cs:114` | Feasibility of horizontal detours; lowering it forces more vertical ones |
| `projection.magnitude < 0.12f` | `droneWithPid.cs:2044` | Detour termination tolerance |
| `currentTime > 720` | `MeasureDeadlocks` | A drone with the same obstacle for 720 s is flagged deadlocked |
| `targetToleranceDistance = 0.2f` | `droneWithPid.cs:70` | Waypoint arrival tolerance |
| `wait s10` | `spawnDroneDrems` | Delivery wait; longer waits keep drones low, shorter ones recycle faster |
| `speed = initialSpeed / 2` rule | `ReduceVelocityAtPossibleCollision` | **[note]** In code, approach 4 slows only the drone with larger `x` (a tie-breaker), whereas the paper text says "reduces by half"; a good ablation |
| PID gains `pFactor/iFactor/dFactor` | Inspector on prefab | Drone agility; changes how closely geometry predictions hold |

### 5.3 Experiments that give better analysis

1. **Reproduce Edge4Drone Fig. 4-8**: for each of the 11 strategies run rates {1,2,4,8}/min (strategy must be switched at `SimulationManager.cs:103`), 30 runs, 50 min (`maximumStableTime = 3000`). Metrics: collision rate, landing rate, takeoff queue.
2. **Two-factor sweep**: 3 avoidance approaches (4,5,6) x 3 DREMS strategies (Stat-C2-2pads, Dyn-C2-1pad-LandingFirst, Unmanaged) at 4 and 8/min. Question: does the better detour algorithm help *at the pad*, or only in cruise?
3. **Separate where collisions happen**: use `droneCollisionData` and the trip-state counters to classify by phase (takeoff / cruise / detour / landing), as in Big City Table II. That is how you show the sequencer moves collisions out of the pad area.
4. **Find the knee**: finer rate steps around 4 to 8/min for single pad; look at when the takeoff queue stops being stationary.
5. **Throughput vs. safety**: sweep `separationTime` (3, 5, 8, 12 s). Edge4Drone assumed the bottleneck is the sequencer, not the pad prep time; test that.
6. **More stations**: `numberOfStationsScenario` 1 -> 4 at constant total rate (per-station load drops).
7. **Altitudes**: `rangey` 1, 2, 5 combined with C2 (which already uses altitude splitting at the DMS).
8. **Statistics**: always report mean and 95% CI across `numberOfExecutions`; compare strategies on the *same* seeds if you add a seed to `UnityEngine.Random.InitState` (the repo does not seed explicitly today, so runs are not reproducible).
9. **Sanity checks**: make sure `summary-*.txt` shows a plateau of drones in the air (stationary state) before trusting rates; at 12/min with SingleDrone the Big City paper shows it does not plateau.

### 5.4 Things to watch out for

- Results folder collision: the run aborts if `SimulationResults/<n>-<case>` already exists.
- `SimulationParameters` expands `averageArrivalRate` and `droneNumbers` into `length x numberOfExecutions` entries, so both arrays must have equal length.
- Run times: ~1 h simulated per ~20 min wall time at timeScale 3; 30 runs x 4 rates x 11 strategies is days. Use the parallel-project trick or reduce replications while developing.
- `README_en.md` says approach "6" is GeoDrone/SpeedDrone and "3" is Seo et al.; the paper's SingleDrone/MultiDrone are 4/5.
