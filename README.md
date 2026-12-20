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

## Layout

- `src/` - stock XCircuit 3.10.46 C source (upstream, unmodified).
- `build_win32/` - runnable Windows tree: modified Tcl scripts, libraries, fonts,
  pixmaps, bundled Tcl/Tk 8.6, and a prebuilt `xcircuit.dll` (fallback). The Tcl
  scripts, libraries and key bindings here are shared by all three platforms.
- `platform/linux`, `platform/macos` - launchers and the macOS `Info.plist`.
- `scripts/` - everything CI runs (nothing outside this repo is used):
  `build_win32_dll.sh` + `patch_xc.py`, `package_win32.sh`, `build_linux.sh`,
  `build_macos.sh`, `overlay_common.sh`.
- `tools/icons/make_icons.py` - regenerates the toolbar PNGs.
- `.github/workflows/build.yml` - the CI workflow.

## Downloads

Push a tag such as `v3.11.01` and the workflow attaches these to a GitHub Release
(other pushes and pull requests only upload them as workflow artifacts):

- `XCircuit-<ver>-win32.zip` - unzip and run `xcircuit.bat` (32-bit, runs on 64-bit Windows).
- `XCircuit-<ver>-linux-x86_64.tar.gz` - extract and run `./xcircuit`; needs Tk 8.6
  (`apt install tk8.6`).
- `XCircuit-<ver>-macos-arm64.zip` - **experimental**. An X11 app: install
  [XQuartz](https://www.xquartz.org) first. The app bundle is ad-hoc signed, not
  notarized: right-click, Open the first time.
