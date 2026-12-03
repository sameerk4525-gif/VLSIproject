# usage: vivado -mode batch -source vivado/run_fast.tcl -tclargs <top> <period_ns>
set top    [lindex $argv 0]
set period [lindex $argv 1]
set part   xc7s50csga324-1
set out    vivado/out_fast/$top
file mkdir $out

set xdc $out/clk.xdc
set fh [open $xdc w]
puts $fh "create_clock -period $period -name clk \[get_ports clk\]"
close $fh

read_verilog {verilog/cla4.v verilog/cla4_reg.v verilog/carry_gate.v \
              verilog/simd_adder8.v verilog/simd_adder8_reg.v}
read_xdc $xdc

synth_design -top $top -part $part -directive PerformanceOptimized
opt_design
place_design -directive Explore
phys_opt_design
route_design -directive Explore
phys_opt_design
report_timing_summary -file $out/impl_timing.rpt
report_timing -max_paths 1 -path_type full -file $out/impl_critical_path.rpt
