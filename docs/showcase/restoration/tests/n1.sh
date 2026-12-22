#!/bin/bash
# tests/n1.sh jobs.ss outname [secs] : native headless run of the unmodified source on the shim
cd "$(dirname "$0")/.."; mkdir -p ref/new; rm -f ref/new/$2.*
timeout ${3:-100} toolchain/host/bin/scheme --script tests/native-run.ss $PWD/ $PWD/ref/new/$2 $1 2>&1 | tail -15; cat ref/new/$2.summary
