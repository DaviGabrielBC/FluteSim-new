#!/bin/bash
# Resumes round 2 and the ablation after the PC was shut down (run it from Git Bash; nothing needs rebuilding).
# For every batch: a finished result folder is skipped; a batch left half done in SimulationResults/2000-0 keeps its
# complete runs, drops the files of the run that was interrupted, and continues from it with -startIndex; a batch
# never started starts from run 0. Same settings as run_full_fix2.sh and run_ablation_C.sh.
# Progress: Builds/full_runs.log. Start it with:  cd <FluteSim>/Builds && nohup bash ./resume_round2.sh > /dev/null 2>&1 &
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
        # files of the interrupted run (index = number of complete runs, since runs go 0, 1, 2, ...)
        rm -rf "SimulationResults/2000-0/2000-$start"
        find SimulationResults/2000-0 -maxdepth 1 -type f \( -name "*-$start.txt" -o -name "*-$start.csv" -o -name "*-$start-drone *" \) -delete
    fi
    if [ "$start" -lt 10 ]; then
        echo "$(date +%H:%M) $copy $out resumed at run $start" >> "$L"
        timeout 14400 ./$copy.exe -batchmode -nographics -logFile ${log}_from$start.log -executions 10 -startIndex $start "$@" > /dev/null 2>&1
        status=$?
    else
        status=0
    fi
    mv SimulationResults/2000-0 "$out"
    echo "$(date +%H:%M) $copy $out finished (exit $status, $(ls "$out"/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
}

round2_copy() {
    copy=$1; approach=$2; shift 2
    run_batch $copy SimulationResults/full_r8_a${approach}_fix2 run_full_r8_a${approach}_fix2 \
        -rates 8 -approach $approach -handoffFix 1 -holdFix 1 "$@"
    run_batch $copy SimulationResults/full_r12s2_a${approach}_fix2 run_full_r12s2_a${approach}_fix2 \
        -rates 12 -stations 2 -approach $approach -handoffFix 1 -holdFix 1 "$@"
}

echo "$(date +%H:%M) resume_round2.sh started" >> "$L"
round2_copy FluteSimA 8 -detourFix 1 &
round2_copy FluteSimB 4 &
round2_copy FluteSimTest2 0 &
run_batch FluteSimC SimulationResults/full_r8_a8_detourfix run_full_r8_a8_detourfix \
    -rates 8 -approach 8 -handoffFix 1 -detourFix 1 &
wait
echo "$(date +%H:%M) round 2 all done" >> "$L"
