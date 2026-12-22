# Contributing

Thank you for wanting to help. This project is early, so ideas count as much as code.

## Ways to help

- **Suggest a commission.** Open an issue with the "Commission idea" form. A good commission can be done by a model working alone for hours, can be checked by someone other than the model that made it, and leaves something a person is glad to find.
- **Report a problem.** Open an issue with the "Bug report" form. Say what you ran, what you expected and what happened.
- **Share a run.** If you ran a commission, tell us what came back and what the critic said, including when it disappointed. Failed runs are how the menu improves.
- **Send a pull request.** Fixes, a new brief, or support for another system are all welcome.

## Pull requests

1. For anything larger than a small fix, open an issue first so we can agree on the direction.
2. Branch from `main` and keep each pull request to one change.
3. Run `bash pilots/rig/check.sh`. The same checks run on every pull request.
4. Say what you changed, why, and how you checked it. If you changed a brief or the rig, run one small commission (`--usd 2` is enough) and say what happened.
5. If a model wrote the change, that is fine. You are still the one vouching for it: read it and run it before you send it.

`main` only changes through pull requests, and a maintainer reviews each one.

## What must never be committed

- Anything from `me/`, `pilots/runs/` or `pilots/logs/`. They are ignored by git on purpose: they hold personal details and run output.
- Names, paths or details of a real person or their project in a brief. Briefs use `<<tokens>>` that are filled from the private `me/` folder when a run starts.
- Keys, passwords or tokens.

## How decisions are recorded

[DESIGN.md](DESIGN.md) holds the principles the project has agreed on and the questions still open. If your change goes against one of them, say so in the issue and make the case; several of them were changed by exactly that.

## Being decent

Be kind and assume good intent. Criticise work, not people. Maintainers may remove comments or block accounts that make the project unpleasant for others.
