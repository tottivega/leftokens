#!/usr/bin/env python3
"""PostToolUse hook: tell the model its real spend each time it crosses another 10%, and warn it before the end."""
import json, os, sys
sys.stdin.read()
f = os.environ["LEFTOKENS_STATE"]
try: s = json.load(open(f))
except Exception: sys.exit(0)
step = int(10 * s["spent"] / s["cap"]); mark = f + ".mark"
last = int(open(mark).read()) if os.path.exists(mark) else -1
if step > last:
    open(mark, "w").write(str(step))
    msg = (f"[fuel gauge] ${s['spent']:.2f} of ${s['cap']:.2f} spent ({100*s['spent']/s['cap']:.0f}%), "
           f"{s['out']:,} tokens written, {s['mins']:.0f} min elapsed. ")
    if s.get("phase") == "critic":
        msg += "Make sure CRITIC.md exists and says what you know so far."
    elif step >= 9:
        msg += ("You will be cut off very soon, without warning. Start nothing new. Make sure what is on disk works as it "
                "stands, that every file REPORT.md mentions exists, and that REPORT.md says truthfully what is unfinished.")
    elif step >= 8:
        msg += ("You are near the end. Finish what is in hand and choose only steps you can complete and check with what is "
                "left. Something half-built is worth less than the smaller thing that works. Keep REPORT.md current.")
    else:
        msg += "Compare with LEDGER.md and re-plan if you are off. Keep REPORT.md current."
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": msg}}))
