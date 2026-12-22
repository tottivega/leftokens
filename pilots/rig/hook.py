#!/usr/bin/env python3
"""PostToolUse hook: tell the model its real spend each time it crosses another 10%."""
import json, os, sys
sys.stdin.read()
f = os.environ["LEFTOKENS_STATE"]
try: s = json.load(open(f))
except Exception: sys.exit(0)
step = int(10 * s["spent"] / s["cap"]); mark = f + ".mark"
last = int(open(mark).read()) if os.path.exists(mark) else -1
if step > last:
    open(mark, "w").write(str(step))
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
        f"[fuel gauge] ${s['spent']:.2f} of ${s['cap']:.2f} spent ({100*s['spent']/s['cap']:.0f}%), "
        f"{s['out']:,} tokens written, {s["mins"]:.0f} min elapsed. Compare with LEDGER.md and re-plan if you are off. Keep REPORT.md current."}}))
