module DAC7811(
	input CLK_IN,
	input RESET,
	output DAC_SCLK,
	output DAC_SYNC,
	output DAC_SDI,
	input [11:0]DA_Freq, //输入信号的频率
	input [9:0]DA_SR, //输入信号的采样频率
	output [44:0]DA_Freq_Par,//计算后的
	output [15:0]DA_SR_Par
	//input DAC_SDO
	);

wire Sys_CLK;

assign Sys_CLK = CLK_IN;

reg [3:0]Ctrl;
wire [11:0]DA_Data;

wire [44:0]FreqStep;
wire [15:0]SampleRate;

Freq_Multiplier Freq_Multiplier (
  .CLK(Sys_CLK), // input clk
  .A(DA_Freq), // input [11 : 0] a
  .P(DA_Freq_Par) // output [44 : 0] p
);//Address


wire rfd;
wire [15:0]SR_quotient;
wire [9:0]fractional;
wire [31:0] m_axis_dout_tdata;
/*SR_Divider SR_Divider (
	.clk(Sys_CLK), // input clk
	.rfd(rfd), // output rfd 相除完毕输出
	.dividend(16'd50000), // input [15 : 0] dividend 被除数
	.divisor(DA_SR), // input [9 : 0] divisor 除数
	.quotient(SR_quotient), // output [15 : 0] quotient
	.fractional(fractional) // output [9 : 0] fractional
); 
*/

div_gen_0 SR_Divider (
  .aclk(Sys_CLK),                                      // input wire aclk
  .s_axis_divisor_tvalid(1'b1),    // input wire s_axis_divisor_tvalid
  .s_axis_divisor_tdata(DA_SR),      // input wire [15 : 0] s_axis_divisor_tdata
  .s_axis_dividend_tvalid(1'b1),  // input wire s_axis_dividend_tvalid
  .s_axis_dividend_tdata(16'd50000),    // input wire [15 : 0] s_axis_dividend_tdata
  .m_axis_dout_tvalid(rfd),          // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata(m_axis_dout_tdata)            // output wire [31 : 0] m_axis_dout_tdata
);
assign SR_quotient = m_axis_dout_tdata[31:16];
assign fractional =  m_axis_dout_tdata[9:0];

assign DA_SR_Par = (fractional >= (DA_SR >> 1'b1)) ? SR_quotient + 1'b1 : SR_quotient;

assign FreqStep = DA_Freq_Par;
assign SampleRate = DA_SR_Par - 16'd50;

//assign FreqStep = 48'd5629499534;	//FreqStep = 2^48/(Sys_CLK_Freq/Freq)
//assign SampleRate = 16'd50;//SampleRate = (1000/SR(KSPS)-1)*50	(SR:1KSPS ~ 1000KSPS)

//assign SampleRate = SR_quotient - 16'd50;
 
DAC7811_SPI DAC7811_SPI (
	.CLK_IN(Sys_CLK), 
	.RESET(RESET), 
	.DAC_EN(1'b1), 
	.DAC_SDO(DAC_SDO), 
	.SampleRate(SampleRate),
	.DA_Data({Ctrl,DA_Data}), 
	.DAC_SCLK(DAC_SCLK), 
	.DAC_SYNC(DAC_SYNC), 
	.DAC_SDI(DAC_SDI)
	);

reg [47:0]Counter;
reg [11:0]Address;

always@(posedge Sys_CLK or negedge RESET)
begin
	if(!RESET)
		Counter <= 48'b0;
	else
		Counter <= Counter + FreqStep;
end

Sine_Table Sine_Table (
  .clka(Sys_CLK), // input clka
  .addra(Address), // input [11 : 0] addra
  .douta(DA_Data) // output [11 : 0] douta
);

parameter No_Operation = 4'b0000;
parameter Load_And_Update = 4'b0001;
parameter Initiate_Readback = 4'b0010;
parameter Daisy_Chain_Disable = 4'b1001;
parameter Change_Rising_Edge = 4'b1010;
parameter Clear_To_Zero = 4'b1011;
parameter Clear_To_Midscale = 4'b1100;

reg [3:0]State;

parameter State_Idle = 4'b0000;
parameter State_Initial = 4'b0001;
parameter State_ReadData = 4'b0010;

reg [1:0]SYNC_Reg;

always@(posedge Sys_CLK or negedge RESET)
begin
	if(!RESET)
		SYNC_Reg <= 2'b0;
	else
		SYNC_Reg <= (SYNC_Reg << 1'b1) + DAC_SYNC;
end

always@(posedge Sys_CLK or negedge RESET)
begin
	if(!RESET)
	begin
		State <= State_Idle;
		Ctrl <= No_Operation;
		Address <= 12'b0;
	end
	else
	begin
		case(State)
			State_Idle:begin
				Ctrl <= No_Operation;
				Address <= 12'b0;
				if(SYNC_Reg == 2'b01)
					State <= State_Initial;
				else
					State <= State_Idle;
			end
			State_Initial:begin
				Ctrl <= Daisy_Chain_Disable;
				Address <= 12'b0;
				if(SYNC_Reg == 2'b01)
					State <= State_ReadData;
				else
					State <= State_Initial;
			end
			State_ReadData:begin
				Ctrl <= Load_And_Update;
				if(SYNC_Reg == 2'b01)
					Address <= Counter[47:36];
				State <= State_ReadData;
			end
			default:begin
				Ctrl <= No_Operation;
				Address <= 12'b0;
				State <= State_Idle;
			end
		endcase
	end	
end

endmodule