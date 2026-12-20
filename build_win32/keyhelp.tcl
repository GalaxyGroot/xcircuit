#-----------------------------------------------------------------
# keyhelp.tcl --- Help window with customizable key bindings
#
# Replaces xcircuit::makehelpwindow / xcircuit::helpwindow.  The "?"
# button opens a table of every XCircuit function and its key
# bindings.  Select a function to see its description, then add or
# remove keys.  Changes take effect immediately and are saved to
#    %APPDATA%/XCircuit/keybindings.tcl
# and re-applied at every start-up.
#-----------------------------------------------------------------

global XCKH
array set XCKH {
   desc {} title {} keyhint {} filter {} show All status {}
   sortby func sortrev 0 mode keys
}
set XCKH(ops) {}
set XCKH(funcs) {}

#-----------------------------------------------------------------
# Description text (xchelp.tcl's printhelp calls this)
#-----------------------------------------------------------------

proc xcircuit::helpdesc {text} {
   global XCKH
   set XCKH(desc) [regsub -all {\s+} [string trim $text] { }]
}

#-----------------------------------------------------------------
# Preferences file: one Tcl list per line,
#   add    <key> <function> <value>
#   forget <key> <function> <value>
#-----------------------------------------------------------------

proc xcircuit::kh_prefsfile {} {
   global env
   if {[info exists env(APPDATA)]} {
      set d [file join $env(APPDATA) XCircuit]
   } else {
      set d [file join ~ .xcircuit]
   }
   return [file join $d keybindings.tcl]
}

set XCKH(basefile) [file join [file dirname [file normalize [info script]]] keybindings_default.tcl]
set XCKH(base) {}

proc xcircuit::kh_writefile {file ops header} {
   if {![llength $ops]} {
      catch {file delete $file}
      return
   }
   file mkdir [file dirname $file]
   set fd [open $file w]
   puts $fd $header
   foreach op $ops {puts $fd $op}
   close $fd
}

proc xcircuit::kh_readfile {file} {
   set ops {}
   if {![file exists $file] || [catch {set fd [open $file r]}]} {return {}}
   set data [read $fd]
   close $fd
   foreach line [split $data {
}] {
      set line [string trim $line]
      if {$line eq "" || [string index $line 0] eq "#"} continue
      if {[catch {llength $line}] || [llength $line] < 3} continue
      lassign $line type key func val
      if {$type ne "add" && $type ne "forget"} continue
      lappend ops [list $type $key $func $val]
   }
   return $ops
}

# Add an op to a list; an add that cancels an earlier forget (or vice
# versa) simply removes the earlier entry.
proc xcircuit::kh_mergeop {listname type key func val} {
   upvar 1 $listname ops
   set inv [expr {$type eq "add" ? "forget" : "add"}]
   set idx 0
   set found -1
   foreach op $ops {
      lassign $op t k f v
      if {$t eq $inv && $k eq $key && $f eq $func} {set found $idx; break}
      incr idx
   }
   if {$found >= 0} {
      set ops [lreplace $ops $found $found]
   } else {
      lappend ops [list $type $key $func $val]
   }
}

proc xcircuit::kh_save {} {
   global XCKH
   if {[catch {xcircuit::kh_writefile [xcircuit::kh_prefsfile] $XCKH(ops) 	"# XCircuit custom key bindings (edited from the ? help window)"} err]} {
      set XCKH(status) "Could not save key bindings: $err"
   }
}

proc xcircuit::kh_load {} {
   global XCKH
   # Personal defaults first (not undone by the Reset buttons), then
   # the changes made since.
   set XCKH(base) [xcircuit::kh_readfile $XCKH(basefile)]
   foreach op $XCKH(base) {catch {xcircuit::kh_apply {*}$op}}
   # drop any bindings (old or default) of functions that cannot work
   foreach f $XCKH(unsupported) {
      catch {
         foreach k [xcircuit::kh_funckeys $f] {xcircuit::bindkey $k $f forget}
      }
   }
   set XCKH(ops) [xcircuit::kh_readfile [xcircuit::kh_prefsfile]]
   foreach op $XCKH(ops) {catch {xcircuit::kh_apply {*}$op}}
}

# Make the current bindings the new defaults.
proc xcircuit::kh_savedefault {} {
   global XCKH
   foreach op $XCKH(ops) {xcircuit::kh_mergeop XCKH(base) {*}$op}
   if {[catch {xcircuit::kh_writefile $XCKH(basefile) $XCKH(base) "# XCircuit personal default key bindings"} err]} {
      tk_messageBox -parent .help -icon error -type ok -title "Key bindings" -message "Could not save the defaults." -detail $err
      return
   }
   set XCKH(ops) {}
   xcircuit::kh_save
   set XCKH(status) "Saved as default: [file nativename $XCKH(basefile)]"
   xcircuit::kh_refresh
}

# Functions XCircuit lists but cannot dispatch from a key (not handled by
# compatible_function()/functiondispatch() in events.c).  Binding a key to
# one of them only produces "not handled" errors.
set XCKH(unsupported) {{Change Style} Graphic Reorder Color {Margin Stop}}

proc xcircuit::kh_apply {type key func {val {}}} {
   global XCKH
   if {[string match "Menu: *" $func]} {
      xcircuit::kh_menuapply $type $key [string range $func 6 end]
      return
   }
   if {$func in $XCKH(unsupported)} {
      if {$type eq "add"} {
         return -code error "\"$func\" cannot be bound to a key in this version of XCircuit."
      }
      catch {xcircuit::bindkey $key $func forget}
      return
   }
   if {$type eq "add"} {
      if {$val eq ""} {
         xcircuit::bindkey $key $func
      } else {
         xcircuit::bindkey $key $func $val
      }
   } else {
      xcircuit::bindkey $key $func forget
   }
}

# Apply a change and remember it (an add that cancels an earlier
# forget, or vice versa, simply removes the earlier entry).

proc xcircuit::kh_do {type key func {val {}}} {
   global XCKH
   xcircuit::kh_apply $type $key $func $val
   xcircuit::kh_mergeop XCKH(ops) $type $key $func $val
   xcircuit::kh_save
}

proc xcircuit::kh_iscustom {func} {
   global XCKH
   foreach op $XCKH(ops) {
      if {[lindex $op 2] eq $func} {return 1}
   }
   return 0
}

#-----------------------------------------------------------------
# Key name helpers
#-----------------------------------------------------------------

proc xcircuit::kh_pretty {k} {
   return [string map {Control_ Ctrl+ Shift_ Shift+ Alt_ Alt+ Hold_ Hold+
	Capslock_ Caps+ Button Mouse} $k]
}

# Keys bound to a function, as a list
proc xcircuit::kh_funckeys {f} {
   global XCKH
   set l {}
   if {[string match "Menu: *" $f]} {
      set path [string range $f 6 end]
      foreach n [array names XCKH mreg,*] {
         if {$XCKH($n) eq $path} {lappend l [string range $n 5 end]}
      }
      return [lsort $l]
   }
   if {![catch {xcircuit::bindkey -func $f} b]} {
      foreach k [split [string map {", " ,} $b] ,] {
         if {$k ne "" && $k ne "<unbound>"} {lappend l $k}
      }
   }
   return $l
}

# Functions bound to a key, as a list ({} if none)
proc xcircuit::kh_keyfuncs {key} {
   global XCKH
   if {[catch {xcircuit::bindkey $key} res]} {return -code error $res}
   set l {}
   if {[info exists XCKH(mreg,$key)]} {lappend l "Menu: $XCKH(mreg,$key)"}
   foreach g [split [string map {", " ,} $res] ,] {
      if {$g ne "" && $g ne "<unbound>"} {lappend l $g}
   }
   return $l
}

#-----------------------------------------------------------------
# Gather bindings for all functions
#-----------------------------------------------------------------

proc xcircuit::kh_collect {} {
   global XCKH
   array unset XCKH keys,*
   set XCKH(funcs) {}
   if {$XCKH(mode) eq "menu"} {
      foreach e [xcircuit::kh_menuentries] {
         set f "Menu: [lindex $e 0]"
         set XCKH(keys,$f) [xcircuit::kh_funckeys $f]
         lappend XCKH(funcs) $f
      }
      return
   }
   foreach f [lsort -dictionary [xcircuit::bindkey]] {
      if {$f eq ""} continue
      set XCKH(keys,$f) [xcircuit::kh_funckeys $f]
      lappend XCKH(funcs) $f
   }
}

# Display name (menu commands carry a "Menu: " prefix internally)
proc xcircuit::kh_disp {f} {
   if {[string match "Menu: *" $f]} {return [string range $f 6 end]}
   return $f
}

#-----------------------------------------------------------------
# Menu commands: list every command in the menu bar, and bind keys
# to them by invoking the menu entry.
#-----------------------------------------------------------------

proc xcircuit::kh_menuwalk {menu prefix} {
   set res {}
   if {[catch {$menu index end} n] || $n eq "none"} {return {}}
   for {set i 0} {$i <= $n} {incr i} {
      if {[catch {$menu type $i} t]} continue
      switch -- $t {
         command - checkbutton - radiobutton {
            if {![catch {$menu entrycget $i -label} lab] && $lab ne ""} {
               lappend res [list "$prefix > $lab" $menu $i]
            }
         }
         cascade {
            if {![catch {$menu entrycget $i -label} lab] && $lab ne ""} {
               if {![catch {$menu entrycget $i -menu} sub] && [winfo exists $sub]} {
                  lappend res {*}[xcircuit::kh_menuwalk $sub "$prefix > $lab"]
               }
            }
         }
      }
   }
   return $res
}

proc xcircuit::kh_menuentries {} {
   global XCOps
   set res {}
   set bar $XCOps(focus).menubar
   foreach b [winfo children $bar] {
      if {[winfo class $b] ne "Menubutton"} continue
      if {[catch {$b cget -menu} m] || $m eq "" || ![winfo exists $m]} continue
      set top [$b cget -text]
      lappend res {*}[xcircuit::kh_menuwalk $m $top]
   }
   # strip the leading " > " duplicates: paths are "Top > Item > ..."
   set out {}
   array unset seen
   foreach e $res {
      set p [lindex $e 0]
      if {![info exists seen($p)]} {set seen($p) 1; lappend out $e}
   }
   return $out
}

proc xcircuit::kh_menuinvoke {path} {
   foreach e [xcircuit::kh_menuentries] {
      lassign $e p m i
      if {$p eq $path} {
         catch {$m invoke $i}
         return
      }
   }
}

# Convert an XCircuit-style key name (Control_Alt_x) to a Tk event sequence
proc xcircuit::kh_tkseq {key} {
   set mods {}
   set k $key
   while {1} {
      if {[regexp {^Control_(.+)$} $k -> k]} {lappend mods Control; continue}
      if {[regexp {^Alt_(.+)$} $k -> k]} {lappend mods Alt; continue}
      if {[regexp {^Shift_(.+)$} $k -> k]} {lappend mods Shift; continue}
      if {[regexp {^Hold_(.+)$} $k -> k]} {continue}
      break
   }
   if {$k eq "" || [string match "Button*" $k] || [string match "0x*" $k]} {
      return -code error "This key cannot be used for a menu command."
   }
   return "<[join [concat $mods [list Key-$k]] -]>"
}

proc xcircuit::kh_menuapply {type key path} {
   global XCKH XCOps
   set seq [xcircuit::kh_tkseq $key]
   set w $XCOps(focus).mainframe.mainarea.drawing
   if {$type eq "add"} {
      set XCKH(mreg,$key) $path
      bind $w $seq "if {!\[xcircuit::keyaction %k %s\]} {xcircuit::kh_menuinvoke [list $path]}"
   } else {
      if {[info exists XCKH(mreg,$key)]} {
         unset XCKH(mreg,$key)
         bind $w $seq {}
      }
   }
}

#-----------------------------------------------------------------
# Fill the table (applies search / filter / sort)
#-----------------------------------------------------------------

proc xcircuit::kh_fill {} {
   global XCKH
   set t .help.main.left.tree
   set sel [$t selection]
   $t delete [$t children {}]

   set pat [string tolower [string trim $XCKH(filter)]]
   set rows {}
   foreach f $XCKH(funcs) {
      set keys $XCKH(keys,$f)
      set custom [xcircuit::kh_iscustom $f]
      switch -- $XCKH(show) {
         Bound      {if {![llength $keys]} continue}
         Unbound    {if {[llength $keys]} continue}
         Customized {if {!$custom} continue}
      }
      set pk {}
      foreach k $keys {lappend pk [xcircuit::kh_pretty $k]}
      if {$pat ne ""} {
         set hay [string tolower "$f [join $pk { }] [join $keys { }]"]
         if {[string first $pat $hay] < 0} continue
      }
      lappend rows [list $f [join $pk "   |   "] $custom [llength $keys]]
   }

   set idx [expr {$XCKH(sortby) eq "func" ? 0 : 1}]
   set rows [lsort -dictionary -index $idx $rows]
   if {$XCKH(sortrev)} {set rows [lreverse $rows]}

   set n 0
   foreach r $rows {
      lassign $r f ktext custom nkeys
      set tags [expr {$n % 2 ? "odd" : "even"}]
      if {$custom} {
         lappend tags custom
      } elseif {$nkeys == 0} {
         lappend tags unbound
      }
      if {$nkeys == 0} {set ktext "(not bound)"}
      if {$f in $XCKH(unsupported)} {set ktext "(not available)"; set tags [lreplace $tags 1 end unbound]}
      $t insert {} end -id $f -values [list [xcircuit::kh_disp $f] $ktext] -tags $tags
      incr n
   }

   if {$sel ne "" && [$t exists [lindex $sel 0]]} {
      $t selection set [list [lindex $sel 0]]
      $t see [lindex $sel 0]
   }
   xcircuit::kh_select

   set nc [llength $XCKH(ops)]
   .help.bottom.count configure -text "$n of [llength $XCKH(funcs)] functions"
   if {$XCKH(status) ne ""} {
      .help.bottom.status configure -text $XCKH(status)
   } elseif {$nc} {
      .help.bottom.status configure -text "$nc custom change[expr {$nc == 1 ? {} : {s}}] saved to [file nativename [xcircuit::kh_prefsfile]]"
   } else {
      .help.bottom.status configure -text "Key bindings are at their defaults. Select a function, then use \"Add Key\" to customize."
   }
   set XCKH(status) {}
}

proc xcircuit::kh_switchmode {} {
   .help.main.left.tree selection set {}
   xcircuit::kh_refresh
}

proc xcircuit::kh_refresh {} {
   xcircuit::kh_collect
   xcircuit::kh_fill
}

proc xcircuit::kh_sortby {col} {
   global XCKH
   if {$XCKH(sortby) eq $col} {
      set XCKH(sortrev) [expr {!$XCKH(sortrev)}]
   } else {
      set XCKH(sortby) $col
      set XCKH(sortrev) 0
   }
   xcircuit::kh_fill
}

#-----------------------------------------------------------------
# Detail pane for the selected function
#-----------------------------------------------------------------

proc xcircuit::kh_current {} {
   set sel [.help.main.left.tree selection]
   if {$sel eq ""} {return ""}
   return [lindex $sel 0]
}

proc xcircuit::kh_select {} {
   global XCKH
   set r .help.main.right
   set lb $r.keys.lb
   $lb delete 0 end
   set f [xcircuit::kh_current]
   if {$f eq ""} {
      set XCKH(title) "No function selected"
      set XCKH(desc) "Select a function in the table to see what it does and to change its keys."
      set XCKH(keyhint) ""
      $r.btns.add configure -state disabled
      $r.btns.del configure -state disabled
      $r.btns.restore configure -state disabled
      return
   }
   set XCKH(title) [xcircuit::kh_disp $f]
   set XCKH(desc) ""
   if {[string match "Menu: *" $f]} {
      set XCKH(desc) "Runs the menu command \"[xcircuit::kh_disp $f]\" when the key is pressed in the drawing window."
   } else {
      catch {xcircuit::printhelp $f}
   }
   if {$XCKH(desc) eq ""} {set XCKH(desc) "No description available."}
   foreach k $XCKH(keys,$f) {$lb insert end [xcircuit::kh_pretty $k]}
   set XCKH(keyhint) [expr {[llength $XCKH(keys,$f)] ? "" : "No keys are bound to this function."}]
   if {$f in $XCKH(unsupported)} {
      append XCKH(desc) " This function cannot be assigned to a key in this version of XCircuit."
      $r.btns.add configure -state disabled
   } else {
      $r.btns.add configure -state normal
   }
   $r.btns.del configure -state disabled
   $r.btns.restore configure -state [expr {[xcircuit::kh_iscustom $f] ? "normal" : "disabled"}]
}

proc xcircuit::kh_keysel {} {
   set lb .help.main.right.keys.lb
   .help.main.right.btns.del configure -state \
	[expr {[llength [$lb curselection]] ? "normal" : "disabled"}]
}

#-----------------------------------------------------------------
# Add a key
#-----------------------------------------------------------------

proc xcircuit::kh_addkey {} {
   global XCKH
   set f [xcircuit::kh_current]
   if {$f eq "" || $f in $XCKH(unsupported)} return
   set r [xcircuit::kh_capture $f]
   if {$r eq ""} return
   lassign $r key val

   set others {}
   catch {
      foreach g [xcircuit::kh_keyfuncs $key] {
         if {$g ne $f} {lappend others $g}
      }
   }
   set reassign 0
   if {[llength $others]} {
      set ans [tk_messageBox -parent .help -icon question -type yesnocancel \
	-title "Key already in use" \
	-message "\"[xcircuit::kh_pretty $key]\" is already assigned to: [join $others {, }]." \
	-detail "Yes:  move the key to \"$f\".\nNo:  keep both assignments.\nCancel:  do nothing."]
      if {$ans eq "cancel"} return
      set reassign [expr {$ans eq "yes"}]
   }
   if {[catch {
      if {$reassign} {
         foreach g $others {xcircuit::kh_do forget $key $g}
      }
      xcircuit::kh_do add $key $f $val
   } err]} {
      tk_messageBox -parent .help -icon error -type ok -title "Key binding" \
	-message "Could not assign the key." -detail $err
   }
   xcircuit::kh_refresh
}

#-----------------------------------------------------------------
# Remove the selected key
#-----------------------------------------------------------------

proc xcircuit::kh_delkey {} {
   global XCKH
   set f [xcircuit::kh_current]
   set lb .help.main.right.keys.lb
   set i [lindex [$lb curselection] 0]
   if {$f eq "" || $i eq ""} return
   set key [lindex $XCKH(keys,$f) $i]
   if {[catch {xcircuit::kh_do forget $key $f} err]} {
      tk_messageBox -parent .help -icon error -type ok -title "Key binding" \
	-message "Could not remove the key." -detail $err
   }
   xcircuit::kh_refresh
}

#-----------------------------------------------------------------
# Restore defaults (one function, or everything)
#-----------------------------------------------------------------

proc xcircuit::kh_restore {{func {}}} {
   global XCKH
   if {$func eq ""} {
      if {![llength $XCKH(ops)]} {
         tk_messageBox -parent .help -icon info -type ok -title "Key bindings" \
		-message "There are no customized key bindings."
         return
      }
      set ans [tk_messageBox -parent .help -icon warning -type okcancel \
	-title "Reset key bindings" \
	-message "Discard all customized key bindings and restore the defaults?"]
      if {$ans ne "ok"} return
   }
   foreach op [lreverse $XCKH(ops)] {
      lassign $op t k f v
      if {$func ne "" && $f ne $func} continue
      catch {xcircuit::kh_do [expr {$t eq "add" ? "forget" : "add"}] $k $f}
   }
   xcircuit::kh_refresh
}

#-----------------------------------------------------------------
# Modal dialog that captures a key combination
#-----------------------------------------------------------------

proc xcircuit::kh_capture {func} {
   global XCKH
   set w .keycap
   catch {destroy $w}
   toplevel $w
   wm withdraw $w
   wm title $w "Assign Key"
   wm transient $w .help
   wm resizable $w 0 0

   set XCKH(cap,key) {}
   set XCKH(cap,disp) "Press a key..."
   set XCKH(cap,note) ""
   set XCKH(cap,val) ""
   set XCKH(cap,result) {}

   ttk::frame $w.f -padding 18
   pack $w.f -fill both -expand 1
   ttk::label $w.f.l1 -text "Assign a key to"
   ttk::label $w.f.fn -text [xcircuit::kh_disp $func] -font XCKHTitle
   ttk::label $w.f.l2 -wraplength 340 -justify left \
	-text "Press the key or key combination you want to use (for example Ctrl+K or F5)."
   label $w.f.disp -textvariable XCKH(cap,disp) -width 24 -height 2 \
	-relief sunken -bd 2 -font XCKHKey -bg white -fg "#1a1a1a"
   ttk::label $w.f.note -textvariable XCKH(cap,note) -wraplength 340 \
	-justify left -foreground "#b45309"
   ttk::frame $w.f.v
   ttk::label $w.f.v.l -text "Value (optional):"
   ttk::entry $w.f.v.e -width 6 -textvariable XCKH(cap,val)
   ttk::label $w.f.vh -foreground gray35 -wraplength 340 -justify left \
	-text "Only for functions that take a number, such as Page."
   ttk::frame $w.f.b
   ttk::button $w.f.b.ok -text "OK" -state disabled -takefocus 0 \
	-command {xcircuit::kh_capok}
   ttk::button $w.f.b.cancel -text "Cancel" -takefocus 0 -command {destroy .keycap}

   pack $w.f.l1 -anchor w
   pack $w.f.fn -anchor w -pady {0 10}
   pack $w.f.l2 -anchor w -pady {0 8}
   pack $w.f.disp -fill x -pady {0 6}
   pack $w.f.note -anchor w -fill x
   pack $w.f.v -anchor w -pady {10 0}
   pack $w.f.v.l -side left
   pack $w.f.v.e -side left -padx 6
   pack $w.f.vh -anchor w -pady {2 0}
   pack $w.f.b -fill x -pady {16 0}
   pack $w.f.b.cancel -side right
   pack $w.f.b.ok -side right -padx 8

   bind $w <KeyPress> [list xcircuit::kh_keypress $func %K %N %s]
   bind $w <Return> {}

   update idletasks
   set x [expr {[winfo rootx .help] + ([winfo width .help] - [winfo reqwidth $w]) / 2}]
   set y [expr {[winfo rooty .help] + ([winfo height .help] - [winfo reqheight $w]) / 2}]
   wm geometry $w +$x+$y
   wm deiconify $w
   tkwait visibility $w
   catch {grab set $w}
   focus -force $w
   tkwait window $w
   catch {grab release $w}
   return $XCKH(cap,result)
}

proc xcircuit::kh_capok {} {
   global XCKH
   set v [string trim $XCKH(cap,val)]
   if {$v ne "" && ![string is integer -strict $v]} {
      set XCKH(cap,note) "The value must be a whole number."
      return
   }
   set XCKH(cap,result) [list $XCKH(cap,key) $v]
   destroy .keycap
}

proc xcircuit::kh_keypress {func K N s} {
   global XCKH tcl_platform
   if {[focus] eq ".keycap.f.v.e"} return
   if {[regexp {^(Shift|Control|Alt|Meta|Super|Hyper|Win)_[LR]$|^(Caps|Num|Scroll)_Lock$|^ISO_|^(NoSymbol|\?\?)$} $K]} return

   set alt [expr {$tcl_platform(platform) eq "windows" ? 0x20000 : 0x8}]
   set pre ""
   if {$s & 4} {append pre Control_}
   if {$s & $alt} {append pre Alt_}
   # XCircuit only records Shift for named keys; for characters the
   # shifted keysym itself (A, plus, exclam, ...) carries the information.
   if {($s & 1) && $N >= 256} {append pre Shift_}
   set key $pre$K

   set b .keycap.f.b.ok
   set XCKH(cap,note) ""
   if {[catch {xcircuit::kh_keyfuncs $key} funcs]} {
      set XCKH(cap,key) {}
      set XCKH(cap,disp) [xcircuit::kh_pretty $key]
      set XCKH(cap,note) "XCircuit cannot bind this key. Try another one."
      $b configure -state disabled
      return
   }
   set XCKH(cap,key) $key
   set XCKH(cap,disp) [xcircuit::kh_pretty $key]
   if {$func in $funcs} {
      set XCKH(cap,note) "Already assigned to this function."
      $b configure -state disabled
      return
   }
   if {[llength $funcs]} {
      set XCKH(cap,note) "Currently used by: [join $funcs {, }]. You will be asked whether to reassign it."
   }
   $b configure -state normal
}

#-----------------------------------------------------------------
# Build the window
#-----------------------------------------------------------------

proc xcircuit::makehelpwindow {} {
   global XCKH
   catch {destroy .help}

   foreach {fn size weight} {XCKHTitle 12 bold XCKHKey 16 bold XCKHRowBold 9 bold} {
      if {$fn ni [font names]} {
         font create $fn {*}[font actual TkDefaultFont] -weight $weight
         if {$fn ne "XCKHRowBold"} {font configure $fn -size $size}
      }
   }
   set rh [expr {[font metrics TkDefaultFont -linespace] + 12}]
   ttk::style configure KH.Treeview -rowheight $rh
   ttk::style configure KH.Treeview.Heading -padding {8 6}

   toplevel .help
   wm withdraw .help
   wm title .help "XCircuit - Key Bindings"
   wm minsize .help 720 420
   wm geometry .help 960x600
   wm protocol .help WM_DELETE_WINDOW {wm withdraw .help}
   bind .help <Escape> {if {![winfo exists .keycap]} {wm withdraw .help}}

   .help configure -background [ttk::style lookup TFrame -background]

   # ---- bottom bar
   ttk::frame .help.bottom -padding {12 8}
   pack .help.bottom -side bottom -fill x
   ttk::label .help.bottom.status -foreground gray35
   ttk::label .help.bottom.count -foreground gray35
   ttk::button .help.bottom.close -text "Close" -command {wm withdraw .help}
   ttk::button .help.bottom.reset -text "Reset All to Defaults" \
	-command {xcircuit::kh_restore}
   pack .help.bottom.close -side right
   pack .help.bottom.reset -side right -padx 8
   pack .help.bottom.status -side left
   pack .help.bottom.count -side right -padx 12
   ttk::separator .help.sep -orient horizontal
   pack .help.sep -side bottom -fill x

   # ---- main area
   ttk::panedwindow .help.main -orient horizontal
   pack .help.main -side top -fill both -expand 1 -padx 12 -pady 12

   # left: toolbar + table
   ttk::frame .help.main.left
   .help.main add .help.main.left -weight 3

   ttk::frame .help.main.left.mode
   pack .help.main.left.mode -side top -fill x -pady {0 8}
   ttk::radiobutton .help.main.left.mode.k -text "Key Functions" -value keys 	-variable XCKH(mode) -style Toolbutton -command {xcircuit::kh_switchmode}
   ttk::radiobutton .help.main.left.mode.m -text "Menu Commands" -value menu 	-variable XCKH(mode) -style Toolbutton -command {xcircuit::kh_switchmode}
   pack .help.main.left.mode.k .help.main.left.mode.m -side left -padx {0 6} -ipadx 8

   ttk::frame .help.main.left.bar
   pack .help.main.left.bar -side top -fill x -pady {0 8}
   ttk::label .help.main.left.bar.sl -text "Search:"
   ttk::entry .help.main.left.bar.se -textvariable XCKH(filter)
   ttk::label .help.main.left.bar.shl -text "Show:"
   ttk::combobox .help.main.left.bar.show -state readonly -width 12 \
	-textvariable XCKH(show) -values {All Bound Unbound Customized}
   pack .help.main.left.bar.sl -side left
   pack .help.main.left.bar.se -side left -fill x -expand 1 -padx 6
   pack .help.main.left.bar.shl -side left -padx {10 0}
   pack .help.main.left.bar.show -side left -padx 6
   trace remove variable XCKH(filter) write xcircuit::kh_trace
   trace add variable XCKH(filter) write xcircuit::kh_trace
   bind .help.main.left.bar.show <<ComboboxSelected>> {
      .help.main.left.bar.show selection clear
      xcircuit::kh_fill
   }

   set t .help.main.left.tree
   ttk::treeview $t -columns {func keys} -show headings -selectmode browse \
	-style KH.Treeview
   ttk::scrollbar .help.main.left.sb -orient vertical -command [list $t yview]
   $t configure -yscrollcommand [list .help.main.left.sb set]
   $t heading func -text "Function" -anchor w -command {xcircuit::kh_sortby func}
   $t heading keys -text "Key bindings" -anchor w -command {xcircuit::kh_sortby keys}
   $t column func -width 230 -minwidth 160 -stretch 0
   $t column keys -width 300 -minwidth 160 -stretch 1
   $t tag configure even -background #ffffff
   $t tag configure odd -background #f3f6fb
   $t tag configure unbound -foreground #8a8f98
   $t tag configure custom -foreground #0b57d0 -font XCKHRowBold
   pack .help.main.left.sb -side right -fill y
   pack $t -side left -fill both -expand 1
   bind $t <<TreeviewSelect>> {xcircuit::kh_select}
   bind $t <Double-1> {
      if {[%W identify region %x %y] eq "cell"} {after idle xcircuit::kh_addkey}
   }
   bind $t <Delete> {}

   # right: details
   ttk::frame .help.main.right -padding {16 0 0 0}
   .help.main add .help.main.right -weight 2
   set r .help.main.right
   ttk::label $r.title -textvariable XCKH(title) -font XCKHTitle -wraplength 300
   ttk::label $r.desc -textvariable XCKH(desc) -wraplength 300 -justify left
   pack $r.title -anchor w
   pack $r.desc -anchor w -fill x -pady {6 14}

   ttk::labelframe $r.keys -text "Keys for this function" -padding 10
   pack $r.keys -fill x
   listbox $r.keys.lb -height 5 -activestyle none -exportselection 0 \
	-relief solid -bd 1 -highlightthickness 0 -font TkDefaultFont \
	-selectbackground #0b57d0 -selectforeground white
   pack $r.keys.lb -side top -fill x
   ttk::label $r.keys.hint -textvariable XCKH(keyhint) -foreground gray35
   pack $r.keys.hint -side top -anchor w -pady {4 0}
   bind $r.keys.lb <<ListboxSelect>> {xcircuit::kh_keysel}
   bind $r.keys.lb <Delete> {xcircuit::kh_delkey}

   ttk::frame $r.btns
   pack $r.btns -fill x -pady {10 0}
   ttk::button $r.btns.add -text "Add Key" -command xcircuit::kh_addkey
   ttk::button $r.btns.del -text "Remove Key" -command xcircuit::kh_delkey
   ttk::button $r.btns.restore -text "Restore Default" 	-command {xcircuit::kh_restore [xcircuit::kh_current]}
   ttk::button $r.btns.savedef -text "Save All as Default" 	-command xcircuit::kh_savedefault
   grid $r.btns.add $r.btns.del -sticky ew -padx 3 -pady 3
   grid $r.btns.restore $r.btns.savedef -sticky ew -padx 3 -pady 3
   grid columnconfigure $r.btns {0 1} -weight 1 -uniform b
   ttk::label $r.tip -foreground gray35 -wraplength 300 -justify left \
	-text "Tip: double-click a row to add a key. Changes apply immediately and are kept between sessions."
   pack $r.tip -anchor w -pady {14 0}

}

proc xcircuit::kh_trace {args} {
   after cancel xcircuit::kh_fill
   after 150 xcircuit::kh_fill
}

#-----------------------------------------------------------------
# Show the window (called by the "?" button)
#-----------------------------------------------------------------

proc xcircuit::helpwindow {} {
   if {![winfo exists .help.main.left.tree]} {
      xcircuit::makehelpwindow
   }
   set wstate [xcircuit::getinitstate .help]
   xcircuit::kh_refresh
   if {"$wstate" != "normal"} {
      wm deiconify .help
      xcircuit::centerwin .help
   }
   raise .help
   focus .help.main.left.tree
}

# Re-apply saved custom bindings once start-up has finished.
after idle {catch xcircuit::kh_load}

#-----------------------------------------------------------------
# Tool-button tooltips showing the current keyboard shortcut(s)
#-----------------------------------------------------------------

set XCKH(tt,text) [list "pan window" "draw wire" "draw box" \
	"draw arc" "draw spline" "enter text" \
	"move element" "copy element" "edit element" "delete element" \
	"rotate 15 degrees clockwise" "rotate 15 degrees counterclockwise" \
	"flip horizontal" "flip vertical" "rescale" "push (edit object)" \
	"pop (return from object edit)" "make an object from selection" \
	"join elements into polygon or path" "separate path into elements" \
	"set color" "set border and line properties" "set fill properties" \
	"parameterize properties" "parameter selection" \
	"go to next library" "go to library directory" \
	"go to page directory" "zoom in" "zoom out" "pop up help window"]
set XCKH(tt,func) [list Pan Wire Box Arc Spline Text Move Copy Edit Delete \
	Rotate Rotate "Flip X" "Flip Y" Rescale Push Pop "Select Save" Join Unjoin \
	{} {} {} {} {} "Next Library" "Library Directory" "Page Directory" \
	"Zoom In" "Zoom Out" Help]
set XCKH(tt,after) {}

proc xcircuit::tt_attach {window} {
   global XCOps XCKH
   set tb ${window}.mainframe.toolbar
   if {![winfo exists $tb] || [catch {set XCOps(tools)}]} return
   set i 0
   foreach name $XCOps(tools) {
      set b ${tb}.b${name}
      if {[winfo exists $b] && ![info exists XCKH(tt,done,$b)]} {
         set XCKH(tt,done,$b) 1
         bind $b <Enter> "+xcircuit::tt_schedule %W $i"
         bind $b <Leave> "+xcircuit::tt_hide"
         bind $b <ButtonPress> "+xcircuit::tt_hide"
      }
      incr i
   }
}

proc xcircuit::tt_schedule {w i} {
   global XCKH
   after cancel $XCKH(tt,after)
   set XCKH(tt,after) [after 600 [list xcircuit::tt_show $w $i]]
}

proc xcircuit::tt_hide {} {
   global XCKH
   after cancel $XCKH(tt,after)
   catch {destroy .xctip}
}

proc xcircuit::tt_show {w i} {
   global XCKH
   if {![winfo exists $w]} return
   set text [lindex $XCKH(tt,text) $i]
   set func [lindex $XCKH(tt,func) $i]
   set keys {}
   if {$func ne "" && ![catch {xcircuit::bindkey -func $func} b]} {
      foreach k [split [string map {", " ,} $b] ,] {
         if {$k ne "" && $k ne "<unbound>"} {lappend keys [xcircuit::kh_pretty $k]}
      }
   }
   set sc ""
   if {[llength $keys]} {set sc " ([join $keys {, }])"}
   catch {destroy .xctip}
   toplevel .xctip -bg #555555
   wm overrideredirect .xctip 1
   wm attributes .xctip -topmost 1
   label .xctip.l -text "[string toupper [string index $text 0]][string range $text 1 end]$sc" \
	-justify left -bg #fffbe6 -fg #202020 -padx 8 -pady 5 -bd 0
   pack .xctip.l -padx 1 -pady 1
   update idletasks
   set x [expr {[winfo rootx $w] - [winfo reqwidth .xctip] - 4}]
   if {$x < 0} {set x [expr {[winfo rootx $w] + [winfo width $w] + 4}]}
   set y [expr {[winfo rooty $w] + ([winfo height $w] - [winfo reqheight .xctip]) / 2}]
   wm geometry .xctip +$x+$y
}

# Attach to toolbars created from now on, and to any that already exist.
if {[llength [info procs xcircuit::createtoolbar]] && \
	![llength [info procs xcircuit::createtoolbar_orig]]} {
   rename xcircuit::createtoolbar xcircuit::createtoolbar_orig
   proc xcircuit::createtoolbar {window} {
      xcircuit::createtoolbar_orig $window
      catch {xcircuit::tt_attach $window}
   }
}
after idle {catch {xcircuit::tt_attach $XCOps(focus)}}
