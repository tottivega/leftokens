import sys
a, b = (open(f).read().split('\n') for f in sys.argv[1:3])
names, n = ['sin', 'cos', 'atan', 'sqrt', 'expt', 'tan', 'acos', 'exp', 'log'], 0
bad = dict.fromkeys(names, 0); worst = 0.0
for x, y in zip(a, b):
    x, y = x.split()[1:], y.split()[1:]
    n += bool(x)
    for k, u, v in zip(names, x, y):
        if u != v:
            bad[k] += 1; worst = max(worst, abs(float(u) - float(v)) / abs(float(u)))
print(n, 'arguments; results that differ:', bad, 'largest relative difference', worst)
