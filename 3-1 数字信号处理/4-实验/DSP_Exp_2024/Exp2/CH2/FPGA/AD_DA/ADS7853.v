module ADS7853(
	input CLK_IN,
	input RESET,
	output AD_SCLK,
	output AD_CS,
	output AD_SDI,
	input AD_SDOA,
	input AD_SDOB,
	output [13:0]AD_SDOA_Data,
	output [13:0]AD_SDOB_Data, 
	input [9:0]AD_SR,
	output [15:0]AD_SR_Par,
	output reg Sample_CLK,
	output [2:0] AD_SPI_State
 );

wire Sys_CLK;

assign Sys_CLK = CLK_IN;

//reg Sample_CLK;
reg [31:0]Sample_Cnt;

wire [15:0]Sample_Cnt_Par;

wire rfd;
wire [9:0]fractional;
wire [15:0]quotient;

/*SR_Divider SR_Divider (
	.clk(Sys_CLK), // input clk
	.rfd(rfd), // output rfd
	.dividend(16'd25000), // input [15 : 0] dividend
	.divisor(AD_SR), // input [9 : 0] divisor
	.quotient(quotient), // output [15 : 0] quotient
	.fractional(fractional) // output [9 : 0] fractional
); */
wire [31:0] m_axis_dout_tdata;
div_gen_0 SR_Divider (
  .aclk(Sys_CLK),                                      // input wire aclk
  .s_axis_divisor_tvalid(1'b1),    // input wire s_axis_divisor_tvalid
  .s_axis_divisor_tdata(AD_SR),      // input wire [15 : 0] s_axis_divisor_tdata
  .s_axis_dividend_tvalid(1'b1),  // input wire s_axis_dividend_tvalid
  .s_axis_dividend_tdata(16'd25000),    // input wire [15 : 0] s_axis_dividend_tdata
  .m_axis_dout_tvalid(rfd),          // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata(m_axis_dout_tdata)            // output wire [31 : 0] m_axis_dout_tdata
);
assign quotient = m_axis_dout_tdata[31:16];
assign fractional = m_axis_dout_tdata[9:0];
assign AD_SR_Par = (fractional >= (AD_SR >> 1'b1)) ? quotient + 1'b1 : quotient;

assign Sample_Cnt_Par = AD_SR_Par;

//Sample_Cnt_Par = Sys_CLK_FREQ(kHz)/AD_SR/2

always@(posedge Sys_CLK or negedge RESET)
begin
	if(!RESET)
	begin
		Sample_CLK <= 1'b0;
		Sample_Cnt <= 32'b0;
	end
	else
	begin
		if(Sample_Cnt < Sample_Cnt_Par - 1)
			Sample_Cnt <= Sample_Cnt + 1'b1;
		else
		begin
			Sample_CLK <= ~Sample_CLK;
			Sample_Cnt <= 32'b0;
		end
	end
end

ADS7853_SPI ADS7853_SPI(
	.CLK_IN(Sys_CLK),
	.RESET(RESET),
	.Sample_CLK(Sample_CLK),
	.AD_SCLK(AD_SCLK),
	.AD_CS(AD_CS),
	.AD_SDI(AD_SDI),
	.AD_SDOA(AD_SDOA),
	.AD_SDOB(AD_SDOB),
	.AD_SDI_Data(16'h8200),
	.AD_SDOA_Data(AD_SDOA_Data),
	.AD_SDOB_Data(AD_SDOB_Data)
);

endmodule
