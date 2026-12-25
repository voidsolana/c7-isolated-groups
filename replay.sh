#!/usr/bin/env bash
# Full replay: fetch Champagne's pinned sixty-round release, strip the two isolated groups, run his checkers,
# then build the Lean proof of Theta(C7) > 32588576922069/10^13.  Usage: bash replay.sh [WORKDIR]
# Needs git, Python 3.10+, elan (lake fetches Lean 4.37.1), about 6 GB for Mathlib and 10 minutes.
set -euo pipefail
PY=${PYTHON:-python3}
HERE=$(cd "$(dirname "$0")" && pwd)
W=${1:-work}; mkdir -p "$W"; W=$(cd "$W" && pwd)
PIN=57c1bb18934af4b8b1a687f8e63d58e58edd6140   # tag Champagne2026-9a-sixty
if [ ! -d "$W/c7-matching-9a" ]; then
  git -c core.autocrlf=false clone -q https://github.com/champagnej/c7-matching-9a.git "$W/c7-matching-9a"
fi
git -C "$W/c7-matching-9a" -c advice.detachedHead=false checkout -q "$PIN"
S="$W/c7-matching-9a/sixty"
cd "$W"
echo "== strip the two isolated groups"
"$PY" -I "$HERE/strip.py" "$S/iter.json" strip2.json
"$PY" -I "$HERE/chk_patch.py" "$S/iter_check.py" chk.py
pass() { "$PY" -I -B -S chk.py "$1" "$2" "$3" 60 | grep -q "^PASS [0-9]"; }
echo "== integer checker (sizes read from the seed)"
pass "$S/iter.json" 32588576710968 10000000000000 && echo "control: original passes at 32588576710968/10^13"
if pass "$S/iter.json" 32588576710969 10000000000000; then echo "control FAILED"; exit 1; else echo "control: original fails at 32588576710969/10^13"; fi
pass strip2.json 3255303460620100 1000000000000000 && echo "stripped passes at 3255303460620100/10^15"
if pass strip2.json 3255303460620101 1000000000000000; then echo "unexpected pass"; exit 1; else echo "stripped fails at 3255303460620101/10^15"; fi
echo "== review checker, unchanged"
"$PY" -B "$S/iter15_review_check.py" strip2.json 32553034606201 10000000000000 60 --log review_6201.log | tail -2
"$PY" -B "$S/iter15_review_check.py" strip2.json 32553034606202 10000000000000 60 --log review_6202.log | tail -1 || true
echo "== Lean"
rm -rf lean && cp -r "$S/lean" lean && cd lean
patch -s -p1 < "$HERE/lean/sixty-lean.patch"
cp ../strip2.json .
"$PY" -I "$HERE/pool.py" strip2.json C9a/Pool.lean
"$PY" -B tools/to_lean.py strip2.json q1 C7/Q1Data.lean
lake exe cache get > /dev/null
lake build C7.Q1Bound 2>&1 | grep -E "q1_bound|core_facts|capacity_gt|error|Build completed" -A6 | grep -v "^warning"
