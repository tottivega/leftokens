"""Writes tests/jobs-rand-{0..3}.ss: 40 problems Metacat's author never chose, with fixed random seeds."""
import random
r = random.Random(20261222)
L = 'abcdefghijklmnopqrstuvwxyz'
def s():
    k, i, n = r.randrange(5), r.randrange(22), r.randint(2, 5)
    return [L[i:i + min(n, 4)], L[i:i + 3][::-1], L[i] * 2 + L[i + 1] * 2 + L[i + 2], L[i] + L[i + 2] * n, ''.join(r.choice(L) for _ in range(3))][k]
jobs = []
for n in range(40):
    a = L[(i := r.randrange(22)):i + 3]
    b = r.choice([a[:2] + L[i + 3], a[::-1], a[0] + a, a[:2] + 'x', L[i + 1] + a[1:]])
    t, seed = s(), r.randrange(1, 2**32)
    jobs.append(f'(list "rand{n:02}" \'({a} {b} {t}{" " + s() if n % 4 == 3 else ""} {seed}) 1)')
for k in range(4):
    open(f'tests/jobs-rand-{k}.ss', 'w').write('(load (string-append *drv-root* "tests/trace-driver.ss"))\n(set! *drv-cap* 3000)\n(drv-main (list\n  ' + '\n  '.join(jobs[k * 10:k * 10 + 10]) + '))\n(exit)\n')
