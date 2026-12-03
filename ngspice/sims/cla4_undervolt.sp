Sameer-2025102012-PartI-CLA4-undervolting
*======================================================================
* cla4_undervolt.sp : Voltage-scaling (undervolting) characterisation.
* Driven by scripts/undervolt_sweep.sh, which overrides .param VDD per run.
* Uses the OWN critical-path vector (toggle a0, the true input->output
* critical net) so t_pd here is the real worst case at each voltage.
*
* Periodic a0 (period 40 ns) lets us read BOTH:
*   - t_pd,max(V)  : a0 rising edge @20n -> s3 (critical output)
*   - P_avg(V)     : average supply power over whole-cycle switching
* Steady-state correctness is checked from the rail levels of s3.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.include ../subckts/cla4_core.sp

.param VDD=1.8
.csparam vddval={VDD}
Vdd vdd 0 DC {VDD}

* sensitising context (B=0, a3..a1=1, cin=1): every carry = f(p0).
* The logic-high inputs are tied to the vdd node so that one `alter Vdd`
* in the sweep scales the whole stimulus (no .param re-parse needed).
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0

* a0 toggles with 40 ns period (20 ns high / 20 ns low), first rise @20n.
* a0ctrl is a 0->1 logic pulse; Ba0 scales it to the current rail v(vdd).
Va0ctrl a0ctrl 0 PULSE(0 1 20n 100p 100p 20n 40n)
Ba0 a0 0 V='v(vdd)*v(a0ctrl)'

Xcla a0 vdd vdd vdd b0 b1 b2 b3 vdd s0 s1 s2 s3 cout vdd 0 cla4
Xo0 s0 so0 vdd 0 invout
Xo1 s1 so1 vdd 0 invout
Xo2 s2 so2 vdd 0 invout
Xo3 s3 so3 vdd 0 invout
Xoc cout soc vdd 0 invout
Co0 so0 0 5f
Co1 so1 0 5f
Co2 so2 0 5f
Co3 so3 0 5f
Coc soc 0 5f

* Single-voltage run. t_pd is read at THIS supply's own 50% point
* (vh = VDD/2). The VDD sweep is driven by scripts/undervolt_sweep.sh, which
* overrides .param VDD per run and collects one row per voltage into
* ngspice/plots/cla4_undervolt.dat. Run that script for the full curve;
* standalone this deck reports the 1.8 V operating point.
.control
let vh = vddval/2
tran 10p 180n
meas tran tpd_s3 TRIG v(a0) VAL=$&vh RISE=1 TARG v(s3) VAL=$&vh FALL=1
meas tran iavg AVG i(Vdd) FROM=60n TO=180n
meas tran s3_hi FIND v(s3) AT=19n
meas tran s3_lo FIND v(s3) AT=39n
let pavg = abs(iavg)*vddval
echo "$&vddval  $&tpd_s3  $&pavg  $&s3_hi  $&s3_lo" >> ../plots/cla4_undervolt.dat
.endc
.end
