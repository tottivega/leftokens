# Security

leftokens lets a model work alone on your machine for hours, so it is worth being clear about what protects you and what does not.

## What the rig does

- **Every shell command the model runs goes through a sandbox** (`pilots/rig/bin/box`, built on bubblewrap). Inside it your home folder, `/mnt`, `/media`, `/tmp` and `/run` are replaced with empty folders. The model can write only in its own run folder. A drive mounted somewhere else is not hidden.
- **File tools are limited to the run folder.** Reads, searches and writes elsewhere are refused. We tested this after finding that searches were not confined at first.
- **Each run has a memory and CPU cap**, enforced by systemd, so a runaway process cannot take the machine down.
- **Your API key is removed from the run's environment.**
- **The about-me step uses a model that can only read.** It has no shell, no web access and cannot write files. Files with well-known secret names (keys, `.env`, credentials, password stores, shell history, browser profiles) are blocked by a list in `pilots/rig/rummage.py`. Through connectors it can only search: it sees subjects, senders, titles, dates and the short previews a search returns, and cannot open a message or document. leftokens keeps its summary and a log of the files and searches it used. The session itself is not saved to disk.

## What it does not do

- **The network is not isolated.** The model needs the internet to research and to install tools, and the sandbox shares your machine's network. So a run can also reach services on your own machine (`localhost`: databases, dev servers) and devices on your local network. It is told never to post, push, sign up or contact anyone, but nothing enforces that.
- **Everything the model reads is sent to Anthropic to be processed**, as with any use of Claude. That includes your about-me text, which is given to the personal commissions, and they have internet access.
- **System files outside your home folder are readable** inside the sandbox.
- **Web pages and downloaded files can contain instructions aimed at the model.** The sandbox limits what a misled model could reach; it does not stop it being misled.
- **The block list is a list of known names, not a guarantee.** The about-me step can open any file whose name does not look secret. If a notes file holds a password, the model may read it. It is told to leave such things out of its summary, and in our test it did.

Run it on a machine and an account you would be comfortable giving a careful stranger, and read `REPORT.md` and `CRITIC.md` before you use anything a run produced.

## Reporting a problem

If you find a way for a run to read or change something outside its folder, or to leak anything from the about-me step, please report it privately through GitHub's "Report a vulnerability" button on the Security tab instead of opening a public issue. You will get a reply within a week.
