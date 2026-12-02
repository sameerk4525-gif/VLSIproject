//======================================================================
// tb_cla4_demo.v : short, readable vector sequence for waveform figures
// Writes a CSV (time,a,b,cin,sum,cout) for dark-theme plotting.
//======================================================================
`timescale 1ns/1ps
module tb_cla4_demo;
    reg  [3:0] a, b; reg cin;
    wire [3:0] sum; wire cout;
    wire [3:0] p_o, g_o;
    integer f, k;

    cla4 DUT (.a(a),.b(b),.cin(cin),.sum(sum),.cout(cout),.p_out(p_o),.g_out(g_o));

    // illustrative vectors: {a,b,cin}
    reg [8:0] vec [0:7];
    initial begin
        vec[0]={4'd3 ,4'd5 ,1'b0};  // 3+5   = 8
        vec[1]={4'd15,4'd0 ,1'b0};  // 15+0  = 15
        vec[2]={4'd15,4'd0 ,1'b1};  // 15+0+1= 16 (carry propagate)
        vec[3]={4'd15,4'd15,1'b0};  // 15+15 = 30 -> 1110, cout=1
        vec[4]={4'd9 ,4'd7 ,1'b0};  // 9+7   = 16
        vec[5]={4'd6 ,4'd6 ,1'b1};  // 6+6+1 = 13
        vec[6]={4'd10,4'd5 ,1'b0};  // 10+5  = 15
        vec[7]={4'd8 ,4'd8 ,1'b0};  // 8+8   = 16
    end

    initial begin
        $dumpfile("cla4_demo.vcd"); $dumpvars(0, tb_cla4_demo);
        f = $fopen("cla4_demo.csv","w");
        $fwrite(f,"time,a,b,cin,sum,cout\n");
        for (k=0;k<8;k=k+1) begin
            {a,b,cin} = vec[k];
            #2;  // let it settle
            $fwrite(f,"%0d,%0d,%0d,%0d,%0d,%0d\n",$time,a,b,cin,sum,cout);
            #8;
            $fwrite(f,"%0d,%0d,%0d,%0d,%0d,%0d\n",$time,a,b,cin,sum,cout);
        end
        $fclose(f);
        $display("cla4_demo done");
        $finish;
    end
endmodule
