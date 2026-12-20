#!/bin/bash
# Build XCircuit.app (experimental).  Runs on a macOS machine with Homebrew:
#   brew install tcl-tk@8 autoconf libx11 libxt libxpm xorgproto
# Usage: scripts/build_macos.sh <version>   -> dist/XCircuit-<ver>-macos-<arch>.zip
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VER=${1:?version}
ARCH=$(uname -m)
TK=$(brew --prefix tcl-tk@8)
W=$ROOT/_work/macos
rm -rf "$W"; mkdir -p "$W/src" "$ROOT/dist"
cp -r "$ROOT/src/." "$W/src/"
cd "$W/src"
BREW=$(brew --prefix)
export CPPFLAGS="-I$TK/include -I$TK/include/tcl-tk -I$BREW/include"
export LDFLAGS="-L$TK/lib -L$BREW/lib"
chmod +x configure config.guess config.sub install-sh mkinstalldirs missing depcomp 2>/dev/null || true
./configure --with-tcl="$TK/lib" --with-tk="$TK/lib" --with-tclincls="$TK/include" --with-tkincls="$TK/include"
make tcl
SO=$(find . \( -name xcircuit.so -o -name xcircuit.dylib \) -path '*lib/tcl*' | head -1)
[ -n "$SO" ] || { echo "xcircuit library not built"; exit 1; }

APP=$ROOT/_work/pkg/XCircuit.app
rm -rf "$ROOT/_work/pkg"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources/xcircuit" "$APP/Contents/Resources/tcltk/lib"
. "$ROOT/scripts/overlay_common.sh"; overlay_shared "$APP/Contents/Resources/xcircuit"
cp "$SO" "$APP/Contents/Resources/xcircuit/xcircuit.so"
sed "s/@VERSION@/$VER/g" "$ROOT/platform/macos/Info.plist" > "$APP/Contents/Info.plist"
install -m755 "$ROOT/platform/macos/XCircuit" "$APP/Contents/MacOS/XCircuit"

# bundle Tcl/Tk 8.6 so the app does not depend on Homebrew being installed
cp "$TK/bin/wish8.6" "$APP/Contents/MacOS/wish"
cp "$TK/lib/libtcl8.6.dylib" "$TK/lib/libtk8.6.dylib" "$APP/Contents/Frameworks/"
cp -R "$TK/lib/tcl8.6" "$TK/lib/tk8.6" "$TK/lib/tcl8" "$APP/Contents/Resources/tcltk/lib/" 2>/dev/null || true
chmod -R u+w "$APP"
relink() {  # relink <binary> <prefix-to-Frameworks>
  for dep in $(otool -L "$1" | awk '/libtcl8\.6|libtk8\.6/ {print $1}'); do
    install_name_tool -change "$dep" "$2/$(basename "$dep")" "$1"
  done
}
relink "$APP/Contents/MacOS/wish" "@executable_path/../Frameworks"
relink "$APP/Contents/Resources/xcircuit/xcircuit.so" "@loader_path/../../Frameworks"
for l in libtcl8.6.dylib libtk8.6.dylib; do
  install_name_tool -id "@rpath/$l" "$APP/Contents/Frameworks/$l"
  relink "$APP/Contents/Frameworks/$l" "@loader_path"
done
codesign --force --deep -s - "$APP" || echo "ad-hoc signing failed (continuing)"
cd "$ROOT/_work/pkg"
ditto -c -k --keepParent XCircuit.app "$ROOT/dist/XCircuit-$VER-macos-$ARCH.zip"
echo "wrote dist/XCircuit-$VER-macos-$ARCH.zip"
