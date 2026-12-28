`timescale 1ns / 1ps 
module experiment1
(
	output wire [7:0] seg_out,
	input wire clk,
	input wire rst_n,
	input wire [1:0]key
);
	reg   	[7:0]   seg	[15:0];  
	reg      [3:0]   count;
	wire 		[7:0] seg_memory;	  
	
	wire w_A, w_B, w_C, w_D, w_A_n, w_B_n, w_C_n, w_D_n ; 
	assign {w_A, w_B, w_C, w_D} = count ;
	not g01( w_A_n, w_A ), g02( w_B_n, w_B ), g03( w_C_n, w_C ), g04( w_D_n, w_D );
	/////////门级电路显示数码管-a
	wire w_g_11, w_g_12, w_g_13, w_g_14, w_g_15, w_g_16 ; 
	wire w_y_a;
	nand g11( w_g_11, w_A_n, w_B, w_D );
	nand g12( w_g_12, w_A_n, w_C );
	nand g13( w_g_13, w_A, w_B_n, w_C_n );
	nand g14( w_g_14, w_A, w_D_n );
	nand g15( w_g_15, w_B_n, w_D_n );
	nand g16( w_g_16, w_B, w_C );
	nand g17( w_y_a, w_g_11, w_g_12, w_g_13, w_g_14, w_g_15, w_g_16 );	
	/////////门级电路显示数码管-b
	wire w_g_21, w_g_22, w_g_23, w_g_24, w_g_25 ; 
	wire w_y_b;
	nand g21( w_g_21, w_A_n, w_B_n );
	nand g22( w_g_22, w_B_n, w_D_n );
	nand g23( w_g_23, w_A, w_C_n, w_D );
	nand g24( w_g_24, w_A_n, w_C_n, w_D_n );
	nand g25( w_g_25, w_A_n, w_C, w_D );
	nand g26( w_y_b, w_g_21, w_g_22, w_g_23, w_g_24, w_g_25);	
	/////////门级电路显示数码管-c		
	wire w_g_31, w_g_32, w_g_33, w_g_34,w_g_35; 
	wire w_y_c;
	nand g31( w_g_31, w_A_n, w_B );
	nand g32( w_g_32, w_A, w_B_n );
	nand g33( w_g_33, w_A_n, w_C_n );
	nand g34( w_g_34, w_A_n, w_D );
	nand g35( w_g_35, w_C_n, w_D );
	nand g36( w_y_c, w_g_31, w_g_32, w_g_33, w_g_34,w_g_35);	
	
	assign seg_memory=seg[count];
	assign seg_out = {seg_memory[7:3],w_y_c,w_y_b,w_y_a};
	
	initial 
	begin               /*******************8***请补全 8~F*********************************/
		seg[0] = 8'h3f;	   //  0
		seg[1] = 8'h06;	   //  1
		seg[2] = 8'h5b;	   //  2
		seg[3] = 8'h4f;	   //  3
		seg[4] = 8'h66;	   //  4
		seg[5] = 8'h6d;	   //  5
		seg[6] = 8'h7d;	   //  6
		seg[7] = 8'h07;	   //  7
		seg[8] = 8'h7f;		//  8
		seg[9] = 8'h6f;		//  9
		seg[10]= 8'h77;	   //  A
		seg[11]= 8'h7c;	   //  b
		seg[12]= 8'h39;	   //  C
		seg[13]= 8'h5e;	   //  d
		seg[14]= 8'h79;	   //  E
		seg[15]= 8'h71;	   //  F
		count = 4'b0000;
	end
	
	wire [1:0]key_ctrl;	
	check_key u1(clk,rst_n,key[0],key_ctrl[0]);
	check_key u2(clk,rst_n,key[1],key_ctrl[1]);
	always @(posedge  clk or negedge rst_n)
	begin
	 if(!rst_n)
	  count <= 4'b0000; 
	 else
	 begin
	  if(key_ctrl!=2'b00)begin
	  count=count+key_ctrl[0]-key_ctrl[1];
	  end
	 end
	end
endmodule     