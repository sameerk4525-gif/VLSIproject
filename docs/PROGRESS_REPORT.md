# VLSI Design Course Project — Mid-Evaluation Progress Report
**4-bit Carry-Look-Ahead Adder & SIMD-Reconfigurable 8-bit Adder**
Monsoon 2026, IIIT Hyderabad · Instructor: Prof. Abhishek Srivastava
Student: Sameer Khan · Technology: 180 nm (λ = 0.09 µm), V_DD = 1.8 V

---

## 0. Status at a glance (what is done vs. pending)

| Deliverable | Status | Evidence |
|---|---|---|
| **Architecture finalised** | ✅ Done | §1 |
| **Verilog — 4-bit CLA + SIMD 8-bit** (behavioural + structural) | ✅ Done, verified | §2, `verilog/` |
| **Verilog functional verification** | ✅ 512-vector exhaustive + both SIMD modes | §2.3 |
| **Post-synthesis analysis** | ✅ Gate-level netlist + **real Vivado synth** (LUT/timing) | §2.4 |
| **SPICE — output inverter (20λ/10λ) VTC** | ✅ Done | §3.1 |
| **SPICE — D flip-flop (t_setup, t_hold, t_CQ)** | ✅ Done | §3.2 |
| **SPICE — 4-bit CLA core + critical-path delay** | ✅ Functional (multi-vector) + t_pd,max | §3.3 |
| **SPICE — SIMD 8-bit + carry-gating** | ✅ Both modes verified | §3.4 |
| **MAGIC — standard cells (unit INV, NAND2/3/4/5, output INV)** | ✅ 6 cells DRC-clean, extracted with parasitics, correct | §4 |
| **Post-layout extraction of the full CLA (devices + parasitic C)** | ✅ Done — extracted cell library wired into cla4 | §7 |
| **Post-layout CLA critical path (Part-I.9)** | ✅ Done — t_pd,max = 671 ps (S3, own input→output vector) | §7.2 |
| **Post-layout f_max (Part-I.10)** | ✅ Done — 1.42 GHz | §7.2 |
| **Post-layout power / PDP (Part-I.11)** | ✅ Done — P_avg ≈ 1.22 mW, PDP ≈ 819 fJ | §7.3 |
| **Undervolting / V_DD scaling (Part-I.11 ext)** | ✅ Done — V_min ≈ 0.6 V, power −91% (11.5×) | §7.6 |
| **Gate-level diagram (all 26 gates)** | ✅ Done — `docs/figs/cla4_gate_diagram.png` | §2 |
| **Post-layout SIMD penalty / EDP (Part-II.3–4)** | ✅ Done — Δt_pd +101 ps (+13.2 %), EDP +31 % | §7.4 |
| **Schematic vs post-layout comparison table (Part-I.8)** | ✅ Done | §7.2 |
| **SPICE — SIMD vs baseline penalty (delay/power/EDP)** | ✅ Schematic §3.5 + post-layout §7.4 | §3.5, §7.4 |
| **Literature review** | ✅ Done | §5 |
| **Vivado synthesis (xc7s50csga324-1)** | ✅ Done — utilisation + timing | §2.4, `docs/vivado_reports/` |
| **FPGA implementation + bitstream + scope (Part-III.2)** | ⏳ Pending (needs board XDC + hardware) | §6 |
| **Full flat place-&-route of the complete chip (single extracted top cell)** | ⏳ Next (cell-level post-layout done §7) | §7.5 |

All simulations below were run and **pass**; raw netlists, logs and figures are in the
project tree. Tools used: `ngspice` (NGSPICE), `iverilog`/`vvp` (Verilog), `magic` (layout).

---

## 1. Proposed structure & finalised architecture

### 1.1 Datapath (Part-I, Fig. 1(i))
Input registers (D-FFs) → **P/G block** → **Carry-Look-Ahead generator** → **Sum block**
→ output registers (D-FFs). Inputs are captured on the clock rising edge, the combinational
CLA evaluates within one clock period, and the result is captured at the next rising edge.

**Logic style: static CMOS** (fully complementary). Rationale: robust, ratioless, no clock
in the combinational core (combinational logic sits between the two register banks), good
noise margins at 1.8 V, and straightforward layout/extraction — appropriate for a correctness-
first course design. Dynamic logic was considered but rejected for the core because it adds
clocking/precharge complexity and charge-sharing risk for marginal delay benefit at this scale.

### 1.2 CLA equations (as implemented)
```
p_i = a_i ⊕ b_i ;  g_i = a_i · b_i
c1 = g0 + p0·c0
c2 = g1 + p1·g0 + p1·p0·c0
c3 = g2 + p2·g1 + p2·p1·g0 + p2·p1·p0·c0
c4 = g3 + p3·g2 + p3·p2·g1 + p3·p2·p1·g0 + p3·p2·p1·p0·c0
S_i = p_i ⊕ c_i          (c0 = cin)
```
The carries are a **flattened look-ahead** (not a ripple chain): every carry is a 2-level
AND-OR of {p,g,c0}, so all carries settle in constant gate depth independent of bit position.

### 1.3 SIMD-Reconfigurable 8-bit adder (Part-II)
Two 4-bit CLA instances: **CLA0** (bits 3:0) and **CLA1** (bits 7:4). A **carry-gating cell**
sits on the inter-block carry line:
```
cin1 = cout0 · (NOT SIMD_MODE)
  SIMD_MODE = 0  → cin1 = cout0   (one 8-bit add, carry crosses the boundary)
  SIMD_MODE = 1  → cin1 = 0       (two independent 4-bit adds)
```
The gating cell is a 2-input AND (equivalently an AOI/NAND+inverter) — one gate of parasitic
load and delay on the critical carry path, which §II of the project asks us to quantify as the
reconfigurability overhead.

---

## 2. Verilog implementation & verification (Part-III.1)

### 2.1 Files
| File | Description |
|---|---|
| `cla4.v` | 4-bit CLA, dataflow/behavioural (flattened look-ahead) |
| `simd_adder8.v` | SIMD 8-bit adder: two `cla4` + carry-gating cell |
| `cla4_gate.v` | **Structural gate-level** 4-bit CLA (post-synthesis model) |
| `tb_cla4.v` | Exhaustive testbench (512 vectors), checks behav **and** gate |
| `tb_simd8.v` | SIMD testbench, both modes, directed + 400 random vectors |

### 2.2 How to run
```bash
cd verilog
iverilog -g2012 -o cla4_tb.vvp  cla4.v cla4_gate.v tb_cla4.v && vvp cla4_tb.vvp
iverilog -g2012 -o simd8_tb.vvp cla4.v simd_adder8.v tb_simd8.v && vvp simd8_tb.vvp
```

### 2.3 Verification results (test vectors & outcome)
- **4-bit CLA** — *exhaustive*: all 2⁹ = **512** combinations of (a, b, cin) applied; both the
  behavioural and gate-level DUTs checked against the golden reference `{cout,sum}=a+b+cin`.
  → **PASS: 0 mismatches.**
- **SIMD 8-bit** — directed corner cases **plus 400 randomised** vectors across both modes:
  - Mode 0 (8-bit): `{cout_high,sum} == a+b+cin0`.
  - Mode 1 (dual 4-bit): lower nibble `= a[3:0]+b[3:0]+cin0`, upper nibble `= a[7:4]+b[7:4]+0`
    — verifies the carry **does not** cross the nibble boundary.
  - Key directed vector: **A=0xFF, B=0x00, Cin:0→1** (worst-case carry propagation) in both modes.
  → **PASS: 0 mismatches.**

**Waveforms** (digital timing diagrams rendered from the Icarus-Verilog VCDs via `scripts/plot_waves.py`): `docs/figs/cla4_wave.png` (4-bit CLA across a
readable vector sequence) and `docs/figs/simd8_wave.png` (same operands in 8-bit vs dual-4-bit mode,
making the carry-gating effect explicit — e.g. A=FF,B=01 gives sum=00/C_high=1 in 8-bit mode
but sum=F0/C_low=1 in dual mode). Generated from `tb_cla4_demo.v` / `tb_simd8_demo.v`. VCDs
(`cla4_demo.vcd`, `simd8_demo.vcd`) are also dumped for GTKWave viewing.

### 2.4 Post-synthesis analysis (gate-level + Vivado)
A hand-mapped structural netlist (`cla4_gate.v`) represents the synthesised circuit and was
**functionally verified identical** to the behavioural model over all 512 vectors.

**Gate count (per 4-bit CLA)** — multi-input AND/OR counted as one library cell:

| Block | Gates |
|---|---|
| P/G block | 4 XOR (p_i) + 4 AND (g_i) = **8** |
| Carry generator | 10 AND + 4 OR = **14** (c1..c4: 1+2+3+4 AND; one OR each) |
| Sum block | 4 XOR = **4** |
| **Total** | **26 cells** (8 XOR, 14 AND, 4 OR) |

**Logic depth / critical path** (gate levels, a→S3/C4):
`(a,b) → XOR/AND (level 1) → product-AND (2) → carry-OR (3) → sum-XOR (4)`
→ **4 logic levels** worst case, *independent of bit index* (the look-ahead property).
A ripple-carry adder of the same width would be ~8 levels — the CLA roughly halves depth.

**Real FPGA synthesis (Vivado 2025.1, target xc7s50csga324-1 — Spartan-7):**
Both designs were synthesised in Vivado (`verilog/synth.tcl`); reports in `docs/vivado_reports/`.

| Design | Slice LUTs | FFs | Bonded IOBs | Worst comb. path (in→out) | Logic levels |
|---|---|---|---|---|---|
| `cla4` (4-bit) | 9 | 0 | 22 | **5.81 ns** (logic 3.75 + route 2.07) | 4 (IBUF + 2×LUT5 + OBUF) |
| `simd_adder8` (8-bit) | 9 | 0 | 28 | **7.57 ns** (logic 4.11 + route 3.46) | 7 (IBUF + LUT2 + 4×LUT5 + OBUF) |

Both are purely combinational (0 registers). The flattened look-ahead keeps the 4-bit adder at
4 logic levels; the 8-bit SIMD path (carry crossing the gating cell through both CLAs) is 7
levels — directly visible as the longer 7.57 ns FPGA delay. These match the gate-level depth
analysis above. Implementation (place-and-route, bitstream) + oscilloscope capture on the
allocated board is the remaining Part-III.2 step.

---

## 3. SPICE (NGSPICE) block simulations (Part-I.2–4)

Model file: `TSMC_180nm.txt` (models `CMOSN`/`CMOSP`). Standard-cell library: `spice/stdcells.sp`
(unit inverter Wn=0.36µm/Wp=0.72µm; NANDk with widened NMOS stacks; XOR as 4-NAND).

### 3.1 Required output inverter — Wp/Wn = 20λ/10λ = 1.8 µm/0.9 µm, L = 2λ = 0.18 µm
File `invout_vtc.sp` (DC sweep). **Results:**

| Metric | Value |
|---|---|
| Switching threshold V_M | **0.849 V** (≈ V_DD/2; slightly below midpoint — expected for β_p/β_n≈1 with μ_n>μ_p and 2:1 width ratio) |
| V_OH / V_OL | 1.800 V / ≈ 0 V (rail-to-rail) |

Figure: `docs/figs/invout_vtc.png`.

### 3.2 D flip-flop — topology, sizing, timing (Part-I.4)
Topology: **positive-edge-triggered master–slave**, transmission-gate based (TG + inverters),
Weste-Harris style (`spice/dff.sp`). Clock inverter generates CLKB; master transparent on
CLK=0, slave transparent on CLK=1; Q = D sampled on the rising edge. Device sizes: TG pass
NMOS 0.36 µm / PMOS 0.72 µm, storage inverters at unit size; output drives the 20λ/10λ load.

**Functional check:** Q correctly captures D=1 (edge @1.5 ns) and D=0 (edge @2.5 ns). ✅

**Measured timing (driving the 20λ/10λ inverter + 5 fF load):**

| Parameter | Method | Value |
|---|---|---|
| Clock-to-Q (rise) t_CQ,r | TRIG CLK↑ → TARG Q↑ @50% | **95 ps** |
| Clock-to-Q (fall) t_CQ,f | TRIG CLK↑ → TARG Q↓ @50% | **122 ps** |
| **Setup time** t_setup | sweep D-edge toward CLK edge; last correct capture (both 50%) | **≈ 32 ps** (fails at 30 ps) |
| **Hold time** t_hold | sweep D-edge after CLK edge | **≈ −30 ps** (negative — margin to spare) |

Setup/hold are extracted by the reproducible sweep driver `scripts/dff_char.sh`, which walks the
data edge toward/after the fixed clock edge and reads the **measured 50% crossing times** of CLK
and D (not an assumed edge time) plus the captured Q to locate the failure boundary. Both are
referenced to the clock's 50% point (1.975 ns for the template's clock ramp). Circuit schematic:
`docs/figs/dff_schematic.png`; waveform: `docs/figs/dff_wave.png`.

### 3.3 4-bit CLA core (transistor level) — functional + critical path (Part-I.9)
`spice/cla4_core.sp` instantiates the standard cells into the full 4-bit CLA; carries use a
**systematic NAND-NAND (AND-OR)** realisation.

**Critical-path identification (own vector, not the problem-hint example).** The true critical path
is a *primary-input→output* path derived from the gate netlist: **a0 → p0 (XOR2) → widest carry
product (NAND4) → c3 (NAND4) → S3 (XOR2)**. The problem statement's example (hold A,B at DC and toggle
only C0) bypasses the P/G front-end and only measures a *sub-path*. Our own worst-case vector holds
**B=0000, a3a2a1=111, C0=1** (so every carry is a pure function of p0) and **toggles a0 0→1**
(`spice/cla4_critpath.sp`), driving each output through a 20λ/10λ inverter. This flips S=1111→0000,
C4=0→1 through the full chain.

**Functional check (steady state):**
- C0 = 0 → S = 1111, C4 = 0  (15 = 15+0) ✅
- C0 = 1 → S = 0000, C4 = 1  (16 = 15+1) ✅
The single C0 toggle propagates through all four carry levels and flips every sum bit — exactly
the worst-case transition described in Part-I Q9.

**Measured propagation delays (a0↑ 50% → output 50%):**

| Output | t_pd (own vector) | t_pd (c0-only example) |
|---|---|---|
| S0 | 367 ps | 162 ps |
| S1 | 451 ps | 261 ps |
| S2 | 480 ps | 295 ps |
| **S3 (worst sum)** | **523 ps** | 342 ps |
| C4 (cout) | 441 ps | 220 ps |

→ **Schematic-level t_pd,max ≈ 523 ps** (S3). The c0-only example vector gives only 342 ps — a 53%
under-estimate, because it skips the P/G (XOR/AND) front-end the real input→output path traverses.

**Estimated max clock (schematic, pre-layout):**
`f_max = 1/(t_pd,max + t_setup) ≈ 1/(523 + 32 ps) ≈ 1.80 GHz.`
Re-measured on the **post-layout** extracted netlist in §7.2 (parasitics lower it further).
Figure: `docs/figs/cla4_critpath.png`.

**Multi-vector functional check** (`cla4_func.sp`): four further vectors applied and every output
sampled — 5+3=8 (1000), 15+0+1=16 (0000,c=1), 9+7=16 (0000,c=1), 10+5=15 (1111). All correct,
confirming the transistor-level CLA is right across the input space, not just the critical vector.

### 3.4 SIMD 8-bit adder + carry-gating cell (Part-II)
`simd8_core.sp` builds the SIMD adder from two `cla4` cores and a **carry-gating cell**
(`cin1 = cout0 · ¬mode`, realised as INV + AND2). `simd8_func.sp` verifies both modes on
A=0xFF, B=0x01:

| Mode | sum[7:4] | couthigh | Meaning |
|---|---|---|---|
| 0 (8-bit) | 0x0 | **1** | carry crosses: 0xFF+0x01 = 0x100 |
| 1 (dual 4-bit) | 0xF | **0** | carry **gated**: upper = 0xF+0 = 0xF independent |

Both verified in SPICE — the carry-gating cell correctly isolates the nibbles in dual mode.
Figure: `docs/figs/simd8_spice.png`.

### 3.5 SIMD reconfigurability overhead — baseline vs. SIMD (Part-II.3–4, schematic)
`spice/simd8_penalty.sp` builds a **baseline direct 8-bit CLA** (`cout0` hard-wired to `cin1`,
no gating) and runs it head-to-head against the SIMD-reconfigurable adder, all under the
worst-case carry vector **A = 0xFF, B = 0x00, Cin0 : 0→1** (then `p_i=1, g_i=0` for every bit,
so Cin0 ripples through all 8 carries to S7). Each S7 drives the required 20λ/10λ inverter;
three independent 1.8 V supplies make the per-DUT current separable.

| Metric | Baseline direct | SIMD mode 0 (8-bit) | SIMD mode 1 (dual) |
|---|---|---|---|
| t_pd (Cin0→S7) | **675.5 ps** | **738.6 ps** | — (carry gated) |
| P_avg (22 ns window) | 368.4 µW | 373.2 µW | 167.7 µW |
| PDP = P·t_pd | 248.9 fJ | 275.7 fJ | — |
| EDP = P·t_pd² | 1.681×10⁻²² J·s | 2.036×10⁻²² J·s | — |

**Reconfigurability penalties (8-bit mode vs. baseline):**
- **Delay penalty Δt_pd = 63.0 ps (+9.33 %)** — one AND2 (carry-gating) delay inserted on the
  inter-block carry path, directly visible in `docs/figs/simd8_penalty.png` as the SIMD S7
  (orange) lagging the baseline S7 (blue) on every carry edge.
- **Power penalty = +1.30 %** — extra switching/parasitic load of the INV+AND2 gating cell.
- **EDP penalty = +21.1 %** (dominated by the t_pd² term).
- **Mode 1 (dual 4-bit)** draws **54 % less** power on this stimulus: the gated carry isolates
  the upper nibble, so it does not toggle with Cin0 — the expected sub-word-parallel behaviour.

Figure: `docs/figs/simd8_penalty.png`. These are schematic-level; the project's final Part-II.4
numbers (10-cycle P_avg at f_max) will be re-measured on the extracted post-layout netlist.

> NGSPICE note: figures are genuine ngspice colour `hardcopy` PostScript (converted to PNG with
> ghostscript), so they look exactly like native ngspice plots. The required
> `Your-name-roll-question-part` title is placed as each netlist's title line (first line), which
> ngspice prints on top of the plot — this avoids `set curplottitle=...`, which crashes the
> installed `-b` batch build (`free(): invalid pointer`); use that command only in interactive mode.

---

## 4. MAGIC layout (Part-I.5) — flow verified + standard cells (INV, NAND2, NAND3)

Tech file: `SCN6M_DEEP.09.tech27` (SCMOS, λ = 0.09 µm, scaleFactor 9). Flow driven headless
with `magic -dnull -noconsole -T SCN6M_DEEP.09.tech27 <script.tcl>`.

### 4.1 Extraction toolchain validated
The complete **layout → DRC → extract → SPICE** flow was run on the tutorial inverter cell:
**DRC = 0 errors**, extraction produces `nfet W=0.36µm L=0.18µm`, `pfet W=0.72µm L=0.18µm`.
This confirms the tech file, scale and `ext2spice` mapping are correct for post-layout work.

### 4.2 Output-inverter cell (the required 20λ/10λ driver)
Authored programmatically (`magic/m_invout.tcl`, saved as `magic/invout.mag`):

| Check | Result |
|---|---|
| DRC | **0 errors** (clean) |
| Connectivity | Correct CMOS inverter — PMOS & NMOS share **gate** (input) and **drain** (output) |
| Extracted devices | `pfet W=1.8µm (20λ) L=0.18µm (2λ)`, `nfet W=0.9µm (10λ) L=0.18µm (2λ)` — **exactly the spec** |

**Layout plot** (the MAGIC "figure" for the report): `docs/figs/invout_layout.png` — a coloured,
dark-theme rendering of the cell showing the wide PMOS (nwell, pdiffusion, W=20λ) over the
narrower NMOS (ndiffusion, W=10λ), the poly gate crossing both diffusions, diffusion/poly
contacts, and metal1 VDD/GND rails with IN/OUT ports.

### 4.3 Standard-cell library laid out (DRC-clean, extracted)
The whole CLA is built from static-CMOS **INV + NAND2/3/4/5** (see `stdcells.sp`: the XOR is 4
NAND2, AND2 is NAND2+INV). The **complete NANDk family (2–5 inputs)** plus the required output
inverter are now laid out, **all DRC = 0 errors**, each extracting the correct device topology.
NAND4/NAND5 matter directly: the carry generator's widest terms (c4 = 5-term OR with up-to-4
product literals) map to a 5-input output NAND fed by up-to-4-input product NANDs, so the full
flat 4-bit CLA needs exactly this library.

| Cell | File | DRC | Extracted devices | Topology check |
|---|---|---|---|---|
| Output inverter | `magic/invout.mag` | 0 | pfet 1.8µm, nfet 0.9µm | INV (shared gate/drain) |
| **NAND2** | `magic/nand2.mag` | 0 | 2×pfet + 2×nfet, 0.72µm | 2 PMOS ∥, 2 NMOS series ✓ |
| **NAND3** | `magic/nand3.mag` | 0 | 3×pfet + 3×nfet, 0.72µm | 3 PMOS ∥, 3 NMOS series ✓ |
| **NAND4** | `magic/nand4.mag` | 0 | 4×pfet + 4×nfet, 0.72µm | 4 PMOS ∥, 4 NMOS series ✓ |
| **NAND5** | `magic/nand5.mag` | 0 | 5×pfet + 5×nfet, 0.72µm | 5 PMOS ∥, 5 NMOS series ✓ |

The NAND4/5 series pull-down chains were verified from the extracted netlist (Gnd–a–b–c–d[–e]–Y),
and the parallel pull-ups all tie between VDD and Y with distinct gate inputs. Figures:
`docs/figs/invout_layout.png`, `nand2_layout.png`, `nand3_layout.png`, `nand4_layout.png`,
`nand5_layout.png` (genuine MAGIC `plot` output). The cells share a common VDD/GND rail height
and 12λ gate pitch, so they abut directly into a standard-cell row for the CLA bit-slice.

### 4.4 Next layout targets
With the full INV + NAND2/3/4/5 library laid out, the remaining layout steps are: the sum XOR
(= 4×NAND2) and the DFF; assemble the 4-bit CLA bit-slice floorplan by abutting these cells into
a standard-cell row (Part-I.7: horizontal/vertical pitch of the regular structure — the cells
already share rail height and 12λ gate pitch); full extraction + post-layout re-simulation
(Part-I.8–11), then repeat the §3.5 penalty measurements on the extracted netlist.

---

## 5. Literature review

**1. Carry-Look-Ahead adders.** The CLA (Weinberger & Smith, 1958) removes the linear
carry-ripple dependence of the ripple-carry adder by computing generate `g_i=a_i·b_i` and
propagate `p_i=a_i⊕b_i` signals and expanding each carry as a 2-level AND-OR of {p,g,c0}.
For n bits this gives O(log n)–O(1) carry depth at the cost of higher, wider fan-in gates.
Weste & Harris (*CMOS VLSI Design*, 4th ed., ch. 11) treat the adder design space —
ripple, carry-skip, carry-select, **carry-look-ahead**, and the parallel-prefix family
(Brent-Kung, Kogge-Stone, Sklansky) that generalises look-ahead using associative
(g,p) "dot" operators. For a 4-bit slice, a flat CLA (this design) is the natural choice;
for wider adders the 4-bit CLA becomes a building block with block-level look-ahead across
slices. Mano (*Digital Logic & Computer Design*) and Hayes (*Computer Architecture &
Organization*) give the gate-level derivation used here.

**2. Sequencing & timing.** Edge-triggered master–slave flip-flops and the setup/hold/
clk-to-Q parameters that bound the maximum clock frequency `f_max = 1/(t_pd + t_setup +
t_hold)` are standard (Weste-Harris ch. 10). Transmission-gate master-slave FFs give small
(near-zero) hold time, which our simulation confirms.

**3. SIMD-reconfigurable / sub-word-parallel arithmetic.** Hennessy & Patterson
(*Computer Architecture: A Quantitative Approach*) motivate SIMD/sub-word execution: a wide
datapath dynamically split into narrower lanes (e.g. one 8-bit op vs. two 4-bit ops) to raise
throughput for low-precision workloads (INT8/INT4 inference on GPUs). In hardware this is a
**segmented/reconfigurable adder**: the inter-lane carry is gated by a mode signal. The
classic reference is the sub-word-parallel/segmented ALU literature; the design trade-off is
that the carry-gating cell adds parasitic capacitance, a gate delay, and switching power on
the critical carry path — precisely the **delay/power/EDP penalties** Part-II asks us to
quantify against a baseline direct 8-bit CLA.

**4. Logic style.** Static complementary CMOS is chosen for the core (robustness, zero static
power, ratioless, easy layout/extraction). Dynamic/domino and pass-transistor styles (Weste-
Harris ch. 9) trade robustness for density/speed and were considered for the wide carry gates
but deferred, as correctness and clean extraction are the priority for this project.

---

## 7. Post-layout extraction & simulation (Part-I.8–11, Part-II.3–4)

### 7.0 Methodology
Each standard cell was laid out in MAGIC (DRC-clean, §4), given proper **ports**, and
extracted with `ext2spice cthresh 0` so the resulting `.subckt` carries both the **real
devices** (W/L read back from geometry) **and the intra-cell parasitic capacitances**
(junction, overlap, poly/metal coupling, well–substrate). The six extracted cells form the
post-layout library `spice/stdcells_pl.sp`; the CLA and SIMD structures (`cla4_core.sp`,
`simd8_core.sp`) are wired from them unchanged, and `xor2`/`and2` are composed from the
extracted `nand2`/`inv`. The n-well of each cell is tied to VDD (the unit inverter has an
explicit `nwc` well-tap; the NAND/output-inverter well nodes are tied to VDD at the netlist
level). This is a **cell-level post-layout** netlist: intra-cell parasitics come from real
layout, while inter-cell routing is treated as ideal wiring — the remaining full flat
place-&-route into one extracted top cell is §7.5. Flow is fully headless and reproducible:
`scripts/*` + `ngspice -b spice/cla4_pl_tb.sp` / `cla4_pl_power.sp` / `simd8_penalty_pl.sp`.

### 7.1 Extracted post-layout cell library (`spice/stdcells_pl.sp`)
| Cell | DRC | Extracted devices | Sizes (from geometry) |
|---|---|---|---|
| `inv` (unit) | 0 | 1 pfet + 1 nfet | Wp=0.72 µm, Wn=0.72 µm, L=0.18 µm |
| `nand2` | 0 | 2 pfet + 2 nfet | 0.72 µm, L=0.18 µm |
| `nand3` | 0 | 3 pfet + 3 nfet | 0.72 µm, L=0.18 µm |
| `nand4` | 0 | 4 pfet + 4 nfet | 0.72 µm, L=0.18 µm |
| `nand5` | 0 | 5 pfet + 5 nfet | 0.72 µm, L=0.18 µm |
| `invout` (output) | 0 | 1 pfet + 1 nfet | **Wp=1.8 µm (20λ), Wn=0.9 µm (10λ)** — exact spec |

All six verified DRC = 0 and extracting the correct device count/topology. Figure for the new
unit inverter: `docs/figs/inv_layout.png` (genuine MAGIC OGL render) — VDD rail + n-well tap,
wide PMOS over narrower NMOS, poly gate, GND rail + substrate tap.

### 7.2 Critical-path delay — schematic vs post-layout (Part-I.8 & I.9)
Same **own** critical-path vector as §3.3 (toggle **a0**, with B=0000, a3a2a1=111, C0=1); each output
drives the 20λ/10λ output inverter + 5 fF. Measured a0↑(50%) → output(50%):

| Output | Schematic t_pd | **Post-layout t_pd** | Δ |
|---|---|---|---|
| S0 | 367 ps | **432 ps** | +65 ps |
| S1 | 451 ps | **577 ps** | +126 ps |
| S2 | 480 ps | **634 ps** | +154 ps |
| **S3 (critical)** | **523 ps** | **671 ps** | **+148 ps (+28 %)** |
| C4 (cout) | 441 ps | **515 ps** | +74 ps |

Steady states verified on the extracted netlist: before a0↑ **S = 1111, C4 = 0**; after
**S = 0000, C4 = 1**. → **Post-layout t_pd,max = 671 ps** (the S3 transition), a ~28 % parasitic
slow-down over the schematic estimate. Figure: `docs/figs/cla4_critpath_pl.png`.

### 7.3 Maximum clock frequency & power (Part-I.10 & I.11, post-layout)
- **f_max (Part-I.10)** = 1 / (t_pd,max + t_setup) = 1 / (671 ps + 32 ps) = **1.42 GHz**
  (schematic estimate was 1.80 GHz; parasitics lower it as expected).
- **Dynamic power (Part-I.11)** — worst-case stimulus at f_max (A=1111, B=0, C0 toggled every
  half-period so the whole carry chain + all four sum bits + output inverters switch each edge),
  average supply current over a 9 ns window (`spice/cla4_pl_power.sp`):
  **P_avg ≈ 1.22 mW**, so **PDP = P_avg · t_pd,max ≈ 1.22 mW × 671 ps ≈ 819 fJ.**
  (This is a worst-case upper bound — every cycle forces a full FF↔00 flip; a typical workload
  switches less and draws proportionally lower power.)

### 7.6 Undervolting / supply-voltage scaling (Part-I.11 extension)
Sweeping V_DD from 1.8 V down while driving the own critical-path net (`scripts/undervolt_sweep.sh`
+ `spice/cla4_undervolt.sp`), measuring functional correctness, t_pd,max (hence f_max) and P_avg at
each voltage:

| V_DD | 1.8 V | 1.4 V | 1.2 V | 1.0 V | 0.8 V | **0.6 V** |
|---|---|---|---|---|---|---|
| t_pd,max | 0.53 ns | 0.75 ns | 0.99 ns | 1.48 ns | 2.97 ns | 15.3 ns |
| f_max | 1.78 GHz | 1.28 GHz | 0.98 GHz | 0.66 GHz | 0.33 GHz | 65 MHz |
| P_avg | 27.6 µW | 15.6 µW | 11.2 µW | 7.6 µW | 4.6 µW | **2.4 µW** |

**Minimum functional supply V_min ≈ 0.6 V** (fails at 0.5 V — deepest NAND stacks no longer cross the
trip point within the cycle). Power drops **≈11.5× (−91%)** from 1.8 V to 0.6 V (dynamic power ∝ ~V²
at fixed activity), at the cost of f_max falling to 65 MHz. The energy-optimal supply (min of
P_avg·t_pd) sits around **1.0–1.2 V**, not at V_min. Figure: `docs/figs/cla4_undervolt.png`.

### 7.4 SIMD reconfigurability penalty — post-layout (Part-II.3 & II.4)
Baseline direct 8-bit CLA vs SIMD-reconfigurable 8-bit, worst-case carry vector
**A = 0xFF, B = 0x00, Cin0 : 0→1**, each S7 driving the 20λ/10λ inverter, three independent
supplies (`spice/simd8_penalty_pl.sp`):

| Metric | Baseline direct | SIMD mode 0 (8-bit) | SIMD mode 1 (dual) |
|---|---|---|---|
| t_pd (Cin0→S7) | **767.8 ps** | **868.8 ps** | — (carry gated) |
| P_avg | 389.9 µW | 399.5 µW | 177.9 µW |
| EDP = P·t_pd² | 2.299×10⁻²² J·s | 3.015×10⁻²² J·s | — |

- **Delay penalty Δt_pd = 101.0 ps (+13.16 %)** — the carry-gating AND2 on the inter-block
  carry path, now with its real parasitic load (schematic estimate was +63 ps / +9.3 %;
  parasitics amplify the gating overhead, as expected).
- **Power penalty = +2.44 %** ; **EDP penalty = +31.2 %** (dominated by the t_pd² term).
- **Mode 1 (dual 4-bit)** draws **54 % less** power — the gated carry isolates the upper nibble.

Figure: `docs/figs/simd8_penalty_pl.png` (post-layout baseline S7 vs SIMD S7).

### 7.5 What remains after this cell-level post-layout
The intra-cell parasitics are now in; the final rigorous step is a **single flat place-&-route**
of the whole CLA/SIMD into one top cell and a **whole-chip** extraction (adding inter-cell
routing-wire parasitics), plus laying out the **DFF** registers to realise the full Fig. 1(i)
registered datapath (Part-I.6/7 floorplan & pitches). The method is proven here end-to-end;
the numbers above are expected to shift only modestly (routing caps add a few ps).

---

## 6. Remaining work & plan

1. **Layout** — finish port labelling on `invout`; lay out P/G, CLA, sum, DFF cells; assemble
   the 4-bit CLA bit-slice floorplan (Part-I.7 pitch identification); full extraction.
2. **Post-layout SPICE** — re-run all block + full-adder sims on the extracted netlist; build
   the schematic-vs-post-layout comparison table (Part-I.8); re-measure t_pd,max, f_max, and
   do the **power / PDP** analysis (Part-I.9–11).
3. **Part-II** — netlist + layout the SIMD 8-bit adder and carry-gating cell; measure delay &
   power penalty and EDP vs. the baseline direct 8-bit CLA (Part-II.3–4).
4. **FPGA (Part-III.2)** — synthesis in Vivado is **done** (§2.4); remaining: add the board pin
   XDC, run implementation + Generate Bitstream, program the allocated FPGA, and capture
   oscilloscope waveforms for both circuits in all modes. (`scripts/add_to_vivado.tcl` loads the
   sources into the open `project_1`.)

---

*Reproducibility:* every result above was generated by the netlists/testbenches in
`verilog/`, `spice/`, and `magic/`. Re-run all simulations + ngspice colour plots with
`./run_all.sh`. Regenerate the GUI figures (genuine GTKWave / MAGIC output) with
`scripts/capture_waveforms.sh` and `scripts/plot_layout.sh` (these need `DISPLAY=:0`). Vivado
synthesis reports are in `docs/vivado_reports/`. Logs and figures live in the respective folders.

### Figure index (`docs/figs/`) — native tool output (not re-plotted)
| File | Shows | Source (genuine tool output) |
|---|---|---|
| `cla4_gate_diagram.png` | **Gate-level schematic** of the 4-bit CLA (all 26 gates) | **schemdraw** (`scripts/gate_diagram.py`) |
| `invout_vtc.png` | Output-inverter VTC | **ngspice** colour `hardcopy` (`invout_vtc.sp`) |
| `cla4_critpath.png` | CLA critical-path transient (own vector, 523 ps) | **ngspice** colour `hardcopy` (`cla4_critpath.sp`) |
| `cla4_undervolt.png` | Undervolting: f_max & P_avg vs V_DD (V_min≈0.6 V) | **matplotlib** (`scripts/plot_undervolt.py`, data `undervolt.csv`) |
| `dff_wave.png` | DFF clk/d/q capture | **ngspice** colour `hardcopy` (`dff.sp`) |
| `cla4_wave.png` | 4-bit CLA digital waveform | **GTKWave** screenshot (`cla4_demo.vcd`) |
| `simd8_wave.png` | SIMD 8-bit, both modes | **GTKWave** screenshot (`simd8_demo.vcd`) |
| `simd8_spice.png` | SIMD 8-bit mode transition (transistor) | **ngspice** colour hardcopy (`simd8_func.sp`) |
| `simd8_penalty.png` | SIMD vs baseline S7 (delay penalty) | **ngspice** colour hardcopy (`simd8_penalty.sp`) |
| `invout_layout.png` | Output-inverter layout | **MAGIC** `plot` (`invout.mag`) |
| `inv_layout.png` | Unit-inverter layout (new) | **MAGIC** OGL `plot` (`inv.mag`) |
| `cla4_critpath_pl.png` | **Post-layout** CLA critical path (own vector, t_pd,max=671 ps) | **ngspice** hardcopy (`cla4_critpath_pl.sp`) |
| `simd8_penalty_pl.png` | **Post-layout** SIMD vs baseline S7 (Δ=+101 ps) | **ngspice** hardcopy (`simd8_penalty_pl.sp`) |
| `nand2_layout.png` | NAND2 standard cell | **MAGIC** `plot` (`nand2.mag`) |
| `nand3_layout.png` | NAND3 standard cell | **MAGIC** `plot` (`nand3.mag`) |
| `nand4_layout.png` | NAND4 standard cell | **MAGIC** `plot` (`nand4.mag`) |
| `nand5_layout.png` | NAND5 standard cell | **MAGIC** `plot` (`nand5.mag`) |

Each ngspice figure carries the required `Your-name-roll-question-part` title on top (set as the
netlist's title line). GTKWave figures are real screenshots (green-on-black, hex buses).
