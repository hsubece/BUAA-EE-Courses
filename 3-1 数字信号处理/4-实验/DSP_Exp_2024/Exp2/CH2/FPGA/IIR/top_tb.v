`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    23:18:58 09/20/2023 
// Design Name: 
// Module Name:    top_tb 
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
module top_tb(
    );
	 
	 wire signed [13:0] Din;
	 wire signed [31:0] Dout;
	 reg clk,rst;
	 reg ch;
	 wire [12:0] cosine0,cosine1;
	 
	 initial begin
		ch=0;
		clk = 0;
	   rst = 1;
		#100
		rst = 0;
		
		#10000
		ch=1;
	 end
	 always #10 clk = ~clk;
	 
//	 i_DDS_0 DDS_0 (
//	  .clk(clk), // input clk
//	  .cosine(cosine0) // output [12 : 0] cosine
//	);
	
	i_DDS DDS_0 (
  .aclk(clk),                                // input wire aclk
  .s_axis_phase_tvalid(1'b1),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata(64'd0),    // input wire [63 : 0] s_axis_phase_tdata
//  .m_axis_data_tvalid(),    // output wire m_axis_data_tvalid
  .m_axis_data_tdata(cosine0)      // output wire [15 : 0] m_axis_data_tdata
//  .m_axis_phase_tvalid(),  // output wire m_axis_phase_tvalid
//  .m_axis_phase_tdata()    // output wire [31 : 0] m_axis_phase_tdata
);
	i_DDS DDS_1 (
  .aclk(clk),                                // input wire aclk
  .s_axis_phase_tvalid(1'b1),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata(64'd0),    // input wire [63 : 0] s_axis_phase_tdata
//  .m_axis_data_tvalid(),    // output wire m_axis_data_tvalid
  .m_axis_data_tdata(cosine1)      // output wire [15 : 0] m_axis_data_tdata
//  .m_axis_phase_tvalid(),  // output wire m_axis_phase_tvalid
//  .m_axis_phase_tdata()    // output wire [31 : 0] m_axis_phase_tdata
);
//	i_DDS_1 DDS_1 (
//	  .clk(clk), // input clk
//	  .cosine(cosine1) // output [12 : 0] cosine
//	);
	
	assign Din=ch?{cosine1[12],cosine1}:{cosine0[12],cosine0};
	
	i_IIR IIR (
		.clk(clk), // input clk
		.Din(Din), // input [13 : 0] din
		.Dout(Dout),
		.rst(rst)); 
		


endmodule
