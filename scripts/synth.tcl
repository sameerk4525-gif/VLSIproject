# Vivado non-project synthesis + reports for the course designs
# usage: vivado -mode batch -source synth.tcl -tclargs <top> <outdir>
set top    [lindex $argv 0]
set outdir [lindex $argv 1]
set part   xc7s50csga324-1
set vdir [file normalize [file join [file dirname [info script]] .. verilog]]
file mkdir $outdir

read_verilog $vdir/cla4.v
read_verilog $vdir/simd_adder8.v

synth_design -top $top -part $part -flatten_hierarchy none

report_utilization              -file $outdir/${top}_utilization.rpt
report_timing_summary -max_paths 10 -file $outdir/${top}_timing_summary.rpt
# longest combinational (input->output) path = FPGA propagation delay
report_timing -max_paths 1 -nworst 1 -path_type full -file $outdir/${top}_worstpath.rpt
write_checkpoint -force $outdir/${top}_synth.dcp
puts "SYNTH_DONE $top"
