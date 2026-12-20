#!/bin/bash
# Build the Linux tarball.  Needs: build-essential tcl8.6-dev tk8.6-dev libx11-dev libxt-dev
#   libxpm-dev zlib1g-dev   (see .github/workflows/build.yml); "cairo" also needs
#   libcairo2-dev libfontconfig1-dev
# Usage: scripts/build_linux.sh <version> [plain|cairo]
#   -> dist/XCircuit-<ver>-linux-<cpu>[-cairo].tar.gz   (default: plain, no Cairo)
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VER=${1:?version}
ARCH=$(uname -m)
VARIANT=${2:-plain}
SUFFIX=""; CAIROOPT=--without-cairo
if [ "$VARIANT" = cairo ]; then SUFFIX=-cairo; CAIROOPT=--with-cairo; fi
W=$ROOT/_work/linux
rm -rf "$W"; mkdir -p "$W" "$ROOT/dist"
mkdir -p "$W/src"; cp -r "$ROOT/src/." "$W/src/"
cd "$W/src"
chmod +x configure config.guess config.sub install-sh mkinstalldirs missing depcomp 2>/dev/null || true
# plain: X11 drawing, fewer run-time libraries, fast on VMs/Raspberry Pi; cairo: smooth lines
./configure $CAIROOPT --with-tcl=/usr/lib/tcl8.6 --with-tk=/usr/lib/tk8.6
make tcl
SO=$(find . -name xcircuit.so -path '*lib/tcl*' | head -1)
[ -n "$SO" ] || { echo "xcircuit.so not built"; exit 1; }
S=$ROOT/_work/pkg/xcircuit-$VER-linux$SUFFIX
rm -rf "$ROOT/_work/pkg"; mkdir -p "$S"
. "$ROOT/scripts/overlay_common.sh"; overlay_shared "$S"
cp "$SO" "$S/xcircuit.so"
echo "$ARCH" > "$S/ARCH"
[ "$VARIANT" = cairo ] && echo cairo > "$S/CAIRO"
install -m755 "$ROOT/platform/linux/xcircuit" "$S/xcircuit"
install -m755 "$ROOT/platform/linux/runme.sh" "$S/runme.sh"
cd "$ROOT/_work/pkg"
tar czf "$ROOT/dist/XCircuit-$VER-linux-$ARCH$SUFFIX.tar.gz" "xcircuit-$VER-linux$SUFFIX"
echo "wrote dist/XCircuit-$VER-linux-$ARCH$SUFFIX.tar.gz"
