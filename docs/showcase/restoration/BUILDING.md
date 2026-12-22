# Metacat 1.2, restored

James B. Marshall's Metacat (GPL v2 or later), running unmodified in a browser. Open `dist/metacat.html`.

This folder is the source of that file. To rebuild it on Linux x86-64 (needs git, curl, gcc, make, Python, Node, uv,
and the package `fonts-liberation`; about 3 GB of disk):

    tools/fetch.sh             # Marshall's original source, checksum-verified
    tools/build-toolchain.sh   # Emscripten 4.0.10 and Chez Scheme 10.2.0
    tools/build-kernel.sh      # Chez Scheme's kernel, compiled to WebAssembly
    tools/build.sh             # dist/metacat.html

- `src/swl-shim.ss`, `src/tk.js`: the replacement for the dead window toolkit. `src/host.*`, `src/main.js`: glue. `src/page.html`: the page.
- `vendor/dl/Metacat-1.2.tgz`: the original program, as downloaded.
- `docs/PROVENANCE.md`: whose it is, licences, evidence. `docs/NOTES.md`: what was broken and how it was fixed.
- `tests/`: the comparison with the author's own stack, which `tools/fetch.sh all` and `tools/build-reference.sh` rebuild.

Chez Scheme's own source is not copied here. It is
https://github.com/cisco/ChezScheme/releases/download/v10.2.0/csv10.2.0.tar.gz
(sha256 b795916d4cfed59240c5f44b1b507a8657efd28e62e72e134d03486e9f3e374a), used without changes.

The new code (`src`, `tools`, `tests`) is under the GPL, version 3 or, at your option, any later version. The combined
`dist/metacat.html` can be passed on under the same terms. The parts keep their own licences: see `licences/`.
