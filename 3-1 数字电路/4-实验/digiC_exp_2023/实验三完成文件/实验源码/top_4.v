/*高位的最高位为操作显示，用0123C等表达等于，加减乘除，清零等操作，次高位空着不用，次低位是符号位，最低位和低位数码管一起做数据位。*/
/*先修改显示模块，再修改输出设定。----十进制显示修改已完成*/
/*再进行cal部分的修改，减法改为取反加一，在第六位补上负号，再在前面加上当前操作符显示*/
module top (
    input clk,
    input rst_n,
    input [7:0] keycode,
    input flag_stack,

    output	[3:0]dig_sel_low,   //数码管的位选驱动端口
	  output	[7:0]dig_data_low,//数码管的段选驱动端口
    
    output	[3:0]dig_sel_high,   //数码管的位选驱动端口(符号位只一位输出用不到所以不定义了)
	  output	[7:0]dig_data_high//数码管的段选驱动端口
);
//中间变量


////////测试tube用

reg [127:0] cnt_test;    //测试记数
reg [16:0]data_tem;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cnt_test <= 0;
    data_tem <= 16'h01234;
  end
  else if (cnt_test == 100_000_000) begin
    cnt_test <= 0;
    data_tem <= data_tem + 1;
  end
  else begin
    cnt_test <= cnt_test + 1;
    data_tem <= data_tem ;
  end
end



///////////下列是模块连接

//一、输入和处理端口
wire [16:0] dataout;
wire flag_fushu;
cal  cal_inst (
    .clk(clk),
    .rst_n(rst_n),
    .keycode(keycode),
    .flag_stack(flag_stack),
    .dataout(dataout),
    .flag_fushu(flag_fushu)
);




//二、数码管输出端口

////输出十六进制转十进制用
wire [15:0] data_low;
wire [15:0] data_high;
wire [16:0] dataout_show;  //进行负数判断处理后的结果。

assign dataout_show = (dataout[16]) ? (~dataout) + 1 : dataout; //这里输出的应该都是正数

//四位四位的转变， 转成十进制最多是五位数
assign data_high[3:0] = dataout_show / 16'd1_0000;
assign data_low[15:12] = (dataout_show % 16'd1_0000) / 16'd1000; 
assign data_low[11:8] = (dataout_show % 16'd1000) / 16'd100; 
assign data_low[7:4] = (dataout_show % 16'd100) / 16'd10; 
assign data_low[3:0] = (dataout_show % 16'd10) ; 



//现在不能直接接dataout了，要接处理后的寄存器
wire [15:0]disp_data;//16位宽的待显示数据

  SevenSegmentDisplay_low  SevenSegmentDisplay_dat_16bit (  //低位数码管
    .data_in(data_low),
  //.data_in(data_tem[15:0]),
    .clk(clk),
    .rst_n(rst_n),
    .segment2(dig_data_low),
    .digit2(dig_sel_low)
  );

  SevenSegmentDisplay_high  SevenSegmentDisplay_sym_1bi (  //高位数码管
    .data_in({11'b0000_0000_0000,flag_fushu | dataout[16],data_high[3:0]}),  //dataout[16]是符号位，为1时是负数
  //.data_in(data_tem[15:0]),
    .clk(clk),
    .rst_n(rst_n),
    .segment2(dig_data_high),
    .digit2(dig_sel_high)
  );



endmodule
