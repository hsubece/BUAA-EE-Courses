`timescale 1ns/1ns
 
module tb_2();
 
reg signed  [16:0]          A;
reg signed  [16:0]           B;
reg clk;
reg rst_n;
reg ready;
wire signed [16:0]         yushu;
wire signed [16:0]         shang;
 
 
division division_inst(
    .clk            (clk),
    .rst_n              (rst_n),
    .A                  (A     ),
    .B                  (B     ),
    .ready              (ready),
    .yushu              (yushu),
    .shang              (shang)
    );
 
initial begin
    
end
 
 
 //always #10 sys_clk = ~sys_clk;
/* initial begin
   sys_clk = 1'd0;
    rst_n <= 1'd0;
    A <= 16'd0;
    B <= 16'd0;
    ready <= 1'd0;
    #10
    rst_n <= 1'd1;
    #100;
    A <= -17'd27;
    B <= 17'd5;
    ready <= 1'd1;
    #20
    ready <= 1'd0;
    
    #400;
    A <= 17'd33;
    B <= -17'd7;
    ready <= 1'd1;
    #20
    ready <= 1'd0;
    
    #400;
    A <= -17'd39;
    B <= -17'd2;
    ready <= 1'd1;
    #20
    ready <= 1'd0;
    
    #400;
    A <= 17'd17;
    B <= 17'd3;
    ready <= 1'd1;
    #20
    ready <= 1'd0;
    
end  */ 
 
endmodule 