Verdict: impressive

Double-click `dist/metacat.html` and Marshall's own Metacat runs, offline, in a browser. I ran problems of my own choosing on both the author's original stack and this version, and they agreed step for step and drawing command for drawing command.
The weak part is the case for "lost": the original is still downloadable, the notes wrongly leave out its Windows installer, and other ports came first. It is an excellent restoration of something hard to run and little known, not a rescue from oblivion.

## Findings, most important first

**1. It works, and the central claim survives an independent test.**
- I made up six problems that are not in its test set (such as `hello help world`) and ran them on the rebuilt original (Chez 9.5.4, SWL, Tk) and on the WebAssembly build. Result: 9,879 steps and 173,988 drawing commands, 0 differences.
- The program and boot files inside `metacat.html` have the same checksums as the ones I tested.
- `Metacat-1.2.tgz` is identical to the file on Marshall's site today, and the unpacked source matches it. "Unmodified" is true, except for the loader `metacat.ss`, which `docs/NOTES.md` discloses.

**2. "Every drawing command is the same" claimed more than was tested, though it holds where I checked.**
- The comparison script (`tests/trace-driver.ss`) writes `_` in place of every colour and font. So the 2.8 million "identical" commands were compared without them. The report does not say so.
- I changed a scratch copy to log colours, font sizes and font styles, and ran three problems (92,820 commands) on both sides. 0 differences.

**3. The case that it was "broken for nearly everyone" is overstated.**
- `docs/PROVENANCE.md` says that beyond Ubuntu 16.04 and macOS 10.15, "for everyone else he offers" a 1.7 GB virtual machine. That is wrong. Marshall's page (saved in `vendor/dl/home.html`) also has a Windows route: one installer that includes SWL and Tcl/Tk, then unzip Metacat and edit a settings file.
- That installer (6 MB) and the virtual machine both still answer at their addresses. Marshall does say the virtual machine "may be the best option" on Windows.
- REPORT.md's "To run it you needed..." paragraph omits this route too. Further down it admits the Windows, macOS and virtual machine routes were not tried. So "hard to run" is fair; "broken for nearly everyone" was not shown.

**4. The evidence that someone misses it is thin.**
- The main witness is the `fargonauts/metacat` port. GitHub shows it was created on 2 October 2026, last changed on 5 October, and had 0 stars. Its README says automated Claude Code sessions wrote the ports. The report mentions none of this.
- The other witness is one Hacker News comment from 2021. It is real, but asks about further developments of Metacat, not for a way to run it.
- The report is candid that those ports came first and were found late. They have graphical interfaces too, but need Racket or Python. Two web searches of mine found no earlier browser version of Metacat.

**5. The dissertation check is miscounted, in a way that undersells it.**
- The report says 14 of "the 21 step numbers it prints" match, and that this covers "all of them" in Runs 1-5, 7 and Figure 5.8. The dissertation prints at least 40. The script checks 21 chosen ones and nothing says 19 were left out.
- I looked up the other 19 in the original's logs. Of the 17 outside Runs 6 and 8, 12 name a specific event, and a fitting step ran at that number or one before (for example a Jootser at 2001 in Run 7). The other 5 say only "by time step N" and cannot be tested this way.
- The mismatch in Runs 6 and 8 is real, openly reported and unexplained.

**6. The feature tests pass.**
- I re-ran them: 30 of 30 in Chromium, Firefox and WebKit, opened from disk with the network off.
- The crash bug in the original appears as described (`mno nno accccc 280073561`), and "Carry on" recovers from it.
- I ran the four "Pick one to watch" problems 30 times each with random seeds. None hit the bug. One had no answer after 12,000 steps.
- The pixel comparison reproduces the report's figures, including the weak Workspace score (84 to 90%).

**7. The first minute could be friendlier.**
- At the default speed, the first button took 37 to 45 seconds to reach an answer in my two runs. The Speed slider fixes this, but only REPORT.md says so, not the page.
- During a run the bottom bar still says "Type a problem such as...".
- On a 1440x810 laptop the windows shrink until the Coderack labels are barely legible. On an upright phone everything sits in the top quarter of the screen, unreadable without zooming. The report calls the phone "not comfortable", which is mild.

**8. Credit, licence and candour are good.**
- Marshall, Mitchell and Hofstadter are credited on the opening panel. The licences are included.
- The HTML file really does contain its source: I extracted 69 entries, including Marshall's archive, and they match the folder.
- The report volunteers its late discovery of the ports, its failures and its untested areas. Its errors above are ones of framing and counting, not of substance.

**9. Nothing else from the shelf was restored.** The commission asked for more if time allowed. The report says so plainly and gives licence reasons. The remaining effort went into testing and polish.

## What I could not check

- **The full rebuild.** From the source inside the HTML file, the download, compiler and kernel stages succeeded (about 9 minutes). The last stage was killed by the system. My scratch space was held in memory, so I suspect it ran out, but I did not confirm that. "Bit-for-bit the same" is therefore unconfirmed.
- Real phones, a Mac, Safari, or Marshall's Windows, macOS and virtual machine routes.
- Why Runs 6 and 8 differ from the dissertation, and the licence reasons given for skipping Copycat and Letter Spirit.
- The legal reasoning on combining licences. It looks sensible to me, but I am not a lawyer.

**Changes I caused in this folder.** By mistake, one round of tests ran here instead of in a scratch copy. It overwrote the ten disposable `build/e2e-*.png` screenshots, and may have touched caches in `.home/`. It also left two small log files in `ref/`, which I deleted. The `.verify*` files that appeared in the top folder during my review are not mine.
