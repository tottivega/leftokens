#!/usr/bin/env bash
# launch.sh <name> [resume] : run one commission as a capped systemd user service, outside whatever app started it.
# Usually called through ../leftokens. USD = allotment at list prices (default 15), MODEL = model id, MEM = memory cap (default 3G).
cd "$(dirname "$0")/.." || exit 1
n=$1
shift
for t in claude bwrap node uv python3 systemd-run; do
  if ! command -v "$t" >/dev/null; then
    echo "Missing: $t. Run ./leftokens doctor" >&2
    exit 2
  fi
done
if [ "$1" != resume ] && [ "$1" != fix ]; then
  python3 rig/preflight.py "$n" "${MODEL:-claude-opus-5-6}" || exit 2
fi
if ! LEFTOKENS_WS="$(mktemp -d)" rig/bin/box 'true' 2>/dev/null; then
  echo "The sandbox does not start on this machine, so nothing would work. Run ./leftokens doctor" >&2
  exit 2
fi
u="leftokens-${n//@/-}"
if systemctl --user is-active --quiet "$u"; then
  echo "$n is already running. See: ./leftokens status" >&2
  exit 2
fi
if [ "$1" = resume ] || [ "$1" = fix ]; then
  if [ ! -f "logs/$n/fuel.json" ]; then
    echo "Nothing to resume for $n." >&2
    exit 2
  fi
elif [ -e "logs/$n" ]; then
  echo "$n has run before. Resume it (./leftokens resume $n) or use a new name, like $n@2." >&2
  exit 2
fi
if [ "$1" != fix ] && python3 -c "import sys; sys.exit(0 if float(sys.argv[1]) < 2 else 1)" "${USD:-15}"; then
  echo "\$${USD} is too little to make and review anything. Use at least --usd 2." >&2
  exit 2
fi
mkdir -p logs runs
systemctl --user reset-failed "$u" 2>/dev/null
seed=()
if [ -d "runs/$n/project" ]; then seed=(-E LEFTOKENS_SEEDED=1); fi
systemd-run --user --quiet --collect --unit="$u" -p MemoryMax="${MEM:-3G}" -p OOMPolicy=continue -p MemorySwapMax=256M -p CPUQuota=200% \
  -p WorkingDirectory="$PWD" -p StandardOutput=append:"$PWD/logs/$n.unit.txt" -p StandardError=append:"$PWD/logs/$n.unit.txt" \
  -E PATH="$PATH" -E HOME="$HOME" "${seed[@]}" python3 rig/run.py "$n" "${MODEL:-claude-opus-5-6}" "${USD:-15}" "$@" || exit 1
echo "Started $n with \$$(printf '%g' "${USD:-15}"). It runs in the background. Check on it with: ./leftokens status"
