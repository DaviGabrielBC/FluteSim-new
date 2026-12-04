# Approach 8: SingleDrone with a corrected detour direction

**In one paragraph.** SingleDrone (approach 4) is the collision avoidance used by every Edge4Drone strategy once a drone
is outside the station's area. Its article says a drone should detour along the edge of the collision cone that needs
the smallest turn, measured in the drone's own frame. The code does something else. It measures angles against the world
x axis without a sign, always picks "left", and places the detour point on a fixed world line. So every detour points
west-northwest (or the opposite way), whatever direction the drone was flying. Two drones in conflict therefore fly side
by side instead of separating. Approach 8 keeps everything else in approach 4 and fixes only the detour geometry, so that
it follows the article. It uses only what the articles allow a drone to know.

**Status (version 2 with three switches; all batches finished, see `RESULTS_SUMMARY.md`):**

- **Version 1** ran in full batches (10 runs each) and crashed far more than approach 4: 22.8% vs 5.3% at 8/min, and
  17.1% vs 5.4% at 12/min with 2 stations. 71% of the crashes happened 170–230 m from the station.
- **Version 2** (this document) adds a closing-speed condition, a new speed rule, a 90° emergency turn and a rule for
  drones in line. It passes all 176 pairs of the encounter test with no collision; approach 4 loses 12. In full
  simulations, though, it still crashed as much as version 1, because of the station hand-off below.
- **Hand-off clashes, found with a drone trace (`-trace 1`).** Departure: the station gives each departing drone a
  waypoint O′ exactly on its 200 m boundary (`Stat_C2_2pads.cs`); the drone slows down to reach it just as its own
  avoidance switches on, and after every detour it flies back to O′ (one drone made 69 detours there in 115 s).
  Arrival: the station takes a returning drone over only when the drone's current target is the station, so a drone
  in the middle of a detour flies on into the area and reaches the pad together with the drone before it.
- **Switch `-handoffFix 1`** (every approach, `droneWithPid.ApplyHandoffFix`): once handed back, a departing drone
  drops O′; inside its home station's area a drone starts no detour, and a returning drone ends its detour so the
  station takes it over at the boundary. Full batches, 8/min, 1 station, 10 × 2,800 s:

  | Approach | Crash rate, before → with the switch | Landings/min | Trip time p95 | Detours per drone |
  |---|---|---|---|---|
  | 0 (no avoidance) | 2.20% → 2.06% | 7.39 → 7.50 | 172 s | 0 |
  | 4 (SingleDrone) | 5.34% → 3.53% | 6.53 → 6.95 | 578 s | 14 |
  | 8 (this one) | 22.8% → 5.09% | 5.80 → 7.20 | 200 s | 4 |

  Approach 8 now flies best (most landings, shortest trips) but still crashes more than approach 4, and both crash
  more than no avoidance at all.
- **What the remaining approach 8 crashes are (traces of 7 crashes, plus the crash files).** 112 of the 114 crashes
  230–500 m from the station happen with both drones in a horizontal detour. The detour waypoint is only a few tens of
  meters away; the drone slows down to stop on it, because approach 4's end-of-detour test (line of sight projected on
  the relative velocity shorter than 0.12 m) is usually stepped over between two physics steps. The next detour is
  then planned from a standstill, where the estimated relative velocity is noise, and in 5 of the 7 traced crashes the
  two drones got new waypoints 6–19 m apart. The speed rule also halved both drones of converging pairs (each has the
  other in front), and a drone in a detour ignores every other drone.
- **Approach 0's crashes are a station problem.** 62 of its 78 crashes are two returning drones the station has taken
  over: holding only cuts the thrust, the drone coasts 15–18 m and stops ~183 m from the station on its arrival
  bearing, and the next drone on a nearby bearing coasts into the same spot.
- **Switch `-detourFix 1`** (approach 8 only, `droneWithPid.ApplyDetourFix` and the comment above it): (a) the detour
  waypoint is placed far along the detour direction, so the drone keeps its speed; (b) the detour ends once the avoided
  drone is past its closest point of approach and outside the safety radius, or out of range; (c) a conflict with a
  closer drone replaces the detour; (d) no speed rule in a conflict; instead, of two drones within the safety radius
  that aren't closing, the one behind flies at half speed until they separate; (e) while the conflict with the avoided
  drone goes on, the detour is planned again every 1.5 s (not counted as a new detour). Encounter test: still 0
  collisions in 176 pairs, closest approach 40–43 m instead of 30–33 m in the normal cases, 20 m instead of 11 m in
  the emergency crossing.
- **Switch `-holdFix 1`** (every approach, `droneWithPid.AssignHoldPoint`): a held drone flies to and holds a point
  40 m inside the boundary on its arrival bearing (so a drone arriving behind it stops before reaching it), stacked
  10 m lower per slot when another held drone is within 60 m (30, 20, 10 m; departures cross the area at 40 m).
- **Screening** (5 runs × 700 s, 8/min, 1 station; few crashes, so wide intervals): approach 8 with all three switches
  2.0 ± 1.5% and 6.36 landings/min, against 3.5% with `-handoffFix` alone. Its remaining crashes are mostly pairs of
  drones whose delivery points are 4–9 m apart (uniform random points), which detour around each other 16–118 times.
- **Finished (2026-11-23):** round 2, the ablation, and the airspace-structure tests (`-nearestStation`, `-splitAltitudes`). Final tables and conclusions are in `RESULTS_SUMMARY.md`: approach 8 ends at 1.7% (8/min) and 2.9% (12/min, 2 stations), against 3.4% and 2.9% for approach 4; with both structure switches approach 0 reaches 0.1% and approach 8 1.9%.

---

## 1. The setting, from the two articles

| Item | Value | Source |
|---|---|---|
| Drone size | 2 m × 2 m × 0.5 m | Big City §V-A, Edge4Drone §IV-A |
| Safety radius `sr` / detection radius `dr` | 30 m / 100 m | both |
| Sensors | Lidar, accurate up to 100 m | Big City §V-A |
| Communication between drones | **none**: each drone decides from its own sensors | Big City §III |
| Cruise altitude and speed | 30 m, 20 m/s | both |
| Turn-rate limit | 150°/s (typical commercial drone) | Big City §IV-A |
| Altitude limits | VSR capped at 80 m in the article; 120 m cited as the usual legal limit | Big City §V-A |
| Station (DMS) area | cylinder of radius `Rs` = 200 m | Edge4Drone §III-A, §IV-A |
| Who controls drones inside the DMS (your `Stat-C2-2pads`) | the **DMS fully controls** them (C-2): departures go F → O → O′, arrivals go E → D1′, at different altitudes | Edge4Drone §III-C |
| Who avoids collisions outside the DMS | **SingleDrone**, in every Edge4Drone strategy | Edge4Drone §IV-A |

In the code, the station hands a drone over by switching off its own avoidance (`detourOn = false`) on takeoff and when
it captures a landing. It switches it back on when the drone leaves the 200 m cylinder (`Stat_C2_2pads.cs`). Approach 8
sits behind that same switch, so **it never acts inside the station area**, exactly like approach 4.

## 2. What SingleDrone is supposed to do (Big City §IV)

1. **Detect.** For each obstacle within `dr`: the relative velocity `Vod` must point towards it (|γ| ≤ 90°), and the closest approach
   must enter its safety sphere: `|vlos|·sin φ < sr`, where φ is the angle between `vlos` (line of sight) and `Vod`.
2. **Slow down.** The drone halves its speed.
3. **Choose the detour.** The two edges of the cone around the obstacle (half-angle β = asin(sr / distance)) are the
   possible detour directions. SingleDrone picks the side with **the smallest detour angle**, `σ = β − φ`.
4. **Horizontal or vertical.** The envelope test `d·cos φ − √(sr² − d²·sin²φ) − |Vod|·σ / 150°/s > 0` checks whether there's
   room to turn in time. If there is, the detour is horizontal; otherwise it's vertical.
5. **Detour point.** A temporary waypoint ahead along the cone edge, defined on the drone's **own sideways and forward axes**.
6. **Emergency.** If the obstacle is already inside the safety radius, a 180° detour.
7. **End.** The detour ends when the projection of the relative velocity on the line of sight drops below 0.12, and the
   drone gets its speed back.

## 3. What the approach 4 code actually does

| Step | Code | Effect |
|---|---|---|
| Side choice (line 1462) | compares `|β − φ|` with `β + φ`, where φ has no sign | the first is never larger, so **it always picks left** |
| Line-of-sight angle (line 1726) | `Vector3.Angle(lineOfSight, +x)` | no sign: a drone due north and one due south both give 90° |
| Detour point (lines 1742–1746) | sideways part on **world z**, forward part `x = z / tan(150°) = −1.73·z` | the point is always on the line x = −1.73·z |
| Vertical detour | height change `length·sin(θ0 + β)`, no limit | up to about ±100 m per detour |
| Emergency | sent to the vertical branch | climbs up to 30 m and drifts west, instead of turning 180° |

**Result:** every horizontal detour points the same way in the world, west-northwest or the opposite, whatever the
drone's heading. In the numeric check (section 6), both drones of every test encounter (head-on, crossing, overtaking) got
the **same heading**. They flew side by side, ended the detour almost immediately because their relative velocity was
near zero, resumed their routes and met again.

**This matches what the simulations showed:**

| Measure (8/min, 1 station) | Approach 4 | Avoidance off (DoNothing) |
|---|---|---|
| Crash rate | 5.34% ± 1.20 | **2.20% ± 0.78** |
| Detours per drone (median) | 16 | 0 |
| Median / slowest-5% trip time | 209 / 588 s | 132 / 172 s |
| Crashes west of x = 0 | 81% | 55% |
| Highest altitude reached | 191 m (1,265 m at 12/min) | 40 m |

The Big City article itself says, in its limitations section, that its deterministic approaches showed unexpected biases
in the direction drones take and where collisions happen, and that this needed more investigation. The side and axis
problems above explain that bias.

## 4. The approach 8 rule

Approach 8 replaces steps 2–6 of section 2. Detection, "one detour at a time" and the end of the detour are the
approach 4 code, with one condition added to detection. All angles are in the horizontal plane, measured
counterclockwise seen from above.

0. **Only real conflicts count.** Besides the article's test, the two drones must be closing on each other at
   **1 m/s or more**. Drones flying the same way at the same speed aren't on a collision course, and their estimated
   relative velocity is mostly noise. Slower than 1 m/s, they'd need more than 30 s to close one safety radius.
   **Speed rule:** the drone that has the other one **in front of it** halves its speed. Approach 4 halves the drone
   with the larger x, which can slow the leading drone of two flying the same way, so the one behind catches up.
1. **Measure** the signed angle α from the line of sight to the relative velocity. It's the same φ as in the article,
   but with a sign that says which side the other drone will pass on.
2. **Choose the side** where the relative velocity already is: the side with the smallest detour angle, as the article
   says. Both drones of a pair measure the same α, so they turn in the same rotational sense and each passes behind the
   other. If |α| < 10° (nearly in line), the drone that has the other one **in front turns right** (head-on: both turn
   right, the rule of the air), and the one that has it **behind turns left**. Without that, when one drone catches up
   with another, both turn right and keep flying in line.
3. **Detour angle:** `σ = β − side·α`. That's the turn that puts the relative velocity on the edge of the cone. With
   the smallest-angle side it's the article's `β − |φ|`; in the head-on case it is `β + |α|`.
4. **Envelope test** (the article's formula) using σ. If there's room to turn at 150°/s, detour horizontally:
   **rotate the drone's own heading** by `σ + 10°` (at most 90°). Place the waypoint along the new heading, at the
   distance to the tangent point of the other drone's safety circle (`d·cos β`, at least 30 m).
5. **Otherwise detour vertically.** The higher drone climbs and the lower one descends **15 m**. Altitude stays **at or
   below 60 m**, and never below the 30 m cruise altitude unless the drone is already lower. If the two drones are at
   the same height, measured position breaks the tie: the drone further along x climbs, then further along z. No IDs
   or messages are needed.
6. **Emergency** (the other drone is already inside 30 m and closing): **turn 90° to the side of rule 2**, without the
   envelope test (there's no time for it), and keep flying. The article sets a 180° detour here. The first version
   read that as "fly straight away from the other drone", and it failed in the full simulation (section 7): a drone
   flew backwards into the drones behind it, and once the detour ended both drones came back on the same collision
   course.

**Why both turns help each other without any communication.** Both drones of a pair see the same signed angle α.
Turning both line of sight and relative velocity by 180° doesn't change the angle between them. So both turn in the same
rotational sense by the same σ. Rotating two velocities by the same angle rotates their difference by that angle too:
`R(vA) − R(vB) = R(vA − vB)`. The relative velocity therefore lands exactly on the edge of the cone, and the 10°
margin adds room. In approach 4 the two drones' offsets cancel instead.

## 5. Checklist against the articles and the simulator

| Requirement | Source | Approach 4 code | Approach 8 |
|---|---|---|---|
| Only Lidar positions within 100 m; no communication | Big City §III, §V-A | ✓ | ✓ (ties broken by position, not ID) |
| DMS has full control inside its 200 m cylinder (C-2) | Edge4Drone §III-C | ✓ (`detourOn`) | ✓ (same switch) |
| Smallest detour angle | Big City §IV-B | ✗ always left | ✓ (right when head-on) |
| Detour on the drone's own axes | Big City §IV-C | ✗ world axes | ✓ |
| Envelope test at 150°/s | Big City §IV-A | ✓ with its own angle | ✓ with the angle it commands |
| Waypoint ahead, along the cone edge | Big City §IV-A | ✗ fixed world line | ✓ |
| Emergency detour inside the safety radius | Big City §IV-A | ✗ climbs and drifts west | ~ turns 90° and keeps flying, instead of 180° |
| Detour ends when relative velocity ⟂ line of sight (0.12) | Big City §IV-A | ✓ | ✓ (same code) |
| Altitude within 80 m (article) / 120 m (law) / 60 m (simulator ceiling) | Big City §V-A, code | ✗ unbounded (191 m, 1,265 m seen) | ✓ ≤ 60 m |
| Speed halved on conflict | Big City §IV-B | code differs: only the drone with the larger x halves | the drone with the other one in front halves |
| Conflict needs a closing speed | (not in the article) | — | ≥ 1 m/s |

## 6. Numeric check of the geometry

`check_detour.py` (in the scratchpad) applies the rule to two drones flying straight at constant speed. It reports how close they
come before and after the detour; without any detour, 30 m would be the edge of the safety sphere:

| Encounter | No detour | Both turn | Only one turns | Both turn + half speed |
|---|---|---|---|---|
| Head-on | 0.0 m | 46.1 m | 23.7 m | 46.1 m |
| Head-on, 5 m offset | 5.0 m | 46.1 m | 21.3 m | 46.1 m |
| Crossing at 90° | 0.0 m | 45.9 m | 23.6 m | **15.8 m** |
| Crossing at 45° | 22.9 m | 46.8 m | 35.1 m | 33.7 m |
| Overtaking | 3.0 m | 38.6 m | 55.8 m | 38.6 m |

The same encounters under the original approach 4 code give both drones the same heading every time. The vertical
tie-break picks exactly one climber in every test pair. Under the emergency rule, two drones 20–25 m apart are 80–85 m
apart three seconds later.

## 7. Assumptions and limits that remain

- **Every drone runs the same rule.** No messages are sent, but the turns only add up if both drones use approach 8,
  like the rules of the air. Approach 4's speed rule makes the same assumption. Against a drone that doesn't turn, the
  test encounters still passed 21–56 m apart: always far from contact, though in some cases inside the 30 m safety radius.
- **The speed rule weakens the guarantee.** Halving one drone's speed changes the relative velocity, so a 90° crossing
  passes 15.8 m apart instead of 45.9 m. That's still 7× the drone size, but under the safety radius.
- **Sensing is perfect and instant,** as in both articles: no Lidar noise and no delay. Edge4Drone's topic,
  communication delay, isn't modeled for this onboard decision.
- **Turns are flown by the simulator's PID controller and physics** towards the waypoint, as in the article. The
  envelope test is the only turn-rate check.
- **Tuning values are mine, not the articles':** 10° margin, 10° head-on dead band, 15 m vertical step, 60 m ceiling.
  They're constants at the top of the approach 8 block and could be varied in an experiment.
- **The scene is empty:** no buildings. That's why descents stop at the cruise altitude.
- **One detour at a time,** as in the article: a drone that is already detouring doesn't react to a second threat
  until the first detour ends (with `-detourFix 1`, a closer conflict replaces the detour).
- **Coincident delivery points.** Delivery points are uniform in the square, so two drones sometimes deliver within a
  few meters of each other; no detour rule resolves that, it needs sequencing at the destination.
- **The "time outside the control volume" output can't be used in this scenario.** It's measured on the Big City
  1 km box, and the Edge4Drone station sits at z = −700, outside it. Every drone is "outside" 34–46% of the time, even
  with avoidance off.
- **Two definitions of collision rate.** Edge4Drone divides collisions by drones that took off. The scripts here count
  colliding drones, which is 2 per crash.

## 8. How to run and judge it

Run it the same way as before, with `-approach 8`, after rebuilding the two headless copies:

- `-rates 8 -approach 8`: compare with `scenario1_r8_min0` (approach 4) **and** `scenario1_r8_approach0_min0`
  (avoidance off). Avoidance only helps if it beats avoidance off (2.2%), not just approach 4.
- `-rates 12 -stations 2 -approach 8`: compare with `scenario2_r12_min0`.

**Checks that it really ran and behaved:**

- Detours per drone should be well below approach 4's 16.
- The share of crashes west of x = 0 should be near 50%.
- No drone should go above about 60 m (column `altitude maxima atingida` in `generalDroneData.csv`).

## 9. Where the code is

- [`droneWithPid.cs:1966`](Assets/code/droneScripts/droneWithPid.cs:1966): the approach 8 block (explanation comment,
  constants, helpers).
- [`droneWithPid.cs:2137`](Assets/code/droneScripts/droneWithPid.cs:2137): `CorrectedSingleDroneDetour`, the rule above.
- [`droneWithPid.cs:2123`](Assets/code/droneScripts/droneWithPid.cs:2123): `CorrectedVerticalDetour`.
- [`droneWithPid.cs:2111`](Assets/code/droneScripts/droneWithPid.cs:2111): `ClimbsInVerticalDetour`, the position-based tie-break.
- [`droneWithPid.cs:1861`](Assets/code/droneScripts/droneWithPid.cs:1861): where `Detour()` sends approach 8 to the new code.
  Approaches 3–6 still use the original code below it.
- [`droneWithPid.cs:191`](Assets/code/droneScripts/droneWithPid.cs:191) and
  [`:1625`](Assets/code/droneScripts/droneWithPid.cs:1625): approach 8 shares approach 4's single-obstacle choice and
  speed rule (the speed rule is not used with `-detourFix 1`).
- [`droneWithPid.cs:2015`](Assets/code/droneScripts/droneWithPid.cs:2015): `-detourFix` (rules a–e, `ApplyDetourFix`).
- [`droneWithPid.cs:1125`](Assets/code/droneScripts/droneWithPid.cs:1125): `-handoffFix` (`ApplyHandoffFix`).
- [`droneWithPid.cs:1083`](Assets/code/droneScripts/droneWithPid.cs:1083): `-holdFix` (`AssignHoldPoint`, used at
  [`:519`](Assets/code/droneScripts/droneWithPid.cs:519)).
- [`DroneTracer.cs`](Assets/code/configSimulationScripts/DroneTracer.cs): `-trace 1`, one CSV row per drone every
  0.5 s of simulated time.
- [`SimulationParameters.cs`](Assets/code/configSimulationScripts/SimulationParameters.cs): approach list comment; select
  it with `-approach 8` on a build, or `collisionAvoidanceApproach = 8` in the Editor.
