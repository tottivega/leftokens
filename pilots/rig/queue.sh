#!/usr/bin/env bash
# queue.sh <name>... : start each pilot when fewer than four are running.
cd "$(dirname "$0")/.." || exit 1
for n in "$@"; do
  while [ "$(systemctl --user list-units 'leftokens-*' --state=active --no-legend | grep -vc queue)" -ge 4 ]; do sleep 30; done
  bash rig/launch.sh "$n"; sleep 20
done
