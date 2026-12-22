# leftokens

**Leftover tokens.** Most weeks you don't use all of your Claude subscription, and what you don't use expires. leftokens spends it on one ambitious piece of work instead: you pick a commission, say how much to spend, and come back to something finished.

> **Status: early.** The idea and the menu are being tested with pilot runs. There is no installer yet. What is here is the design, the pilot rig we test with, and what the pilots produced. Ideas and pull requests are welcome.

## How it works

1. **You pick a commission** from the menu below and set an allotment: an amount of usage, or "whatever is left this week".
2. **The model works alone.** It never comes back with questions. It plans against the allotment, watches its real spend, and keeps going toward the goal until the allotment is used.
3. **A second model reviews the result.** About a tenth of the allotment pays for a fresh model that tries to break what was made. You read its verdict unedited.
4. **You decide what happens next.** Everything stays on your machine. Nothing is posted, pushed or sent.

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

Each pilot ran alone on about $15 of usage at list prices, roughly an hour of work.

| Commission | What it made | Review |
|---|---|---|
| The Gift | A bilingual puzzle in a single web page, made for one person | The person: "really cute" |
| The Bug Whisperer | 38 old bug reports in one open source library, each with a script that reproduces it or shows it is already fixed | We re-ran all 38 scripts: 37 behaved as described, one lacked an install step |
| Free time | The model chose to study sentences that count their own letters, and wrote a search that finds them | We recounted three by hand; the wider claims are unchecked |
| The Missing Tool | A tool that gives an ebook the page numbers of its print edition, so you can cite from it | Critic: "solid". On our own test it placed 367 of 383 pages at exactly the right words; the ones we looked at among the other 16 were blank pages before a chapter |
| The Second Look | A re-check of 1950s claims about von Neumann's middle-square random numbers | Critic: "solid", and it found a display bug the maker missed. We confirmed two of the main results with our own code |

Here is the top of what The Second Look left behind: a single web page, made by a model working alone for under two hours.

![The Second Look's result: six claims from the 1940s and 50s about the middle-square method, each marked as holding, nearly holding, or off, with the evidence](docs/second-look.png)

Five more pilots are running. Any commission whose pilot disappoints gets cut from the menu.

## Try the pilot rig

The rig is test code, not the product. It works on Linux and on Windows through WSL. It needs [Claude Code](https://claude.com/claude-code) signed in, Python 3, Node, `uv`, `bubblewrap` and systemd.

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

- It spends real usage from your plan, up to the amount you set.
- [SECURITY.md](SECURITY.md) says what the sandbox protects and what it does not. Read it first.
- The model has internet access inside the sandbox. It is told not to post or contact anyone, and we have not seen it do so, but the sandbox does not enforce that.
- Anthropic documents that a signed-in `claude -p` draws from your plan. Its terms do not say whether unattended, scheduled runs are allowed. Until that is clear, start runs yourself.

## The commissions about you

The Gift, The Shelf, The Deep Dive and The Rival need to know something about you. leftokens asks permission first, separately for your files and for your connected accounts. A separate model that can only read does the looking, and only its short summary is kept, in a `me/` folder that never leaves your machine and that git ignores. If you say no, it asks you seven questions instead. Details are in [DESIGN.md](DESIGN.md).

## Contributing

The most useful thing you can send is **a commission idea**: something a model could do alone, over hours, that someone would be glad to come back to. Open an issue. Bug reports and pull requests are welcome too. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT. See [LICENSE](LICENSE).
