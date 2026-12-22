"""Compares the photograph of the original (tests/ref-picture.ss) with the restoration's canvases (tests/pixels.mjs).
"Ink" is every pixel that is not the window's background. An ink pixel is found again if the other picture has a
similar colour (within 80 of 255 per channel) at most one pixel away. Browser and Tk smooth edges differently."""
import numpy as np
from PIL import Image
ref = np.asarray(Image.open('ref/out/pic.png').convert('RGB')).astype(int)
at = {'Workspace': (614, 24), 'Slipnet': (614, 660), 'Coderack': (1426, 24), 'Vertical Themes': (1668, 24), 'Top Themes': (1276, 660),
      'Bottom Themes': (1276, 836), 'Temporal Trace': (614, 1020), 'Commentary': (12, 235), 'Episodic Memory': (340, 235)}
def found(a, b, bg):
    ink = np.abs(a - bg).max(2) > 80
    hit = np.zeros(ink.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            hit |= np.abs(a - np.roll(b, (dy, dx), (0, 1))).max(2) <= 80
    return 100 * (hit & ink).sum() / max(1, ink.sum()), ink.sum()
print('| Window | Pixels the same (within 80/255) | Original ink found in the restoration | Restoration ink found in the original |\n|---|---|---|---|')
for name, (x, y) in at.items():
    new = np.asarray(Image.open(f'build/px/{name}.png').convert('RGB')).astype(int)[4:-4, 4:-4]
    h, w = new.shape[:2]; best = None
    for dy in range(0, 12):
        for dx in range(-4, 12):
            o = ref[y + dy:y + dy + h, x + dx:x + dx + w]
            if o.shape != new.shape: continue
            e = (np.abs(o - new).max(2) > 80).mean()
            if best is None or e < best[0]: best = (e, dx, dy, o)
    if best is None: print('|', name, '| no overlap |'); continue
    e, dx, dy, o = best
    c, k = np.unique(new.reshape(-1, 3), axis=0, return_counts=True); bg = c[k.argmax()]
    (p, n), (q, m) = found(o, new, bg), found(new, o, bg)
    print(f'| {name} ({w}x{h}) | {100 * (1 - e):.2f}% | {p:.1f}% of {n} | {q:.1f}% of {m} |')
