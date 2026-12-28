//段选共阴，位选共阳真有一套
module SevenSegmentDisplay_high(
    input [15:0] data_in,   // 输入信号
    input clk,              // 时钟信号
    input rst_n,            // 复位信号，下降沿触发
    output wire [7:0] segment2, // 8位的段选
    output wire [3:0] digit2     // 4位的位选
  );
  
  parameter [16:0] SEGMENT_MAP = {
      8'h3F, // 数字0
      8'h06, // 数字1
      8'h5B, // 数字2
      8'h4F, // 数字3
      8'h66, // 数字4
      8'h6D, // 数字5
      8'h7D, // 数字6
      8'H07, // 数字7
      8'h7F, // 数字8
      8'h6F, // 数字9
      8'h77, // 数字A
      8'h7C, // 数字B
      8'h39, // 数字C
      8'h5E, // 数字D
      8'h79, // 数字E
      8'h71, // 数字F
      8'b0000_0000  // 空显示
  };
  
    reg [1:0] counter; // 计数器
    reg [7:0] segment;
    reg [3:0] digit;
    reg [63:0] cnt;

  assign  segment2 = segment; //注意取反的问题
  assign  digit2 = digit;
  


  //位选更新记数器
  always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
          cnt <= 0;
      end
      else if (cnt < 63'd100_000 ) begin
          cnt <= cnt + 1;
      end
      else begin
          cnt <= 0;
      end
  end
  
    always @(posedge clk or negedge rst_n) begin
      if (~rst_n) begin
        counter <= 4'b0000; // 复位时将计数器清零
        segment <= 8'b0000_0000; // 关闭所有数码管
        digit   <= 4'b1111;     // 不显示任何位
      end else begin
          if(cnt == 63'd99_999)begin
                    counter <= counter + 1; // 计数器自增
                  
                  case(counter)
                      4'd0: //熄灭
                      begin
                          //segment <= ~SEGMENT_MAPdata_in[15:12]];
                          case (data_in[15:12])
                          //case (4'ha)
                          0: segment <= 0;
                          //0: segment <= 8'h3F;
                          1: segment <= 8'h40;  //负号
                          //1: segment <= 8'h06;  
                              2: segment <= 8'h5B;
                              3: segment <= 8'h4F;
                              4: segment <= 8'h66;
                              5: segment <= 8'h6D;
                              6: segment <= 8'h7D;
                              7: segment <= 8'H07;
                              8: segment <= 8'h7F;
                              9: segment <= 8'h6F;
                              10: segment <= 8'h77;
                              11: segment <= 8'h7C;
                              12: segment <= 8'h39;
                              13: segment <= 8'h5E;
                              14: segment <= 8'h79;
                              15: segment <= 8'h71;
                              default: segment <= 8'h00;
                          endcase
                          //segment <= ~{data_in[15:12], 4'b0000}; // 显示最高位
                          digit   <= 4'b1110; // 打开第一位数码管
                      end
                      4'd1: //熄灭
                      begin
                          //segment <= ~SEGMENT_MAP[data_in[11:8]];
                          case (data_in[11:8])
                          //case (4'hb)
                          0: segment <= 0;
                          //0: segment <= 8'h3F;
                          1: segment <= 8'h06;
                          2: segment <= 8'h5B;
                          3: segment <= 8'h4F;
                          4: segment <= 8'h66;
                          5: segment <= 8'h6D;
                          6: segment <= 8'h7D;
                          7: segment <= 8'H07;
                          8: segment <= 8'h7F;
                          9: segment <= 8'h6F;
                          10: segment <= 8'h77;
                          11: segment <= 8'h7C;
                          12: segment <= 8'h39;
                          13: segment <= 8'h5E;
                          14: segment <= 8'h79;
                          15: segment <= 8'h71;
                          default: segment <= 8'h00;
                      endcase
                          //segment <= ~{data_in[11:8], 4'b0000}; // 显示次高位
                          digit   <= 4'b1101; // 打开第二位数码管
                      end
                      4'd2: //正负号显示，有就负号，没有就熄灭
                      begin
                          //segment <= ~SEGMENT_MAP[data_in[7:4]];
                          case (data_in[7:4])
                          //case (4'hc)
                          0: segment <= 0;
                          //0: segment <= 8'h3F;
                          1: segment <= 8'h40;  //负号
                          //1: segment <= 8'h06;                         
                          2: segment <= 8'h5B;
                          3: segment <= 8'h4F;
                          4: segment <= 8'h66;
                          5: segment <= 8'h6D;
                          6: segment <= 8'h7D;
                          7: segment <= 8'H07;
                          8: segment <= 8'h7F;
                          9: segment <= 8'h6F;
                          10: segment <= 8'h77;
                          11: segment <= 8'h7C;
                          12: segment <= 8'h39;
                          13: segment <= 8'h5E;
                          14: segment <= 8'h79;
                          15: segment <= 8'h71;
                          default: segment <= 8'h00;
                      endcase
                          //segment <= ~{data_in[7:4], 4'b0000}; // 显示次低位
                          digit   <= 4'b1011; // 打开第三位数码管
                      end
                      4'd3: //数字显示
                      begin
                          //segment <= ~SEGMENT_MAP[data_in[3:0]];
                          case (data_in[3:0])
                          //case (4'hd)
                          0: segment <= 8'h3F;
                          1: segment <= 8'h06;
                          2: segment <= 8'h5B;
                          3: segment <= 8'h4F;
                          4: segment <= 8'h66;
                          5: segment <= 8'h6D;
                          6: segment <= 8'h7D;
                          7: segment <= 8'H07;
                          8: segment <= 8'h7F;
                          9: segment <= 8'h6F;
                          10: segment <= 8'h77;
                          11: segment <= 8'h7C;
                          12: segment <= 8'h39;
                          13: segment <= 8'h5E;
                          14: segment <= 8'h79;
                          15: segment <= 8'h71;
                          default: segment <= 8'h00;
                      endcase
                          //segment <= ~{data_in[3:0], 4'b0000}; // 显示最低位
                          digit   <= 4'b0111; // 打开第四位数码管
                      end
                      default:
                      begin
                          segment <= 8'b0000_0000; // 关闭所有数码管
                          digit   <= 4'b1111;     // 不显示任何位
                      end
                  endcase
          end
          else begin
              counter <= counter; // 复位时将计数器清零
              segment <= segment; // 关闭所有数码管
              digit   <= digit;     // 不显示任何位
          end
        
      end
    end
  
  endmodule
  