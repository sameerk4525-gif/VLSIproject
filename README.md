# VLSI Course Project — 4-bit CLA & SIMD-Reconfigurable 8-bit Adder
Sameer Khan · 180 nm, λ=0.09 µm, V_DD=1.8 V

[Final report](CourseProject_Report.pdf) · [Implementation evidence](Implementation_Evidence.pdf) · [Progress report](docs/PROGRESS_REPORT.md)

## Layout of this folder
```
cla/                  Vivado project and bitstream for the 4-bit CLA
simd/                 Vivado project and bitstream for the 8-bit SIMD adder
verilog/              Verilog RTL + gate-level + testbenches (iverilog/vvp) + synth.tcl
spice/                NGSPICE netlists: stdcells, CLA core, DFF, output inverter
magic/                MAGIC layout (SCN6M_DEEP tech): extraction flow + invout cell
docs/                 Progress report + figures (docs/figs/*.png)
docs/vivado_reports/  Vivado synthesis reports (utilisation, timing)
scripts/              capture_waveforms.sh, plot_layout.sh, add_to_vivado.tcl, synth.tcl
run_all.sh            Re-runs every simulation + ngspice colour plots
```

## Quick start
```bash
./run_all.sh                         # sims + ngspice colour plots (headless)
scripts/capture_waveforms.sh         # genuine GTKWave screenshots  (needs display)
scripts/plot_layout.sh               # genuine MAGIC layout plot     (needs display)
```

## Key results (mid-eval checkpoint)
| Item | Result |
|---|---|
| 4-bit CLA Verilog | PASS — exhaustive 512 vectors (behav + gate-level) |
| SIMD 8-bit Verilog | PASS — both modes, directed + 400 random |
| **Vivado synth (xc7s50csga324-1)** | cla4: 9 LUT, 5.81 ns, 4 levels · simd8: 9 LUT, 7.57 ns, 7 levels |
| Output inverter 20λ/10λ | V_M = 0.849 V, rail-to-rail |
| D flip-flop | t_CQ ≈ 95/122 ps, t_setup ≈ 82 ps, t_hold ≈ 0 ps |
| 4-bit CLA critical path (A=1111,B=0,C0 0→1) | t_pd,max ≈ 342 ps (S3); f_max,schematic ≈ 2.36 GHz |
| SIMD penalty (A=FF,B=0,Cin0 0→1, schematic) | Δt_pd +63 ps (+9.3%), ΔP +1.3%, EDP +21%; dual-mode saves 54% power |
| MAGIC std-cell library | INV(20λ/10λ) + NAND2/3/4/5 — **5 cells DRC-clean**, correct extraction |

Figures are **native tool output** (ngspice colour hardcopy, GTKWave screenshots, MAGIC plot) —
not re-plotted. Required tools include `ngspice`, `iverilog`/`vvp`, `magic`, and Vivado 2025.1.
