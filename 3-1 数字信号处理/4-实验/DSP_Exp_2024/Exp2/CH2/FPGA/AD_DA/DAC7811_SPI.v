module DAC7811_SPI(
	input CLK_IN,
	input RESET,
	input DAC_EN,//DAC使能，控制发送
	input DAC_SDO,
	input [15:0]SampleRate,
	input [15:0]DA_Data,
	output reg DAC_SCLK, //SPI时钟信号
	output reg DAC_SYNC, //片选信号，指示数据传输的开始和结束
	output reg DAC_SDI //串行数据输入到DAC
	);
//利用输入的DAC_EN控制DAC7811_SPI发送DA_Data的数据，每个CLK_IN的上升沿发送一个数据。
reg [15:0]SPI_Cnt;

reg [3:0]DataOUT_cnt;

always@(posedge CLK_IN or negedge RESET)
begin
	if(!RESET)
	begin
		DAC_SCLK <= 1'b0;
		DAC_SYNC <= 1'b1; //低电平有效
		DAC_SDI <= 1'b0;
		SPI_Cnt <= 16'b0;
		DataOUT_cnt <= 4'b0;
	end
	else
	begin
		if(DAC_EN)
		begin
			if(SPI_Cnt == 16'd0)
			begin
				DAC_SCLK <= 1'b0;
				DAC_SYNC <= 1'b1;
				DAC_SDI <= 1'b0;
				SPI_Cnt <= SPI_Cnt + 1'b1;
				DataOUT_cnt <= 4'b0;
			end
			else if(SPI_Cnt >= 16'd1 && SPI_Cnt <= 16'd33)
			begin
				DAC_SYNC <= 1'b0;
				if(SPI_Cnt[0])
				begin
					DAC_SCLK <= 1'b0;
				end
				else
				begin
					DAC_SCLK <= 1'b1;
					DAC_SDI <= DA_Data[4'd15 - DataOUT_cnt];
					DataOUT_cnt <= DataOUT_cnt + 1'b1;
				end
				SPI_Cnt <= SPI_Cnt + 1'b1;
			end
			else if(SPI_Cnt >= 16'd34 && SPI_Cnt < (16'd49 + SampleRate))
			begin
				DAC_SCLK <= 1'b0;
				DAC_SYNC <= 1'b1;
				DAC_SDI <= 1'b0;
				SPI_Cnt <= SPI_Cnt + 1'b1;
				DataOUT_cnt <= 4'd0;
			end
			else
			begin
				DAC_SCLK <= 1'b0;
				DAC_SYNC <= 1'b1;
				DAC_SDI <= 1'b0;
				SPI_Cnt <= 16'd0;
				DataOUT_cnt <= 4'd0;
			end
		end
		else
		begin
			DAC_SCLK <= 1'b0;
			DAC_SYNC <= 1'b1;
			DAC_SDI <= 1'b0;
			SPI_Cnt <= 16'b0;
			DataOUT_cnt <= 4'b0;
		end
	end
end

endmodule