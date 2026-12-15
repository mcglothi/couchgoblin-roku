#!/bin/sh
# Runs the fixture-mode build in the simulator and presses remote keys over ECP, then prints the app's debug log.
# Usage: scripts/sim-walk.sh Info Select Lit_s ...   (a bare number waits that many seconds)
cd "$(dirname "$0")/.."
npx bsc --project bsconfig.sim.json >/dev/null || exit 1
log=$(mktemp)
npx brs-cli out/couchgoblin-sim.zip -e >"$log" 2>&1 &
pid=$!
i=0
until curl -sf -o /dev/null http://localhost:8060/query/device-info 2>/dev/null || [ $i -ge 30 ]; do sleep 0.5; i=$((i+1)); done
sleep 4
for k in "$@"; do
  case "$k" in
    *[!0-9.]*) curl -s -o /dev/null -X POST "http://localhost:8060/keypress/$k"; sleep 1.5 ;;
    *) sleep "$k" ;;
  esac
done
sleep 3
kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
grep -vE 'task-sync|^\[sg\] (Calling|Task function)' "$log" | grep -E '^\[|ERROR|EADDR|rror'
command rm -f "$log"
