#!/bin/bash
# Disturbance tests, second round: same as run_disturbance_tests.sh, plus -speedAwareSequencing 1 (the station orders
# landings and takeoffs by predicted arrival / boundary-crossing time, so that a fast drone cleared after a slow one
# does not catch it above the pad or at the area boundary). 12/min, 2 stations, 10 runs x 2800 s each.
#   FluteSimD: a0_dist2     FluteSimA: a8_dist2     FluteSimB: a8lr_dist2     FluteSimTest2: a4_dist2
#   FluteSimC: a0_struct_seq (no disturbances; checks that the sequencing changes nothing with equal speeds)
# The script first rebuilds FluteSimA, FluteSimB, FluteSimTest2 and FluteSimC with the current code (FluteSimD is
# already built). Finished batches are skipped and a batch left half done continues from the interrupted run, so the
# script can simply be started again. Progress: Builds/full_runs.log.
# Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_disturbance_tests2.sh > /dev/null 2>&1 &
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"
MARK=.sequencing_build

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

echo "$(date +%H:%M) run_disturbance_tests2.sh started" >> "$L"
touch "$B/FluteSimD/$MARK"
cd "$B/.."
P="$(pwd -W 2>/dev/null || pwd)"
for copy in FluteSimA FluteSimB FluteSimTest2 FluteSimC; do
    [ -f "$B/$copy/$MARK" ] && continue
    "/c/Program Files/Unity/Hub/Editor/2022.3.22f1/Editor/Unity.exe" -batchmode -quit -projectPath "$P" \
        -executeMethod HeadlessBuild.Build -buildName $copy -logFile build-$copy-seq.log
    status=$?
    errors=$(grep -c 'error CS' build-$copy-seq.log)
    echo "$(date +%H:%M) rebuilt $copy with speed-aware sequencing (exit $status, $errors compile errors)" >> "$L"
    [ "$status" -eq 0 ] && [ "$errors" -eq 0 ] && touch "$B/$copy/$MARK"
done

S="-rates 12 -stations 2 -handoffFix 1 -holdFix 1 -nearestStation 1 -splitAltitudes 1 -speedAwareSequencing 1"
D="-speedSpread 0.2 -navError 3"
[ -f "$B/FluteSimD/$MARK" ] && run_batch FluteSimD SimulationResults/full_r12s2_a0_dist2 run_full_r12s2_a0_dist2 $S $D -approach 0 &
[ -f "$B/FluteSimA/$MARK" ] && run_batch FluteSimA SimulationResults/full_r12s2_a8_dist2 run_full_r12s2_a8_dist2 $S $D -approach 8 -detourFix 1 &
[ -f "$B/FluteSimB/$MARK" ] && run_batch FluteSimB SimulationResults/full_r12s2_a8lr_dist2 run_full_r12s2_a8lr_dist2 $S $D -approach 8 -detourFix 1 -avoidTrigger 10 &
[ -f "$B/FluteSimTest2/$MARK" ] && run_batch FluteSimTest2 SimulationResults/full_r12s2_a4_dist2 run_full_r12s2_a4_dist2 $S $D -approach 4 &
[ -f "$B/FluteSimC/$MARK" ] && run_batch FluteSimC SimulationResults/full_r12s2_a0_struct_seq run_full_r12s2_a0_struct_seq $S -approach 0 &
wait
echo "$(date +%H:%M) disturbance tests 2 all done" >> "$L"
