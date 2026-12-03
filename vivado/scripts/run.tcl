# usage: vivado -mode batch -source vivado/run.tcl -tclargs <top>
set top  [lindex $argv 0]
set part xc7s50csga324-1
set out  vivado/out/$top
file mkdir $out

read_verilog {verilog/cla4.v verilog/cla4_reg.v verilog/carry_gate.v \
              verilog/simd_adder8.v verilog/simd_adder8_reg.v}
read_xdc vivado/constraints/timing.xdc

synth_design -top $top -part $part
report_utilization    -file $out/synth_util.rpt
report_timing_summary -file $out/synth_timing.rpt
write_verilog -force -mode funcsim $out/${top}_synth.v

opt_design
place_design
route_design
report_utilization    -file $out/impl_util.rpt
report_timing_summary -file $out/impl_timing.rpt
report_timing -max_paths 1 -path_type full -file $out/impl_critical_path.rpt
write_verilog -force -mode timesim -sdf_anno true $out/${top}_impl.v
write_sdf -force $out/${top}_impl.sdf
