#!/bin/bash
# Fetches Emscripten + Chez Scheme and builds (1) a native host Chez and
# (2) nothing else -- the wasm program is linked by tools/build.sh.
# Everything lands in ./toolchain (about 2 GB, disposable).
set -e
cd "$(dirname "$0")/.."; ROOT=$PWD
mkdir -p toolchain && cd toolchain
export HOME=$ROOT/.home
[ -d emsdk ] || git clone -q --depth 1 https://github.com/emscripten-core/emsdk
cd emsdk && ./emsdk install 4.0.10 && ./emsdk activate 4.0.10 && cd ..
CHEZ=10.2.0
[ -d csv$CHEZ ] || { curl -sLO https://github.com/cisco/ChezScheme/releases/download/v$CHEZ/csv$CHEZ.tar.gz; tar xzf csv$CHEZ.tar.gz; }
[ -x host/bin/scheme ] || { rm -rf hostbuild; cp -r csv$CHEZ hostbuild; cd hostbuild; ./configure --installprefix=$ROOT/toolchain/host --disable-x11 --disable-curses; nice make -j2; make install; cd ..; }
echo TOOLCHAIN-OK
