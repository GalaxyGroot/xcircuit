#!/bin/bash
# Build xcircuit.dll (32-bit, Tcl flavour) from ./src in a scratch copy.
# Run from an MSYS2 "MINGW32" shell with: mingw-w64-i686-gcc, -tcl, -tk, python.
# Usage: scripts/build_win32_dll.sh <output-dir>      (xcircuit.dll is written there)
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(cd "${1:?output dir required}" && pwd)
W=$ROOT/_work/win32
rm -rf "$W"; mkdir -p "$W"
cp -r "$ROOT/src/." "$W/"
cd "$W"
python "$ROOT/scripts/patch_xc.py" "$W"

PREFIX=C:/XCircuit          # only a fallback: the launcher sets XCIRCUIT_LIB_DIR
T=${MINGW_PREFIX:-/mingw32}
DEFS="-DXC_WIN32 -DHAVE_PUTENV -DDOUBLEBUFFER -DTCL_WRAPPER -DSIZEOF_VOID_P=4 \
-DSIZEOF_UNSIGNED_INT=4 -DSIZEOF_UNSIGNED_LONG=4 -DSIZEOF_UNSIGNED_LONG_LONG=8 -D_MSC_VER \
-DSPICE_EXEC=\"ngspice.exe\" -DGS_EXEC=\"gswin64c.exe\" -DGM_EXEC=\"gm.exe\" \
-DPROG_VERSION=\"3.10\" -DPROG_REVISION=\"46\" -DCAD_DIR=\"$PREFIX\" -DTEMP_DIR=\"C:/Temp\" \
-DSCRIPTS_DIR=\"$PREFIX\" -DBUILTINS_DIR=\"$PREFIX\" -DBUILTINS_FILE=\"\" \
-DUSER_RC_FILE=\".xcircuitrc\" -DPROLOGUE_DIR=\"$PREFIX\" -DPROLOGUE_FILE=\"xcircps2.pro\" \
-DSTARTUP_FILE=\"xcstartup.tcl\" -DLGF_LIB=\"lgf.lps\" -DCYRILLIC_ENC_FILE=\"cyrillic.enc\" \
-DISOLATIN2_ENC_FILE=\"isolatin2.enc\" -DISOLATIN5_ENC_FILE=\"isolatin5.enc\""
CF="-g -O1 -w -include windows.h -include io.h -include fcntl.h -include stdlib.h -include string.h $DEFS -I. -I$T/include"
SRCS="elements events filelist files flate fontfile formats functions graphic help keybindings libraries menucalls netlist ngspice parameter python rcfile render svg schema selection text undo tclxcircuit tkSimple xcircuit w32x11 xcwrap"

mkdir -p obj; fail=0
for s in $SRCS; do
  gcc $CF -c $s.c -o obj/$s.o 2> obj/$s.err || { echo "FAIL $s"; cat obj/$s.err; fail=1; }
done
[ $fail = 0 ] || exit 1
gcc -shared -o xcircuit.dll obj/*.o -L$T/lib -ltk86 -ltcl86 \
    -lgdi32 -luser32 -lcomdlg32 -lcomctl32 -limm32 -lole32 -loleaut32 -luuid -lshell32 -lws2_32
cp xcircuit.dll "$OUT/xcircuit.dll"
echo "built $OUT/xcircuit.dll"
