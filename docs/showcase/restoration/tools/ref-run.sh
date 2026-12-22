#!/bin/bash
# Runs the ORIGINAL Metacat on the original stack (Chez 9.5.4 + SWL + real Tk) in a virtual X display.
#   tools/ref-run.sh driver.ss out-name [seconds]
# driver.ss is loaded after metacat.ss, in SWL's own load thread.
cd "$(dirname "$0")/.."; ROOT=$PWD
export HOME=$ROOT/.home
DRV=$ROOT/$1; OUT=$2; SECS=${3:-60}; D=${DISPNUM:-77}
[ -d ref/Metacat ] || { cp -r vendor/dl/Metacat ref/Metacat; }
mkdir -p ref/out
cat > ref/start-$OUT.ss <<EOF
(define *platform* 'linux)
(define *metacat-directory* "$ROOT/ref/Metacat/")
(define *file-dialog-directory* "$ROOT/ref/out/")
(define *drv-out* "$ROOT/ref/out/$OUT")
(define *drv-root* "$ROOT/")
(load "$ROOT/ref/Metacat/metacat.ss")
(load "$DRV")
EOF
Xvfb :$D -screen 0 1920x1200x24 -dpi 96 -nolisten tcp >/dev/null 2>&1 & XV=$!
sleep 1
export DISPLAY=:$D TCL_LIBRARY=/usr/share/tcltk/tcl8.6 TK_LIBRARY=/usr/share/tcltk/tk8.6
export SWL_ROOT=$ROOT/ref/build/swl1.3/lib SWL_LIBRARY=$ROOT/ref/build/swl1.3/lib/a6le
timeout $SECS ref/prefix/bin/scheme -b $SWL_LIBRARY/swl.boot ref/start-$OUT.ss > ref/out/$OUT.log 2>&1 </dev/null &
P=$!
if [ -n "$SHOT" ]; then sleep $SHOT; python3 tools/xshot.py :$D ref/out/$OUT.png; fi
wait $P; echo "exit $?"; kill $XV
tail -c 1500 ref/out/$OUT.log
