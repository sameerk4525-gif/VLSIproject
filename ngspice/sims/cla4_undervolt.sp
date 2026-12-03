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
Vdd vdd 0 DC {VDD}

* sensitising context (B=0, a3..a1=1, cin=1): every carry = f(p0)
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Vcin cin 0 DC {VDD}

* a0 toggles with 40 ns period (20 ns high / 20 ns low), first rise @20n
Va0 a0 0 PULSE(0 {VDD} 20n 100p 100p 20n 40n)

Xcla a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd 0 cla4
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

.control
tran 10p 180n
* critical-path delay at this voltage: a0 rise @20n -> s3 falls (1111->0000)
* measured at this voltage's own 50% point (__VH__ = VDD/2, set by sweep)
meas tran tpd_s3 TRIG v(a0) VAL=__VH__ RISE=1 TARG v(s3) VAL=__VH__ FALL=1
* average supply power over 3 full switching cycles (60n..180n)
meas tran iavg AVG i(Vdd) FROM=60n TO=180n
* correctness: sample s3 deep in each stable half-cycle
meas tran s3_hi FIND v(s3) AT=19n
meas tran s3_lo FIND v(s3) AT=39n
.endc
.end
