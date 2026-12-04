#!/bin/bash
# PLANNED, NOT YET RUN. Head-to-head with the articles under the same conditions: the original configuration
# (every drone cruises at 30 m, as in Edge4Drone and the original code; no -splitAltitudes), changing only the
# routing (-nearestStation 1). ("Same height" in the request meant "on equal footing", not the altitude.)
# 12/min with 2 stations (the original high-demand scenario), 10 runs x 2800 s each. Compare with
# scenario2_r12_min0 (approach 4, original code), scenario2_r12_approach0_fix2 / _nearest, and the other 12/min folders.
#   FluteSimA: approach 4, original station code + nearest station (only the routing changes)
#   FluteSimB: approach 0, original station code + nearest station
#   FluteSimC: approach 4, station fixes (-handoffFix -holdFix) + nearest station
#   FluteSimD: approach 8 (-detourFix), station fixes + nearest station
#   FluteSimTest2: approach 8 last resort (-detourFix -avoidTrigger 10), station fixes + nearest station
# Then, on FluteSimC after its batch (another ~2.6 h, ~5.2 h in all), a separate control for the disturbance tests:
#   approach 4 with round 3's setup but no disturbances (station fixes, nearest station, altitude layers, speed-aware
#   sequencing; no -speedSpread / -navError) -> full_r12s2_a4_struct_seq, the baseline for full_r12s2_a4_dist3
#   (like full_r12s2_a0_struct_seq for approach 0). Not part of the head-to-head comparison.
# All copies already have every switch built in. Finished batches are skipped and a batch left half done continues
# from the interrupted run. Progress: Builds/full_runs.log.
# Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_same_height_tests.sh > /dev/null 2>&1 &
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

echo "$(date +%H:%M) run_same_height_tests.sh started" >> "$L"
R="-rates 12 -stations 2 -nearestStation 1"
F="-handoffFix 1 -holdFix 1"
run_batch FluteSimA SimulationResults/full_r12s2_a4_nearest_orig run_full_r12s2_a4_nearest_orig $R -approach 4 &
run_batch FluteSimB SimulationResults/full_r12s2_a0_nearest_orig run_full_r12s2_a0_nearest_orig $R -approach 0 &
S="-rates 12 -stations 2 -handoffFix 1 -holdFix 1 -nearestStation 1 -splitAltitudes 1 -speedAwareSequencing 1"
{ run_batch FluteSimC SimulationResults/full_r12s2_a4_nearest_fix run_full_r12s2_a4_nearest_fix $R $F -approach 4
  run_batch FluteSimC SimulationResults/full_r12s2_a4_struct_seq run_full_r12s2_a4_struct_seq $S -approach 4; } &
run_batch FluteSimD SimulationResults/full_r12s2_a8_nearest_fix run_full_r12s2_a8_nearest_fix $R $F -approach 8 -detourFix 1 &
run_batch FluteSimTest2 SimulationResults/full_r12s2_a8lr_nearest_fix run_full_r12s2_a8lr_nearest_fix $R $F -approach 8 -detourFix 1 -avoidTrigger 10 &
wait
echo "$(date +%H:%M) same-height tests all done" >> "$L"
