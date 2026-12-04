# FluteSim: results and conclusion

*Updated 2026-12-03 with the avoidance-only batches (the main comparison with the articles, below). Method details and code references: `APPROACH_8.md`.*

## What we set out to do

The simulator reproduces two UNICAMP articles:

- **"Drones in the Big City"** (IEEE T-ITS 2024): its geometric collision-avoidance rule, SingleDrone (approach 4 in the code), reduces collisions compared with not detouring (DoNothing, approach 0).
- **Edge4Drone** (INFOCOM workshops 2025): the edge-managed station Stat-C2-2pads controls every drone inside a 200 m radius, and SingleDrone handles everything outside it.

We found that the approach 4 code doesn't follow the article's detour rule. Its angles are measured against the world axis without a sign, it always turns "left", and so every detour points west-northwest. We wrote a corrected version (approach 8) and compared approaches 0, 4 and 8 in the Edge4Drone scenario:

- delivery area 900 × 900 m, station 200 m radius, 30 m cruise, 20 m/s;
- Poisson arrivals at 8/min with 1 station, or 12/min with 2 stations on opposite sides;
- every batch is 10 runs × 2,800 s (about 3,700 flights at 8/min, 5,500 at 12/min).

**Crash rate** = drones that crashed ÷ drones that took off, with a 95% confidence interval.

## The switches we added (all off by default)

| Switch | Applies to | What it does |
|---|---|---|
| `-handoffFix` | all | Cleans up the station hand-off. Departing drones stop flying back to a waypoint on the 200 m boundary, and returning drones are taken over at the boundary even mid-detour. |
| `-holdFix` | all | Drones the station puts on hold wait 40 m inside the boundary, stacked at 30, 20 and 10 m, instead of coasting to a stop in the arrival lane. |
| `-detourFix` | approach 8 | Keeps speed during a detour and ends it once the drones are past their closest point and more than 30 m apart. Reacts to closer threats and re-plans every 1.5 s. Only the drone behind slows down. |
| `-nearestStation` | all | Each drone uses the station nearest its delivery point, instead of a random one. |
| `-splitAltitudes` | all | Outbound cruise at 60 m, return at 30 m. Departing drones leave the station at 60 m. |
| `-avoidTrigger D` | approach 8 | "Last resort" avoidance: a detour starts only when the predicted closest pass is under D m (10 m in our runs) instead of the 30 m safety radius. The detour still aims to pass 30 m away. |
| `-speedAwareSequencing` | all | The station clears a landing only if the drone will reach the pad at least 5 s after the previous one, and a takeoff only if the drone will cross the 200 m boundary at least 5 s after the previous departure. |
| `-speedSpread S` | disturbance | Each drone's cruise speed is drawn uniformly within ±S of the usual 20 m/s (±20%: 16–24 m/s). |
| `-navError E` | disturbance | Each drone has a slowly varying horizontal position error, like a GPS error: standard deviation E m per axis, 60 s correlation time. The drone steers where it believes it is, and it still senses other drones where they really are. The error is zero within 50 m of the station and full beyond 200 m. |

## Main comparison: the avoidance rule alone, in the published setup

These batches keep the articles' setup: the original station code, a random station for each delivery and a single 30 m cruise altitude. Only the drones' avoidance changes. The "+ hand-off rule" columns add only `-handoffFix`, which sets where the station's control ends and the drone's avoidance begins; station choice, altitudes and pads stay the same.

Crash rate, with landings per minute in brackets:

| Avoidance | 12/min, published | 12/min, + hand-off rule | 8/min, published | 8/min, + hand-off rule |
|---|---|---|---|---|
| 0, none | 2.2 ± 0.8% (11.17) | 2.4 ± 0.6% (11.11) | 2.2 ± 0.8% (7.39) | 2.1 ± 0.9% (7.50) |
| 4, SingleDrone as coded | 5.4 ± 0.9% (10.16) | 3.8 ± 0.8% (10.21) | 5.3 ± 1.2% (6.53) | 3.5 ± 1.3% (6.95) |
| 8, corrected, on every predicted pass under 30 m | stalls† | 2.9 ± 0.6% (11.25) | stalls† | 2.5 ± 0.8% (7.54) |
| 8, corrected, last resort (passes under 10 m) | 1.9 ± 0.5% (11.00) | **0.4 ± 0.3% (11.38)** | stalls† | 1.5 ± 0.8% (7.42) |

Approach 8 has the detour fix in every row. The new batches are `Builds/FluteSimA/SimulationResults/full_r12s2_a0_published`, `Builds/FluteSimC/SimulationResults/full_r12s2_a8lr_published` and `Builds/<copy>/SimulationResults/*_handoff`. The 8/min always-on batch with the hand-off rule is `SimulationResults/scenario1_r8_approach8_detourfix`.

- **Last-resort avoidance is the only rule that beats doing nothing.** At 12/min with the hand-off rule it crashes 0.4%: 9 times less than SingleDrone (3.8%), 6 times less than no avoidance (2.4%), and it lands the most drones per minute. In the untouched published setup it crashes 1.9% against SingleDrone's 5.4%.
- **It removes most collisions away from the stations without creating new ones.** Collision events more than 230 m from the station, at 12/min with the hand-off rule: 57 with no avoidance, 80 with SingleDrone, 77 with the corrected rule always on, and **11** with last resort (published setup: 53, 93, stalled, 7). A drone is 2 m wide, so most predicted passes under 30 m would have been harmless misses. A rule that detours for all of them (a median of 3 detours per drone for approach 8, 10 for approach 4) keeps putting drones across their neighbours' paths. With a 10 m trigger the median drone detours once per trip, and only when a collision is likely.
- **In the published setup, what last resort leaves is the station's.** 46 of its 53 collision events are within 230 m of the station, mostly two landing drones (62% of the events). A returning drone in the middle of a detour isn't taken over by the station, so it flies on and reaches the pad together with the drone before it. With the hand-off rule none are left.

Cited only (no gain worth highlighting):

- The corrected rule used on every predicted pass under 30 m beats SingleDrone (2.9% vs 3.8%, 2.5% vs 3.5%) but not doing nothing.
- At 8/min (one station) last resort's 1.5% is within the interval of doing nothing (2.1%). About half its collision events are returning drones at the station edge, where the original hold makes drones coast to a stop in the arrival lane. That is the station's problem; the hold fix takes approach 0 to 0.5%.
- †With the published hand-off, approach 8 always on (both rates) and last resort at 8/min stall. Departing drones keep looping back to the station's exit waypoint on the 200 m boundary (some flew 20–25 km), up to 136 drones are in the air at once (40–68 for approach 4), and the simulation slows to a crawl: 0–1 finished runs in 5 hours. Those single runs crashed 14.3% (always on, 8/min) and 4.8% (last resort, 8/min).

## Results: 8/min, 1 station

| Approach | Original code | + hand-off fix | + detour fix | + hold fix (round 2) | Landings/min (round 2) |
|---|---|---|---|---|---|
| 0, no avoidance | 2.20 ± 0.78% | 2.06 ± 0.89% | n/a | **0.5 ± 0.4%** | 7.54 |
| 4, SingleDrone as coded | 5.34 ± 1.20% | 3.53 ± 1.31% | n/a | 3.4 ± 0.6% | 6.90 |
| 8, corrected SingleDrone | 22.8 ± 3.45% | 5.09 ± 0.96% | 2.5 ± 0.8% | **1.7 ± 0.6%** | 7.51 |
| 8, last resort | stalls (with the detour fix) | | 1.5 ± 0.8% | | |

## Results: 12/min, 2 stations (the original high-demand scenario, same pads)

| Approach | Original code | + hand-off fix | + hold fix (+ detour fix for 8) | + nearest station | + altitude layers | + both |
|---|---|---|---|---|---|---|
| 0, no avoidance | 2.2 ± 0.8% | 2.4 ± 0.6% | 2.3 ± 0.5% | 0.3 ± 0.2% | 2.9 ± 0.6% | **0.1 ± 0.1%** |
| 4 | 5.4 ± 0.9% | 3.8 ± 0.8% | 2.9 ± 0.8% | 1.6 ± 0.3% | | 0.9 ± 0.3%\* |
| 8 | 17.1 ± 2.5% | 4.8 ± 0.9% | 2.9 ± 0.9% | 1.6 ± 0.4% | | 1.9 ± 0.5% |
| 8, last resort | 1.9 ± 0.5%‡ | 0.4 ± 0.3%‡ | | **0.2 ± 0.2%** | | 0.4 ± 0.4% |

The "+ nearest station", "+ altitude layers" and "+ both" columns all include the hand-off and hold fixes (and the detour fix for approach 8). \*This run also has `-speedAwareSequencing`, which changes nothing without disturbances (approach 0: 0.1% either way). ‡With the detour fix; from the main comparison above.

**Throughput and flight quality at 12/min:**

| Setup | Landings/min | Trip time, median / 95th pct. | Detours per drone | Highest altitude |
|---|---|---|---|---|
| Approach 0, round 2 | 11.35 | 127 / 169 s | 0 | 40 m |
| Approach 0, both switches | **11.75** | **109 / 129 s** | 0 | 60 m |
| Approach 4, round 2 | 10.41 | 179 / 421 s | 35 | 330 m |
| Approach 8, round 2 | 10.98 | 136 / 178 s | 6.1 | 55 m |
| Approach 8, both switches | 11.12 | 111 / 133 s | 1.3 | 60 m |

## Head-to-head: the published setup with only the routing changed (12/min, 2 stations)

To compare with the articles under the same conditions, these runs keep the original configuration: a single 30 m cruise altitude and no altitude layers. Only the way drones pick their station changes.

| Approach | Original code, random station | Original code, nearest station | Station fixes, random station | Station fixes, nearest station |
|---|---|---|---|---|
| 0, no avoidance | 2.2 ± 0.8% | 0.7 ± 0.3% | 2.3 ± 0.5% | 0.3 ± 0.2% |
| 4, SingleDrone as coded | 5.4 ± 0.9% | 3.5 ± 0.5% | 2.9 ± 0.8% | 1.6 ± 0.3% |
| 8, corrected SingleDrone | 17.1 ± 2.5% | not run | 2.9 ± 0.9% | 1.6 ± 0.4% |
| 8, last resort (`-avoidTrigger 10`) | 1.9 ± 0.5% | not run | not run | **0.2 ± 0.2%** |

"Station fixes" are the hand-off and hold fixes, plus the detour fix for approach 8. The new batches are in `Builds/<copy>/SimulationResults/full_r12s2_*_nearest_orig` and `*_nearest_fix`.

- **The routing alone cuts approach 4 from 5.4% to 3.5%**, and landings rise from 10.16 to 10.88 per minute.
- **With the original station code, most of what's left is the station's.** Approach 0's 0.7% is mostly returning drones colliding at the station edge: 28 of 38 crashed drones were 170–230 m from the station. The hand-off fix removes these (0.3%). Approach 4 still loses 54 drones on the pads and 52 at the edge.
- **With the station fixes, approaches 4 and 8 tie at 1.6%**, five times more than doing nothing. Approach 4 still climbs to 151 m; approach 8 stays under 50 m.
- **Avoidance as a last resort is as safe as doing nothing.** Approach 8 with a 10 m trigger crashes 0.2% and lands 11.36 drones per minute (approach 0: 0.3%, 11.44).

## Disturbances: mixed speeds and navigation error (12/min, 2 stations, both structure switches)

Conclusion 7 below asks what happens without perfect navigation. These runs add mixed speeds (`-speedSpread 0.2`) and a 3 m position error (`-navError 3`), with the station's speed-aware sequencing on.

Two problems had to be fixed before the results meant anything:

- **The station assumed equal speeds.** It released landings and takeoffs 5 s apart, so with mixed speeds a fast drone caught a slow one above the pad: 114–148 crashed drones per batch on the pads. Speed-aware sequencing brought this to 0–2.
- **Drones hovered at waypoints.** A drone stops at each waypoint within 0.2 m of where it believes it is. With a drifting error it trailed the moving point and hovered for up to 100 s at the station's boundary waypoint, where the next departure hit it. Where the error acts, a waypoint now counts as reached within 2 m horizontally, like a real autopilot's acceptance radius (ArduPilot's default is 2 m). The first two disturbance rounds (`*_dist`, `*_dist2`) had this artifact and are kept only as a record.

| Approach | No disturbances | Mixed speeds only | Mixed speeds + navigation error |
|---|---|---|---|
| 0, no avoidance | 0.1 ± 0.1% | 0.3 ± 0.3% | 0.3 ± 0.2% |
| 4, SingleDrone as coded | 0.9 ± 0.3% | not run | 0.6 ± 0.3% |
| 8, corrected SingleDrone | 1.9 ± 0.5% | not run | 1.6 ± 0.7% |
| 8, last resort | 0.4 ± 0.4% | not run | **0.2 ± 0.2%** |

The disturbed batches are in `Builds/<copy>/SimulationResults/full_r12s2_*_dist3` and `full_r12s2_a0_speedonly3`; approach 4's undisturbed control is `FluteSimC/SimulationResults/full_r12s2_a4_struct_seq`.

- **No approach is significantly worse with the disturbances.** Doing nothing still crashes only 0.3%, and last-resort avoidance 0.2%.
- **Approach 4's crashes are the same with or without disturbances:** consecutive departures at 60 m near the station edge (20 of 21 such collisions in the undisturbed run were 170–230 m from the station). The leader has just left the station's area and started a detour, while the follower, still inside the area where avoidance is off, runs into it.
- Landings drop slightly with the disturbances (approach 0: 11.49 → 11.32 per minute).

## Conclusions

1. **With nothing else changed, avoidance pays off only as a last resort.** In the published setup at 12/min, the corrected rule with a 10 m trigger crashes 1.9% against SingleDrone's 5.4%. With only the hand-off rule added, it crashes 0.4% against 3.8% for SingleDrone and 2.4% for doing nothing, and lands the most drones. It cuts collisions away from the stations from 57 events to 11, while SingleDrone and the corrected rule used on every predicted pass under 30 m cause more of them than doing nothing (80 and 77). At 8/min with one station most crashes happen at the station edge, where avoidance is off, and last resort's gain is within the intervals (1.5% vs 2.1%).

2. **The approach 4 code isn't the article's SingleDrone.** Its fixed west-northwest detours make drones fly side by side instead of separating, it averages 35 detours per drone and it climbs to 330–400 m.

   The corrected rule (approach 8, with the detour fix) is collision-free in two-drone encounters. It halves approach 4's crash rate at 8/min (1.7% vs 3.4%) and ties it at 12/min (2.9% each). It does so with far fewer detours, shorter trips (a quarter shorter at the median, more than half shorter at the 95th percentile) and altitudes under 60 m.

3. **Most crashes came from how the station hands drones over, not from avoidance.** The fixes cut approach 8 from 22.8% to 5.1% (8/min) and from 17.1% to 4.8% (12/min). The holding fix then took approach 0 from 2.1% to 0.5% at 8/min.

   After these fixes almost nothing crashes inside the station's area. This supports Edge4Drone's main claim: full station control near the hub works.

4. **Airspace structure matters far more than the avoidance rule.**
   - Sending each drone to its nearest station cut approach 0 at 12/min from 2.3% to 0.3%. With random stations, the two stations' flows crossed in the middle of the area, and trips were 14% longer.
   - Altitude layers alone didn't help (2.9%). With random stations, the two stations' outbound flows still met head-on, now inside the 60 m layer.
   - With both switches, approach 0 crashed 8 drones in 5,686 flights (**0.1%**) while landing the most drones per minute: about 15 times better than the best original setup (2.2%).

5. **Reactive avoidance still costs safety when the airspace is structured.** With both switches, approach 8 crashes 1.9%, about 13 times more than doing nothing.

   A trace shows why:
   - most detours are triggered by drones on the same layer near the stations, at crossing angles that undisturbed departures never have;
   - so one detour puts a drone across its neighbours' paths, and that creates new conflicts;
   - about 10% of detours are false alarms against a drone in the other layer, because the layers are exactly one safety radius apart.

   Avoidance reacts to every predicted pass within 30 m of a 2 m drone, which happens far more often than an actual collision. Every maneuver can create a new conflict, so in orderly traffic it does more harm than good. This is the "secondary threat" the Big City article warns about.

   Used only as a last resort (a detour only for predicted passes under 10 m), approach 8 matches doing nothing in structured traffic: 0.4% with both switches, 0.2% in the published 30 m setup with nearest stations, and 0.2% with disturbances. In the published setup, where the traffic isn't structured, it beats doing nothing (conclusion 1).

6. **Two stations don't help by themselves.** Each pad handles one operation per 5 s, which is enough for 12/min, so pad capacity was never the bottleneck. What matters is how the traffic is organised in the air.

7. **The low crash rates hold under moderate disturbances.** Approach 0's 0.1% relied on perfect navigation, so we added ±20% cruise speeds and a 3 m GPS-like position error. Doing nothing then crashes 0.3%, and no approach gets significantly worse. Two station-side changes were needed: sequencing landings and takeoffs by predicted time instead of a fixed 5 s, and a 2 m waypoint acceptance radius. Stronger disturbances (gusts that push drones off course, errors in sensing other drones, communication delay) are still untested, and there doing nothing may fail.

## Limitations

- **Simulation:** a single cruise altitude in the original setup, uniform random delivery points, perfect and instant sensing of other drones, no communication delay, wind, buildings or battery limits. Mixed speeds and position error appear only in the disturbance runs.
- **Statistics:** random seeds aren't paired between batches, so differences smaller than the confidence intervals aren't meaningful.
- **Scope of the switches:** they change both the article's method and the Edge4Drone station, so results with them are variants of the published setup. The main comparison changes only the avoidance rule, plus the hand-off rule in two of its columns. The original-code results are kept separately in `SimulationResults`.
