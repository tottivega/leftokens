# The pilot rig

Test code for trying commissions. It is deliberately small and will be replaced by the real product.

## What is here

| Path | What it is |
|---|---|
| `briefs/` | One brief per commission. `_common.md` is given to every maker, `_critic.md` to every reviewer |
| `leftokens` | The one command you use; the rest are its parts |
| `rig/launch.sh` | Starts one commission as a background service with a memory and CPU cap |
| `rig/status.py` | The status view |
| `rig/autoresume.sh` | Carries on interrupted runs, also after a reboot |
| `rig/check.sh` | The checks every pull request must pass |
| `rig/preflight.py` | Checks a run has what it needs before anything is spent, and fills the briefs' `<<tokens>>` |
| `rig/run.py` | The runner: the maker works until about 90% of the allotment is used, then a fresh critic gets the rest (at least $0.60) |
| `rig/bin/box` | The sandbox every shell command runs in. It hides your home folder and other drives |
| `rig/hook.py` | Shows the model its real spend as it works |
| `rig/supervise.sh` | Restarts runs that die, from where they stopped |
| `rig/rummage.py` | Asks permission, then learns about you for the personal commissions |

## Commands

```bash
./leftokens
```

With no arguments it lists everything it can do. The main ones:

| Command | What it does |
|---|---|
| `./leftokens doctor` | Checks that everything it needs is installed |
| `./leftokens menu` | Lists the commissions (the files in `briefs/`) |
| `./leftokens run missing-tool --usd 5` | Starts one in the background. `--usd` is the allotment at API list prices (default 15); `--model` picks the model (default `claude-opus-5-6`) |
| `./leftokens status` | Every run: alive or not, what it is doing, what it has spent |
| `./leftokens resume` | Carries on runs that were interrupted by a crash or reboot |
| `./leftokens autoresume on` | Does that by itself every two minutes, also after a reboot |
| `./leftokens stop missing-tool` | Stops a run and keeps its files |

To run the same commission twice, give the second run a suffix: `./leftokens run missing-tool@2`.

When a run finishes, read `runs/<name>/REPORT.md`, then `CRITIC.md`. `logs/<name>/summary.json` has the costs.

## The personal commissions

The Gift, The Shelf, The Deep Dive and The Rival need the private `me/` folder. Create it with:

```bash
./leftokens about-me
```

It asks before looking at anything. The Shelf and The Rival also need a copy of your project in `runs/shelf/project/` or `runs/rival/project/`, and a one-sentence description of it in `me/brief-values.json`:

```json
{ "shelf": { "project": "a game they made and have not touched in five months." } }
```

## Known limits

- Linux or WSL only: it needs `bubblewrap` and systemd user services. On Ubuntu 24.04 and later the sandbox may need a system setting changed; `./leftokens doctor` tells you.
- The sandbox does not isolate the network: a run can reach the internet, your machine's own services and your local network. It can read system files outside your home folder.
- A reboot stops every run. `./leftokens autoresume on` carries them on.
- Two copies of the repo on one machine share run names, so use different names in each.
- Costs are estimated from list prices; on a subscription they show as a share of your limits instead.
