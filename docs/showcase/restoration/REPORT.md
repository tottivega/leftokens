# Metacat, restored

**Open `dist/metacat.html`** (double-click). That one 8.5 MB file is the whole thing: nothing to install, no network needed.
Press one of the "Pick one to watch" buttons. Or type `abc abd xyz` in the Control Panel, press **Go** to load it and **Go** again to run it.
Drag the Speed slider to the right if you are impatient.

## What it is

Metacat answers puzzles such as *"if abc changes to abd, what does xyz change to?"*. It is the last big program to come out of Douglas
Hofstadter's research on analogy: James B. Marshall wrote it for his 1999 PhD, building on Copycat by Melanie Mitchell and Hofstadter. You watch
thousands of small random agents build and tear down ways of seeing the letters. It notices when it is stuck, remembers its answers and
compares them in English.

To run it you needed a window toolkit nobody maintains any more (SWL) on an old Chez Scheme, or a 1.7 GB virtual machine for the
long-unsupported VirtualBox 5.2. Here, Marshall's own 44 source files run unmodified in the browser, on the real Chez Scheme compiled to WebAssembly.
Only the dead window layer was rewritten. It is free software (GPL v2 or later), so it is legal to share.

## Read this before sharing it

- **It was not completely lost.** Alexandre Linhares and others already ported Metacat to Racket and Python
  (github.com/fargonauts/metacat). I first believed no port existed and found theirs late. What is new here is the original program itself,
  with its original windows, needing no installation. I found no earlier browser version.
- An expert can still build the original on current Linux; I did, to have something to compare with. "Broken" means broken for nearly everyone.
- Nobody has been told about this. Marshall's page is science.slc.edu/~jmarshall/metacat; writing to him first would be the decent order.

## How faithful is it?

I built the author's own stack from his instructions and ran the same problems with the same random seeds in both, logging every step the
program takes and every drawing command it gives.

- **69 problems, 147,675 steps, 2.8 million drawing commands: no differences.** 29 problems are Marshall's demos, dissertation examples and others I
  chose; 40 were generated at random and cut off at 3,000 steps each. Every step, temperature, comment and drawing command is the same
  (`docs/comparison.md`).
- An earlier build differed by one pixel in a few commands, in at least 5 of the problems. The cause was sines and cosines rounded differently in their last digit. The
  build now computes them more precisely, and the differences went away.
- The limits of that check: it ran the shipped WebAssembly program without a page, and compares what Metacat *asks* to have drawn. How the new
  window layer then puts it on the screen is the subject of the last points below, and of the feature tests.

- **Against the 1999 dissertation:** 14 of the 21 step numbers it prints match exactly, which covers all of them in Runs 1, 2, 3, 4, 5, 7 and
  Figure 5.8. **All 7 in Runs 6 and 8 differ.** The original stack gives the same numbers as the restoration there, so version 1.2 itself no longer
  reproduces those two printed runs. I don't know why (`docs/dissertation-check.md`).
- **On the screen:** I photographed the original at the end of Run 1 and compared nine windows with the restoration's, pixel by pixel. Between 96.3% and
  99.7% of each window's pixels agree roughly in colour (within 80 of 255). That flatters it, as much of a window is empty, so I also counted only the drawn pixels: 94% or more
  of them have a match within one pixel in eight windows, but only 84 to 90% in the Workspace. Its thin curves are smooth here and jagged in Tk.
  This was one moment of one run (`tests/pixels.py`).
- That comparison also exposed a real fault: recoloured curves came out too dark and too thick. It is fixed. The Workspace score did not go up with
  the fix, but side by side the colours and line weights now look right.
- Buttons and scrollbars are imitations, not copies. `docs/NOTES.md` lists the known differences.

## A bug in Metacat itself

Four of the 40 random problems make Metacat stop with "Ooops: bad message...". That is a bug in the original, already in the 2003 release: it asks a
whole string something only letters and groups can answer. I left it alone, because the point was to run his program as he left it. In the original, by its code, the
buttons then stay disabled; here the bar at the bottom explains and offers "Carry on". To see it: `mno nno accccc 280073561`.

## What was checked

| Check | Result |
|---|---|
| 30 features from Metacat's own help file, clicked through automatically in the finished page, offline | Chromium 30 of 30, Firefox 30 of 30, WebKit 30 of 30 |
| Phone, tablet, laptop, large and high-density screens, emulated in Chromium | starts and stops by tap or click, all open windows on screen |
| Stopping on the bug above, "Carry on", then a new problem | works |
| Rebuilding from an empty folder, using only the source archive inside the HTML file (`tests/rebuild.sh`) | works, about 10 minutes; the WebAssembly program came out bit-for-bit the same. Done on this same computer, so its compiler and fonts were already there |
| Speed | page ready in about 2 s; thesis Run 2 (1747 steps) computes in 2.5 s without drawing on this computer |

## What was not checked, or failed

- **No real phone, Mac or Safari.** Safari's engine (WebKit) was tested in its Linux build only. On a phone the whole desktop is shown small and you pinch to
  zoom: usable, not comfortable.
- **No person has used it** except through automated clicks and screenshots.
- The author's Windows, macOS and virtual machine routes were not tried. That they are hard is an inference from his instructions.
- **Next thing from the shelf: nothing.** Original Copycat has no stated licence, and Letter Spirit has no word from its authors. Someone could just ask them.

## What is in this folder

| | |
|---|---|
| `dist/metacat.html` | the restoration. About, "Save the source code" gives its full source, so passing on this one file satisfies the GPL |
| `docs/PROVENANCE.md` | whose it is, licences, evidence that it was broken and missed |
| `docs/NOTES.md` | what was broken, what I did, known differences |
| `docs/comparison.md`, `docs/dissertation-check.md` | the results, problem by problem |
| `docs/marshall-2003/` | four screenshots from Marshall's 2003 site, kept as evidence; no licence stated, so not for republishing |
| `src/`, `tools/`, `tests/`, `README.md` | the new code, build scripts and tests |
| `vendor/` | the originals, as downloaded: Metacat 1.2, and Metacat 1.0 from the Wayback Machine |
| `LEDGER.md` | choices, rejections, costs |

**Large and disposable:** `toolchain/`, `.home/`, `ref/` and `build/` (compilers, test browsers, the author's stack, logs; nearly 4 GB). Delete them if you
only want the result. The scripts can fetch and rebuild them, except that `tools/build-reference.sh` was not retried from an empty folder.
