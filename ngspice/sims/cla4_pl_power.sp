Sameer-2025102012-PartI-CLA4-power-POSTLAYOUT
*======================================================================
* Post-layout dynamic power of 4-bit CLA at f_max (own-vector critical path).
* f_max = 1/(tpd,max + tsetup + thold) = 1/(686+50-20 ps) = 1.40 GHz
*   -> clock period T = 716 ps.  Averaged over 10 clock cycles.
* Worst-case switching: A=1111,B=0, cin toggled every half-period so the
* whole carry chain + all sum bits flip each edge. Sum bits drive 20L/10L.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells_pl.sp
.include ../subckts/cla4_core.sp
.param VDD=1.8
.param TC=716p
Vdd vdd 0 DC {VDD}
Va0 a0 0 DC {VDD}
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0
* cin : full period 2*TC, 50% duty -> one add every TC worst-case
Vcin cin 0 PULSE(0 {VDD} 0 30p 30p '{TC}-30p' '2*TC')
Xcla a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd 0 cla4
Xo0 s0 so0 vdd 0 invout
Xo1 s1 so1 vdd 0 invout
Xo2 s2 so2 vdd 0 invout
Xo3 s3 so3 vdd 0 invout
Co0 so0 0 5f
Co1 so1 0 5f
Co2 so2 0 5f
Co3 so3 0 5f
.control
* 10 clock cycles at f_max; cin toggles every half-period (period 2*TC)
* so 10 full add/clear cycles occur over t = 0 .. 20*TC = 14.32 ns.
tran 2p 14.32n
* skip the first cycle (initialisation), average supply current over cycles 2-10
meas tran iavg  AVG i(vdd) from=1.432n to=14.32n
let pavg = -1.8 * iavg
let pdp  = pavg * 686p
print pavg
print pdp
.endc
.end
