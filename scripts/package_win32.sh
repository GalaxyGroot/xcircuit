#!/bin/bash
# Zip the runnable Windows tree (build_win32, bundled Tcl/Tk) -> dist/XCircuit-<ver>-win32.zip
# Usage: scripts/package_win32.sh <version> [path-to-fresh-xcircuit.dll]
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VER=${1:?version}; DLL=$2
S=$ROOT/_work/pkg/XCircuit-win32
rm -rf "$ROOT/_work/pkg"; mkdir -p "$S" "$ROOT/dist"
cp -r "$ROOT/build_win32/." "$S/"
[ -n "$DLL" ] && [ -f "$DLL" ] && cp "$DLL" "$S/xcircuit.dll"
echo "$VER" > "$S/version.txt"   # release tag version, shown in the welcome message
cd "$ROOT/_work/pkg"
rm -f "$ROOT/dist/XCircuit-$VER-win32.zip"
if command -v zip >/dev/null; then zip -qr "$ROOT/dist/XCircuit-$VER-win32.zip" XCircuit-win32
else 7z a -tzip -bso0 "$ROOT/dist/XCircuit-$VER-win32.zip" XCircuit-win32; fi
echo "wrote dist/XCircuit-$VER-win32.zip"
