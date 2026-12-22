#!/usr/bin/env python3
"""status.py [--watch] : every run at a glance. Is it alive, what is it doing, how much has it spent."""
import json, os, subprocess, sys, time
from pathlib import Path
R = Path(__file__).resolve().parent.parent


def last_action(n):
    """The most recent thing the model did, from the tail of its stream."""
    p = R/"logs"/n/"stream.jsonl"
    try:
        with open(p, "rb") as f:
            f.seek(max(0, p.stat().st_size - 200_000))
            lines = f.read().decode("utf8", "ignore").splitlines()[1:]
    except OSError:
        return ""
    for line in reversed(lines):
        try: o = json.loads(line)
        except ValueError: continue
        if o.get("type") != "assistant": continue
        for c in reversed(o["message"].get("content", [])):
            if c.get("type") == "tool_use":
                i = c.get("input", {})
                what = i.get("description") or i.get("file_path") or i.get("command") or i.get("query") or i.get("pattern") or ""
                return f"{c['name']}: {str(what)}".replace("\n", " ")
            if c.get("type") == "text" and c["text"].strip():
                return c["text"].strip().replace("\n", " ")
    return ""


def show():
    rows = []
    for f in sorted((R/"logs").glob("*/fuel.json")):
        n = f.parent.name
        try: s = json.loads(f.read_text())
        except ValueError: continue
        alive = subprocess.run(["systemctl", "--user", "is-active", "--quiet", "leftokens-" + n.replace("@", "-")]).returncode == 0
        stream = f.parent/"stream.jsonl"
        quiet = (time.time() - stream.stat().st_mtime) / 60 if stream.exists() else 0
        if (f.parent/"summary.json").exists() and not alive:
            state = "finished"
            note = json.loads((f.parent/"summary.json").read_text()).get("critic", "")
        elif alive:
            state = "reviewing" if s["phase"] == "critic" else s["phase"][:10]
            note = last_action(n)
            if quiet > 20: note = f"(quiet for {quiet:.0f} min) {note}"
        else:
            by_hand = (f.parent/"stopped").exists()
            state = "stopped" if by_hand else "STOPPED"
            when = f"{quiet:.0f} min" if quiet < 120 else f"{quiet/60:.0f} h" if quiet < 2880 else f"{quiet/1440:.0f} days"
            note = f"{'stopped by you' if by_hand else 'interrupted'} {when} ago. Carry on with: ./leftokens resume {n}"
        allot = s.get("allot") or 1
        tenths = min(10, int(10 * s["spent"] / allot))
        bar = "#" * tenths + "." * (10 - tenths)
        rows.append(f"{n:<14} {state:<10} [{bar}] ${s['spent']:>6.2f} of ${allot:<6.2f} {s['mins']:>5.0f} min  {note[:72]}")
    print(time.strftime("%H:%M:%S") + ("" if rows else "  No runs yet. Start one: ./leftokens run missing-tool --usd 5"))
    if rows: print("\n".join(rows))


if "--watch" in sys.argv:
    try:
        while True:
            os.system("clear")
            show()
            time.sleep(10)
    except KeyboardInterrupt:
        pass
else:
    show()
