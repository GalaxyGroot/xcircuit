# XCircuit 3.11

A schematic capture and drawing program for circuits and technical figures, with a
refreshed Tcl/Tk interface. Based on XCircuit 3.10.46 and available as ready-to-run
downloads for Windows, Linux and macOS.

What's new in this version: a key-bindings help window listing every key function and
menu command with default shortcuts, a Browse button in the file list window, an updated
ASICedu symbol library, and PNG toolbar icons.

## Acknowledgements

This project is based on [XCircuit](https://github.com/RTimothyEdwards/XCircuit) by
Tim Edwards (the previous/upstream version, 3.10.46). Many thanks to Tim Edwards for
creating and maintaining XCircuit over the years.

## Downloads

Get the latest build for your system from the
[Releases page](https://github.com/GalaxyGroot/xcircuit/releases). Each release
has one file per platform, named `XCircuit-<version>-<platform>`. Pick your system below.

### Windows

Works on 64-bit Windows 10 and 11 (it is a 32-bit program). Tcl/Tk is included, so
nothing else needs to be installed.

```powershell
# 1. Download XCircuit-<version>-win32.zip, then unzip it, for example:
Expand-Archive XCircuit-3.11.02-win32.zip -DestinationPath C:\Tools

# 2. Start XCircuit (opens with the Tcl console)
C:\Tools\XCircuit-win32\xcircuit.bat

# Optional: start without the console, or open a drawing
C:\Tools\XCircuit-win32\xcircuit.bat -noconsole
C:\Tools\XCircuit-win32\xcircuit.bat myschematic.ps
```

You can also unzip with Explorer and double-click `xcircuit.bat`. Closing the console
window only hides it; press `%` in the drawing window to bring it back.

### Linux

Needs an X11 (or XWayland) desktop session. The package includes `runme.sh`, which
installs what is missing (Tk 8.6), adds XCircuit to your
application menu and starts it.

```bash
# 1. Check your CPU type, then download the matching file:
#    x86_64  -> XCircuit-<version>-linux-x86_64.tar.gz (Intel/AMD PCs)
#    aarch64 -> XCircuit-<version>-linux-aarch64.tar.gz (ARM: Raspberry Pi, VMs on Apple Silicon)
uname -m
#    (smooth-line "Cairo" version: add -cairo before .tar.gz and to the folder name, see below)

# 2. Extract it
tar xzf XCircuit-3.11.02-linux-$(uname -m).tar.gz
cd xcircuit-3.11.02-linux

# 3. Set up and start (asks before installing packages with sudo)
./runme.sh

# Later, start it from the application menu, or:
xcircuit                  # or ./xcircuit in this folder
./xcircuit -noconsole     # without the Tcl console
./xcircuit myschematic.ps # open a drawing
```

**Two Linux versions.** The default package draws with plain X11: it is the fastest on
virtual machines and Raspberry Pi and needs only Tk 8.6. A second package with `-cairo`
in its name (`XCircuit-<version>-linux-<cpu>-cairo.tar.gz`, folder
`xcircuit-<version>-linux-cairo`) draws with Cairo for smoother, anti-aliased lines and
also needs `libcairo2` and `libfontconfig1` (`runme.sh` installs them for you).

`./runme.sh --help` lists the options (`--setup-only`, `--no-menu`, `-y`). To install the
packages yourself instead: `sudo apt install tk8.6` (Debian, Ubuntu),
`sudo dnf install tk` (Fedora) or `sudo pacman -S tk` (Arch).

### macOS (experimental)

XCircuit is an X11 program, so macOS needs [XQuartz](https://www.xquartz.org).
Apple Silicon (arm64) build; the app is not notarized.

```bash
# 1. Install XQuartz once (log out and back in afterwards)
brew install --cask xquartz

# 2. Download XCircuit-<version>-macos-arm64.zip, then unzip it
unzip XCircuit-3.11.02-macos-arm64.zip

# 3. Allow the unsigned app to run (clears the download quarantine flag)
xattr -dr com.apple.quarantine XCircuit.app

# 4. Start XCircuit (or double-click XCircuit.app in Finder)
open XCircuit.app
```

If macOS still refuses to open it, right-click `XCircuit.app`, choose Open, then confirm.

## File structure

| Path | What it is |
|---|---|
| `src/` | Stock XCircuit 3.10.46 C source (upstream, unmodified) |
| `build_win32/` | Runnable tree: modified Tcl scripts, libraries, fonts, pixmaps, bundled Tcl/Tk 8.6 and a prebuilt `xcircuit.dll`. The Tcl scripts, libraries and key bindings are shared by all three platforms |
| `build_win32/fonts/` | Vector fonts (stock fonts plus 20 extra fonts) and their licenses |
| `platform/linux/` | Linux launcher (`xcircuit`) |
| `platform/macos/` | macOS app launcher and `Info.plist` |
| `scripts/` | Everything the CI build runs: `build_win32_dll.sh`, `patch_xc.py`, `package_win32.sh`, `build_linux.sh`, `build_macos.sh`, `overlay_common.sh` |
| `tools/fonts/ttf2xcfont.py` | Converts TrueType fonts to XCircuit fonts |
| `tools/icons/make_icons.py` | Regenerates the toolbar PNG icons |
| `.github/workflows/build.yml` | GitHub Actions workflow: builds all three packages, and publishes a release when a `v*` tag is pushed |
