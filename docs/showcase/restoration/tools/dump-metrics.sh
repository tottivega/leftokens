#!/bin/bash
# Regenerates src/metrics.ss and src/metrics.js from a real Tk at 96 dpi.
cd "$(dirname "$0")/.."
Xvfb :79 -screen 0 1600x1200x24 -dpi 96 >/dev/null 2>&1 & X=$!; sleep 1
DISPLAY=:79 wish tools/dump-metrics.tcl src/metrics.ss src/metrics.js; kill $X
