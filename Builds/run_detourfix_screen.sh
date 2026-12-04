#!/bin/bash
# Rebuilds FluteSimC with the current code, then tests approach 8 with -detourFix 1 on it:
# 1. encounter test (176 two-drone geometries), 2. screening 5 x 700 s at 8/min with all fixes (traced),
# 3. the same without -holdFix. Results: Builds/FluteSimC/SimulationResults/<name>. Progress: Builds/detourfix_runs.log
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/detourfix_runs.log"
cd "$B/.."
echo "$(date +%H:%M) build started" >> "$L"
"/c/Program Files/Unity/Hub/Editor/2022.3.22f1/Editor/Unity.exe" -batchmode -quit -projectPath "$(pwd -W 2>/dev/null || pwd)" \
    -executeMethod HeadlessBuild.Build -buildName FluteSimC -logFile build-C.log
echo "$(date +%H:%M) build finished (exit $?, $(grep -c 'error CS' build-C.log) compile errors)" >> "$L"
cd "$B/FluteSimC"
rm -rf SimulationResults/2000-0
timeout 1800 ./FluteSimC.exe -batchmode -nographics -logFile encounter_a8_detourfix.log -rates 8 -executions 1 -startIndex 0 \
    -stations 0 -minStable 0 -maxStable 36 -approach 8 -encounterTest 1 -detourFix 1 > /dev/null 2>&1
mkdir -p SimulationResults/encounter_a8_detourfix; mv SimulationResults/encounterTest-approach8.csv SimulationResults/encounter_a8_detourfix/ 2>/dev/null
rm -rf SimulationResults/2000-0
echo "$(date +%H:%M) encounter test finished" >> "$L"
screen() {
    name=$1; shift
    rm -rf SimulationResults/2000-0 SimulationResults/trace-*.csv
    echo "$(date +%H:%M) $name started" >> "$L"
    timeout 3600 ./FluteSimC.exe -batchmode -nographics -logFile run_$name.log -rates 8 -approach ${APPROACH:-8} -executions 5 -startIndex 0 \
        -minStable 0 -maxStable 700 "$@" > /dev/null 2>&1
    mv SimulationResults/2000-0 SimulationResults/$name
    mv SimulationResults/trace-*.csv SimulationResults/$name/ 2>/dev/null
    echo "$(date +%H:%M) $name finished ($(ls SimulationResults/$name/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
}
screen screen_a8_allfix_v2 -handoffFix 1 -detourFix 1 -holdFix 1 -trace 1
APPROACH=0 screen screen_a0_holdfix_v2 -handoffFix 1 -holdFix 1 -trace 1
echo "$(date +%H:%M) all done" >> "$L"
