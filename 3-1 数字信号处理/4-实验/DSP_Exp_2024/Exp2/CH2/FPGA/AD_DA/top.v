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

wire RESET = resetn;

//wire clk_100M;
wire clk_50M;
//wire CLKIN_IBUFG_OUT;
wire CLKIN_IBUFG_OUT;
wire LOCKED_OUT;

  clk_wiz_0 mclk
   (
    // Clock out ports
    .clk_out1(clk_50M),     // output clk_out1
    // Status and control signals
    .resetn(resetn), // input resetn
    .locked(LOCKED_OUT),       // output locked
   // Clock in ports
    .clk_in1(CLK_IN));      // input clk_in1
    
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

wire ad_sample_clk;
wire [35:0] FFT_data_S;
wire FFT_data_out_v;
wire FFT_data_out_done;
wire [8:0] FFT_data_out_index;

//clk_wiz_0 zhuanhuan
//   (
//    // Clock out ports
//    .clk_out1(ad_sample_clk),     // output clk_out1
//    // Status and control signals
//    .resetn(resetn), // input resetn
//    .locked(locked),       // output locked
//   // Clock in ports
//    .clk_in1(AD_Sample_CLK));      // input clk_in1
    
  FFT_512 FFT_512_inst
(
	 	.FFT_data_in_i	(AD_SDOB_Data),
	 	.FFT_data_in_q	(14'd0),
	 	.CLK_256K			(AD_Sample_CLK),
		.RST_n				(RESET),
	
	 	//FFT_data_out_i	(),
	 	//FFT_data_out_q	(),
	 	.FFT_data_out_v	(FFT_data_out_v),
	 	.FFT_data_out_done(FFT_data_out_done),
		.FFT_data_out_index(FFT_data_out_index),
	
	   .FFT_data_S	(FFT_data_S)
);

 

wire [11:0]DA_Freq;
wire [9:0]DA_SR;
wire [44:0]DA_Freq_Par;
wire [15:0]DA_SR_Par;

DAC7811 DAC7811(
	.CLK_IN(clk_50M),
	.RESET(RESET),
	.DAC_SCLK(DAC_SCLK),
	.DAC_SYNC(DAC_SYNC),
	.DAC_SDI(DAC_SDI),
	.DA_Freq(DA_Freq),
	.DA_SR(DA_SR),
	.DA_Freq_Par(DA_Freq_Par),
	.DA_SR_Par(DA_SR_Par)
);

AD_ILA AD_ILA (
	.clk(clk_50M), // input wire clk
	.probe0(AD_SDOA_Data), // input wire [13:0]  probe0  
	.probe1(AD_SDOB_Data), // input wire [13:0]  probe1 
	.probe2({DA_SR_Par,AD_SR_Par}), // input wire [31:0]  probe2 
	.probe3({FFT_data_S,FFT_data_out_done,FFT_data_out_v,FFT_data_out_index}), // input wire [46:0]  probe3
	.probe4(DAC_SDI), // input wire [0:0]  probe4
	.probe5(AD_SDOB)
);

wire [9:0]DA_SR_IN;
wire [11:0]DA_Freq_IN;
wire [9:0]AD_SR_IN;

assign DA_SR = (DA_SR_IN > 10'd0 && DA_SR_IN <= 10'd1000) ? DA_SR_IN : 10'd1000;
assign DA_Freq = DA_Freq_IN;
assign AD_SR = (AD_SR_IN > 10'd0 && AD_SR_IN <= 10'd1000) ? AD_SR_IN : 10'd1000;

VIO_top VIO_top (
  .clk(clk_50M),               
  .probe_out0(DA_SR_IN),  // 
  .probe_out1(DA_Freq_IN),
  .probe_out2(AD_SR_IN)
);

endmodule