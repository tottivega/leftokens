#!/usr/bin/env bash
# autoresume.sh on|off : a systemd user timer that, every two minutes, carries on any run that stopped before finishing.
# It survives reboots (with lingering enabled). A run that keeps dying is given up on after 5 tries.
here="$(cd "$(dirname "$0")/.." && pwd)"
d="$HOME/.config/systemd/user"
case "$1" in
  on)
    mkdir -p "$d"
    cat > "$d/leftokens-autoresume.service" <<E
[Unit]
Description=leftokens: carry on interrupted runs
[Service]
Type=oneshot
Environment=PATH=$PATH
ExecStart=/usr/bin/env bash $here/rig/autoresume.sh tick
E
    cat > "$d/leftokens-autoresume.timer" <<E
[Unit]
Description=leftokens: check for interrupted runs
[Timer]
OnBootSec=90
OnUnitActiveSec=120
[Install]
WantedBy=timers.target
E
    systemctl --user daemon-reload
    systemctl --user enable --now leftokens-autoresume.timer
    echo "On. Interrupted runs carry on by themselves, at most four at a time."
    ;;
  off)
    systemctl --user disable --now leftokens-autoresume.timer 2>/dev/null
    echo "Off."
    ;;
  tick)
    cd "$here" || exit 1
    for f in logs/*/fuel.json; do
      [ -f "$f" ] || continue
      n=$(basename "$(dirname "$f")")
      [ -f "logs/$n/summary.json" ] && continue
      systemctl --user is-active --quiet "leftokens-${n//@/-}" && continue
      [ -f "logs/$n/stopped" ] && continue
      running=$(systemctl --user list-units 'leftokens-*.service' --state=active --no-legend | grep -vc -e autoresume -e supervise)
      [ "$running" -ge "${LEFTOKENS_MAX:-4}" ] && break
      tries=$(cat "logs/$n/tries" 2>/dev/null || echo 0)
      [ "$tries" -ge 5 ] && continue
      echo $((tries + 1)) > "logs/$n/tries"
      echo "$(date '+%F %T') resume $n (try $((tries + 1)))" >> logs/autoresume.txt
      ./leftokens resume "$n"
    done
    ;;
  *)
    if systemctl --user is-active --quiet leftokens-autoresume.timer; then echo "Auto-resume is on."; else echo "Auto-resume is off. Turn it on with: ./leftokens autoresume on"; fi
    ;;
esac
