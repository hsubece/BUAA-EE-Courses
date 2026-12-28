module check_key(
	input wire clk,
	input wire rst_n,
	input wire key,
	output wire key_ctrl
	);
	
reg  key_rst;	// 读取当前时刻的按键值
always @(posedge clk or negedge rst_n)
begin
 if(!rst_n)
  key_rst <= 1'b1;
 else
  key_rst <= key; 
end

reg  key_rst_r;   // 将上一时刻的按键值进行存储
always @(posedge clk or negedge rst_n)
begin
 if(!rst_n)
  key_rst_r <= 1'b1;
 else
  key_rst_r <= key_rst;  
end
	
wire key_an = key_rst_r & (~key_rst);  // 当键值从0到1时key_an改变  
reg [15:0] cnt;  // 延时用计数器
always @(posedge clk or negedge rst_n)
begin
 if(!rst_n)
  cnt <= 16'd0;
 else if(key_an)
   cnt <= 16'd0;
  else
   cnt <= cnt + 16'd1;
end

reg  key_value;
always @(posedge clk or negedge rst_n)
begin
 if(!rst_n)
  key_value <= 1'b1;
 else if(cnt == 16'hffff) // 6ms
   key_value <= key; // 去抖6ms后读取当前时刻的按键值
end
	
	
reg  key_value_r; 
always @(posedge clk or negedge rst_n)
begin
 if(!rst_n)
  key_value_r <= 1'b1;
 else
  key_value_r <= key_value; // 将去抖前一时刻的按键值进行存储
end

assign key_ctrl = key_value_r & (~key_value);
endmodule     