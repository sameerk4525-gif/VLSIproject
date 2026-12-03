//======================================================================
// tb_simd8.v : Testbench for the SIMD-Reconfigurable 8-bit adder
// Verifies BOTH modes:
//   mode 0 (8-bit)      : {cout_high,sum} == a + b + cin0
//   mode 1 (dual 4-bit) : sum[3:0],cout_low  == a[3:0]+b[3:0]+cin0
//                         sum[7:4],cout_high == a[7:4]+b[7:4]+0
// Directed corner vectors followed by an EXHAUSTIVE sweep of all 262144
// (a,b,cin0,simd_mode) combinations (self-checking, 0 errors).
//======================================================================
`timescale 1ns/1ps
module tb_simd8;
    reg  [7:0] a, b;
    reg        cin0, simd_mode;
    wire [7:0] sum;
    wire       cout_low, cout_high;

    integer errors = 0;
    integer i;
    integer ia, ib, ic, im;   // exhaustive-sweep indices

    // golden references
    reg [8:0] g8;           // 8-bit mode result
    reg [4:0] glo, ghi;     // dual-mode nibble results

    simd_adder8 DUT (.a(a),.b(b),.cin0(cin0),.simd_mode(simd_mode),
                     .sum(sum),.cout_low(cout_low),.cout_high(cout_high));

    task check;
        begin
            #5;
            if (simd_mode == 1'b0) begin
                g8 = a + b + cin0;
                if ({cout_high, sum} !== g8) begin
                    errors = errors + 1;
                    $display("8b  MISMATCH a=%h b=%h cin=%b : {%b,%h} exp %b",
                             a,b,cin0,cout_high,sum,g8);
                end
            end else begin
                glo = a[3:0] + b[3:0] + cin0;
                ghi = a[7:4] + b[7:4];          // inter-block carry forced to 0
                if ({cout_low, sum[3:0]} !== glo || {cout_high, sum[7:4]} !== ghi) begin
                    errors = errors + 1;
                    $display("4b  MISMATCH a=%h b=%h cin=%b : lo{%b,%h}exp%b hi{%b,%h}exp%b",
                             a,b,cin0,cout_low,sum[3:0],glo,cout_high,sum[7:4],ghi);
                end
            end
            #5;
        end
    endtask

    initial begin
        $dumpfile("simd8.vcd");
        $dumpvars(0, tb_simd8);

        // ---- Directed corner cases ----
        // worst-case carry propagation: A=0xFF B=0x00 cin 0->1 in 8-bit mode
        simd_mode=0; a=8'hFF; b=8'h00; cin0=0; check;
        cin0=1; check;                       // should ripple to sum=0x00, cout=1
        // same vector in dual mode: carry must NOT cross nibble boundary
        simd_mode=1; a=8'hFF; b=8'h00; cin0=1; check;
        a=8'hFF; b=8'h01; cin0=0; check;     // lower overflows, upper unaffected
        simd_mode=0; a=8'hFF; b=8'h01; cin0=0; check;
        a=8'hAA; b=8'h55; cin0=0; check;
        a=8'h7F; b=8'h01; cin0=0; check;

        // ---- EXHAUSTIVE : every (a,b,cin0,simd_mode) = 256*256*2*2 = 262144 vectors ----
        for (im = 0; im <= 1; im = im + 1)
          for (ic = 0; ic <= 1; ic = ic + 1)
            for (ia = 0; ia <= 255; ia = ia + 1)
              for (ib = 0; ib <= 255; ib = ib + 1) begin
                  simd_mode = im[0]; cin0 = ic[0];
                  a = ia[7:0];       b = ib[7:0];
                  check;
              end

        if (errors == 0)
            $display("PASS: simd_adder8 verified EXHAUSTIVELY in both modes (262144 vectors, 0 errors).");
        else
            $display("FAIL: %0d mismatches.", errors);
        $finish;
    end
endmodule
