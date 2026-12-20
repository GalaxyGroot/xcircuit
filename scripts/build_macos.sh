#!/bin/bash
# Build XCircuit.app (experimental, X11 flavour: needs XQuartz at runtime).
# Aqua Tk cannot be used: XCircuit draws through Xlib, so Tcl/Tk 8.6 is built from
# source here with X11 support, and the stock XCircuit source is compiled against it.
# Runs on macOS with Homebrew:  brew install autoconf libx11 libxt libxpm xorgproto dylibbundler
# Usage: scripts/build_macos.sh <version>   -> dist/XCircuit-<ver>-macos-<arch>.zip
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VER=${1:?version}
ARCH=$(uname -m)
TCLV=8.6.14
BREW=$(brew --prefix)
W=$ROOT/_work/macos
P=$W/tcltk                       # private Tcl/Tk install prefix
rm -rf "$W"; mkdir -p "$W/src" "$ROOT/dist"

echo "=== Tcl/Tk $TCLV (X11)"
cd "$W"
for p in tcl tk; do
  curl -fsSL -o $p.tgz "https://downloads.sourceforge.net/project/tcl/Tcl/$TCLV/$p$TCLV-src.tar.gz"
  tar xzf $p.tgz
done
( cd tcl$TCLV/unix && ./configure --prefix="$P" --enable-64bit && make -j4 && make install )
( cd tk$TCLV/unix && ./configure --prefix="$P" --with-tcl="$P/lib" --enable-64bit --enable-aqua=no \
    --with-x --x-includes="$BREW/include" --x-libraries="$BREW/lib" && make -j4 && make install )
ls "$P/bin" "$P/lib" | head -20

echo "=== XCircuit"
cp -r "$ROOT/src/." "$W/src/"
cd "$W/src"
# scratch copy only: macOS's SDK already defines caddr_t as char *
perl -pi -e 's/^typedef void \*\s*caddr_t;/#ifndef __APPLE__\ntypedef void * caddr_t;\n#endif/' xcircuit.h
grep -n -B1 -A1 "caddr_t" xcircuit.h | head -6
chmod +x configure config.guess config.sub install-sh mkinstalldirs missing depcomp 2>/dev/null || true
export CPPFLAGS="-I$P/include -I$BREW/include"
# Apple clang turns old-C idioms into hard errors; this code base predates that
export CFLAGS="-g -O1 -w -Wno-implicit-function-declaration -Wno-int-conversion -Wno-incompatible-pointer-types -Wno-incompatible-function-pointer-types"
export LDFLAGS="-L$P/lib -L$BREW/lib"
./configure --with-tcl="$P/lib" --with-tk="$P/lib" --with-tclincls="$P/include" --with-tkincls="$P/include" \
    --x-includes="$BREW/include" --x-libraries="$BREW/lib"
set -o pipefail
make tcl CFLAGS="$CFLAGS" 2>&1 | tee "$W/make.log" || { echo "=== compile errors:"; grep -n -A3 "error:" "$W/make.log" | head -60; exit 1; }
SO=$(find . \( -name xcircuit.so -o -name xcircuit.dylib \) -path '*lib/tcl*' | head -1)
[ -n "$SO" ] || { echo "xcircuit library not built"; exit 1; }

echo "=== App bundle"
APP=$ROOT/_work/pkg/XCircuit.app
rm -rf "$ROOT/_work/pkg"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources/xcircuit" "$APP/Contents/Resources/tcltk/lib"
. "$ROOT/scripts/overlay_common.sh"; overlay_shared "$APP/Contents/Resources/xcircuit"
cp "$SO" "$APP/Contents/Resources/xcircuit/xcircuit.so"
sed "s/@VERSION@/$VER/g" "$ROOT/platform/macos/Info.plist" > "$APP/Contents/Info.plist"
install -m755 "$ROOT/platform/macos/XCircuit" "$APP/Contents/MacOS/XCircuit"
cp "$P/bin/wish8.6" "$APP/Contents/MacOS/wish"
cp -R "$P/lib/tcl8.6" "$P/lib/tk8.6" "$APP/Contents/Resources/tcltk/lib/"
[ -d "$P/lib/tcl8" ] && cp -R "$P/lib/tcl8" "$APP/Contents/Resources/tcltk/lib/" || true
chmod -R u+w "$APP"
# copy every non-system dylib (Tcl, Tk, libX11, ...) into Frameworks and relink
dylibbundler -of -b -cd -d "$APP/Contents/Frameworks" -p @executable_path/../Frameworks \
  -x "$APP/Contents/MacOS/wish" -x "$APP/Contents/Resources/xcircuit/xcircuit.so"
codesign --force --deep -s - "$APP" || echo "ad-hoc signing failed (continuing)"
cd "$ROOT/_work/pkg"
ditto -c -k --keepParent XCircuit.app "$ROOT/dist/XCircuit-$VER-macos-$ARCH.zip"
echo "wrote dist/XCircuit-$VER-macos-$ARCH.zip"
