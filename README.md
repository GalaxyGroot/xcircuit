# xcircuit

XCircuit 3.10.46 (schematic capture) with a modified Tcl/Tk GUI, packaged for
Windows, Linux and macOS by GitHub Actions. Version 3.11 rev 01.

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
- `XCircuit-<ver>-macos-arm64.zip` - **experimental**. The app bundle is ad-hoc signed,
  not notarized: right-click, Open the first time.

## Status

The workflow has not been run yet. The Windows job rebuilds `xcircuit.dll` from `src/`
and falls back to the checked-in DLL if that fails. The macOS job is allowed to fail
(XCircuit draws through Xlib, which Aqua Tk only partly emulates), and a release is
published once Windows and Linux succeed.
