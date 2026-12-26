#!/usr/bin/env bash
# Evaluate Pulikkoonattu and Shivaram's unchanged `initial` schedule (3.25885887603884 as published) with its own
# unchanged checker at higher rates. Usage: bash initial-root/replay.sh [WORKDIR]
# Needs git and Python 3.10+, standard library only. Each integer run takes about 22 minutes and 400 MB on one core;
# the three runs below go in parallel.
set -euo pipefail
PY=${PYTHON:-python3}
W=${1:-work-initial}; mkdir -p "$W"; W=$(cd "$W" && pwd)
PIN=9754396dc6d710f7cadc609bc8392eee42176cd5   # geekymode/shannon_capacity_graph_c7, "Add initial_325885887603884 certificate"
R="$W/shannon_capacity_graph_c7"
if [ ! -d "$R" ]; then git clone -q https://github.com/geekymode/shannon_capacity_graph_c7.git "$R"; fi
git -C "$R" -c advice.detachedHead=false checkout -q "$PIN"
C="$R/experiments/c7-cascade/initial_325885887603884"
(cd "$C" && sha256sum -c --quiet SHA256SUMS)
echo "== pinned files match their SHA256SUMS"
for r in 3.25885887603884 3.25885887606402 3.25885887606403; do
  mkdir -p "$W/rate-$r"; cp "$C/witness/schedule.json" "$W/rate-$r/schedule.json"; echo "$r" > "$W/rate-$r/rate.txt"
done
run() { local rc=0; (cd "$C/witness" && "$PY" -B -I verify_compass.py "$1" "$W/rate-$2") > "$W/$1-$2.log" 2>&1 || rc=$?; echo "exit $rc" >> "$W/$1-$2.log"; }
run integer 3.25885887603884 & run integer 3.25885887606402 & run integer 3.25885887606403 & wait
run decimal 3.25885887606402
for f in "$W"/integer-*.log "$W"/decimal-*.log; do echo "== $(basename "$f")"; grep -E "Excess|weight|PASS|exit" "$f"; done
grep -q "PASS strict lower endpoint 3.25885887606402" "$W/integer-3.25885887606402.log"
grep -q "PASS cell-box projections and decimal arithmetic" "$W/decimal-3.25885887606402.log"
if grep -q "^PASS" "$W/integer-3.25885887606403.log"; then echo "control unexpectedly passed"; exit 1; fi
echo "== 3.25885887606402 passes both checkers; 3.25885887606403 fails the integer checker"
