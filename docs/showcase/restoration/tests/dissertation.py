#!/usr/bin/env python3
"""Checks step numbers printed in Marshall's 1999 dissertation (section 5.2-5.3) against the traces.
A codelet is numbered by the count shown while it runs, so "at step N" may be line N or N-1.
usage: dissertation.py TRACE_PREFIX [out.md]"""
import sys
C = [  # run, step, what the text says happened, codelet that must have run (substring)
 ('run1', 1187, 'bottom rule "Increase length of rightmost group by one" gets built', 'rule-builder'),
 ('run1', 2688, 'bridge built between the whole-string groups abc and mrrjjj', 'bridge-builder'),
 ('run2', 1550, 'an Answer-justifier codelet runs', 'answer-justifier'),
 ('run2', 1747, 'successful justification of mrrkkk', 'answer-justifier'),
 ('run3', 1495, 'a Progress-watcher notices the lack of Workspace activity', 'progress-watcher'),
 ('run4', 1882, 'a Progress-watcher notices the lack of Workspace activity', 'progress-watcher'),
 ('run4', 2354, 'second rule-codelet clamp', 'progress-watcher'),
 ('run4', 2892, 'third clamp', 'progress-watcher'),
 ('run5', 2637, 'clamps the same pair of rules again', 'answer-justifier'),
 ('run5', 4493, 'notices its repetitive behaviour and gives up', 'jootser'),
 ('run6', 2740, 'bottom rule "Swap lengths of ..." gets built', 'rule-builder'),
 ('run6', 2874, 'clamps patterns based on these rules', 'answer-justifier'),
 ('run6', 6196, 'finally gives up', 'jootser'),
 ('run7', 904, 'first snag', 'answer-finder'), ('run7', 1031, 'second snag', 'answer-finder'),
 ('run7', 2170, 'answer wyz', 'answer-finder'),
 ('run8', 1104, 'first attempt at the rule: snag', 'answer-finder'),
 ('run8', 4280, 'a Jootser notices the repeated snags', 'jootser'),
 ('run8', 5040, 'another Jootser clamps both Object-Type themes', 'jootser'),
 ('run8', 5933, 'a Jootser ends the run', 'jootser'),
 ('fig5.8', 733, 'successful justification of hjkk', 'answer-justifier'),
]
out, good = ['| Run | Step in the 1999 text | What it says happened | Codelet that ran at that step here | |', '|---|---|---|---|---|'], 0
cache = {}
for run, n, what, want in C:
    if run not in cache:
        d = {}
        for l in open(f'{sys.argv[1]}.{run}.trace'):
            p = l.split()
            if len(p) == 3 and p[0].isdigit(): d[int(p[0])] = p[1]
        cache[run] = d
    d = cache[run]; hit = next((k for k in (n, n - 1) if want in d.get(k, '')), None)
    good += hit is not None
    out.append(f'| {run} | {n} | {what} | {d.get(n, "(run had already ended)") if hit is None else d[hit]} | {"match" if hit is not None else "**differs**"} |')
t = '\n'.join(out) + f'\n\n{good} of {len(C)} match.\n'
print(t)
if len(sys.argv) > 2: open(sys.argv[2], 'w').write(t)
