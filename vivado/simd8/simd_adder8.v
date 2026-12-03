//======================================================================
// simd_adder8.v : SIMD-Reconfigurable 8-bit Adder
// Built from two 4-bit CLA modules (CLA0 = LSB nibble, CLA1 = MSB nibble)
//
//   SIMD_MODE = 0 : 8-bit mode. Cout of CLA0 feeds Cin of CLA1
//                   -> one 8-bit addition  (a[7:0] + b[7:0] + cin0)
//   SIMD_MODE = 1 : dual 4-bit mode. Inter-block carry forced to 0
//                   -> CLA0 does a[3:0]+b[3:0]+cin0 (independent)
//                      CLA1 does a[7:4]+b[7:4]+0    (independent)
//
// Carry-gating cell: cin1 = cout0 AND (NOT SIMD_MODE)
//======================================================================
`timescale 1ns/1ps

module simd_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin0,       // carry into the lower nibble (CLA0)
    input  wire       simd_mode,  // 0 = 8-bit, 1 = dual 4-bit
    output wire [7:0] sum,
    output wire       cout_low,   // c4  : carry out of CLA0 (nibble carry)
    output wire       cout_high   // c8  : carry out of CLA1 (overall MSB carry)
);

    wire [3:0] p0, g0, p1, g1;
    wire       cout0, cout1;

    // ---- Lower 4-bit CLA ----
    cla4 CLA0 (
        .a    (a[3:0]),
        .b    (b[3:0]),
        .cin  (cin0),
        .sum  (sum[3:0]),
        .cout (cout0),
        .p_out(p0), .g_out(g0)
    );

    // ---- Carry-gating cell on the inter-block carry line ----
    //   mode 0 -> cin1 = cout0 ; mode 1 -> cin1 = 0
    wire cin1 = cout0 & ~simd_mode;

    // ---- Upper 4-bit CLA ----
    cla4 CLA1 (
        .a    (a[7:4]),
        .b    (b[7:4]),
        .cin  (cin1),
        .sum  (sum[7:4]),
        .cout (cout1),
        .p_out(p1), .g_out(g1)
    );

    assign cout_low  = cout0;   // valid nibble carry in dual-4-bit mode
    assign cout_high = cout1;   // overall carry in 8-bit mode

endmodule
