#!/bin/bash
# Avoidance policy alone, in the published setup: original station code, random station, single 30 m cruise altitude
# (no -handoffFix, -holdFix, -nearestStation, -splitAltitudes, -speedAwareSequencing). Only the drones' avoidance
# changes, so these compare directly with the published approach 4 (scenario1_r8_min0, scenario2_r12_min0) and
# approach 0 (scenario1_r8_approach0_min0). 10 runs x 2800 s each, about 2.6 h with all five copies in parallel.
#   FluteSimA: 12/min, 2 stations, approach 0 (no avoidance; the published-setup baseline that was missing)
#   FluteSimB: 12/min, 2 stations, approach 8 + detour fix (corrected SingleDrone)
#   FluteSimC: 12/min, 2 stations, approach 8 + detour fix, last resort (-avoidTrigger 10)
#   FluteSimD: 8/min, 1 station, approach 8 + detour fix
#   FluteSimTest2: 8/min, 1 station, approach 8 + detour fix, last resort
# Finished batches are skipped and a batch left half done continues from the interrupted run. Progress:
# Builds/full_runs.log. Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_avoidance_only.sh > /dev/null 2>&1 &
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

echo "$(date +%H:%M) run_avoidance_only.sh started" >> "$L"
R12="-rates 12 -stations 2"
R8="-rates 8"
A8="-approach 8 -detourFix 1"
run_batch FluteSimA SimulationResults/full_r12s2_a0_published run_full_r12s2_a0_published $R12 -approach 0 &
run_batch FluteSimB SimulationResults/full_r12s2_a8df_published run_full_r12s2_a8df_published $R12 $A8 &
run_batch FluteSimC SimulationResults/full_r12s2_a8lr_published run_full_r12s2_a8lr_published $R12 $A8 -avoidTrigger 10 &
run_batch FluteSimD SimulationResults/full_r8_a8df_published run_full_r8_a8df_published $R8 $A8 &
run_batch FluteSimTest2 SimulationResults/full_r8_a8lr_published run_full_r8_a8lr_published $R8 $A8 -avoidTrigger 10 &
wait
echo "$(date +%H:%M) avoidance-only tests all done" >> "$L"
