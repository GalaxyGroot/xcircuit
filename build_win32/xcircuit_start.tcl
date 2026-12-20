# Start XCircuit: hide the Tk root, pass the command line on, run the wrapper.
wm withdraw .
set XCIRCUIT_LIB_DIR $env(XCIRCUIT_LIB_DIR)
source $XCIRCUIT_LIB_DIR/xcircuit.tcl
