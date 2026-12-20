#!/bin/sh
# runme.sh - get XCircuit ready on this computer, then start it.
#
#   ./runme.sh                 install what is missing, add a menu entry, start XCircuit
#   ./runme.sh myfile.ps       same, and open myfile.ps
#   ./runme.sh --setup-only    set up but do not start
#   ./runme.sh --no-menu       do not add the application-menu entry / ~/.local/bin link
#   ./runme.sh -y              do not ask before installing packages
#
# It only changes the system by installing the missing packages (needs sudo) and by
# writing two small files under ~/.local (the menu entry and a link named "xcircuit").
HERE=$(dirname "$(readlink -f "$0")")
ASSUME_YES=0; MENU=1; START=1; ARGS=""
for a in "$@"; do
  case $a in
    -y|--yes) ASSUME_YES=1 ;;
    --no-menu) MENU=0 ;;
    --setup-only) START=0 ;;
    -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) ARGS="$ARGS $a" ;;
  esac
done
say() { printf '%s\n' "$*"; }
chmod +x "$HERE/xcircuit" 2>/dev/null

# 1. right CPU type?
say "[1/4] Checking this computer ($(uname -m))"
if [ -f "$HERE/ARCH" ] && [ "$(cat "$HERE/ARCH")" != "$(uname -m)" ]; then
  say "This package is for $(cat "$HERE/ARCH"), but this computer is $(uname -m)."
  say "Download XCircuit-<version>-linux-$(uname -m).tar.gz from the Releases page instead."
  exit 1
fi

# 2. missing programs / libraries?
missing_libs() { ldd "$HERE/xcircuit.so" 2>/dev/null | awk '/not found/ {print $1}'; }
have_wish() { command -v wish8.6 >/dev/null 2>&1 || command -v wish >/dev/null 2>&1; }
say "[2/4] Checking for Tk 8.6 and the libraries XCircuit needs"
EXTRA=0; [ -f "$HERE/CAIRO" ] && EXTRA=1   # the -cairo package also needs Cairo + fontconfig
MISSING=$(missing_libs)
if [ -n "$MISSING" ] || ! have_wish; then
  [ -n "$MISSING" ] && say "  missing libraries: $(echo $MISSING)"
  have_wish || say "  missing: wish (Tk 8.6)"
  if command -v apt-get >/dev/null 2>&1; then
    PM="apt-get install -y tk8.6 libx11-6"; [ $EXTRA = 1 ] && PM="$PM libcairo2 libfontconfig1"
  elif command -v dnf >/dev/null 2>&1; then
    PM="dnf install -y tk libX11"; [ $EXTRA = 1 ] && PM="$PM cairo fontconfig"
  elif command -v pacman >/dev/null 2>&1; then
    PM="pacman -S --needed --noconfirm tk libx11"; [ $EXTRA = 1 ] && PM="$PM cairo fontconfig"
  elif command -v zypper >/dev/null 2>&1; then
    PM="zypper install -y tk libX11-6"; [ $EXTRA = 1 ] && PM="$PM cairo fontconfig"
  else
    say "  Unknown package manager. Please install Tk 8.6, Cairo, fontconfig and libX11 yourself."
    exit 1
  fi
  SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
  say "  will run:  $SUDO $PM"
  if [ $ASSUME_YES = 0 ]; then
    printf '  Install now? [Y/n] '; read ANS
    case $ANS in n|N|no|NO) say "Cancelled."; exit 1 ;; esac
  fi
  $SUDO $PM || { say "Package installation failed."; exit 1; }
  MISSING=$(missing_libs)
  if [ -n "$MISSING" ] || ! have_wish; then
    say "Still missing: $(echo $MISSING). Install it with your package manager and run this again."
    exit 1
  fi
fi
say "  ok"

# 3. menu entry and command
if [ $MENU = 1 ]; then
  say "[3/4] Adding XCircuit to your application menu"
  mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
  ln -sf "$HERE/xcircuit" "$HOME/.local/bin/xcircuit"
  cat > "$HOME/.local/share/applications/xcircuit.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=XCircuit
Comment=Schematic capture and drawing
Exec=$HERE/xcircuit %f
Icon=$HERE/pixmaps/xcircuit.gif
Terminal=false
Categories=Graphics;Electronics;Engineering;
DESK
  say "  menu entry: ~/.local/share/applications/xcircuit.desktop"
  say "  command:    ~/.local/bin/xcircuit  (log out and in if 'xcircuit' is not found)"
else
  say "[3/4] Skipping menu entry"
fi

# 4. start
if [ $START = 1 ]; then
  say "[4/4] Starting XCircuit"
  exec "$HERE/xcircuit" $ARGS
fi
say "[4/4] Setup finished. Start XCircuit with: $HERE/xcircuit"
