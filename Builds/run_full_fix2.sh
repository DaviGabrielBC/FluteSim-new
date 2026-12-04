#!/bin/bash
# Second round of full batches. Builds the three copies right away into Builds/next/ (freezing the code as it is now),
# waits for the first round (run_full_handoffFix.sh) to finish, copies the new builds over the old ones (results are
# kept), then each copy runs one approach, first 8/min with 1 station, then 12/min with 2 stations (10 runs x 2800 s
# each, same settings as before). Every run has -handoffFix 1 -holdFix 1; approach 8 also has -detourFix 1.
# Results: Builds/<copy>/SimulationResults/full_r8_a<N>_fix2 and full_r12s2_a<N>_fix2. Progress: Builds/full_runs.log
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"
cd "$B/.."
P="$(pwd -W 2>/dev/null || pwd)"
for copy in FluteSimA FluteSimB FluteSimTest2; do
    "/c/Program Files/Unity/Hub/Editor/2022.3.22f1/Editor/Unity.exe" -batchmode -quit -projectPath "$P" \
        -executeMethod HeadlessBuild.Build -buildName $copy -buildFolder Builds/next/$copy -logFile build-next-$copy.log
    echo "$(date +%H:%M) round 2: built Builds/next/$copy (exit $?, $(grep -c 'error CS' build-next-$copy.log) compile errors)" >> "$L"
done
until grep -qE "^[0-9]{2}:[0-9]{2} all done$" "$L"; do sleep 60; done   # the line round 1 writes at its end
for copy in FluteSimA FluteSimB FluteSimTest2; do
    cp -r "$B/next/$copy/." "$B/$copy/"
done
echo "$(date +%H:%M) round 2: new builds copied over FluteSimA, FluteSimB, FluteSimTest2" >> "$L"
run_copy() {
    copy=$1; approach=$2; extra=$3
    cd "$B/$copy" || return
    for setup in "r8:-rates 8" "r12s2:-rates 12 -stations 2"; do
        name=${setup%%:*}; args=${setup#*:}
        out=SimulationResults/full_${name}_a${approach}_fix2
        if [ -d "$out" ]; then echo "$(date +%H:%M) $copy $out exists, skipped" >> "$L"; continue; fi
        rm -rf SimulationResults/2000-0
        echo "$(date +%H:%M) $copy approach $approach $name (fix2) started" >> "$L"
        timeout 14400 ./$copy.exe -batchmode -nographics -logFile run_full_${name}_a${approach}_fix2.log $args \
            -approach $approach -executions 10 -startIndex 0 -handoffFix 1 -holdFix 1 $extra > /dev/null 2>&1
        status=$?
        mv SimulationResults/2000-0 "$out"
        echo "$(date +%H:%M) $copy approach $approach $name (fix2) finished (exit $status, $(ls "$out"/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
    done
}
run_copy FluteSimA 8 "-detourFix 1" &
run_copy FluteSimB 4 "" &
run_copy FluteSimTest2 0 "" &
wait
echo "$(date +%H:%M) round 2 all done" >> "$L"
