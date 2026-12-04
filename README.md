# VLSI Course Project — 4-bit CLA & SIMD-Reconfigurable 8-bit Adder

**Sameer Khan · 2025102012**
180 nm CMOS (SCMOS, λ = 0.09 µm), V_DD = 1.8 V · Tools: NGSPICE, Magic, Icarus Verilog, Xilinx Vivado

📄 **[Final report](report/CourseProject_Report.pdf)**

## Repository layout
```
report/     Final report (PDF + LaTeX source + figures)
verilog/    RTL (cla4, cla4_gate, cla4_reg, simd_adder8, simd_adder8_reg,
            carry_gate) + testbenches + synth.tcl
ngspice/    SPICE (static + domino + TG cell characterisation of the full-custom design)
            models/    — TSMC 180 nm BSIM3 (tsmc180.lib; tsmc180_magic.lib for extractions)
            cells/     — schematic subckts (inv, nor2, xor2, tgxor, aoi21, oai21, domino_c4g, dff, dffx, …)
            layout/    — Magic-extracted subckts (.spice) of the same cells
            netlists/  — cla4_final, simd_baseline / simd_mode (+ _post)
            tb/        — runnable testbenches (schematic + _post twins)
            results/   — characterisation summaries (cell_summary.md, cla4_spec_tpd, dse_results, simd_results…)
            plots/     — NGSPICE transients (spice_*.png)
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
| Vivado impl (xc7s50csga324-1, registered) | cla4_reg: 4 LUT, 14 reg, ~591 MHz · simd_reg: 9 LUT, 28 reg, ~405 MHz |
| Output inverter (20λ/10λ) | V_M ≈ 0.85 V, rail-to-rail |
| D flip-flop (sch / post-layout) | t_CQ 98–112 / 135–155 ps · t_setup 25 / 50 ps · t_hold −40 / −20 ps |
| CLA worst arc φ→S3 (sch / post) | 221.6 ps / **260.3 ps** |
| CLA f_max | **1.255 / 1.044 GHz** (measured T_min 797/958 ps) · 2.49 GHz (spec formula) · 1.245 GHz (domino half-cycle) |
| CLA post-layout power (at T_min) | 2.27 mW logic / 11.77 mW total (10 cycles) |
| Undervolting | functional down to V_min ≈ 0.6 V, ≈11× power reduction |
| SIMD reconfig penalty | +73.7 / **+94.7 ps** (+7.8 %) worst-case delay, 8-bit mode; T_min mode0/mode1 1685/1204 ps |
| Magic std-cell library | INV, INVOUT, NAND2–5, AND2, TG — **9 cells DRC-clean + LVS-clean** (netgen) |
| Full-custom top-level layout | **DRC-0**, registered datapaths · CLA 254.7×89.7 µm (562 FETs, 7 rows) · SIMD 279.0×174.2 µm (1092 FETs) · DFF 18 FETs / DFFX 22 FETs — TG-XOR, AOI21/OAI21, domino carry; top-level LVS deferred |
| FPGA hardware (Boolean board) | sum correct on LEDs; DSO: C_out tracks C_in, carry blocked in dual 4-bit mode |

## Reproduce
```bash
# Verilog (behavioural + gate-level, exhaustive self-check)
cd verilog && iverilog -o tb tb_cla4.v cla4.v cla4_gate.v && vvp tb
cd verilog && iverilog -o tbs tb_simd8.v simd_adder8.v cla4.v && vvp tbs
# SPICE (run from ngspice/; include paths are models/ cells/ layout/ ...)
cd ngspice && ngspice -b tb/tb_inv.sp          # cell delay (schematic); _post twin = extracted
cd ngspice && ngspice -b tb/tb_cla4_post.sp    # registered 4-bit CLA critical path + T_min (post-layout)
cd ngspice && ngspice -b tb/tb_simd8_post.sp   # SIMD baseline/mode0/mode1 T_min + penalty
# Characterisation summaries are in ngspice/results/ (cell_summary.md, cla4_spec_tpd.txt, dse_results.txt)
# Magic: open the full-custom DRC-0 layouts (needs display)
cd magic && magic -d XR -T SCN6M_DEEP.09.tech27 cla4.mag    # also: simd8, dff, dffx, tgxor, aoi21, domino_c4g
# DRC-check / extract a layout headless
cd magic && echo 'load cla4; drc check; drc catchup; puts [drc list count total]; quit -noprompt' | magic -dnull -T SCN6M_DEEP.09.tech27
# Genuine screenshot (display :1)
cd magic && bash capture.sh cla4 ../report/figs/cla4_layout.png
```

All figures in the report are native tool output (NGSPICE hardcopy, GTKWave screenshots,
Magic layouts, Keysight DSO captures) — not re-plotted.
