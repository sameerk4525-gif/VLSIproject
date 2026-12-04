* inverter, unit size Wn = 10L, Wp = 20L (L = lambda = 0.09u)
* diffusion extends 0.45u past the gate

.subckt inv in out vdd gnd wn=0.9u wp=1.8u
Mp  out in vdd vdd CMOSP W={wp} L=0.18u
+   AD={wp*0.45u} AS={wp*0.45u} PD={2*(wp+0.45u)} PS={2*(wp+0.45u)}
Mn  out in gnd gnd CMOSN W={wn} L=0.18u
+   AD={wn*0.45u} AS={wn*0.45u} PD={2*(wn+0.45u)} PS={2*(wn+0.45u)}
.ends inv
