#!/bin/bash
# Diagnostic: traced short runs of the round-2 disturbance setup (speed spread + navigation error + speed-aware
# sequencing), to see why outbound drones still collide near the station-area boundary (170-230 m).
#   FluteSimD: approach 0, runs 0-2      FluteSimC: approach 4, runs 0-2      (1,400 s each, traced every 0.5 s)
# Results: Builds/<copy>/SimulationResults/trace_boundary_a0 / trace_boundary_a4. Progress: Builds/full_runs.log
cd "$(dirname "$0")"
B="$(pwd)"
L="$B/full_runs.log"
S="-rates 12 -stations 2 -handoffFix 1 -holdFix 1 -nearestStation 1 -splitAltitudes 1 -speedAwareSequencing 1 -speedSpread 0.2 -navError 3"
trace() {
    copy=$1; name=$2; shift 2
    cd "$B/$copy" || return
    [ -d "SimulationResults/$name" ] && return
    rm -rf SimulationResults/2000-0 SimulationResults/trace-*.csv
    echo "$(date +%H:%M) $copy $name started" >> "$L"
    timeout 5400 ./$copy.exe -batchmode -nographics -logFile run_$name.log -executions 3 -startIndex 0 \
        -minStable 0 -maxStable 1400 -trace 1 $S "$@" > /dev/null 2>&1
    mv SimulationResults/2000-0 SimulationResults/$name
    mv SimulationResults/trace-*.csv SimulationResults/$name/ 2>/dev/null
    echo "$(date +%H:%M) $copy $name finished ($(ls SimulationResults/$name/generalSimulationData-*.csv 2>/dev/null | wc -l) runs)" >> "$L"
}
trace FluteSimD trace_boundary_a0 -approach 0 &
trace FluteSimC trace_boundary_a4 -approach 4 &
wait
echo "$(date +%H:%M) boundary trace done" >> "$L"
