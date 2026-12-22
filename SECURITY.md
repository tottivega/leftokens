# Security

leftokens lets a model work alone on your machine for hours, so it is worth being clear about what protects you and what does not.

## What the rig does

- **Every shell command the model runs goes through a sandbox** (`pilots/rig/bin/box`, built on bubblewrap). Inside it your home folder, other drives and local sockets are replaced with empty folders. The model can write only in its own run folder.
- **File tools are limited to the run folder.** Reads and writes elsewhere are refused.
- **Each run has a memory and CPU cap**, enforced by systemd, so a runaway process cannot take the machine down.
- **Your API key is removed from the run's environment.**
- **The about-me step uses a model that can only read.** It has no shell, no web access and cannot write files. Keys, `.env` files and credentials are blocked by rule, and only its short summary is kept.

## What it does not do

- **The sandbox allows internet access.** The model needs it to research and to install tools. It is told never to post, push, sign up or contact anyone, but nothing enforces that.
- **System files outside your home folder are readable** inside the sandbox.
- **Web pages and downloaded files can contain instructions aimed at the model.** The sandbox limits what a misled model could reach; it does not stop it being misled.
- **The about-me step can open any file whose name does not look secret.** If a notes file holds a password, the model may read it. It is told to leave such things out of its summary, and in our test it did.

Run it on a machine and an account you would be comfortable giving a careful stranger, and read `REPORT.md` and `CRITIC.md` before you use anything a run produced.

## Reporting a problem

If you find a way for a run to read or change something outside its folder, or to leak anything from the about-me step, please report it privately through GitHub's "Report a vulnerability" button on the Security tab instead of opening a public issue. You will get a reply within a week.
