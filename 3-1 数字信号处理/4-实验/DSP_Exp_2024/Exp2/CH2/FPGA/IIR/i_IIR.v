`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:27:15 10/02/2023 
// Design Name: 
// Module Name:    i_IIR 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module i_IIR(
	 input signed [13:0] Din,
	 output signed [31:0] Dout,
	 input clk,
	 input rst
    );
	 
	 wire signed [42:0] Xout;
	wire signed [31:0] Yin;
	wire signed [58:0] Yout;

	zero U0
	(
		 .rst   (rst),             
		 .clk   (clk),              
		 .Xin   (Din),  
		 .Xout  (Xout)  
	);

	pole U1
	(
		 .rst   (rst),             
		 .clk   (clk),              
		 .Yin   (Yin),  
		 .Yout  (Yout)  
	);

	//-------------------------------------------------------
	//   反馈结构，右移实现除法
	//-------------------------------------------------------
	wire signed [58:0] Ysum = {{16{Xout[42]}},Xout} - Yout; //减法器
	wire signed [58:0] Ydiv = {{18{Ysum[58]}},Ysum[58:18]};  //除法器
	assign Yin = rst ? 'd0 : Ydiv[31:0];   //反馈
	assign Dout = Yin;  //输出


endmodule
