`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/12/19 21:19:26
// Design Name: 
// Module Name: adder_16
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

///adder_16
module adder_16(
    input 	[15:0]	A,
	input 	[15:0]	B,
	input 		CI,
	
	output 	[15:0]	S,
	output 		CO
    );
    wire 		[15:0]	G;
	wire 		[15:0]	P;
	wire 		[3:0]	GM;
	wire 		[3:0]	PM;
	wire 		[3:0]	cout;										
	
	adder_4		CLA_4bit_1        (.a_4b(A[3:0]  ),.b_4b(B[3:0]  ),.ci(CI),.s_4b(S[3:0]  ),.g_4b(G[3:0]  ),.p_4b(P[3:0]  )),
				CLA_4bit_2        (.a_4b(A[7:4]  ),.b_4b(B[7:4]  ),.ci(cout[0]),.s_4b(S[7:4]  ),.g_4b(G[7:4]  ),.p_4b(P[7:4]  )),
				CLA_4bit_3        (.a_4b(A[11:8] ),.b_4b(B[11:8] ),.ci(cout[1]),.s_4b(S[11:8] ),.g_4b(G[11:8] ),.p_4b(P[11:8] )),
				CLA_4bit_4        (.a_4b(A[15:12]),.b_4b(B[15:12]),.ci(cout[2]),.s_4b(S[15:12]),.g_4b(G[15:12]),.p_4b(P[15:12]));
												
	pgm_generator	    PGM1		(.g(G[3:0]  ),.p(P[3:0]  ),.gm(GM[0]),.pm(PM[0])),
						PGM2		(.g(G[7:4]  ),.p(P[7:4]  ),.gm(GM[1]),.pm(PM[1])),
						PGM3		(.g(G[11:8] ),.p(P[11:8] ),.gm(GM[2]),.pm(PM[2])),
						PGM4		(.g(G[15:12]),.p(P[15:12]),.gm(GM[3]),.pm(PM[3]));
												
	cla_clu			CLU		(.g(GM),.p(PM),.ci(CI),.co(cout));
	
	assign CO=cout[3];
endmodule

//adder_4
module adder_4(
    input 	[3:0]	a_4b,
	input 	[3:0]	b_4b,
	input		ci,
	
	output 	[3:0]	s_4b,
	
	output 	[3:0]	g_4b,
	output 	[3:0]	p_4b
    );
    wire 		[3:0]	co_4b;
	wire 		[3:0]	t_4b;

	pg_generator        PG0 	(.a(a_4b[0]),.b(b_4b[0]),.g(g_4b[0]),.p(p_4b[0])),
						PG1 	(.a(a_4b[1]),.b(b_4b[1]),.g(g_4b[1]),.p(p_4b[1])),
						PG2 	(.a(a_4b[2]),.b(b_4b[2]),.g(g_4b[2]),.p(p_4b[2])),
						PG3 	(.a(a_4b[3]),.b(b_4b[3]),.g(g_4b[3]),.p(p_4b[3]));
			
	cla_tu			TU  	(.g(g_4b),.p(p_4b),.t(t_4b));
									
	cla_clu 		CLU 	(.g(g_4b),.p(p_4b),.ci(ci),.co(co_4b));

	assign s_4b[0]=t_4b[0]^ci;
	assign s_4b[1]=t_4b[1]^co_4b[0];
	assign s_4b[2]=t_4b[2]^co_4b[1];
	assign s_4b[3]=t_4b[3]^co_4b[2];
	
endmodule

module cla_clu(
    input 	[3:0]	g,
	input 	[3:0]	p,
	input 		ci,
	
	output 	[3:0]	co
    );
    assign co[0]=g[0]|ci&p[0];
	assign co[1]=g[1]|g[0]&p[1]|ci&p[1]&p[0];
	assign co[2]=g[2]|g[1]&p[2]|g[0]&p[2]&p[1]|ci&p[2]&p[1]&p[0];
	assign co[3]=g[3]|g[2]&p[3]|g[1]&p[3]&p[2]|g[0]&p[3]&p[2]&p[1]|ci&p[3]&p[2]&p[1]&p[0];
endmodule

module cla_tu(
    input 	[3:0]	g,
	input 	[3:0]	p,
	
	output 	[3:0]	t
    );
    assign t=~g&p;
endmodule


module pg_generator(
    input 	a,
	input 	b,
	
	output 	g,
	output 	p
    );
    assign g=a&b;
	assign p=a|b;
endmodule

module pgm_generator(
    input 	[3:0]	g,
	input 	[3:0]	p,
	
	output			gm,
	output			pm
    );
    assign gm=g[3]|g[2]&p[3]|g[1]&p[3]&p[2]|g[0]&p[3]&p[2]&p[1];
	assign pm=p[3]&p[2]&p[1]&p[0];
endmodule




