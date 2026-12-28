module DAC7811_Drive(
	input CLK_IN,
	input RESET,
	input Sample_CLK,
	output reg DAC_SCLK,
	output reg DAC_SYNC,
	output reg DAC_SDI,
	input [15:0]DA_Data
);

reg [1:0]Sample_CLK_Reg;

always@(posedge CLK_IN or negedge RESET)
begin
	if(!RESET)
		Sample_CLK_Reg <= 2'b0;
	else
		Sample_CLK_Reg <= (Sample_CLK_Reg << 1'b1) + Sample_CLK;
end

reg [15:0]DA_Data_Reg;

reg [5:0]SPI_Cnt;
reg [3:0]DataOUT_cnt;

always@(posedge CLK_IN or negedge RESET)
begin
	if(!RESET)
	begin
		DAC_SCLK <= 1'b0;
		DAC_SYNC <= 1'b1;
		DAC_SDI <= 1'b0;
		DA_Data_Reg <= 16'b0;
		SPI_Cnt <= 6'b0;
		DataOUT_cnt <= 4'b0;
	end
	else
	begin
		if(SPI_Cnt == 6'd0)
		begin
			DAC_SCLK <= 1'b0;
			DAC_SYNC <= 1'b1;
			DAC_SDI <= 1'b0;
			if(Sample_CLK_Reg == 2'b01)
			begin
				SPI_Cnt <= SPI_Cnt + 1'b1;
				DA_Data_Reg <= DA_Data;
			end
			else
				SPI_Cnt <= 6'd0;
			
			DataOUT_cnt <= 4'b0;
		end
		else if(SPI_Cnt >= 6'd1 && SPI_Cnt <= 6'd33)
		begin
			DAC_SYNC <= 1'b0;
			if(SPI_Cnt[0])
			begin
				DAC_SCLK <= 1'b0;
			end
			else
			begin
				DAC_SCLK <= 1'b1;
				DAC_SDI <= DA_Data_Reg[4'd15 - DataOUT_cnt];
				DataOUT_cnt <= DataOUT_cnt + 1'b1;
			end
			SPI_Cnt <= SPI_Cnt + 1'b1;
		end
		else
		begin
			DAC_SCLK <= 1'b0;
			DAC_SYNC <= 1'b1;
			DAC_SDI <= 1'b0;
			SPI_Cnt <= 6'd0;
			DataOUT_cnt <= 4'd0;
		end
	end
end

endmodule