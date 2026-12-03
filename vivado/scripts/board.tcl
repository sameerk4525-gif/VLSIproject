# usage: vivado -mode batch -source vivado/board.tcl -tclargs <top_cla4|top_simd>
set top  [lindex $argv 0]
set part xc7s50csga324-1
set out  vivado/out_board
file mkdir $out

if {$top eq "top_cla4"} {
    read_verilog {rtl/cla4.v rtl/cla4_reg.v board/sq_div.v board/top_cla4.v}
    read_xdc vivado/board_cla4.xdc
} else {
    read_verilog {rtl/cla4.v rtl/carry_gate.v rtl/simd_adder8.v rtl/simd_adder8_reg.v \
                  board/sq_div.v board/btn_toggle.v board/top_simd.v}
    read_xdc vivado/board_simd.xdc
}

synth_design -top $top -part $part
opt_design
place_design
route_design
report_utilization    -file $out/${top}_util.rpt
report_timing_summary -file $out/${top}_timing.rpt
report_io             -file $out/${top}_io.rpt
write_bitstream -force $out/${top}.bit
