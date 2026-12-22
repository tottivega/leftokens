#!/bin/bash
# Builds the author's OWN official stack (Chez 9.5.4 + patched SWL 1.3 + Tcl/Tk 8.6 + Metacat 1.2)
# without root, as the ground truth the restoration is compared with.
# Follows the Linux recipe on Marshall's page; every deviation is marked DEVIATION.
cd "$(dirname "$0")/.."; ROOT=$PWD
export HOME=$ROOT/.home
P=$ROOT/ref/prefix; mkdir -p $P ref/build
# DEVIATION: no root, so the -dev packages are unpacked into a private prefix.
for d in ref/debs/*.deb; do dpkg -x $d $P; done
cd ref/build
[ -d ChezScheme ] || cp -r $ROOT/vendor/dl/ChezScheme .
[ -d swl1.3 ] || cp -r $ROOT/vendor/dl/swl1.3 .
chmod -R u+w .
export CPATH=$P/usr/include:$P/usr/include/tcl8.6:$P/usr/include/x86_64-linux-gnu
export LIBRARY_PATH=$P/usr/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu
if [ ! -x $P/bin/scheme ]; then
  cd ChezScheme
  ./configure --installprefix=$P --temproot= 2>&1 | tail -2
  make -j2 > ../chez.log 2>&1 || echo "chez make failed"; make install >> ../chez.log 2>&1; cd ..
  echo "chez: $(echo '(scheme-version)' | $P/bin/scheme -q)"
fi
export PATH=$P/bin:$PATH
cd swl1.3
make Scheme=$P/bin/scheme CFLAGS_EXTRA= > ../swl.log 2>&1 && echo SWL-BUILD-OK || { echo SWL-BUILD-FAILED; tail -15 ../swl.log; }
