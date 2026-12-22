#!/bin/bash
# Playwright's WebKit (the engine of Safari) needs system libraries that need root to install.
# This unpacks them into toolchain/wk instead. Then: source toolchain/wk/env; node tests/e2e.mjs webkit
cd "$(dirname "$0")/.."; ROOT=$PWD; export HOME=$ROOT/.home
export PLAYWRIGHT_BROWSERS_PATH=$HOME/.cache/ms-playwright
W=$ROOT/toolchain/wk; mkdir -p $W/debs $W/root
PK=$(cd toolchain/pw && npx playwright install-deps --dry-run webkit 2>/dev/null | awk "/^  [a-z]/{print \$1}" | grep -vE "xvfb|xserver|soundfont|^fonts" | sort -u)
echo "wanted: $(echo $PK | wc -w) packages"
cd $W/debs
# with their dependencies, leaving out what is installed already
apt-get install -s --no-install-recommends $PK 2>/dev/null | awk '/^Inst/{print $2}' > list
echo "missing: $(wc -l < list)"
xargs -r -n 40 apt-get download < list > dl.log 2>&1
for d in *.deb; do dpkg -x "$d" $W/root; done
L=$W/root/usr/lib/x86_64-linux-gnu
cat > $W/env <<EOF
export LD_LIBRARY_PATH=$L:$L/blas:$L/lapack:$L/pulseaudio GST_PLUGIN_SYSTEM_PATH=$L/gstreamer-1.0
export PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1
EOF
. $W/env
B=$(ls -d $PLAYWRIGHT_BROWSERS_PATH/webkit*/ | head -1)
echo "still missing:"; find $B -name 'MiniBrowser' -o -name 'WPEWebProcess' -o -name 'WebKit*Process' -o -name '*.so*' | xargs -r ldd 2>/dev/null | grep 'not found' | sort -u | head -20
for d in $PLAYWRIGHT_BROWSERS_PATH/webkit*/minibrowser-wpe/sys/lib; do find $W/root -name "*.so*" \( -type f -o -type l \) -exec ln -sf -t $d {} +; done  # the launcher only looks here
