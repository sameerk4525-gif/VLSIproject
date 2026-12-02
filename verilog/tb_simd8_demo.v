//======================================================================
// tb_simd8_demo.v : readable sequence showing the SIMD mode difference.
// Same operands run in 8-bit mode then dual-4-bit mode so the carry-gating
// effect is visible. CSV: time,a,b,cin0,mode,sum,cout_low,cout_high
//======================================================================
`timescale 1ns/1ps
module tb_simd8_demo;
    reg  [7:0] a,b; reg cin0, simd_mode;
    wire [7:0] sum; wire cout_low, cout_high;
    integer f,k;

    simd_adder8 DUT(.a(a),.b(b),.cin0(cin0),.simd_mode(simd_mode),
                    .sum(sum),.cout_low(cout_low),.cout_high(cout_high));

    // {a,b} pairs; each run once in mode 0 then mode 1
    reg [15:0] ab [0:3];
    initial begin
        ab[0]={8'hFF,8'h01};  // 8b: 0x100 ; 4b: lo F+1=0 (clow=1), hi F+0=F
        ab[1]={8'h3C,8'h14};  // 8b: 0x50  ; 4b: lo C+4=0 (clow=1), hi 3+1=4
        ab[2]={8'hAA,8'h55};  // 8b: 0xFF  ; 4b: lo A+5=F, hi A+5=F (no carry)
        ab[3]={8'h7F,8'h01};  // 8b: 0x80  ; 4b: lo F+1=0 (clow=1), hi 7+0=7
    end

    task apply; input m; begin
        simd_mode = m; cin0 = 0; #2;
        $fwrite(f,"%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                $time,a,b,cin0,simd_mode,sum,cout_low,cout_high);
        #8;
        $fwrite(f,"%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                $time,a,b,cin0,simd_mode,sum,cout_low,cout_high);
    end endtask

    initial begin
        $dumpfile("simd8_demo.vcd"); $dumpvars(0, tb_simd8_demo);
        f=$fopen("simd8_demo.csv","w");
        $fwrite(f,"time,a,b,cin0,mode,sum,cout_low,cout_high\n");
        for (k=0;k<4;k=k+1) begin
            {a,b} = ab[k];
            apply(1'b0);   // 8-bit mode
            apply(1'b1);   // dual 4-bit mode
        end
        $fclose(f);
        $display("simd8_demo done");
        $finish;
    end
endmodule
