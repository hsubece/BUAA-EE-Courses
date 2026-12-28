module top(
	input CLK_IN,
	input resetn,
	output AD_SCLK,
	output AD_CS,
	output AD_SDI,
	input AD_SDOA,
	input AD_SDOB,
	output AD_Sample_CLK,
	output DAC_SCLK,
	output DAC_SYNC,
	output DAC_SDI
);

wire RESET;
wire clk_50M;
wire CLKIN_IBUFG_OUT;
wire LOCKED_OUT;
assign RESET = resetn;

  CLK_Wizard CLK_Wizard
   (
    // Clock out ports
    .clk_out1(clk_50M),     // output clk_out1
    // Status and control signals
    .resetn(resetn), // input resetn
    .locked(LOCKED_OUT),       // output locked
   // Clock in ports
    .clk_in1(CLK_IN)
    );      // input clk_in1


wire [13:0]AD_SDOA_Data;
wire [13:0]AD_SDOB_Data;
wire [9:0]AD_SR;
wire [15:0]AD_SR_Par;

ADS7853 ADS7853(
	.CLK_IN(clk_50M),
	.RESET(RESET),
	.AD_SCLK(AD_SCLK),
	.AD_CS(AD_CS),
	.AD_SDI(AD_SDI),
	.AD_SDOA(AD_SDOA),
	.AD_SDOB(AD_SDOB),
	.AD_SDOA_Data(AD_SDOA_Data),
	.AD_SDOB_Data(AD_SDOB_Data),
	.AD_SR(AD_SR),
	.AD_SR_Par(AD_SR_Par),
	.Sample_CLK(AD_Sample_CLK)
);

wire [21:0] dout;
wire [13:0] din;

assign din=AD_SDOB_Data-14'd7350;

//i_FIR FIR (
//	.clk(AD_Sample_CLK), // input clk
//	.rfd(), // output rfd
//	.rdy(), // output rdy
//	.din(din), // input [13 : 0] din
//	.dout(dout)); // output [21 : 0] dout
	
wire s_axis_data_tready,m_axis_data_tvalid;
wire [23:0] m_axis_data_tdata;
i_FIR FIR (
  .aclk(AD_Sample_CLK),                              // input wire aclk
  .s_axis_data_tvalid(1'b1),  // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),  // output wire s_axis_data_tready
  .s_axis_data_tdata(din),    // input wire [15 : 0] s_axis_data_tdata
  .m_axis_data_tvalid(m_axis_data_tvalid),  // output wire m_axis_data_tvalid
  .m_axis_data_tdata(m_axis_data_tdata)    // output wire [23 : 0] m_axis_data_tdata
);
//clk_50MÌæ´úÁËAD_Sample_CLK
assign dout = m_axis_data_tdata[21:0];
wire [11:0] DA_Data;
assign DA_Data=dout[18:7]+12'd2048;

DAC7811_Drive DAC7811_Drive(
	.CLK_IN(clk_50M),
	.RESET(RESET),
	.Sample_CLK(AD_Sample_CLK),
	.DAC_SCLK(DAC_SCLK),
	.DAC_SYNC(DAC_SYNC),
	.DAC_SDI(DAC_SDI),
	.DA_Data({4'h1,DA_Data})
);		

wire [35:0] FFT_data_S;
wire FFT_data_out_v;
wire FFT_data_out_done;
wire [8:0] FFT_data_out_index;

  FFT_512 FFT_512_inst
(
	 	.FFT_data_in_i	(dout[21:8]),
	 	.FFT_data_in_q	(14'd0),
	 	.CLK_256K			(AD_Sample_CLK),
		.RST_n				(RESET),
	 	.FFT_data_out_v	(FFT_data_out_v),
	 	.FFT_data_out_done(FFT_data_out_done),
		.FFT_data_out_index(FFT_data_out_index),
	   .FFT_data_S	(FFT_data_S)
);
wire [46:0] FFT_data_result;
assign FFT_data_result = {FFT_data_S,FFT_data_out_done,FFT_data_out_v,FFT_data_out_index};
ILA AD_ILA (
	.clk(AD_Sample_CLK), // input wire clk
	.probe0(AD_SDOA_Data), // input wire [13:0]  probe0  
	.probe1(AD_SDOB_Data), // input wire [13:0]  probe1 
	.probe2(AD_SR_Par), // input wire [31:0]  probe2 
	.probe3(FFT_data_result), // input wire [46:0]  probe3 
	.probe4(dout), // input wire [21:0]  probe4 
	.probe5(din) // input wire [13:0]  probe5
);


wire [9:0]AD_SR_IN;
wire [9:0]DA_SR_IN;
wire [11:0]DA_Freq_IN;

assign DA_SR = (DA_SR_IN > 10'd0 && DA_SR_IN <= 10'd1000) ? DA_SR_IN : 10'd1000;
assign DA_Freq = DA_Freq_IN;
assign AD_SR = (AD_SR_IN > 10'd0 && AD_SR_IN <= 10'd1000) ? AD_SR_IN : 10'd1000;

VIO_top VIO_top (
  .clk(clk_50M),                // input wire clk
  .probe_out0(DA_SR_IN),  // output wire [9 : 0] probe_out0
  .probe_out1(AD_SR_IN),  // output wire [9 : 0] probe_out1
  .probe_out2(DA_Freq_IN)  // output wire [11 : 0] probe_out2
);

endmodule