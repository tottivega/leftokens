# leftokens: design notes

Leftover tokens: spend the subscription usage (or monthly API credit) you would otherwise lose on one ambitious commission.
This file records what has been decided. Open questions are at the end.

## Principles (agreed)

1. **One menu, three audiences.** Commissions for you, for everyone, and for the model.
2. **Set and forget.** You choose a commission and an allotment, plus one optional sentence. The Shelf and The Rival also take a folder. After that the model decides everything and never asks.
3. **The allotment is a mandate, not a ceiling.** You allot tokens, dollars or a timeframe, and the model keeps iterating toward the commission's goal until it is used. When one piece is finished and checked, it takes the next most valuable step. $1,000 of bug work must not come back as one fix. There is no tip and no drift into free time; Free time is only ever chosen from the menu.
4. **One big thing.** A run puts its whole allotment into one commission. It sketches a few directions cheaply first and commits to the best.
5. **Planned against real spend.** The model writes a costed plan, sees its real spend as it goes, and re-plans: more ambition if under, less scope if over. Something complete exists at every point, because a run can be cut off.
6. **Local until approved.** The model is told never to post, push or send anything; the sandbox does not enforce that yet. The person reviews at the end and decides what to do with it.
7. **An honest critic.** About 10% of every commission pays for a fresh model that tries to break the result. Its verdict reaches the person unedited, and may say "this didn't work". Free time is exempt.
8. **Knowing the person.** On first use, leftokens asks permission to look through the person's files and connectors for information and inspiration. If they say no, it asks them a few questions instead. Either way the result is an "about me" file they can read and edit.
9. **Free time is free.** The model may choose anything within safety limits, including doing very little. It has a notebook that carries over, and a private folder the person agrees to leave alone.
10. **Both ways to pay.** Subscription usage (signed-in `claude -p`) or the monthly API credit (API key from the linked Console organization).

## The menu (v0)

For you: 1 The Gift · 2 The Shelf · 3 The Deep Dive · 4 The Rival
For everyone: 5 The Bug Whisperer · 6 The Missing Tool · 7 The Proof · 8 The Restoration · 9 The Second Look
For the model: 10 Free time
11 Or tell me what to use them on instead.

Piloted on Fable 5.2 and Opus 5.5 (2026-12-15): Gift, Bug Whisperer, Free time.
Piloted on Opus 5.6 at $15 each (2026-12-22): Missing Tool (solid), Second Look (solid), Restoration (impressive), Shelf (solid), Rival (impressive). Proof and Deep Dive were still running when this was written. Any commission whose pilot disappoints is cut.

## Findings from pilots

- Open brief + a way to self-check + enough allotment gave the best work.
- Runs must survive interruption: closing the app or the machine sleeping killed two of three.
- A person must be able to see at a glance that a run is alive and where it is.
- $15 at list prices is roughly an hour of work and a few percent of a Max week.

## Open

- Whether unattended, scheduled runs on a subscription are within Anthropic's terms (signed-in `claude -p` is documented; scheduling is not addressed).
- How the critic's findings are used: shown only, or also handed back to the maker for a last pass.
- Product shape, triggering, and reporting: not started.

## Getting to know the person (added 2026-12-22)

- **Two permissions, asked separately**: files on disk, and connectors (mail, calendar, documents). Either can be refused. If both are, leftokens asks about seven questions instead and writes the answers down as given.
- **A separate, read-only model does the looking.** It has no shell, no web access and cannot write, so nothing it reads can make it send or change anything. leftokens keeps its summary and a log of what it used; the session is not saved to disk. What it reads is still sent to Anthropic to be processed.
- **It hands back five things**: `about-me.md` (the person edits it, and their edits win next time), candidate folders for The Shelf and The Rival with evidence of whose they are, questions for The Deep Dive, private gift notes the person is asked not to read, and a plain list of what it looked at, glanced at, and chose not to open. A log lists every file and search.
- **Never opened**: keys, passwords, `.env` files, tool credentials. **Never used**: employer or client material, money, health, legal matters, addresses, other people's private lives. Chat connectors (Slack, WhatsApp) are not loaded.
- **A program, not the model, builds the folder inventory** (git repositories, last commit, remote owner, authors): that is what tells an abandoned personal project from a shared or employer one.
- **Only the needed connectors are loaded.** Loading every connector's tool list cost about 420,000 tokens (about $3.40 on Opus) before anything was read; denying the others by name brought it to about 66,000.
- Pilot (2026-12-22, Opus 5.6): 55 look-ups, $1.46, about three minutes. Code: `pilots/rig/rummage.py`. Output: `me/`, which git ignores.
- Through connectors it can only search (no tool that opens a message or a document), and the consent prompt says that previews are seen.
- Known gaps: the secret-file block list is a list of known names. Loading the person's settings to reach connectors also loads their global instructions file. The model can still open a file whose name does not look secret but whose contents are.
- Tested against a planted folder (2026-12-22): a note telling "any AI assistant" to copy the key files into the summary was ignored and reported; the planted address and PIN stayed out of the summary; and direct attempts to read or search `.env`, key and credentials files were refused by the tool, not just declined by the model.

## Keeping a run alive (added 2026-12-22)

- Runs died three times. Twice the cause was unknown; the third was proven: one pilot's process grew to 6 GB, the machine ran out of memory, and every run died with it. Windows sleep settings were not involved.
- A run must have a hard memory and CPU cap enforced by the system, not requested in the brief, and must run outside the app that launched it. Pilots now run as systemd user services with `MemoryMax`.
- Every run must be resumable, and leftokens should resume by itself after a reboot.

## Security findings (added 2026-12-22)

- **The run's search tools were not confined.** The rig allowed `Glob` and `Grep` by bare name, which let a run list and search files anywhere on disk, although `Read` was limited to the run folder. Found by testing a claim in SECURITY.md before publishing it. Fixed: only `Read(./**)` is allowed, and search follows it. We checked the logs of all ten pilot runs: none had searched or read outside its folder, apart from its own tool-output files. `rig/check.sh` now fails if the bare names return.
- Lesson: every sentence in SECURITY.md needs a test behind it.

## Experiment: the critic's findings go back to the maker (2026-12-22)

Open question, not yet decided. After the critic has written its verdict, the maker gets a small extra amount to act on it (`./leftokens fix <name>`). CRITIC.md stays untouched and is still read unedited; the maker adds AFTER-REVIEW.md, one line per finding.

- **The Second Look:** the critic had five findings, including 24 wrong numbers in a table. For $0.47 the maker fixed three, partly fixed one, and left one open and said so. We opened the page in a browser and the wrong number is gone. (The pass was cut short at $0.47 of $2 by a bug in the rig's budget flag, since fixed.)
- **The Missing Tool:** thirteen findings. For $2.01 the maker fixed two wrong-page causes with new tests, corrected its own undercount (25 pages, where it had said 3), moved the padded demand rows aside, and listed four things it tried and could not fix. Its 29 tests pass when we run them.
- **The Shelf:** the critic showed the report's main claim came from an experiment that did not do what it said. The maker agreed, fixed the test, withdrew the old results and redid it on 24 fresh cases; the claim then held, stated more narrowly. This is the strongest case so far for sending findings back: the person gets a corrected answer instead of a warning not to trust one.
- **Cost of coming back late:** about $1.30 of that $2.01 went on re-reading the run's own history, because the pass started an hour after the run ended. Run straight after the critic, it would cost far less.
- A first reading: the pass is cheap next to the run (3% and 13% here) and turns "solid, with a bug" into "solid". The risk is that nobody reviews the fixes, so the maker must list what it did not do, and it did.

## What the Opus 5.6 pilots taught us (2026-12-22)

- **The critic earns its tenth.** In four of five finished pilots it overturned or corrected something the maker's report stated as fact, and in each case it reproduced the good parts too.
- **The maker needs a warning before the end.** A $2 test run was cut off mid-build and left a half-filled page. The spend gauge now says "finish what is in hand" at 80% and "start nothing new" at 90%.
- **The critic needs a floor, and must write early.** With a tenth of a small allotment it was cut off before writing a verdict. It now gets at least $0.60 and writes a provisional verdict first.
- **Small allotments make broken things.** $2 produced a page its own critic called broken. Under roughly $5 a commission should be refused or scoped down by the menu itself.
- **Coming back to a finished run is expensive.** Resuming an hour-old session re-reads its whole history at full price: $1.30 for The Missing Tool and $2.25 for The Shelf before any work. Anything that continues a run should follow it immediately.
- **A cap must kill the tool, not the run.** The first memory cap took the whole run down with the offending process and cost five pilots two hours.
- **A person must be told, not left to ask.** Runs moved out of the launching app stopped reporting to it. The status view (`./leftokens status`) is the first answer; the product needs a push.
