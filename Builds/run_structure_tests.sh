#!/bin/bash
# Airspace-structure tests at 12/min with 2 stations (10 runs x 2800 s each), all with -handoffFix 1 -holdFix 1
# (plus -detourFix 1 for approach 8), compared with round 2's full_r12s2_a<N>_fix2 batches:
#   FluteSimD: approach 0 with -nearestStation 1 -splitAltitudes 1, then approach 8 with both switches
#   FluteSimC: after its ablation batch ends, rebuilt with the current code, then approach 0 with -nearestStation 1
#              only, then approach 0 with -splitAltitudes 1 only (to separate the two switches)
# Batches already finished are skipped, and a batch left half done (e.g., PC shut down) continues from the run that
# was interrupted, so this script can simply be started again. Progress: Builds/full_runs.log.
# Start it from Git Bash:  cd <FluteSim>/Builds && nohup bash ./run_structure_tests.sh > /dev/null 2>&1 &
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"

# run_batch <copy> <result folder> <log name> <arguments...>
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

COMMON="-rates 12 -stations 2 -handoffFix 1 -holdFix 1"

copy_D() {
    run_batch FluteSimD SimulationResults/full_r12s2_a0_struct run_full_r12s2_a0_struct $COMMON -approach 0 \
        -nearestStation 1 -splitAltitudes 1
    run_batch FluteSimD SimulationResults/full_r12s2_a8_struct run_full_r12s2_a8_struct $COMMON -approach 8 -detourFix 1 \
        -nearestStation 1 -splitAltitudes 1
}

copy_C() {
    # wait for the ablation batch (resume_round2.sh), then rebuild FluteSimC with the structure switches
    until [ -d "$B/FluteSimC/SimulationResults/full_r8_a8_detourfix" ] && ! tasklist | grep -qi "FluteSimC.exe"; do sleep 60; done
    if [ ! -f "$B/FluteSimC/.structure_build" ]; then
        until ! tasklist | grep -qi "^Unity.exe"; do sleep 30; done
        cd "$B/.."
        "/c/Program Files/Unity/Hub/Editor/2022.3.22f1/Editor/Unity.exe" -batchmode -quit -projectPath "$(pwd -W 2>/dev/null || pwd)" \
            -executeMethod HeadlessBuild.Build -buildName FluteSimC -logFile build-C.log
        status=$?
        errors=$(grep -c 'error CS' build-C.log)
        echo "$(date +%H:%M) rebuilt FluteSimC with the structure switches (exit $status, $errors compile errors)" >> "$L"
        [ "$errors" -eq 0 ] && touch "$B/FluteSimC/.structure_build" || return
    fi
    run_batch FluteSimC SimulationResults/full_r12s2_a0_nearest run_full_r12s2_a0_nearest $COMMON -approach 0 -nearestStation 1
    run_batch FluteSimC SimulationResults/full_r12s2_a0_split run_full_r12s2_a0_split $COMMON -approach 0 -splitAltitudes 1
}

echo "$(date +%H:%M) run_structure_tests.sh started" >> "$L"
copy_D &
copy_C &
wait
echo "$(date +%H:%M) structure tests all done" >> "$L"
