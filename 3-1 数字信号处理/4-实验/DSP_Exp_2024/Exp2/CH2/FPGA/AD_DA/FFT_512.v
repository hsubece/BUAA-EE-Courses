module FFT_512
(
	input	wire[13:0]	FFT_data_in_i	,
	input	wire [13:0]	FFT_data_in_q	,
	input	wire			CLK_256K			,
	input	wire			RST_n				,
	
	output wire	[17:0]	FFT_data_out_i	, //FFT_data_out_i[17:0]有效
	output wire [17:0]	FFT_data_out_q	, //FFT_data_out_q[17:0]有效
	output wire				FFT_data_out_v	,
	output wire				FFT_data_out_done,
	output wire [8:0] 	FFT_data_out_index,
	
	output reg [35:0]  	FFT_data_S	
);



reg [13:0] FFT_data_in_i_d1;
reg [13:0] FFT_data_in_i_d2;
reg [13:0] FFT_data_in_q_d1;
reg [13:0] FFT_data_in_q_d2;
reg [7:0] s_axis_config_tdata;
wire s_axis_config_tvalid, s_axis_config_tready;
wire FWD_INV = 1'b1;
reg [4:0] NFFT = 5'b01000;
always@(posedge CLK_256K)begin
	if(!RST_n)begin
		FFT_data_in_i_d1 <= 'd0;
		FFT_data_in_i_d2 <= 'd0;
		FFT_data_in_q_d1 <= 'd0;
		FFT_data_in_q_d2 <= 'd0;
	end
	else begin
		FFT_data_in_i_d1 <= FFT_data_in_i-7500;
		FFT_data_in_i_d2 <= FFT_data_in_i_d1;
		FFT_data_in_q_d1 <= FFT_data_in_q;
		FFT_data_in_q_d2 <= FFT_data_in_q_d1;
	end

end
wire [47:0] m_axis_data_tdata;
wire s_axis_data_tready,event_frame_started, event_tlast_unexpected, event_tlast_missing, event_status_channel_halt, event_data_in_channel_halt, event_data_out_channel_halt;
FFT_ip FFT_ip_inst (
  .aclk(CLK_256K),                                            // input wire aclk
  .s_axis_config_tdata({7'b0000000,1'b1}),                  // input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(1'b1),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
  .s_axis_data_tdata({FFT_data_in_q_d2[13:6],FFT_data_in_i_d2[13:6]}),     // input wire [15 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(1'b1),                    // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
  .s_axis_data_tlast(1'b0),                      // input wire s_axis_data_tlast
  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [47 : 0] m_axis_data_tdata
  .m_axis_data_tvalid(FFT_data_out_v),                    // output wire m_axis_data_tvalid
  .m_axis_data_tready(1'b1),                    // input wire m_axis_data_tready
  .m_axis_data_tlast(FFT_data_out_done),                      // output wire m_axis_data_tlast
  .event_frame_started(event_frame_started),                  // output wire event_frame_started
  .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
  .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
  .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
  .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
  .event_data_out_channel_halt(event_data_out_channel_halt)  // output wire event_data_out_channel_halt
);
assign FFT_data_out_q = m_axis_data_tdata[41:24];
assign FFT_data_out_i =  m_axis_data_tdata[17:0];
/*FFT_ip FFT_ip_inst (
  .clk(CLK_256K), // input clk
  .start(1'b1), // input start
  .xn_re(FFT_data_in_i_d2[13:6]), // input [7 : 0] xn_re
  .xn_im(FFT_data_in_q_d2[13:6]), // input [7 : 0] xn_im
  .fwd_inv(1'd1), // input fwd_inv
  .fwd_inv_we(1'd1), // input fwd_inv_we
  .rfd( ), // output rfd
  .xn_index( ), // output [8 : 0] xn_index
  .busy( ), // output busy
  .edone( ), // output edone
  .done(FFT_data_out_done), // output done
  .dv(FFT_data_out_v), // output dv
  .xk_index(FFT_data_out_index), // output [8 : 0] xk_index
  .xk_re(FFT_data_out_i), // output [17 : 0] xk_re
  .xk_im(FFT_data_out_q) // output [17 : 0] xk_im
);
*/

 reg [9:0] FFT_data_out_i1;
 reg [9:0] FFT_data_out_q1;
 
 always@(posedge CLK_256K)begin
	if(!RST_n)begin
		FFT_data_out_i1 <= 'd0;
		FFT_data_out_q1 <= 'd0;
	end
	else begin
		FFT_data_out_i1 <= {FFT_data_out_i[17],FFT_data_out_i[8:0]};
		FFT_data_out_q1 <= {FFT_data_out_q[17],FFT_data_out_q[8:0]};
	end
 end
//latency 1

wire [35:0] data_multi_i;
wire [35:0] data_multi_q;

multiply_new multiply_ip_inst_i (
  .CLK(CLK_256K),  // input wire CLK
  .A(FFT_data_out_i),      // input wire [17 : 0] A
  .B(FFT_data_out_i),      // input wire [17 : 0] B
  .P(data_multi_i)      // output wire [35 : 0] P
);

//latency 3
multiply_new multiply_ip_inst_q (
  .CLK(CLK_256K),  // input wire CLK
  .A(FFT_data_out_q),      // input wire [17 : 0] A
  .B(FFT_data_out_q),      // input wire [17 : 0] B
  .P(data_multi_q)      // output wire [35 : 0] P
);

always@(posedge CLK_256K)begin
	if(!RST_n)begin
		FFT_data_S <= 'd0; 
	end
	else begin
		FFT_data_S <= data_multi_i+data_multi_q; 
	end

end

//latency 1


endmodule