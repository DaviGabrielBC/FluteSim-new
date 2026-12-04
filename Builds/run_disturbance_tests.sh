#!/bin/bash
# Disturbance tests at 12/min with 2 stations (10 runs x 2800 s each). Every batch has the station fixes and the
# airspace structure (-handoffFix 1 -holdFix 1 -nearestStation 1 -splitAltitudes 1). "dist" batches add the
# disturbances: a mixed fleet (-speedSpread 0.2: cruise speeds 16-24 m/s) and a GPS-like navigation error
# (-navError 3: 3 m standard deviation per axis, drifting over about a minute). Approach 8 always has -detourFix 1;
# "a8lr" is the last-resort variant (-avoidTrigger 10: detour only when the predicted pass is under 10 m).
#   FluteSimD: a0_dist      FluteSimA: a8_dist      FluteSimB: a8lr_dist
#   FluteSimC: a8lr_struct (no disturbances)        FluteSimTest2: a4_dist
# Compare with FluteSimD's full_r12s2_a0_struct and full_r12s2_a8_struct (same structure, no disturbances).
# The script first rebuilds FluteSimA, FluteSimB, FluteSimTest2 and FluteSimC with the current code (FluteSimD is
# already built). Finished batches are skipped and a batch left half done continues from the interrupted run, so the
# script can simply be started again. Progress: Builds/full_runs.log.
# Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_disturbance_tests.sh > /dev/null 2>&1 &
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"
MARK=.disturbance_build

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

echo "$(date +%H:%M) run_disturbance_tests.sh started" >> "$L"
touch "$B/FluteSimD/$MARK"
cd "$B/.."
P="$(pwd -W 2>/dev/null || pwd)"
for copy in FluteSimA FluteSimB FluteSimTest2 FluteSimC; do
    [ -f "$B/$copy/$MARK" ] && continue
    "/c/Program Files/Unity/Hub/Editor/2022.3.22f1/Editor/Unity.exe" -batchmode -quit -projectPath "$P" \
        -executeMethod HeadlessBuild.Build -buildName $copy -logFile build-$copy-dist.log
    status=$?
    errors=$(grep -c 'error CS' build-$copy-dist.log)
    echo "$(date +%H:%M) rebuilt $copy for the disturbance tests (exit $status, $errors compile errors)" >> "$L"
    [ "$status" -eq 0 ] && [ "$errors" -eq 0 ] && touch "$B/$copy/$MARK"
done

S="-rates 12 -stations 2 -handoffFix 1 -holdFix 1 -nearestStation 1 -splitAltitudes 1"
D="-speedSpread 0.2 -navError 3"
[ -f "$B/FluteSimD/$MARK" ] && run_batch FluteSimD SimulationResults/full_r12s2_a0_dist run_full_r12s2_a0_dist $S $D -approach 0 &
[ -f "$B/FluteSimA/$MARK" ] && run_batch FluteSimA SimulationResults/full_r12s2_a8_dist run_full_r12s2_a8_dist $S $D -approach 8 -detourFix 1 &
[ -f "$B/FluteSimB/$MARK" ] && run_batch FluteSimB SimulationResults/full_r12s2_a8lr_dist run_full_r12s2_a8lr_dist $S $D -approach 8 -detourFix 1 -avoidTrigger 10 &
[ -f "$B/FluteSimC/$MARK" ] && run_batch FluteSimC SimulationResults/full_r12s2_a8lr_struct run_full_r12s2_a8lr_struct $S -approach 8 -detourFix 1 -avoidTrigger 10 &
[ -f "$B/FluteSimTest2/$MARK" ] && run_batch FluteSimTest2 SimulationResults/full_r12s2_a4_dist run_full_r12s2_a4_dist $S $D -approach 4 &
wait
echo "$(date +%H:%M) disturbance tests all done" >> "$L"
