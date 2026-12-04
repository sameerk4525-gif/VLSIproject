* inter-block carry gate, ci = c4.mb, cin = c4n+m (sizes x2)
.subckt carry_gate c4 c4n m mb ci cin vdd gnd
Mp1 x c4 vdd vdd CMOSP W=3.60u L=0.18u AD={3.60u*0.45u} AS={3.60u*0.45u} PD={2*(3.60u+0.45u)} PS={2*(3.60u+0.45u)}
Mp2 x mb vdd vdd CMOSP W=3.60u L=0.18u AD={3.60u*0.45u} AS={3.60u*0.45u} PD={2*(3.60u+0.45u)} PS={2*(3.60u+0.45u)}
Mn1 x c4 n1 gnd CMOSN W=3.60u L=0.18u AD={3.60u*0.45u} AS={3.60u*0.45u} PD={2*(3.60u+0.45u)} PS={2*(3.60u+0.45u)}
Mn2 n1 mb gnd gnd CMOSN W=3.60u L=0.18u AD={3.60u*0.45u} AS={3.60u*0.45u} PD={2*(3.60u+0.45u)} PS={2*(3.60u+0.45u)}
Mp3 ci x vdd vdd CMOSP W=7.20u L=0.18u AD={7.20u*0.45u} AS={7.20u*0.45u} PD={2*(7.20u+0.45u)} PS={2*(7.20u+0.45u)}
Mn3 ci x gnd gnd CMOSN W=1.80u L=0.18u AD={1.80u*0.45u} AS={1.80u*0.45u} PD={2*(1.80u+0.45u)} PS={2*(1.80u+0.45u)}
Mp4 n2 m vdd vdd CMOSP W=7.20u L=0.18u AD={7.20u*0.45u} AS={7.20u*0.45u} PD={2*(7.20u+0.45u)} PS={2*(7.20u+0.45u)}
Mp5 y c4n n2 vdd CMOSP W=7.20u L=0.18u AD={7.20u*0.45u} AS={7.20u*0.45u} PD={2*(7.20u+0.45u)} PS={2*(7.20u+0.45u)}
Mn4 y c4n gnd gnd CMOSN W=1.80u L=0.18u AD={1.80u*0.45u} AS={1.80u*0.45u} PD={2*(1.80u+0.45u)} PS={2*(1.80u+0.45u)}
Mn5 y m gnd gnd CMOSN W=1.80u L=0.18u AD={1.80u*0.45u} AS={1.80u*0.45u} PD={2*(1.80u+0.45u)} PS={2*(1.80u+0.45u)}
Mp6 cin y vdd vdd CMOSP W=7.20u L=0.18u AD={7.20u*0.45u} AS={7.20u*0.45u} PD={2*(7.20u+0.45u)} PS={2*(7.20u+0.45u)}
Mn6 cin y gnd gnd CMOSN W=1.80u L=0.18u AD={1.80u*0.45u} AS={1.80u*0.45u} PD={2*(1.80u+0.45u)} PS={2*(1.80u+0.45u)}
.ends carry_gate
