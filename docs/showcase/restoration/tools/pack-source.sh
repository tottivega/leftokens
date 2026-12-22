#!/bin/bash
# Makes build/source.tar.gz (what "Save the source code" in the About panel gives you)
# and build/licences.txt (what its "Licences" section shows).
set -e
cd "$(dirname "$0")/.."; mkdir -p licences build
cpif() { [ -f "$1" ] && cp "$1" "licences/$2" || [ -f "licences/$2" ]; }
cpif vendor/dl/Metacat/LICENSE Metacat-GPL-2.0-or-later.txt
cpif toolchain/csv10.2.0/LICENSE ChezScheme-Apache-2.0.txt
cpif toolchain/csv10.2.0/NOTICE ChezScheme-NOTICE.txt
cpif toolchain/csv10.2.0/lz4/lib/LICENSE LZ4-BSD-2-Clause.txt
cpif toolchain/csv10.2.0/zlib/LICENSE zlib.txt
cpif toolchain/emsdk/upstream/emscripten/LICENSE Emscripten-MIT.txt
cpif /usr/share/doc/fonts-liberation/copyright Liberation-fonts-OFL-1.1.txt
: > build/licences.txt
for f in licences/*.txt; do printf '\n===== %s =====\n\n' "$(basename "$f" .txt)" >> build/licences.txt; cat "$f" >> build/licences.txt; done
tar --sort=name --mtime=2026-12-22 --owner=0 --group=0 --numeric-owner --transform 's,^,metacat-restoration/,' \
  --exclude=__pycache__ --exclude=docs/marshall-2003 -cf - README.md src tools tests docs licences vendor/dl/Metacat-1.2.tgz | gzip -9n > build/source.tar.gz
ls -la build/source.tar.gz build/licences.txt
