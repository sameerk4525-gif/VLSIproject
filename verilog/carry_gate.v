`timescale 1ns/1ps
// carry_gate : Part-II.2 carry-gating cell.
// Passes the inter-nibble carry in 8-bit mode (simd_mode = 0) and blocks it in
// dual 4-bit mode (simd_mode = 1), so the two nibbles add independently.
// RTL view of the AND2-with-inverted-input CMOS cell (Magic: and2.mag):
//   c_out = c_in AND (NOT simd_mode)

module carry_gate (
    input  c_in,
    input  simd_mode,
    output c_out
);
    assign c_out = c_in & ~simd_mode;
endmodule
