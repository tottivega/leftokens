#!/usr/bin/env bash
# launch.sh <name> [resume] : run one pilot as a capped systemd user service, outside whatever app started it.
cd "$(dirname "$0")/.." || exit 1; n=$1; shift
mem=3G
seed=(); [ -d "runs/$n/project" ] && seed=(-E LEFTOKENS_SEEDED=1)
systemd-run --user --quiet --collect --unit="leftokens-$n" -p MemoryMax=$mem -p OOMPolicy=continue -p MemorySwapMax=256M -p CPUQuota=200% \
  -p WorkingDirectory="$PWD" -p StandardOutput=append:"$PWD/logs/$n.unit.txt" -p StandardError=append:"$PWD/logs/$n.unit.txt" \
  -E PATH="$PATH" -E HOME="$HOME" "${seed[@]}" python3 rig/run.py "$n" "${MODEL:-claude-opus-5-6}" "${USD:-15}" "$@"
