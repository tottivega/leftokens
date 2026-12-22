#!/bin/bash
# (1) boot files for the pb64l machine type (portable bytecode, 64-bit little-endian);
# (2) a native Chez that runs and generates pb64l code, used as the compiler;
# (3) the Chez kernel itself compiled by Emscripten for pb64l (toolchain/em64/libkernel.a).
# pb64l rather than plain pb because only it can be pre-compiled to C ("pbchunks"), and
# 64-bit words keep every number identical to the original x86-64 program.
set -e
cd "$(dirname "$0")/.."; ROOT=$PWD; export HOME=$ROOT/.home
cd toolchain; V=csv10.2.0
if [ ! -e hostbuild/boot/pb64l/petite.boot ]; then (cd hostbuild; nice bin/zuo . bootquick pb64l); fi
if [ ! -x pb64host/pb64l/bin/pb64l/scheme ]; then
  rm -rf pb64host; cp -r $V pb64host; cp -r hostbuild/boot/pb64l pb64host/boot/
  (cd pb64host; ./configure -m=pb64l --disable-x11 --disable-curses; nice make -j2) || true
fi
ls pb64host/pb64l/bin/pb64l/
. emsdk/emsdk_env.sh 2>/dev/null
if [ ! -e emhost/em-pb/boot/pb/libkernel.a ]; then
  rm -rf emhost; cp -r $V emhost
  (cd emhost; ./configure --pb --emscripten --empetite CFLAGS="-O3"; nice make -j2) || true
fi
if [ ! -e em64/libkernel.a ]; then
  mkdir -p em64/o; cd em64
  B=$ROOT/toolchain/pb64host/boot/pb64l; [ -e $B/scheme.h ] || B=$ROOT/toolchain/pb64host/pb64l/boot/pb64l
  cp $B/petite.boot $B/*.h .; cp $B/*.inc . 2>/dev/null || true
  cp ../emhost/em-pb/c/config.h .
  for f in $(ls ../emhost/em-pb/c/*.o | xargs -n1 basename | sed 's/\.o$//'); do
    [ $f = main ] && continue
    emcc -DPORTABLE_BYTECODE -I. -I../emhost/c -I../emhost/em-pb/lz4/lib -I../emhost/lz4/lib -O3 -s USE_ZLIB=1 -c ../emhost/c/$f.c -o o/$f.o
  done
  emar rc libkernel.a o/*.o; cd ..
fi
echo KERNEL-OK
