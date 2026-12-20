# XCircuit personal default key bindings
add Control_s SPICE {}
add Control_S {SPICE Flat} {}
add Control_d Push {}
add Control_u Pop {}
add Control_t {Menu: File > Tcl Console} {}

# ---- Added defaults for menu commands / functions that had no key ----
# Convention: Ctrl+<letter> = menu command, Shift = the "other" variant.
# Alt+<letter> is left alone (text-mode keys use it).
# File
add Control_n {Menu: File > New Window} {}
add Control_w {Menu: File > Close Window} {}
add Control_o {Menu: File > Read XCircuit File} {}
add Control_i {Menu: File > Import > Import XCircuit File} {}
add Control_p {Menu: File > Format Page Output} {}
add Control_e {Menu: File > Execute Script} {}
add Control_l {Menu: Window > Next Library} {}
add Control_L {Menu: File > New Library Page} {}
add Control_q {Menu: File > Quit} {}
# Edit
add Control_m {Menu: Edit > Make User Object} {}
add Control_h {Menu: Edit > Replace} {}
add Control_r {Menu: Edit > Rotate/Flip > Rotate CW 90} {}
add Control_R {Menu: Edit > Rotate/Flip > Rotate CCW 90} {}
# Text
add Alt_p {Menu: Text > Parameterize} {}
add Alt_P {Menu: Text > Unparameterize} {}
# Options
add Control_g {Menu: Options > Grid > Grid Spacing} {}
add Control_k {Menu: Options > Snap-to > Snap Spacing} {}
# Netlist
add Control_a {Menu: Netlist > Auto-number Components} {}
add Control_A {Menu: Netlist > Un-number Components} {}
add Control_j {Menu: Netlist > Make Matching Symbol} {}
add Control_J {Menu: Netlist > Associate With Symbol} {}
add Control_y Sim {}
add Control_b PCB {}

# ---- Complete default set: every menu command has a key ----
# File: Ctrl+Alt+letter | Edit: Ctrl+Alt+Shift+letter | Text: Alt+letter |
# Options: Alt+Shift+letter | Window/Netlist: Ctrl+Shift+letter; F-keys when a pool is full.
add Control_z {Menu: Edit > Undo} {}
add Control_Z {Menu: Edit > Redo} {}
add Control_Delete {Menu: Edit > Delete} {}
add Control_c {Menu: Edit > Copy} {}
add Control_x {Menu: Edit > Move} {}
add Control_Return {Menu: Edit > Edit} {}
add Control_space {Menu: Edit > Deselect} {}
add Control_equal {Menu: Window > Zoom In} {}
add Control_minus {Menu: Window > Zoom Out} {}
add Control_period {Menu: Window > Pan} {}
add F5 {Menu: Window > Refresh} {}
add Control_F2 {Menu: Window > Library Directory} {}
add Control_F3 {Menu: Window > Page Directory} {}
add F1 {Menu: Options > Help!} {}
add Control_T {Menu: Netlist > Make Pin} {}
add Control_I {Menu: Netlist > Make Info Pin} {}
add Control_G {Menu: Netlist > Make Global Pin} {}
add Control_H {Menu: Netlist > Highlight Connectivity} {}
add Control_W {Menu: File > Write All...} {}
add Control_Left {Menu: Edit > Rotate/Flip > Flip Horizontal} {}
add Control_Up {Menu: Edit > Rotate/Flip > Flip Vertical} {}
add Control_Alt_l {Menu: File > Load Dependencies} {}
add Control_Alt_i {Menu: File > Import > Import background PS} {}
add Control_Alt_g {Menu: File > Import > Import graphic image} {}
add Control_Alt_e {Menu: File > Export > Export SVG} {}
add Control_Alt_t {Menu: File > Load Technology (.lps)} {}
add Control_Alt_s {Menu: File > Save Technology (.lps)} {}
add Control_Alt_c {Menu: File > Clear Page} {}
add Control_Alt_R {Menu: Edit > Rotate/Flip > Rescale} {}
add Control_Alt_C {Menu: Edit > Rotate/Flip > Rotate CW 45} {}
add Control_Alt_O {Menu: Edit > Rotate/Flip > Rotate CW 30} {}
add Control_Alt_T {Menu: Edit > Rotate/Flip > Rotate CW 15} {}
add Control_Alt_A {Menu: Edit > Rotate/Flip > Rotate CW 5} {}
add Control_Alt_E {Menu: Edit > Rotate/Flip > Rotate CW 1} {}
add Control_Alt_W {Menu: Edit > Rotate/Flip > Rotate CCW 45} {}
add Control_Alt_B {Menu: Edit > Rotate/Flip > Rotate CCW 30} {}
add Control_Alt_D {Menu: Edit > Rotate/Flip > Rotate CCW 15} {}
add Control_Alt_F {Menu: Edit > Rotate/Flip > Rotate CCW 5} {}
add Control_Alt_G {Menu: Edit > Rotate/Flip > Rotate CCW 1} {}
add Control_Alt_S {Menu: Edit > Select Filter > Disable selection} {}
add Control_Alt_M {Menu: Edit > Select Filter > Remove all disabled} {}
add Control_Alt_L {Menu: Edit > Select Filter > Labels} {}
add Control_Alt_J {Menu: Edit > Select Filter > Objects} {}
add Control_Alt_P {Menu: Edit > Select Filter > Polygons} {}
add Control_Alt_H {Menu: Edit > Select Filter > Arcs} {}
add Control_Alt_I {Menu: Edit > Select Filter > Splines} {}
add Control_Alt_K {Menu: Edit > Select Filter > Paths} {}
add Control_Alt_N {Menu: Edit > Select Filter > Graphic Images} {}
add Control_Alt_U {Menu: Edit > Push Selected} {}
add Control_Alt_Y {Menu: Edit > Pop Hierarchy} {}
add Control_Alt_Q {Menu: Edit > Change Technology} {}
add Control_Alt_V {Menu: Edit > Make Arc} {}
add Control_Alt_X {Menu: Edit > Make Box} {}
add Control_Alt_Z {Menu: Edit > Make Spline} {}
add Control_Alt_F1 {Menu: Edit > Make Wire} {}
add Control_Alt_F2 {Menu: Edit > Join} {}
add Control_Alt_F3 {Menu: Edit > Unjoin} {}
add Control_Alt_F4 {Menu: Edit > Raise/Lower} {}
add Alt_t {Menu: Text > Text Size} {}
add Alt_a {Menu: Text > Font > Add New Font} {}
add Alt_r {Menu: Text > Style > Normal} {}
add Alt_l {Menu: Text > Style > Bold} {}
add Alt_I {Menu: Text > Style > Italic} {}
add Alt_d {Menu: Text > Style > BoldItalic} {}
add Alt_S {Menu: Text > Style > Subscript} {}
add Alt_U {Menu: Text > Style > Superscript} {}
add Alt_m {Menu: Text > Style > Normalscript} {}
add Alt_N {Menu: Text > Style > Underline} {}
add Alt_v {Menu: Text > Style > Overline} {}
add Alt_L {Menu: Text > Style > No Line} {}
add Alt_T {Menu: Text > Encoding > Standard} {}
add Alt_1 {Menu: Text > Encoding > ISOLatin1} {}
add Alt_A {Menu: Text > Insert > Tab stop} {}
add Alt_F {Menu: Text > Insert > Tab forward} {}
add Alt_k {Menu: Text > Insert > Tab backward} {}
add Alt_g {Menu: Text > Insert > Margin stop} {}
add Alt_C {Menu: Text > Insert > Carriage Return} {}
add Alt_2 {Menu: Text > Insert > 1/2 space} {}
add Alt_4 {Menu: Text > Insert > 1/4 space} {}
add Alt_K {Menu: Text > Insert > Kern} {}
add Alt_H {Menu: Text > Insert > Character} {}
add Alt_R {Menu: Text > Insert > Parameter} {}
add Alt_E {Menu: Text > Anchoring > Left Anchored} {}
add Alt_O {Menu: Text > Anchoring > Center Anchored} {}
add Alt_G {Menu: Text > Anchoring > Right Anchored} {}
add Alt_D {Menu: Text > Anchoring > Top Anchored} {}
add Alt_M {Menu: Text > Anchoring > Middle Anchored} {}
add Alt_B {Menu: Text > Anchoring > Bottom Anchored} {}
add Alt_j {Menu: Text > Anchoring > Left Justified} {}
add Alt_J {Menu: Text > Anchoring > Center Justified} {}
add Alt_y {Menu: Text > Anchoring > Right Justified} {}
add Alt_V {Menu: Text > Anchoring > Flip Invariant} {}
add Alt_X {Menu: Text > LaTeX mode} {}
add Alt_z {Menu: Text > Make Text} {}
add Alt_Q {Menu: Options > Alt Colors} {}
add Alt_W {Menu: Options > Show Bounding Box} {}
add Alt_Y {Menu: Options > Edit In Place} {}
add Alt_Z {Menu: Options > Show Pin Positions} {}
add Control_Alt_F5 {Menu: Options > Wires Stay Attached to Pins} {}
add Control_Alt_F6 {Menu: Options > Show Clipmask Outlines} {}
add Control_Alt_F7 {Menu: Options > Show Technology Namespaces} {}
add Control_Alt_F8 {Menu: Options > Disable Toolbar} {}
add Control_Alt_F9 {Menu: Options > Allow HOLD Mode} {}
add Control_Alt_F10 {Menu: Options > Grid > Grid} {}
add Control_Alt_F11 {Menu: Options > Grid > Axes} {}
add Control_Alt_F12 {Menu: Options > Grid > Grid type/display > Decimal Inches} {}
add Shift_F1 {Menu: Options > Grid > Grid type/display > Fractional Inches} {}
add Shift_F2 {Menu: Options > Grid > Grid type/display > Centimeters} {}
add Shift_F3 {Menu: Options > Grid > Grid type/display > Internal Units} {}
add Shift_F4 {Menu: Options > Grid > Grid type/display > Drawing Scale} {}
add Shift_F5 {Menu: Options > Snap-to > Snap-to} {}
add Shift_F6 {Menu: Options > Linewidth > Wire Linewidth} {}
add Shift_F7 {Menu: Options > Linewidth > Global Linewidth} {}
add Shift_F8 {Menu: Options > Elements > Border > Linewidth} {}
add Shift_F9 {Menu: Options > Elements > Border > Solid} {}
add Shift_F10 {Menu: Options > Elements > Border > Dashed} {}
add Shift_F11 {Menu: Options > Elements > Border > Dotted} {}
add Shift_F12 {Menu: Options > Elements > Border > Unbordered} {}
add Control_Shift_F1 {Menu: Options > Elements > Border > Closed} {}
add Control_Shift_F2 {Menu: Options > Elements > Border > Square Endcaps} {}
add Control_Shift_F3 {Menu: Options > Elements > Border > Bounding Box} {}
add Control_Shift_F4 {Menu: Options > Elements > Border > Clipmask} {}
add Control_Shift_F5 {Menu: Options > Elements > Border > Manhattan Draw} {}
add Control_Shift_F6 {Menu: Options > Elements > Border > Manhattan Edit} {}
add Control_Shift_F7 {Menu: Options > Elements > Fill > Opaque} {}
add Control_Shift_F8 {Menu: Options > Elements > Fill > Transparent} {}
add Control_Shift_F9 {Menu: Options > Elements > Color > Add New Color} {}
add Control_Shift_F10 {Menu: Options > Elements > Color > Inherit Color} {}
add Control_Shift_F11 {Menu: Options > Elements > Parameters > Manage Parameters} {}
add Control_Shift_F12 {Menu: Options > Elements > Parameters > X Position} {}
add Alt_F1 {Menu: Options > Elements > Parameters > Y Position} {}
add Alt_F2 {Menu: Options > Elements > Parameters > Anchoring} {}
add Alt_F3 {Menu: Options > Elements > Parameters > Rotation} {}
add Alt_F5 {Menu: Options > Elements > Parameters > Style} {}
add Alt_F6 {Menu: Options > Elements > Parameters > Scale} {}
add Alt_F7 {Menu: Options > Elements > Parameters > Linewidth} {}
add Alt_F8 {Menu: Options > Elements > Parameters > Color} {}
add Alt_F9 {Menu: Options > Elements > Parameters > Start Angle} {}
add Alt_F10 {Menu: Options > Elements > Parameters > End Angle} {}
add Alt_F11 {Menu: Options > Elements > Parameters > Radius} {}
add Alt_F12 {Menu: Options > Elements > Parameters > Minor Axis} {}
add Control_Alt_0 {Menu: Options > Elements > Scale} {}
add Control_Alt_1 {Menu: Options > Elements > Center Object} {}
add Control_Alt_2 {Menu: Options > Elements > Instance Scale-invariant Linewidth} {}
add Control_Alt_3 {Menu: Options > Elements > Manhattan Draw} {}
add Control_Alt_4 {Menu: Options > Elements > Link Curve Tangents} {}
add Control_Alt_5 {Menu: Options > Elements > Polygon Edit > Manhattan Box Edit} {}
add Control_Alt_6 {Menu: Options > Elements > Polygon Edit > Rhomboid X} {}
add Control_Alt_7 {Menu: Options > Elements > Polygon Edit > Rhomboid Y} {}
add Control_Alt_8 {Menu: Options > Elements > Polygon Edit > Rhomboid A} {}
add Control_Alt_9 {Menu: Options > Elements > Polygon Edit > Normal} {}
add Control_N {Menu: Netlist > Convert Label To... > Normal label} {}
add Control_P {Menu: Netlist > Convert Label To... > Local Pin} {}
add Control_O {Menu: Netlist > Convert Label To... > Global Pin} {}
add Control_F {Menu: Netlist > Convert Label To... > Info label} {}
add Control_V {Menu: Netlist > Pin Visibility} {}
add Control_E {Menu: Netlist > Netlistable Instance} {}
add Control_C {Menu: Netlist > SPICE .end statement} {}
add Control_Y {Menu: Netlist > Always regenerate netlists} {}
add Control_B {Menu: Netlist > Write SPICE netlist} {}
add Control_D {Menu: Netlist > Write flattened SPICE} {}
add Control_M {Menu: Netlist > Write sim} {}
add Control_K {Menu: Netlist > Write pcb} {}
add Control_Alt_d {Menu: File > Import > Import SPICE Deck} {}
add Control_Alt_m {Menu: File > Import > Import Matlab PS} {}
add Control_Alt_p {Menu: File > Import > Import text} {}
add Control_Alt_r {Menu: File > Import > Read EDIF file} {}
add Control_Alt_a {Menu: File > Import > Read Synopsys library} {}

add Control_Alt_b {Menu: File > Library Manager} {}
