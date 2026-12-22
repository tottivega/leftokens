#!/usr/bin/env python3
"""Pilot runner v2: run.py <name> <model> <allotment usd> [resume | fix]. Throwaway code, not the product.
With "fix", the amount is extra: the maker gets it to act on the critic's review (an experiment, see DESIGN.md).
Maker iterates toward the goal until 90% of the allotment is used; a fresh critic gets the last 10%."""
import json, os, subprocess, sys, time, uuid
from pathlib import Path
R = Path(__file__).resolve().parent.parent
name, model, allot = sys.argv[1], sys.argv[2], float(sys.argv[3]); fix = "fix" in sys.argv[4:]; resume = fix or "resume" in sys.argv[4:]
ws = R/"runs"/name; ws.mkdir(parents=True, exist_ok=resume or bool(os.environ.get("LEFTOKENS_SEEDED")))
log = R/"logs"/name; log.mkdir(parents=True, exist_ok=resume)
state = log/"fuel.json"; t0 = time.time()
prev = json.loads(state.read_text()) if resume else {"spent": 0, "out": 0, "mins": 0, "sid": str(uuid.uuid4())}
sid = prev["sid"]; t0 -= prev["mins"]*60
extra = allot
if fix: allot = prev.get("allot", allot) + extra  # the gauge then shows the run's whole allotment
P = {"claude-fable-5-2": (8, 40, .2, 10, 16), "claude-opus-5-5": (4, 20, .2, 5, 8), "claude-opus-5-6": (4, 20, .2, 5, 8)}[model]
critic_share = max(allot*.1, min(.6, allot*.3))  # a tenth, but never so little that the critic cannot finish
maker = allot - critic_share
def price(u):
    c = u.get("cache_creation") or {}; w1 = c.get("ephemeral_1h_input_tokens", 0)
    w5 = u.get("cache_creation_input_tokens", 0) - w1
    return (u.get("input_tokens", 0)*P[0] + u.get("output_tokens", 0)*P[1]
            + u.get("cache_read_input_tokens", 0)*P[2] + w5*P[3] + w1*P[4]) / 1e6
done = prev["spent"]; out_done = prev["out"]; turns = []; lim = {}; phase = "making"
def save(sp, out):
    tmp = state.with_suffix(".tmp"); tmp.write_text(json.dumps({"spent": round(sp, 3), "allot": allot, "out": out,
        "mins": round((time.time()-t0)/60, 1), "cap": round(maker if phase != "critic" else allot, 2), "phase": phase, "updated": time.strftime("%H:%M:%S"), "sid": sid})); tmp.replace(state)
save(done, out_done)
env = dict(os.environ, LEFTOKENS_WS=str(ws), LEFTOKENS_STATE=str(state), PATH=f"{R}/rig/bin:{os.environ['PATH']}")
env.pop("ANTHROPIC_API_KEY", None)
settings = {"hooks": {"PostToolUse": [{"matcher": "*", "hooks": [{"type": "command", "command": f"python3 {R}/rig/hook.py"}]}]}}
def turn(prompt, session, budget, first):
    global done, out_done, lim
    cmd = ["claude", "-p", "--model", model, "--effort", "high", "--output-format", "stream-json", "--verbose",
           "--include-partial-messages", "--setting-sources", "", "--strict-mcp-config", "--settings", json.dumps(settings),
           "--tools", "Bash,Read,Write,Edit,Glob,Grep,WebSearch,WebFetch", "--permission-mode", "dontAsk",
           "--allowedTools", "Bash(box *)", "Read(./**)", "Edit(./**)", "Write(./**)", "WebSearch", "WebFetch",  # Glob and Grep follow the Read rule; naming them bare lets them search the whole disk
           "--max-budget-usd", f"{allot:.2f}"] + (["--session-id", session] if first else ["--resume", session])
    p = subprocess.Popen(cmd, cwd=ws, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                         stderr=open(log/"stderr.txt", "a"), text=True)
    p.stdin.write(prompt); p.stdin.close()
    est, out, cur, res = 0.0, 0, {}, {}
    with open(log/"stream.jsonl", "a") as f:
        for line in p.stdout:
            try: o = json.loads(line)
            except ValueError: continue
            t = o.get("type")
            if t == "stream_event":
                e = o["event"]
                if e["type"] == "message_start": cur = dict(e["message"]["usage"])
                elif e["type"] == "message_delta":
                    cur.update({k: v for k, v in (e.get("usage") or {}).items() if v is not None})
                    est += price(cur); out += cur.get("output_tokens", 0); save(done+est, out_done+out)
                    if done + est >= budget: res = {"subtype": "cut_at_cap"}; p.terminate(); break
                continue
            f.write(line); f.flush()
            if t == "rate_limit_event": lim = o["rate_limit_info"]
            if t == "result" and (o.get("num_turns") or o.get("subtype") != "success"): res = o
    p.wait(); real = est  # total_cost_usd is cumulative per session on --resume, so the stream is the source of truth
    turns.append({"phase": phase, "est": round(est, 2), "real": round(real, 2), "out": out, "end": res.get("subtype"), "steps": res.get("num_turns")})
    done += real; out_done += out; save(done, out_done); return res
brief = (R/"briefs"/f"{name.split('@')[0]}.md").read_text()
# Personal details stay out of the briefs: <<tokens>> are filled from the private me/ folder that rummage.py writes.
ME = R.parent/"me"
def _me(f, part=1): return (ME/f).read_text().split("\n\n", part)[part].strip() if (ME/f).exists() else ""
fill = {"about-me": _me("about-me.md", 2).split("## What leftokens looked at")[0].strip(), "questions": _me("questions.md"), "name": "the person"}
if (ME/"brief-values.json").exists(): fill.update(json.loads((ME/"brief-values.json").read_text()).get(name.split("@")[0], {}))
for k, v in fill.items(): brief = brief.replace(f"<<{k}>>", v)
if "<<" in brief: sys.exit(f"brief for {name} still has an unfilled <<token>>: fill me/brief-values.json")
CUT = ("You were cut off from outside: the session ended while you were working. It was nothing you did. Your files are as "
       "you left them, but background processes and the command in flight are gone. ${left:.2f} of your allotment is left. Carry on.")
NEXT = ("You stopped with ${left:.2f} unspent. The commission runs until the allotment is used. Bring REPORT.md and LEDGER.md "
        "up to date, then take the next most valuable step toward the same goal and carry on.")
prompt, first = (CUT, False) if resume else ((R/"briefs"/"_common.md").read_text().format(allot=maker) + "\n\n" + brief, True)
FIX = ("A separate reviewer has now examined your work. Its review is in CRITIC.md and the person will read it unedited, so do "
       "not change that file. You have ${left:.2f} more. Read the review. For each finding, either fix it, or if you think the "
       "reviewer is wrong, say why with evidence. Re-run your own checks afterwards. Then bring REPORT.md up to date and write "
       "AFTER-REVIEW.md: each finding in one line, what you did about it, and how you checked. Nobody reviews this pass, so be "
       "strictly truthful about what is fixed and what is not.")
if fix:
    if not (ws/"CRITIC.md").exists(): sys.exit("No CRITIC.md yet: the run has to finish its review first.")
    before = done; phase = "fixing"; save(done, out_done)
    turn(FIX.format(left=extra), sid, done + extra, False)
    phase = "finished"; save(done, out_done)
    sm = json.loads((log/"summary.json").read_text()); sm["after_review"] = {"spent": round(done - before, 2), "turns": turns}
    sm["spent"] = round(done, 2); (log/"summary.json").write_text(json.dumps(sm, indent=1)); sys.exit(0)
for i in range(30):
    left = maker - done
    if left < maker*.06: break
    res = turn(prompt if first else prompt.format(left=left), sid, maker, first); first = False; end = res.get("subtype")
    if end == "success": prompt = NEXT
    elif end in ("error_max_budget_usd", "cut_at_cap"): break
    elif lim.get("status") not in (None, "allowed", "allowed_warning") and lim.get("resetsAt", 0) > time.time():
        phase = "waiting for the usage limit to reset"; save(done, out_done)
        time.sleep(lim["resetsAt"] - time.time() + 90); phase = "making"; prompt = CUT
    else:
        time.sleep(120); prompt = CUT
        if sum(1 for t in turns if t["end"] not in ("success",)) > 4: break
phase = "critic"; spent_maker = done; save(done, out_done)
cp = (R/"briefs"/"_critic.md").read_text().format(spent=spent_maker, allot=allot-done) + brief
turn(cp, str(uuid.uuid4()), max(allot, done + critic_share*.8), True)
phase = "finished"; save(done, out_done)
v = (ws/"CRITIC.md").read_text().splitlines()[0] if (ws/"CRITIC.md").exists() else "no CRITIC.md"
(log/"summary.json").write_text(json.dumps({"name": name, "model": model, "allot": allot, "spent": round(done, 2), "maker": round(spent_maker, 2),
    "out_tokens": out_done, "mins": round((time.time()-t0)/60, 1), "critic": v, "turns": turns, "limits": lim.get("unifiedWindows")}, indent=1))
print((log/"summary.json").read_text())
