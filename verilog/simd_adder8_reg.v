`timescale 1ns/1ps
// simd_adder8_reg : SIMD-reconfigurable 8-bit adder with input and output
// registers (registered datapath of Fig. 1(i) applied to Part-II).
//   cout    = overall MSB carry  (cout_high / c8 of the core)
//   cout_lo = lower-nibble carry (cout_low  / c4 of the core)

module simd_adder8_reg (
    input            clk,
    input      [7:0] a,
    input      [7:0] b,
    input            cin,
    input            simd_mode,
    output reg [7:0] sum,
    output reg       cout,
    output reg       cout_lo
);
    reg  [7:0] a_q, b_q;
    reg        cin_q, mode_q;
    wire [7:0] sum_c;
    wire       cout_hi_c, cout_lo_c;

    // input registers
    always @(posedge clk) begin
        a_q    <= a;
        b_q    <= b;
        cin_q  <= cin;
        mode_q <= simd_mode;
    end

    // combinational SIMD core (port names: cin0 / cout_low / cout_high)
    simd_adder8 u_simd (
        .a(a_q), .b(b_q), .cin0(cin_q), .simd_mode(mode_q),
        .sum(sum_c), .cout_low(cout_lo_c), .cout_high(cout_hi_c)
    );

    // output registers
    always @(posedge clk) begin
        sum     <= sum_c;
        cout    <= cout_hi_c;
        cout_lo <= cout_lo_c;
    end
endmodule
