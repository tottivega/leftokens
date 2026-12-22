#!/bin/bash
# Rebuilds dist/metacat.html in an empty folder from nothing but the source archive carried inside it, following README.md.
cd "$(dirname "$0")/.."; ROOT=$PWD
rm -rf rebuild; mkdir rebuild; node -e '
const h = require("fs").readFileSync("dist/metacat.html", "utf8"), m = /ASSETS\.source="([^"]+)"/.exec(h);
require("fs").writeFileSync("rebuild/source.tar.gz", Buffer.from(m[1], "base64"));'
cd rebuild; tar xzf source.tar.gz; cd metacat-restoration
for s in fetch build-toolchain build-kernel build; do
  t=$(date +%s); tools/$s.sh > ../$s.log 2>&1 && echo "$s ok, $(( $(date +%s) - t )) s" || { echo "$s FAILED"; tail -15 ../$s.log; exit 1; }
done
ls -l dist/metacat.html $ROOT/dist/metacat.html; sha256sum dist/metacat.html $ROOT/dist/metacat.html build/chez.wasm $ROOT/build/chez.wasm build/chunked/metacat.boot $ROOT/build/chunked/metacat.boot | cut -c1-120
