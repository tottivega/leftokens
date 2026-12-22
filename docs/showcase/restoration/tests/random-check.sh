#!/bin/bash
# 40 random problems with random seeds, on the original stack and in the WebAssembly build, then compared.
#   tests/random-check.sh ref|wasm|compare
cd "$(dirname "$0")/.."
python3 tests/gen-random.py
case $1 in
  ref)  for k in 0 1 2 3; do rm -f ref/out/r$k.*; DISPNUM=8$k tools/ref-run.sh tests/jobs-rand-$k.ss r$k 550 & [ $((k%2)) = 1 ] && wait; done; wait ;;
  wasm) for k in 0 1 2 3; do rm -rf ref/wr$k; node tests/wasm-run.mjs tests/jobs-rand-$k.ss ref/wr$k/w & [ $((k%2)) = 1 ] && wait; done; wait ;;
  compare) for k in 0 1 2 3; do python3 tests/compare.py ref/out/r$k ref/wr$k/w ref/random-report-$k.md; done
           grep -h HALTED ref/out/r?.*.trace | wc -l ;;
esac
