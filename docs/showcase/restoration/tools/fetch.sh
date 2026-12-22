#!/bin/bash
# Fetches the author's originals into vendor/dl and checks them against the checksums recorded on 2026-12-22.
#   tools/fetch.sh        only Metacat 1.2 (enough to build dist/metacat.html)
#   tools/fetch.sh all    also his Chez Scheme, his patched SWL and the Tcl/Tk headers, for the reference build
set -e
cd "$(dirname "$0")/.."; mkdir -p vendor/dl; cd vendor/dl
B=https://science.slc.edu/jmarshall/metacat
get() { [ -f "$1" ] || curl -fsSLO "$B/$1"; echo "$2  $1" | sha256sum -c -; [ -d "$3" ] || tar xzf "$1"; }
get Metacat-1.2.tgz ec73bdc18b4e91f5a9f38fcc5af06028b8d7fe0c4bcfdbcc50e6b3c239971f4d Metacat
[ "$1" = all ] || exit 0
get ChezScheme-9.5.4.tgz 110219fdef069c4c503c3f12c4d257ef52196e18669f026b1eb72aae05ee3a9e ChezScheme
get swl1.3-src-patched-linux.tgz 58b9382066ef6ce87843fcf6dbbc11905231680ec0a4afa9e9f3c4cdbb5086f1 swl1.3
mkdir -p ../../ref/debs; cd ../../ref/debs
ls ./*.deb >/dev/null 2>&1 || apt-get download libncurses-dev libtcl8.6 libtk8.6 libx11-dev tcl8.6-dev tk8.6-dev uuid-dev
