# VLSI Course Project — 4-bit CLA & SIMD-Reconfigurable 8-bit Adder

**Sameer Khan · 2025102012**
180 nm CMOS (SCMOS, λ = 0.09 µm), V_DD = 1.8 V · Tools: NGSPICE, Magic, Icarus Verilog, Xilinx Vivado

📄 **[Final report](report/CourseProject_Report.pdf)**

## Repository layout
```
report/     Final report (PDF + LaTeX source + figures)
verilog/    RTL (cla4, cla4_gate, cla4_reg, simd_adder8, simd_adder8_reg,
            carry_gate) + testbenches + synth.tcl
ngspice/    SPICE, organised by type
            models/    — TSMC 180 nm device model
            subckts/   — library building blocks (stdcells, stdcells_pl, cla4_core, simd8_core)
            sims/      — runnable test decks (VTC, critical path, DFF, reg, undervolt, SIMD)
            plots/     — NGSPICE hardcopy plots (.ps)
magic/      Magic layouts (.mag), SCN6M_DEEP tech, build/extract TCLs, LVS logs
vivado/     Boolean-board FPGA flow (Part III.2)
            board_top/     — board wrappers top_cla4.v, top_simd.v (+ btn_toggle, sq_div)
            bitstream/     — top_cla4.bit, top_simd.bit
            constraints/   — board + timing .xdc
            reports/       — synth/impl timing, utilisation, critical path (100 MHz + f_max)
            dso_images/    — oscilloscope captures (C_in / C_out on PmodA)
            led_images/    — on-board LED/7-seg results
            scripts/       — run.tcl, run_fast.tcl, board.tcl
            HOWTO_LAB.txt  — board programming + scope hookup guide
```

## Key results
| Item | Result |
|---|---|
| Verilog (CLA / SIMD) | PASS — exhaustive self-checking (512 / 262,144 vectors), 0 errors |
| Vivado synth (xc7s50csga324-1) | cla4: 9 LUT, 5.814 ns, 4 levels · simd8: 9 LUT, 7.572 ns, 7 levels |
| Output inverter (20λ/10λ) | V_M ≈ 0.85 V, rail-to-rail |
| D flip-flop (sch / post-layout) | t_CQ 98–112 / 135–155 ps · t_setup 25 / 50 ps · t_hold −40 / −20 ps |
| CLA critical path (own vector, both edges) | 494 ps schematic / **686 ps post-layout** (S3) |
| CLA f_max | 2.09 / 1.40 GHz (formula) · **1.08 GHz** (measured period sweep) |
| CLA post-layout power / PDP | 0.74 mW / 506 fJ (at 1.40 GHz, 10 cycles) |
| Undervolting | functional down to V_min ≈ 0.6 V, ≈11× power reduction |
| SIMD reconfig penalty | +68 / **+101 ps** delay, +2.5 % power, +31 % EDP (8-bit mode) |
| Magic std-cell library | INV, INVOUT, NAND2–5, AND2, TG — **9 cells DRC-clean + LVS-clean** (netgen) |
| Routed top-level layout | CLA **DRC-0** (54 cells, 248 FETs) · SIMD **DRC-0** (109 cells, 502 FETs) — router-friendly cells, metal2/3 routing; top-level LVS deferred |
| FPGA hardware (Boolean board) | sum correct on LEDs; DSO: C_out tracks C_in, carry blocked in dual 4-bit mode |

## Reproduce
```bash
# Verilog (behavioural + gate-level, exhaustive self-check)
cd verilog && iverilog -o tb tb_cla4.v cla4.v cla4_gate.v && vvp tb
cd verilog && iverilog -o tbs tb_simd8.v simd_adder8.v cla4.v && vvp tbs
# SPICE
cd ngspice/sims && ngspice -b cla4_critpath.sp
# DFF setup/hold sweep (native ngspice control-loop)
cd ngspice/sims && ngspice -b dff_setup_tmpl.sp   # -> ../plots/dff_setup.dat
# Undervolting sweep (ngspice driven per-voltage by a shell loop)
cd ngspice && bash scripts/undervolt_sweep.sh     # -> plots/cla4_undervolt.dat
# Magic (needs display)
cd magic && magic -d XR -T SCN6M_DEEP.09.tech27 nand2.mag
```

All figures in the report are native tool output (NGSPICE hardcopy, GTKWave screenshots,
Magic layouts, Keysight DSO captures) — not re-plotted.
