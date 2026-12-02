# Add the course Verilog sources to your OPEN Vivado project_1 and run synthesis.
# In the Vivado Tcl Console (your project_1 is already open) run:
#     source scripts/add_to_vivado.tcl
#
# Target part of project_1 is xc7s50csga324-1 (Spartan-7). After synthesis, open
# the Synthesized Design and add the XDC pin constraints for your board before
# Implementation + Generate Bitstream.

set vdir [file normalize [file join [file dirname [info script]] .. verilog]]

# add RTL (skip if already present)
add_files -norecurse [list \
    $vdir/cla4.v \
    $vdir/simd_adder8.v ]
update_compile_order -fileset sources_1

# pick the top you want to synthesize/implement on the board:
#   set_property top simd_adder8 [current_fileset]   ;# 8-bit SIMD adder
set_property top cla4 [current_fileset]
update_compile_order -fileset sources_1

puts "Sources added. Set 'top', add board XDC, then: launch_runs synth_1; launch_runs impl_1 -to_step write_bitstream"
