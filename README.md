# leftokens

**Leftover tokens.** Most weeks you don't use all of your Claude subscription, and what you don't use expires. leftokens spends it on one ambitious piece of work instead: you pick a commission, say how much to spend, and come back to something finished.

> **Status: early.** The idea and the menu are being tested with pilot runs. There is no installer yet. What is here is the design, the pilot rig we test with, and what the pilots produced. Ideas and pull requests are welcome.

## Things it has made

We asked three runs for "something beautiful a stranger would stop for". Each worked alone for one and a half to three and a half hours on about $15 of usage, then a second model reviewed it. Click a picture to open the real thing.

### The last boat home

[![A small fishing town stacked on a rock in the sea at night, its windows lit, paper lanterns rising past a lighthouse under a full moon](docs/showpiece-picture.jpg)](https://tottivega.github.io/leftokens/showcase/picture/)

A fishing town on a rock, living through its days and nights in your browser. Windows light one by one as the boats come in, and each night someone walks down to the pier with a lantern and waits for the last one. Leave it open: the nights differ (snow, paper lanterns, rain, northern lights, fog). Tap a window to switch it, or pull the sky to move the hours. The model built the town with a program, rendered it once per light source, and blends those renders live. Critic: "impressive", with a warning that nobody had yet watched it on real hardware. [Report and review](docs/showcase/picture)

### Sundowning

[![A sunlit wall at dusk: on the left a carer's note in glass letters, on the right the letters' shadows spelling what the woman in her care says](docs/showpiece-poem.jpg)](https://tottivega.github.io/leftokens/showcase/poem/)

A carer's note about a woman with dementia, in glass letters on a sunlit wall: *she may bite · it hurts · she hums · do not say no*. As the sun goes down, each letter's shadow slides away and the same letters settle into what she says: *this is not my house but those are my hands*. Every pair of lines is an exact anagram, so the instructions about her and her own voice are made of the same material. Drag the sun to hold the light. Critic: "impressive"; it recounted all 414 letters, and noted that some lines carry filler. [Report and review](docs/showcase/poem)

### Rosace

[![A glowing stained-glass rose window with thirteen petals, ringed by smaller windows](docs/showpiece-music.jpg)](https://tottivega.github.io/leftokens/showcase/music/)

A stained-glass rose window that is the music you are hearing. The left channel moves a point of light sideways and the right channel moves it up and down, so the sound wave itself draws the glass. The two-minute piece was written so that each chord closes into a window of 4, 5, 7, 11 or 13 petals. Touch it to hear it, or type a name to grow its window. Critic: "solid": the idea is real and the first screen is beautiful, but the model that wrote the music cannot hear, and the windows are sometimes messier in motion than in this picture. [Report and review](docs/showcase/music)

There is also a restored 1999 research program you can run: see [The Restoration](#what-the-pilots-have-produced-so-far) below.

## How it works

1. **You pick a commission** from the menu below and set an allotment: an amount of usage, or "whatever is left this week".
2. **The model works alone.** It never comes back with questions. It plans against the allotment, watches its real spend, and keeps going toward the goal until the allotment is used.
3. **A second model reviews the result.** About a tenth of the allotment pays for a fresh model that tries to break what was made. You read its verdict unedited.
4. **You decide what happens next.** The work stays in a folder on your machine. The model is told not to post, push or send anything, and what happens to the result is up to you.

## The menu

**For you**

| | Commission | What you come back to |
|---|---|---|
| 1 | The Gift | Something made for you that you would never have asked for |
| 2 | The Shelf | A project you abandoned, moved as far toward finished as the allotment allows |
| 3 | The Deep Dive | An answer to a question you'd love answered, worked out from data and experiments |
| 4 | The Rival | A competitor to something you built, and a precise list of where yours is weak |

**For everyone**

| | Commission | What you come back to |
|---|---|---|
| 5 | The Bug Whisperer | Old bug reports in an open source project, reproduced and diagnosed, ready to hand to its maintainers |
| 6 | The Missing Tool | A small tool people keep asking for that nobody has built |
| 7 | The Proof | Published mathematical claims turned into machine-checked proofs |
| 8 | The Restoration | Old software that no longer runs, running again |
| 9 | The Second Look | An old published result, re-checked from scratch and pushed further |

**For the model**

| | Commission | What you come back to |
|---|---|---|
| 10 | Free time | Whatever the model chose to do, including very little |

**11. Or tell it what to use the tokens on instead.**

## What the pilots have produced so far

Each pilot ran alone on about $15 of usage at list prices, which bought one to two and a half hours of work.

| Commission | What it made | Review |
|---|---|---|
| The Gift | A bilingual puzzle in a single web page, made for one person | The person: "really cute" |
| The Bug Whisperer | 38 old bug reports in one open source library, each with a script that reproduces it or shows it is already fixed | We re-ran all 38 scripts: 37 behaved as described, one lacked an install step |
| Free time | The model chose to study sentences that count their own letters, and wrote a search that finds them | We recounted three by hand; the wider claims are unchecked |
| The Missing Tool | A tool that gives an ebook the page numbers of its print edition, so you can cite from it | Critic: "solid". On our own test it placed 367 of 383 pages at exactly the right words; the ones we looked at among the other 16 were blank pages before a chapter |
| The Second Look | A re-check of 1950s claims about von Neumann's middle-square random numbers | Critic: "solid", and it found a display bug the maker missed. Given $0.47 more, the maker fixed it. We confirmed two of the main results with our own code |
| The Restoration | Metacat, a 1999 analogy-making program, running its original code in a single offline web page | Critic: "impressive", though it says "lost" overstates it: the original can still be installed with effort. We opened it offline and it solved a demo problem |
| The Shelf | The missing second half of a game its owner had not touched in five months: fifteen more nights and an ending, as ten patches | Critic: "solid". It showed that the report's headline balance claim came from a faulty experiment. We confirmed the patches apply cleanly to the owner's current code |
| The Rival | A competitor to a film-picking app its owner had built, ten reproducible bugs in the original, and a patch that gets a couple to a match in about a third fewer cards | Critic: "impressive". It reproduced all ten bugs and the speed-up, and showed that two of the comparisons against the rival were more flattering than the evidence. We opened the side-by-side page and it plays |

**[Try it in your browser](https://tottivega.github.io/leftokens/showcase/restoration/metacat.html)**, and read the maker's report and the critic's review in [docs/showcase/restoration](docs/showcase/restoration).

Here is what The Restoration left behind: Metacat, a 1999 program from Douglas Hofstadter's research group that solves letter analogies, running its original code in a web page. Before, running it took an unmaintained window toolkit or an old virtual machine. The critic ran its own problems on the original and on this version and found no differences in 9,879 steps.

![Metacat running in a browser: it has just worked through "abc changes to abd; what does xyz change to?" and answered xyd](docs/restoration.png)

Two more finished after this table was written. The Deep Dive studied sentences that read as valid Spanish and valid English at once (critic: "solid"). The Proof turned 2,483 "empirical" recurrences from the OEIS into machine-checked Lean theorems (critic: "solid", but its review ran out of budget before its independent checks finished). Any commission whose pilot disappoints gets cut from the menu.

## Why there is a critic

A model reporting on its own work is too kind to it. In these pilots the critic, a fresh model with a tenth of the allotment, found:

- 24 wrong numbers in a table that the maker's own page test had passed.
- That an experiment "banning" one option had not banned it, so the report's main conclusion did not follow.
- Pages a tool labelled "exact" that were wrong, where the report had admitted to 3 and there were 25.

It also said plainly what was good, and reproduced the main results before saying so. When we gave three makers a little extra to act on their reviews, each fixed the main findings, withdrew what did not hold, and listed what it could not fix.

## Try the pilot rig

The rig is test code, not the product. It works on Linux and on Windows through WSL. It needs [Claude Code](https://claude.com/claude-code) signed in, Python 3.10 or later, Node, `uv`, `bubblewrap` and systemd. `./leftokens doctor` checks all of it, including that the sandbox starts.

```bash
git clone https://github.com/tottivega/leftokens && cd leftokens/pilots
```

```bash
./leftokens doctor
```

```bash
./leftokens run missing-tool --usd 5
```

```bash
./leftokens status
```

`doctor` checks that everything is installed. `run` starts one commission in the background, in a sandbox that cannot see your home folder and with a memory cap. `status` shows whether it is alive, what it is doing and what it has spent:

```
missing-tool   making     [####......] $  2.10 of $5.00      14 min  Bash: Run the accuracy check on the held-out books
```

Results appear in `pilots/runs/missing-tool/`: start with `REPORT.md`, then `CRITIC.md`. [pilots/README.md](pilots/README.md) explains the rest.

**Before you run it, know that:**

- It spends real usage from your plan: about the amount you set. The last step can overshoot by a little.
- [SECURITY.md](SECURITY.md) says what the sandbox protects and what it does not. Read it first.
- The sandbox hides your files but not your network. A run can reach the internet, services on your own machine and your local network. It is told not to post or contact anyone, and we have not seen it do so, but nothing enforces that.
- Check that your plan allows this. Anthropic documents that a signed-in `claude -p` draws from your plan's limits, but its [consumer terms](https://www.anthropic.com/legal/consumer-terms) restrict automated access, and we do not know how they apply to long unattended runs. Read them yourself. The rig can resume and wait out usage limits by itself; whether to let it is your call.

## The commissions about you

The Gift, The Shelf, The Deep Dive and The Rival need to know something about you. leftokens asks permission first, separately for your files and for your connected accounts. A separate model that can only read does the looking. What it reads is sent to Anthropic to be processed, like anything you show Claude. leftokens keeps only its short summary and a list of what it opened, in a `me/` folder that git ignores. The summary is then given to the commissions that need it. If you say no, it asks you seven questions instead. Details are in [DESIGN.md](DESIGN.md).

## Contributing

The most useful thing you can send is **a commission idea**: something a model could do alone, over hours, that someone would be glad to come back to. Open an issue. Bug reports and pull requests are welcome too. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT. See [LICENSE](LICENSE). The showcase in `docs/showcase/` has its own licences.

leftokens is an independent project. It is not affiliated with or endorsed by Anthropic.
