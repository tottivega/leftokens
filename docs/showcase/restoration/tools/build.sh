#!/bin/bash
# Builds dist/metacat.html from vendor/ (original source) + src/ (the replacement GUI layer).
# Needs tools/build-toolchain.sh and tools/build-kernel.sh to have run once.
set -e
cd "$(dirname "$0")/.."; ROOT=$PWD; export HOME=$ROOT/.home
mkdir -p build/so build/chunked/o dist
K=$ROOT/toolchain/em64; S="toolchain/pb64host/pb64l/bin/pb64l/scheme --script"
$S tools/compile.ss $ROOT/ > build/compile.log 2>&1 || { tail -20 build/compile.log; exit 1; }
$S tools/chunk.ss $ROOT/
. toolchain/emsdk/emsdk_env.sh 2>/dev/null
[ -d build/fonts ] || bash tools/fonts.sh
cc1() { # recompile a chunk only when its C text changed
  local f=$1 o=build/chunked/o/$(basename $1 .c); local h=$(md5sum < $f)
  [ -e $o.o ] && [ "$(cat $o.md5 2>/dev/null)" = "$h" ] && return
  emcc -DPORTABLE_BYTECODE -O2 -I$K -Itoolchain/emhost/c -Itoolchain/emhost/lz4/lib -s USE_ZLIB=1 -c $f -o $o.o && echo "$h" > $o.md5
}
export -f cc1; export K
ls build/chunked/*.c | xargs -P2 -I{} bash -c 'cc1 {}'
emcc -O3 -I$K src/host.c build/chunked/o/*.o $K/libkernel.a toolchain/emhost/em-pb/lz4/lib/liblz4.a -o build/chez.js \
  -s USE_ZLIB=1 -s ALLOW_MEMORY_GROWTH=1 -s INITIAL_MEMORY=134217728 -s STACK_SIZE=4194304 \
  -s MODULARIZE=1 -s EXPORT_NAME=ChezModule -s EXPORTED_RUNTIME_METHODS=ccall,FS,UTF8ToString,stringToNewUTF8 \
  -s FORCE_FILESYSTEM=1 -s ENVIRONMENT=web,node -s EXPORTED_FUNCTIONS=_malloc,_free
ls -la build/chez.* build/chunked/*.boot
bash tools/pack-source.sh
node tools/bundle.mjs
