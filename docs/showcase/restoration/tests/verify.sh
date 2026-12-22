#!/bin/bash
# The whole comparison of dist's program with the author's original stack: 40 random problems, then the 29 chosen ones.
# Needs tools/build-reference.sh and tools/build.sh. Two processes at a time.   tests/verify.sh [noref]
cd "$(dirname "$0")/.."
[ "$1" = noref ] || tests/random-check.sh ref > ref/r.log 2>&1
[ -f ref/out/all.run1.trace ] || tools/ref-run.sh tests/jobs-all.ss all 1500 > ref/all.log 2>&1
rm -rf ref/wasm; node tests/wasm-run.mjs tests/jobs-all.ss ref/wasm/w > ref/wasm.log 2>&1 &
for k in 0 1 2 3; do rm -rf ref/wr$k; node tests/wasm-run.mjs tests/jobs-rand-$k.ss ref/wr$k/w > ref/wr$k.log 2>&1; done
wait
{ echo "# Original stack against the restoration"; echo; echo "## 29 chosen problems"; echo; python3 tests/compare.py ref/out/all ref/wasm/w
  echo; echo "## 40 random problems, at most 3000 codelets each"
  for k in 0 1 2 3; do echo; python3 tests/compare.py ref/out/r$k ref/wr$k/w; done
  echo; echo "Problems on which Metacat halted on its own bug (original stack, then restoration):"; echo; echo '```'
  grep -H HALTED ref/out/r?.*.trace ref/wr?/*.trace; echo '```'; } > docs/comparison.md
tail -20 docs/comparison.md
