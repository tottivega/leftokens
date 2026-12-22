# Ledger

Allotment: $13.50. Actuals come from the harness's fuel gauge, not from guesses. Where a phase's end was not
metered on its own I say so.

## What I chose

**Metacat 1.2** (James B. Marshall, 1999-2020, GPL v2 or later): the "self-watching" analogy program from Douglas
Hofstadter's research group, successor to Copycat. The aim: it opens with a double-click, by running the *original, unmodified
Scheme source* in the browser on the real Chez Scheme, with only the dead window layer (SWL + Tcl/Tk) replaced.

Why it qualifies: `docs/PROVENANCE.md` (licence, evidence that it is broken, evidence that it is missed, and the ports that already exist).

## What I rejected

| Direction | Why not |
|---|---|
| NASA Glenn's Java applets (FoilSim, KiteModeler, TunnelSim...) | Public domain, source on GitHub, loved by teachers. But NASA already has most of them running on nasa.gov through a Java emulator. Not lost. |
| Kali / Geometry Center programs | Still packaged in Debian/Ubuntu. Not lost. |
| Original Copycat (Mitchell, Common Lisp) | No licence stated on her page or in the source. Also ported many times. |
| Letter Spirit (McGraw, Rehling) | No licence word from its authors; the MIT notice was added by the archive's owner. A JavaScript port exists. |
| Transcribing a public-domain book from scans | Doable, but I found no one to point to who misses a particular one. |
| Metacat 1.0 (2003) as a second build | Compared with 1.2, ignoring comments and spacing: only identifier spellings, messages and window workarounds differ. Nothing to see. |

**A mistake in the choosing.** At the start I wrote here that Metacat had no port. That was wrong: `fargonauts/metacat` has Racket and
Python ports. I found them late, during the shelf survey for phase 6. I kept going because this is a different thing
(the original program itself, nothing to install), but it does make the need smaller than I first believed.

## Phases

| # | Phase | Estimate | Actual |
|---|---|---|---|
| 0 | Look around, choose | $0.70 | $0.91 |
| 1 | Chez Scheme to WebAssembly; Metacat's core runs headless | $1.80 | phases 1-4 together: about $6.2, |
| 2 | Ground truth: build the author's own SWL/Tk version, to compare against | $1.20 | against $8.00 estimated |
| 3 | SWL/Tk replacement; single HTML file | $3.50 | (the session was cut off once in the middle, |
| 4 | Verification: same seed, same answer, same drawing | $1.50 | so the split between them was not kept) |
| 5 | Shelf survey, provenance and technical notes | part of $1.30 | about $1.0 |
| 6 | Re-planned, see below | $2.50 | see below |

## Re-plan at $8.14

The "next thing from the same shelf" turned out to have nothing I could legally and usefully restore (table above). So the rest went
into Metacat itself:

| Work | What came of it |
|---|---|
| 40 random problems, original against restoration | Found that Metacat has a crash bug of its own, and that it left a browser user stuck. Added a way out. |
| Chasing the one-pixel differences | Cause found (last-digit rounding of sine and cosine) and fixed in the build. |
| Safari's engine | Was "could not start here"; now runs and passes. |
| The file carries its own source and licences | So passing on the one HTML file is enough to satisfy the GPL. |
| Phones and tablets | The Workspace was missing on a phone. Now the whole desktop is shown. |
| Rebuild from an empty folder | Works; same WebAssembly program, bit for bit. |
| Pixel comparison with a photograph of the original | Exposed curves drawn too dark and thick; fixed. |

Cost of all this: about $4.6, for about $12.7 of $13.50 in total (the session was cut off a second time along the way). The rest, under a dollar, is left
unspent on purpose: what is still open needs a real phone, a Mac, or a letter to Marshall, not more tokens.
