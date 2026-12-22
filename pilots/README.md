# The pilot rig

Test code for trying commissions. It is deliberately small and will be replaced by the real product.

## What is here

| Path | What it is |
|---|---|
| `briefs/` | One brief per commission. `_common.md` is given to every maker, `_critic.md` to every reviewer |
| `rig/launch.sh` | Starts one commission as a background service with a memory and CPU cap |
| `rig/run.py` | The runner: the maker works until 90% of the allotment is used, then a fresh critic gets the rest |
| `rig/bin/box` | The sandbox every shell command runs in. It hides your home folder and other drives |
| `rig/hook.py` | Shows the model its real spend as it works |
| `rig/supervise.sh` | Restarts runs that die, from where they stopped |
| `rig/rummage.py` | Asks permission, then learns about you for the personal commissions |

## Run a commission

```bash
USD=5 bash rig/launch.sh missing-tool
```

The name is a file in `briefs/` without `.md`. `USD` is the allotment at API list prices (default 15) and `MODEL` picks the model (default `claude-opus-5-6`).

Watch it:

```bash
cat logs/missing-tool/fuel.json
```

Resume it after a crash or reboot:

```bash
USD=5 bash rig/launch.sh missing-tool resume
```

When it finishes, `logs/missing-tool/summary.json` appears. Read `runs/missing-tool/REPORT.md`, then `CRITIC.md`.

## The personal commissions

The Gift, The Shelf, The Deep Dive and The Rival need the private `me/` folder. Create it with:

```bash
python3 rig/rummage.py
```

It asks before looking at anything. The Shelf and The Rival also need a copy of your project in `runs/shelf/project/` or `runs/rival/project/`, and a one-sentence description of it in `me/brief-values.json`:

```json
{ "shelf": { "project": "a game they made and have not touched in five months." } }
```

## Known limits

- Linux or WSL only: it needs `bubblewrap` and systemd user services.
- The sandbox allows internet access, and it can read system files outside your home folder.
- A reboot stops every run. Resume them by hand or with `rig/supervise.sh`.
- Costs are estimated from list prices; on a subscription they show as a share of your limits instead.
