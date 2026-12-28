`timescale 1ns/1ps
//-------------------------------------------------------
//   IIR滤波器极点系数模块，结构与FIR滤波器相同
//-------------------------------------------------------
module pole
(
    input rst,                 //高电平有效复位信号
    input clk,                 //系统时钟256kHz
    input signed [31:0] Yin,   //采样数据输入256kHz
    output signed [58:0] Yout  //极点系数模块输出
);

//-------------------------------------------------------
//   数据存入移位寄存器中
//-------------------------------------------------------
reg signed [31:0] Yin_reg [7:0];
reg [4:0] i,j;

always @ (posedge clk or posedge rst)
    if (rst) begin
        for (i=0; i<8; i=i+1'b1)
            Yin_reg[i] <= 'd0;
    end
    else begin
        for (j=0; j<7; j=j+1'b1)
            Yin_reg[j+1] <= Yin_reg[j];
        Yin_reg[0] <= Yin;
    end

//-------------------------------------------------------
//   滤波器系数定义，24bit量化
//-------------------------------------------------------
wire signed [23:0] coe [8:0]; 
//assign coe[0] = 'd262144;  //y(n)系数，此处无需使用
assign coe[1] = -24'd1701548;
assign coe[2] =  24'd4863323;
assign coe[3] = -24'd7990134;
assign coe[4] =  24'd8249472;
assign coe[5] = -24'd5478721;
assign coe[6] =  24'd2284893;
assign coe[7] = -24'd546939;
assign coe[8] =  24'd57517;
//-------------------------------------------------------
//   与对应系数做乘法；使用乘法器IP核
//-------------------------------------------------------
wire signed [58:0] Mult_reg [7:0];  //不可能出现最大负值，23bit即可

assign Mult_reg[0] = {{25{Yin_reg[0][31]}},Yin_reg[0],2'd0}+{{24{Yin_reg[0][31]}},Yin_reg[0],3'd0}+{{22{Yin_reg[0][31]}},Yin_reg[0],5'd0}+
							{{20{Yin_reg[0][31]}},Yin_reg[0],7'd0}+{{18{Yin_reg[0][31]}},Yin_reg[0],9'd0}+{{17{Yin_reg[0][31]}},Yin_reg[0],10'd0}+
							{{15{Yin_reg[0][31]}},Yin_reg[0],12'd0}+{{14{Yin_reg[0][31]}},Yin_reg[0],13'd0}+{{13{Yin_reg[0][31]}},Yin_reg[0],14'd0}+
							{{12{Yin_reg[0][31]}},Yin_reg[0],15'd0}+{{11{Yin_reg[0][31]}},Yin_reg[0],16'd0}+{{8{Yin_reg[0][31]}},Yin_reg[0],19'd0}+
							{{7{Yin_reg[0][31]}},Yin_reg[0],20'd0};//
							
assign Mult_reg[1] = {{27{Yin_reg[1][31]}},Yin_reg[1]}+{{26{Yin_reg[1][31]}},Yin_reg[1],1'd0}+{{24{Yin_reg[1][31]}},Yin_reg[1],3'd0}+
							{{23{Yin_reg[1][31]}},Yin_reg[1],4'd0}+{{21{Yin_reg[1][31]}},Yin_reg[1],6'd0}+{{19{Yin_reg[1][31]}},Yin_reg[1],8'd0}+
							{{17{Yin_reg[1][31]}},Yin_reg[1],10'd0}+{{15{Yin_reg[1][31]}},Yin_reg[1],12'd0}+{{14{Yin_reg[1][31]}},Yin_reg[1],13'd0}+
							{{10{Yin_reg[1][31]}},Yin_reg[1],17'd0}+{{8{Yin_reg[1][31]}},Yin_reg[1],19'd0}+{{5{Yin_reg[1][31]}},Yin_reg[1],22'd0};
							
assign Mult_reg[2] = {{26{Yin_reg[2][31]}},Yin_reg[2],1'd0}+{{25{Yin_reg[2][31]}},Yin_reg[2],2'd0}+{{23{Yin_reg[2][31]}},Yin_reg[2],4'd0}+
							{{22{Yin_reg[2][31]}},Yin_reg[2],5'd0}+{{21{Yin_reg[2][31]}},Yin_reg[2],6'd0}+{{19{Yin_reg[2][31]}},Yin_reg[2],8'd0}+
							{{18{Yin_reg[2][31]}},Yin_reg[2],9'd0}+{{16{Yin_reg[2][31]}},Yin_reg[2],11'd0}+{{14{Yin_reg[2][31]}},Yin_reg[2],13'd0}+
							{{13{Yin_reg[2][31]}},Yin_reg[2],14'd0}+{{12{Yin_reg[2][31]}},Yin_reg[2],15'd0}+{{11{Yin_reg[2][31]}},Yin_reg[2],16'd0}+
							{{8{Yin_reg[2][31]}},Yin_reg[2],19'd0}+{{7{Yin_reg[2][31]}},Yin_reg[2],20'd0}+{{6{Yin_reg[2][31]}},Yin_reg[2],21'd0}+{{5{Yin_reg[2][31]}},Yin_reg[2],22'd0};
							
assign Mult_reg[3] = {{20{Yin_reg[3][31]}},Yin_reg[3],7'd0}+{{14{Yin_reg[3][31]}},Yin_reg[3],13'd0}+{{13{Yin_reg[3][31]}},Yin_reg[3],14'd0}+
							{{12{Yin_reg[3][31]}},Yin_reg[3],15'd0}+{{11{Yin_reg[3][31]}},Yin_reg[3],16'd0}+{{9{Yin_reg[3][31]}},Yin_reg[3],18'd0}+
							{{8{Yin_reg[3][31]}},Yin_reg[3],19'd0}+{{7{Yin_reg[3][31]}},Yin_reg[3],20'd0}+{{6{Yin_reg[3][31]}},Yin_reg[3],21'd0}+
							{{5{Yin_reg[3][31]}},Yin_reg[3],22'd0};//

assign Mult_reg[4] = {{27{Yin_reg[4][31]}},Yin_reg[4]}+{{21{Yin_reg[4][31]}},Yin_reg[4],6'd0}+{{19{Yin_reg[4][31]}},Yin_reg[4],8'd0}+
							{{16{Yin_reg[4][31]}},Yin_reg[4],11'd0}+{{15{Yin_reg[4][31]}},Yin_reg[4],12'd0}+{{12{Yin_reg[4][31]}},Yin_reg[4],15'd0}+
							{{11{Yin_reg[4][31]}},Yin_reg[4],16'd0}+{{10{Yin_reg[4][31]}},Yin_reg[4],17'd0}+{{7{Yin_reg[4][31]}},Yin_reg[4],20'd0}+
							{{5{Yin_reg[4][31]}},Yin_reg[4],22'd0};//

assign Mult_reg[5] = {{27{Yin_reg[5][31]}},Yin_reg[5]}+{{25{Yin_reg[5][31]}},Yin_reg[5],2'd0}+{{24{Yin_reg[5][31]}},Yin_reg[5],3'd0}+
							{{23{Yin_reg[5][31]}},Yin_reg[5],4'd0}+{{21{Yin_reg[5][31]}},Yin_reg[5],6'd0}+{{19{Yin_reg[5][31]}},Yin_reg[5],8'd0}+
							{{17{Yin_reg[5][31]}},Yin_reg[5],10'd0}+{{16{Yin_reg[5][31]}},Yin_reg[5],11'd0}+{{15{Yin_reg[5][31]}},Yin_reg[5],12'd0}+
							{{13{Yin_reg[5][31]}},Yin_reg[5],14'd0}+{{12{Yin_reg[5][31]}},Yin_reg[5],15'd0}+{{10{Yin_reg[5][31]}},Yin_reg[5],17'd0}+{{6{Yin_reg[5][31]}},Yin_reg[5],21'd0};//

assign Mult_reg[6] = {{27{Yin_reg[6][31]}},Yin_reg[6]}+{{26{Yin_reg[6][31]}},Yin_reg[6],1'd0}+{{24{Yin_reg[6][31]}},Yin_reg[6],3'd0}+
							{{23{Yin_reg[6][31]}},Yin_reg[6],4'd0}+{{22{Yin_reg[6][31]}},Yin_reg[6],5'd0}+{{21{Yin_reg[6][31]}},Yin_reg[6],6'd0}+
							{{16{Yin_reg[6][31]}},Yin_reg[6],11'd0}+{{15{Yin_reg[6][31]}},Yin_reg[6],12'd0}+{{13{Yin_reg[6][31]}},Yin_reg[6],14'd0}+
							{{8{Yin_reg[6][31]}},Yin_reg[6],19'd0};//

assign Mult_reg[7] = {{27{Yin_reg[7][31]}},Yin_reg[7]}+{{25{Yin_reg[7][31]}},Yin_reg[7],2'd0}+{{24{Yin_reg[7][31]}},Yin_reg[7],3'd0}+
							{{22{Yin_reg[7][31]}},Yin_reg[7],5'd0}+{{20{Yin_reg[7][31]}},Yin_reg[7],7'd0}+{{14{Yin_reg[7][31]}},Yin_reg[7],13'd0}+
							{{13{Yin_reg[7][31]}},Yin_reg[7],14'd0}+{{12{Yin_reg[7][31]}},Yin_reg[7],15'd0};//

assign Yout = Mult_reg[7]-Mult_reg[0]+Mult_reg[1]- Mult_reg[2]+Mult_reg[3]- Mult_reg[4]+Mult_reg[5]-Mult_reg[6]; 	

//wire signed [55:0] Mult_reg [7:0];  //不可能出现最大负值，23bit即可						
//
//mult_gen_0 m0
//(
//    .a  (coe[1]),
//    .b  (Yin_reg[0]),
//    .p  (Mult_reg[0])
//);
//
//mult_gen_0 m1
//(
//    .a  (coe[2]),
//    .b  (Yin_reg[1]),
//    .p  (Mult_reg[1])
//);
//mult_gen_0 m2
//(
//    .a  (coe[3]),
//    .b  (Yin_reg[2]),
//    .p  (Mult_reg[2])
//);
//mult_gen_0 m3
//(
//    .a  (coe[4]),
//    .b  (Yin_reg[3]),
//    .p  (Mult_reg[3])
//);
//mult_gen_0 m4
//(
//    .a  (coe[5]),
//    .b  (Yin_reg[4]),
//    .p  (Mult_reg[4])
//);
//mult_gen_0 m5
//(
//    .a  (coe[6]),
//    .b  (Yin_reg[5]),
//    .p  (Mult_reg[5])
//);
//mult_gen_0 m6
//(
//    .a  (coe[7]),
//    .b  (Yin_reg[6]),
//    .p  (Mult_reg[6])
//);
//mult_gen_0 m7
//(
//    .a  (coe[8]),
//    .b  (Yin_reg[7]),
//    .p  (Mult_reg[7])
//);
//	
////-------------------------------------------------------
////   乘法结果累加输出，高位补符号位
////-------------------------------------------------------	
//assign Yout = {{3{Mult_reg[7][55]}},Mult_reg[7]}
//				+ {{3{Mult_reg[0][55]}},Mult_reg[0]} 
//            + {{3{Mult_reg[1][55]}},Mult_reg[1]}
//            + {{3{Mult_reg[2][55]}},Mult_reg[2]}
//            + {{3{Mult_reg[3][55]}},Mult_reg[3]}
//            + {{3{Mult_reg[4][55]}},Mult_reg[4]}
//            + {{3{Mult_reg[5][55]}},Mult_reg[5]}
//            + {{3{Mult_reg[6][55]}},Mult_reg[6]}; 	
			
endmodule






