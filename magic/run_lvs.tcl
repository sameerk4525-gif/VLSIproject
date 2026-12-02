source /home/sameer-khan/Desktop/VLSI/VLSI_CourseProject_Codex/tools/local/usr/lib/netgen/tcl/netgen-local.tcl
set a [lindex $argv 0]; set ac [lindex $argv 1]
set b [lindex $argv 2]; set bc [lindex $argv 3]
set setup [lindex $argv 4]; set out [lindex $argv 5]
lvs [list $a $ac] [list $b $bc] $setup $out
quit
