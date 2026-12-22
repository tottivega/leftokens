# Provenance: what this is, whose it is, and whether it was really lost

## The work

**Metacat**, by **James B. Marshall**. Written for his PhD at Indiana University (1999, advisor Douglas
Hofstadter), released as 1.0 in December 2003, last updated as 1.2. It extends **Copycat** by
**Melanie Mitchell** and **Douglas Hofstadter**. The graphics code began on SchemeXM/SGL by John B. Zuckerman
(Motorola) and was moved by Marshall to **SWL**, the Scheme Widget Library, by Oscar Waddell and others at
Indiana. Frank Sinapsi patched SWL for 64-bit Chez Scheme in 2020.

| Item | Where from | Licence, and where I read it |
|---|---|---|
| Metacat 1.2 source | http://science.slc.edu/~jmarshall/metacat/ (`vendor/dl/Metacat-1.2.tgz`) | GPL v2 "or (at your option) any later version": header of every `.ss` file, plus `LICENSE` |
| Metacat 1.0 source (2003) | Wayback Machine, snapshot 2006-10-12 of cs.pomona.edu/~marshall (`vendor/metacat-1.0/`) | the same |
| 4 screenshots from 2003 | Wayback Machine, same site (`docs/marshall-2003/`) | no separate licence stated; kept only as evidence, not shipped in the program |
| Chez Scheme 10.2.0 | github.com/cisco/ChezScheme | Apache 2.0 |
| Liberation fonts (subset, renamed) | Ubuntu package fonts-liberation | SIL OFL 1.1 |
| Emscripten runtime, zlib, LZ4 library | emsdk 4.0.10 / Chez tree | MIT, zlib, BSD-2 |

The combined file `dist/metacat.html` can be passed on under **GPL v3 or later**. (Apache 2.0 code cannot be combined
under GPL v2 alone; Marshall's "or any later version" is what makes this legal. I am not a lawyer.) The file carries its source:
About, then "Save the source code" gives Marshall's archive as downloaded, everything added here, and the build scripts. Chez Scheme's
own source is not inside; the README there gives its address and checksum.

## Was it broken?

Yes, for nearly everyone; not beyond rescue for an expert. Precisely:

- It needs SWL, which is no longer maintained, on Chez Scheme 9.5.4, with Tcl/Tk development files.
- The author's instructions were tested on **Ubuntu 16.04** and macOS 10.15. For everyone else he offers a **1.7 GB virtual
  machine needing VirtualBox 5.2** ("NOT version 6"), a 2020 release that is long out of support and is for Intel/AMD machines only.
- I followed his Linux recipe on Ubuntu 24.04, and **it still builds** if you know what you are doing (`tools/build-reference.sh`).
  I used that as the yardstick. I did not test his Windows, macOS or VM routes.

## Does anyone miss it?

- **Alexandre Linhares and others (github.com/fargonauts/metacat)** cared enough to port the whole program to Racket and Python.
  Their README says of the original: SWL "is no longer maintained. Until now, the easy way to run it was a VirtualBox image."
- Hacker News, 2021 (item 28508894): "I have always believed that Hofstadter's (or FARG's) models like copycat or metacat go
  much further in the direction of AI than any neural network... Would anybody know if there were further developments of
  metacat or similar systems?"

## What already existed, and what is new here

**The fargonauts Racket and Python ports came first** (their last commit is 5 October 2026) and are described as matching the
original event for event. I found them only after most of this work was done; no code from them is used here. If you want Metacat
in a modern language to read or extend, use theirs.

This differs in two ways. It is **not a port**: Marshall's own 44 source files run, byte for byte. And it needs
**nothing installed**: one file, any recent browser, offline. I found no earlier browser version.

## Considered next and rejected

- **Original Copycat** (Mitchell, Common Lisp). Her page says it "will not run as is". But neither her page nor the source states a
  licence, so it is not mine to republish. It also has several ports already. *Someone should simply ask her.*
- **Letter Spirit** (McGraw, Rehling). The archived copy sits under a blanket MIT licence added by the archive's owner; the files
  themselves carry no word from the authors. Paul-G2 has already ported it to JavaScript.
- **Metacat 1.0 as a separate build.** I compared it with 1.2, leaving out comments and spacing. Apart from respelled
  identifiers (`id#` to `id-num`, `enumerate` to `enumerate-letter`), 5 files differ besides the loader's settings and messages:
  menu colours, a window-size workaround and how rounding functions are defined. No change to the model. The source is preserved here all the same, since
  the author's current page no longer offers it.
