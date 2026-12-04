* d flip-flop with buffered outputs: dff latches, q and qn from separate x-sized inverters

.subckt dffx d clk q qn vdd gnd x=3
Mpc clkb clk vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mnc clkb clk gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}

Mn1 d  clkb n1 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp1 d  clk  n1 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp2 n2 n1 vdd vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn2 n2 n1 gnd gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp3 n2b n2 vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn3 n2b n2 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn4 n2b clk  n1 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp4 n2b clkb n1 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}

Mn5 n2 clk  n3 gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp5 n2 clkb n3 vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp6 m  n3 vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn6 m  n3 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp7 mb m vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn7 mb m gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn8 mb clkb n3 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp8 mb clk  n3 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}

Mpq q  n3 vdd vdd CMOSP W={1.8u*x} L=0.18u AD={1.8u*x*0.45u} AS={1.8u*x*0.45u} PD={2*(1.8u*x+0.45u)} PS={2*(1.8u*x+0.45u)}
Mnq q  n3 gnd gnd CMOSN W={0.9u*x} L=0.18u AD={0.9u*x*0.45u} AS={0.9u*x*0.45u} PD={2*(0.9u*x+0.45u)} PS={2*(0.9u*x+0.45u)}
Mpb qn m  vdd vdd CMOSP W={1.8u*x} L=0.18u AD={1.8u*x*0.45u} AS={1.8u*x*0.45u} PD={2*(1.8u*x+0.45u)} PS={2*(1.8u*x+0.45u)}
Mnb qn m  gnd gnd CMOSN W={0.9u*x} L=0.18u AD={0.9u*x*0.45u} AS={0.9u*x*0.45u} PD={2*(0.9u*x+0.45u)} PS={2*(0.9u*x+0.45u)}
.ends dffx
