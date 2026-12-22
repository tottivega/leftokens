#!/bin/bash
# Compares the browser build's maths functions with this machine's C library, bit for bit.
cd "$(dirname "$0")/.."
tests/n1.sh tests/jobs-libm.ss libm > /dev/null 2>&1
node tests/wasm-run.mjs tests/jobs-libm.ss ref/libm/w > /dev/null
python3 tests/libm.py ref/new/libm.libm ref/libm/w.libm
