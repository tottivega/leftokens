#!/usr/bin/env bash
# Exits (waking whoever started it) when a pilot finishes, a pilot dies, everything stops, or 45 minutes pass.
cd "$(dirname "$0")/.." || exit 1
s0=$(ls logs/*/summary.json 2>/dev/null | wc -l); l0=$(wc -l < logs/supervise.txt); t0=$(date +%s)
while sleep 30; do
  s=$(ls logs/*/summary.json 2>/dev/null | wc -l); l=$(wc -l < logs/supervise.txt)
  [ "$s" -gt "$s0" ] && { echo "a pilot finished"; break; }
  [ "$l" -gt "$l0" ] && { echo "supervisor event: $(tail -1 logs/supervise.txt)"; break; }
  systemctl --user is-active --quiet leftokens-supervise || { echo "supervisor stopped"; break; }
  [ $(( $(date +%s) - t0 )) -gt 2700 ] && { echo "45 minute check-in"; break; }
done
date +%T; ls logs/*/summary.json; for f in logs/*/fuel.json; do echo "$f $(cut -c1-70 $f)"; done
