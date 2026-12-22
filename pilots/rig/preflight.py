#!/usr/bin/env python3
"""preflight.py <name> <model> : everything a run needs, checked before anything is created or spent.
Also holds the one place where a brief's <<tokens>> are filled from the private me/ folder."""
import json, sys
from pathlib import Path
R = Path(__file__).resolve().parent.parent
ME = R.parent/"me"
# $ per million tokens: input, output, cache read, 5-minute cache write, 1-hour cache write
PRICES = {"claude-fable-5-2": (8, 40, .2, 10, 16), "claude-opus-5-5": (4, 20, .2, 5, 8), "claude-opus-5-6": (4, 20, .2, 5, 8),
          "claude-sonnet-5-5": (2, 10, .1, 2.5, 4)}


def _me(f, part=1):
    p = ME/f
    if not p.exists(): return ""
    bits = p.read_text().split("\n\n", part)
    return bits[part].strip() if len(bits) > part else ""


def fill(name):
    """Returns (brief text, list of problems). Personal details never live in briefs/: they come from me/."""
    base = name.split("@")[0]
    f = R/"briefs"/f"{base}.md"
    if not f.exists(): return "", [f"There is no brief called '{base}'. See: ./leftokens menu"]
    brief = f.read_text(); problems = []
    values = {"about-me": _me("about-me.md", 2).split("## What leftokens looked at")[0].strip(), "questions": _me("questions.md"), "name": "the person"}
    if (ME/"brief-values.json").exists():
        try: values.update(json.loads((ME/"brief-values.json").read_text()).get(base, {}))
        except ValueError: problems.append("me/brief-values.json is not valid JSON.")
    for k, v in values.items():
        if f"<<{k}>>" in brief and not v:
            if k in ("about-me", "questions"): problems.append("This commission needs to know about you first. Run: ./leftokens about-me")
            continue
        brief = brief.replace(f"<<{k}>>", v)
    if "<<project>>" in f.read_text():
        if "<<project>>" in brief:
            problems.append(f'Describe your project in one sentence in me/brief-values.json, like: {{"{base}": {{"project": "a game I made and have not touched in a year."}}}}')
        if not (R/"runs"/name/"project").is_dir():
            problems.append(f"This commission works on a copy of a project of yours. Put the copy in runs/{name}/project/ first.")
    return brief, list(dict.fromkeys(problems))


if __name__ == "__main__":
    name, model = sys.argv[1], sys.argv[2]
    _, problems = fill(name)
    if model not in PRICES: problems.append(f"Unknown model '{model}'. Known: {', '.join(PRICES)}")
    for p in problems: print(p, file=sys.stderr)
    sys.exit(1 if problems else 0)
