# Showcase: The Restoration

**[Open it in your browser](https://tottivega.github.io/leftokens/showcase/restoration/metacat.html)** (8 MB, then it works offline). Press one of the "Pick one to watch" buttons.

This folder is what one leftokens commission left behind, as it left it. A model working alone on about $15 of usage chose this program, restored it, and wrote the report. A second model then tried to break it and wrote the review. Nothing here was edited afterwards, except that four screenshots from 2003 with no stated licence were left out.

## What it is

Metacat answers puzzles like "if abc changes to abd, what does xyz change to?". James B. Marshall wrote it for his 1999 PhD, building on Copycat by Melanie Mitchell and Douglas Hofstadter. To run it you needed an old Scheme and a window toolkit nobody maintains, or a virtual machine. Here his own source files run unmodified in a web page, on Chez Scheme compiled to WebAssembly. Only the window layer was rewritten.

## Read these

- [REPORT.md](REPORT.md): the maker's own account, including what it did not check.
- [CRITIC.md](CRITIC.md): the reviewer's verdict, unedited. Its verdict was "impressive", with corrections: the original was hard to run, not lost; other ports existed first; and one of the report's counts was off.
- [BUILDING.md](BUILDING.md): how to rebuild the page from source. In it and in the report, `dist/metacat.html` means `metacat.html` in this folder.
- [docs/PROVENANCE.md](docs/PROVENANCE.md): whose work this is and under which licences.

## Whose it is

Metacat is James B. Marshall's, released under the GPL, version 2 or later. His page is at science.slc.edu/~jmarshall/metacat. The new code in `src`, `tools` and `tests` is under the GPL, version 3 or later. The other parts keep their own licences, in `licences/`. The rest of the leftokens repository is MIT; this folder is not.

This restoration was made without Professor Marshall's involvement. If you are him, or know him, we would be glad to hear from you through an issue on this repository.
