The commission: bug whisperer.

Open source maintainers are buried in bug reports nobody has managed to reproduce, and in AI pull requests nobody asked for. Do the part that actually helps. Pick one active open source project, and turn as many of its stuck, vague or unconfirmed bug reports as you can into something a maintainer can act on in a minute: a minimal script that fails for the reason reported, the exact versions, and where you can find it, the cause and the commit that introduced it.

Choose the project yourself. It should be widely relied on, build and run in this sandbox, have real unconfirmed reports, and not have a policy that refuses AI-assisted contributions; read its contributing guide and note what it says. Prefer depth in one project over a tour of many.

A report that cannot be reproduced, or that is already fixed, is also a useful finding if you show the evidence. A wrong confirmation costs a maintainer more than silence, so re-run each script from a clean state before you claim it, and say how sure you are.

Leave one folder per bug with the script and a short report a maintainer could paste into the issue, and an INDEX.md that ranks them by value with one line each.
