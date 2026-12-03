Sameer-2025102012-PartI-DFF-POSTLAYOUT-ROUTED
* dff_routed_pl.sp : POST-LAYOUT sim of the FULL-CUSTOM ROUTED DFF layout
* Netlist = MAGIC extraction of magic/dff_routed.mag (DRC=0, LVS=match),
* cthresh=0 -> includes BOTH intra-cell AND inter-cell (routing) parasitics.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/dff_routed_pl.spice
.param VDD=1.8
Vdd vdd 0 DC {VDD}
* CLK : 1 GHz, rising edges at 0.5n,1.5n,...
Vclk clk 0 PULSE(0 {VDD} 0.5n 50p 50p 0.45n 1n)
* D : 0 captured at 0.5n edge; 1 at 1.5n; 1 at 2.5n; 0 at 3.5n
Vd   d   0 PWL(0 0  0.9n 0  1.0n {VDD}  1.9n {VDD}  2.0n 0  2.9n 0  3.0n {VDD} 4.5n {VDD})
Xdff d clk q vdd 0 dff_routed
Cl q 0 5f
.tran 2p 5n
.control
run
meas tran tcq_r  TRIG v(clk) VAL=0.9 RISE=2 TARG v(q) VAL=0.9 RISE=1
meas tran tcq_f  TRIG v(clk) VAL=0.9 RISE=3 TARG v(q) VAL=0.9 FALL=1
* functional capture checks: q should equal D sampled on each rising edge
meas tran q_at_1n  FIND v(q) AT=1.4n
meas tran q_at_2n  FIND v(q) AT=2.4n
meas tran q_at_4n  FIND v(q) AT=4.4n
.endc
.end
