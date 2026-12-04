#!/bin/bash
# Ablation on FluteSimC (same code as round 2): approach 8 at 8/min, 1 station, 10 x 2800 s, with -handoffFix 1
# -detourFix 1 but without -holdFix, to separate the effect of the hold fix from the detour fix.
# Waits for run_detourfix_screen.sh to finish. Result: Builds/FluteSimC/SimulationResults/full_r8_a8_detourfix.
# Progress: Builds/full_runs.log
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"
until grep -qE "^[0-9]{2}:[0-9]{2} all done$" "$B/detourfix_runs.log"; do sleep 30; done
cd "$B/FluteSimC"
out=SimulationResults/full_r8_a8_detourfix
rm -rf SimulationResults/2000-0
echo "$(date +%H:%M) FluteSimC approach 8 r8 (handoffFix + detourFix, no holdFix) started" >> "$L"
timeout 14400 ./FluteSimC.exe -batchmode -nographics -logFile run_full_r8_a8_detourfix.log -rates 8 -approach 8 \
    -executions 10 -startIndex 0 -handoffFix 1 -detourFix 1 > /dev/null 2>&1
status=$?
mv SimulationResults/2000-0 "$out"
echo "$(date +%H:%M) FluteSimC approach 8 r8 (handoffFix + detourFix) finished (exit $status, $(ls "$out"/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
