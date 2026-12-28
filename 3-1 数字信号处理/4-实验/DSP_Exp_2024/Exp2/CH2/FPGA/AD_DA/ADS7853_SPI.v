 module ADS7853_SPI(
 	input CLK_IN,
 	input RESET,
 	input Sample_CLK,
 	output reg AD_SCLK,
 	output reg AD_CS,
 	output reg AD_SDI,
 	input AD_SDOA,
 	input AD_SDOB,
	input [15:0]AD_SDI_Data,
	output reg [13:0]AD_SDOA_Data,
	output reg [13:0]AD_SDOB_Data
);

reg [1:0]Sample_CLK_Reg;

always@(posedge CLK_IN or negedge RESET)
begin
	if(!RESET)
		Sample_CLK_Reg <= 2'b0;
	else
		Sample_CLK_Reg <= (Sample_CLK_Reg << 1'b1) + Sample_CLK;
end

reg [15:0]AD_SDOA_Data_Reg;
reg [15:0]AD_SDOB_Data_Reg;

reg [1:0]SCLK_Cnt;
reg [3:0]Data_Cnt;

reg [2:0]AD_SPI_State;

always@(posedge CLK_IN or negedge RESET)
begin
	if(!RESET)
	begin
		AD_SCLK <= 1'b0;
		AD_CS <= 1'b1;
		AD_SDI <= 1'b0;
		AD_SDOA_Data <= 14'b0;
		AD_SDOB_Data <= 14'b0;
		AD_SDOA_Data_Reg <= 16'b0;
		AD_SDOB_Data_Reg <= 16'b0;
		SCLK_Cnt <= 2'b0;
		Data_Cnt <= 4'b0;
		AD_SPI_State <= 3'b0;
	end
	else
	begin
		case(AD_SPI_State)
			3'd0:begin
				AD_SCLK <= 1'b0;
				AD_CS <= 1'b1;
				AD_SDI <= 1'b0;
				AD_SDOA_Data_Reg <= 16'b0;
				AD_SDOB_Data_Reg <= 16'b0;
				SCLK_Cnt <= 2'b0;
				Data_Cnt <= 4'b0;
				if(Sample_CLK_Reg == 2'b01)
					AD_SPI_State <= 3'd1;
				else
					AD_SPI_State <= 3'd0;
			end
			3'd1:begin
				AD_SCLK <= 1'b1;
				AD_CS <= 1'b0;
				AD_SDI <= AD_SDI_Data[4'd15 - Data_Cnt];
				if(SCLK_Cnt < 2'd1)
				begin
					SCLK_Cnt <= SCLK_Cnt + 1'b1;
					AD_SPI_State <= 3'd1;
				end
				else
				begin
					SCLK_Cnt <= 2'b0;
					AD_SPI_State <= 3'd2;
				end
			end
			3'd2:begin
				AD_SCLK <= 1'b0;
				AD_CS <= 1'b0;
				if(SCLK_Cnt < 2'd1)
				begin
					SCLK_Cnt <= SCLK_Cnt + 1'b1;
					AD_SPI_State <= 3'd2;
				end
				else
				begin
					SCLK_Cnt <= 2'b0;
					if(Data_Cnt < 4'd15)
					begin
						Data_Cnt <= Data_Cnt + 1'b1;
						AD_SPI_State <= 3'd1;
					end
					else
					begin
						Data_Cnt <= 4'b0;
						AD_SPI_State <= 3'd3;
					end
				end
			end
			3'd3:begin
				AD_SCLK <= 1'b1;
				AD_CS <= 1'b0;
				AD_SDI <= 1'b0;
				if(SCLK_Cnt < 2'd1)
				begin
					SCLK_Cnt <= SCLK_Cnt + 1'b1;
					AD_SPI_State <= 3'd3;
				end
				else
				begin
					SCLK_Cnt <= 2'b0;
					AD_SPI_State <= 3'd4;
				end
			end
			3'd4:begin
				AD_SCLK <= 1'b0;
				AD_CS <= 1'b0;
				AD_SDI <= 1'b0;
				if(SCLK_Cnt < 2'd1)
				begin
					AD_SDOA_Data_Reg[4'd15 - Data_Cnt] <=  AD_SDOA;
					AD_SDOB_Data_Reg[4'd15 - Data_Cnt] <=  AD_SDOB;
					SCLK_Cnt <= SCLK_Cnt + 1'b1;
					AD_SPI_State <= 3'd4;
				end
				else
				begin
					SCLK_Cnt <= 2'b0;
					if(Data_Cnt < 4'd15)
					begin
						Data_Cnt <= Data_Cnt + 1'b1;
						AD_SPI_State <= 3'd3;
					end
					else
					begin
						Data_Cnt <= 4'b0;
						AD_SPI_State <= 3'd5;
					end
				end
			end
			3'd5:begin
				AD_SCLK <= 1'b0;
				AD_CS <= 1'b1;
				AD_SDI <= 1'b0;
				AD_SDOA_Data <= AD_SDOA_Data_Reg[15:2];
				AD_SDOB_Data <= AD_SDOB_Data_Reg[15:2];
				SCLK_Cnt <= 2'b0;
				Data_Cnt <= 4'b0;
				AD_SPI_State <= 3'd0;
			end
			default:begin
				AD_SCLK <= 1'b0;
				AD_CS <= 1'b1;
				AD_SDI <= 1'b0;
				AD_SDOA_Data <= 14'b0;
				AD_SDOB_Data <= 14'b0;
				AD_SDOA_Data_Reg <= 16'b0;
				AD_SDOB_Data_Reg <= 16'b0;
				SCLK_Cnt <= 2'b0;
				Data_Cnt <= 4'b0;
				AD_SPI_State <= 3'b0;
 			end
 		endcase
 	end
 end

 endmodule

