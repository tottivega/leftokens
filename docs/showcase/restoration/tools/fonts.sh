#!/bin/bash
# Subsets the Liberation fonts (OFL 1.1) to printable ASCII. Their internal names are dropped,
# because the licence reserves the name "Liberation" for unmodified copies.
cd "$(dirname "$0")/.."; mkdir -p build/fonts; export HOME=$PWD/.home
for f in Sans Serif; do for s in Regular Bold Italic BoldItalic; do
  uv tool run --with brotli --from fonttools pyftsubset /usr/share/fonts/truetype/liberation/Liberation$f-$s.ttf \
    --unicodes=U+0020-007E,U+2013,U+2019,U+201C,U+201D,U+2026,U+2192 --flavor=woff2 --name-IDs= --layout-features= --output-file=build/fonts/$f-$s.woff2
done; done; ls -la build/fonts
