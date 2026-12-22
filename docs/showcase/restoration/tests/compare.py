#!/usr/bin/env python3
"""compare.py REF_PREFIX NEW_PREFIX [report.md]
Compares, line by line, what the original Metacat (Chez 9.5.4 + SWL + Tk) did with what
the restoration did: codelets, temperatures, commentary (.trace) and canvas commands (.draw)."""
import glob, sys, os
ref, new = sys.argv[1:3]
rows, bad = [], 0
for f in sorted(glob.glob(ref + '.*.trace')):
    name = f[len(ref) + 1:-6]
    g = f'{new}.{name}.trace'
    if not os.path.exists(g):
        rows.append((name, 'MISSING', '', '', '')); bad += 1; continue
    a, b = open(f).read().split('\n'), open(g).read().split('\n')
    steps = sum(1 for l in a if l[:1].isdigit() and l.count(' ') == 2)
    same = a == b
    da, db = open(f[:-6] + '.draw').read().split('\n'), open(g[:-6] + '.draw').read().split('\n')
    # canvases are numbered in order of first use, so the numbering is comparable
    dsame = da == db
    first = '' if dsame else next((i for i, (x, y) in enumerate(zip(da, db)) if x != y), min(len(da), len(db)))
    ndiff = 0 if dsame else sum(1 for x, y in zip(da, db) if x != y) + abs(len(da) - len(db))
    bad += (not same) + (not dsame)
    rows.append((name, steps, 'identical' if same else 'DIFFERENT', len(da) - 1,
                 'identical' if dsame else f'{ndiff} differ, first at {first}'))
out = ['| Problem | Codelets run | Codelets, temperatures, commentary | Canvas commands | Drawing |', '|---|---|---|---|---|']
out += ['| ' + ' | '.join(map(str, r)) + ' |' for r in rows]
t = '\n'.join(out) + f'\n\n{len(rows)} problems, {sum(r[1] for r in rows if r[1] != "MISSING")} codelets, {sum(r[3] or 0 for r in rows)} canvas commands compared; {bad} mismatches.\n'
print(t)
if len(sys.argv) > 3: open(sys.argv[3], 'w').write(t)
