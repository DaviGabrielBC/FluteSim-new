#!/bin/bash
# Full batches with the hand-off fix: each copy runs one approach, first 8/min with 1 station, then 12/min with
# 2 stations (10 runs x 2800 s each, same settings as the earlier full batches plus -handoffFix 1).
# Results: Builds/<copy>/SimulationResults/full_r8_a<N>_fix and full_r12s2_a<N>_fix. Progress: Builds/full_runs.log
cd "$(dirname "$0")"
B="$(pwd)"
run_copy() {
    copy=$1; approach=$2
    cd "$B/$copy" || return
    for setup in "r8:-rates 8" "r12s2:-rates 12 -stations 2"; do
        name=${setup%%:*}; args=${setup#*:}
        out=SimulationResults/full_${name}_a${approach}_fix
        if [ -d "$out" ]; then echo "$(date +%H:%M) $copy $out exists, skipped" >> "$B/full_runs.log"; continue; fi
        rm -rf SimulationResults/2000-0
        echo "$(date +%H:%M) $copy approach $approach $name started" >> "$B/full_runs.log"
        timeout 14400 ./$copy.exe -batchmode -nographics -logFile run_full_${name}_a${approach}.log $args \
            -approach $approach -executions 10 -startIndex 0 -handoffFix 1 > /dev/null 2>&1
        status=$?
        mv SimulationResults/2000-0 "$out"
        echo "$(date +%H:%M) $copy approach $approach $name finished (exit $status, $(ls "$out"/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$B/full_runs.log"
    done
}
run_copy FluteSimA 8 &
run_copy FluteSimB 4 &
run_copy FluteSimTest2 0 &
wait
echo "$(date +%H:%M) all done" >> "$B/full_runs.log"
