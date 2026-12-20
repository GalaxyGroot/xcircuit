# Sourced by build_linux.sh / build_macos.sh.
# Copies the platform-independent part of build_win32 (Tcl scripts, libraries,
# fonts, pixmaps, encodings) into a package directory.  Windows-only files and
# the bundled Windows Tcl/Tk are left out.
overlay_shared() {
  local dest=$1
  ( cd "$ROOT/build_win32" && tar cf - \
      --exclude=tcltk --exclude=xcircuit.dll --exclude=xcircuit.bat \
      --exclude=README_win32.txt --exclude='*.bak' . ) | ( cd "$dest" && tar xf - )
  echo "$VER" > "$dest/version.txt"   # release tag version, shown in the welcome message
}
