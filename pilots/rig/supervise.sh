#!/usr/bin/env bash
# supervise.sh <name>... : keep each pilot going until it has a summary.json. At most four at once; resumes one that died, up to 4 times.
cd "$(dirname "$0")/.." || exit 1
declare -A tries
while :; do
  left=0
  for n in "$@"; do
    [ -f "logs/$n/summary.json" ] && continue
    left=$((left+1))
    systemctl --user is-active --quiet "leftokens-$n" && continue
    [ "$(systemctl --user list-units 'leftokens-*' --state=active --no-legend | grep -vc supervise)" -ge 4 ] && continue
    t=${tries[$n]:-0}; [ "$t" -ge 4 ] && { left=$((left-1)); continue; }
    tries[$n]=$((t+1)); systemctl --user reset-failed "leftokens-$n" 2>/dev/null
    echo "$(date +%T) start $n (try $((t+1)))" >> logs/supervise.txt
    if [ -f "logs/$n/fuel.json" ]; then bash rig/launch.sh "$n" resume; else bash rig/launch.sh "$n"; fi
    sleep 15
  done
  [ "$left" -eq 0 ] && { echo "$(date +%T) all done" >> logs/supervise.txt; exit 0; }
  sleep 45
done
