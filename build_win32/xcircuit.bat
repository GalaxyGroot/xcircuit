@echo off
rem Launch XCircuit (Win32 build, runs on 64-bit Windows) inside the tkcon Tcl
rem console, with its own Tcl/Tk 8.6.  Close the console window = it hides;
rem press % in the drawing window (or Options > Tcl console) to bring it back.
set "XC_HOME=%~dp0"
set "XCIRCUIT_LIB_DIR=%XC_HOME:\=/%"
if "%XCIRCUIT_LIB_DIR:~-1%"=="/" set "XCIRCUIT_LIB_DIR=%XCIRCUIT_LIB_DIR:~0,-1%"
set "XCIRCUIT_SRC_DIR=%XCIRCUIT_LIB_DIR%"
set "TCL_LIBRARY=%XC_HOME%tcltk\lib\tcl8.6"
set "TK_LIBRARY=%XC_HOME%tcltk\lib\tk8.6"
set TKCON=1
for %%i in (%*) do (
	if "%%i" == "-noconsole" set TKCON=0
)
if "%TKCON%" == "1" (
   start "" "%XC_HOME%tcltk\bin\wish86.exe" "%XCIRCUIT_LIB_DIR%/tkcon.tcl" -eval "source %XCIRCUIT_LIB_DIR%/console.tcl" -slave "package require Tk; set argv [list %*]; set argc [llength $argv]; source %XCIRCUIT_LIB_DIR%/xcircuit.tcl; catch {raise .xcircuit; focus -force .xcircuit}"
) else (
   start "" "%XC_HOME%tcltk\bin\wish86.exe" "%XC_HOME%xcircuit_start.tcl" %*
)
