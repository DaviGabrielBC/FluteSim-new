#!/bin/bash
# Avoidance policy plus the hand-off rule (-handoffFix), otherwise the published setup: original hold code, random
# station, single 30 m cruise altitude (no -holdFix, -nearestStation, -splitAltitudes, -speedAwareSequencing).
# Needed because approach 8 with -detourFix alone stalls with the published hand-off: departing drones loop around the
# station's exit waypoint on the 200 m boundary and the number of airborne drones grows without bound
# (run_avoidance_only.sh, 2026-12-02). The hand-off rule only sets where the station's control ends and the drone's
# avoidance begins. Compare with approach 4 + hand-off (scenario2_r12_approach4_handoffFix 3.8%,
# scenario1_r8_approach4_handoffFix 3.5%) and approach 0 + hand-off (scenario2_r12_approach0_handoffFix 2.4%,
# scenario1_r8_approach0_handoffFix 2.1%). Approach 8 + hand-off + detour fix at 8/min already exists
# (scenario1_r8_approach8_detourfix, 2.5%). 10 runs x 2800 s each, about 2.6 h in parallel.
#   FluteSimA: 12/min, 2 stations, approach 8 + detour fix + hand-off
#   FluteSimB: 12/min, 2 stations, approach 8 + detour fix + hand-off, last resort (-avoidTrigger 10)
#   FluteSimD: 8/min, 1 station, approach 8 + detour fix + hand-off, last resort
#   FluteSimC: finishes the 10th run of full_r12s2_a8lr_published (published setup, no hand-off rule); that folder
#              was moved back to SimulationResults/2000-0 so the batch resumes at run 9.
# Finished batches are skipped and a batch left half done continues from the interrupted run. Progress:
# Builds/full_runs.log. Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_avoidance_handoff.sh > /dev/null 2>&1 &
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"

run_batch() {
    copy=$1; out=$2; log=$3; shift 3
    cd "$B/$copy" || return
    if [ -d "$out" ]; then echo "$(date +%H:%M) $copy $out exists, skipped" >> "$L"; return; fi
    start=0
    if [ -d SimulationResults/2000-0 ]; then
        start=$(ls SimulationResults/2000-0/generalSimulationData-*.csv 2>/dev/null | wc -l)
        rm -rf "SimulationResults/2000-0/2000-$start"
        find SimulationResults/2000-0 -maxdepth 1 -type f \( -name "*-$start.txt" -o -name "*-$start.csv" -o -name "*-$start-drone *" \) -delete
    fi
    if [ "$start" -lt 10 ]; then
        echo "$(date +%H:%M) $copy $out started at run $start" >> "$L"
        timeout 18000 ./$copy.exe -batchmode -nographics -logFile ${log}_from$start.log -executions 10 -startIndex $start "$@" > /dev/null 2>&1
        status=$?
    else
        status=0
    fi
    mv SimulationResults/2000-0 "$out"
    echo "$(date +%H:%M) $copy $out finished (exit $status, $(ls "$out"/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
}

if tasklist | grep -qi "FluteSim"; then
    echo "Another batch is still running (see tasklist); start this script once it has finished."
    exit 1
fi

echo "$(date +%H:%M) run_avoidance_handoff.sh started" >> "$L"
R12="-rates 12 -stations 2"
R8="-rates 8"
A8H="-approach 8 -detourFix 1 -handoffFix 1"
run_batch FluteSimA SimulationResults/full_r12s2_a8df_handoff run_full_r12s2_a8df_handoff $R12 $A8H &
run_batch FluteSimB SimulationResults/full_r12s2_a8lr_handoff run_full_r12s2_a8lr_handoff $R12 $A8H -avoidTrigger 10 &
run_batch FluteSimD SimulationResults/full_r8_a8lr_handoff run_full_r8_a8lr_handoff $R8 $A8H -avoidTrigger 10 &
run_batch FluteSimC SimulationResults/full_r12s2_a8lr_published run_full_r12s2_a8lr_published $R12 -approach 8 -detourFix 1 -avoidTrigger 10 &
wait
echo "$(date +%H:%M) hand-off avoidance tests all done" >> "$L"
