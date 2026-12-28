//除数和被除数正常传进来，移位在cell里做
//若a此位比移位b小，则a<=a<<1，
//若a此位比移位b大，则a<=(a-b+1)<<1
//
//
//8位流水线除法器设计
module Div_8bit_Pipeline #(
    parameter size_a=8,
    parameter size_b=8  //除数的位置，就是移位的次数
) (
    input clk,
    input rst_n,

    input [size_a - 1:0] a,     //被除数
    input [size_b - 1:0] b,     //除数

    output [size_a - 1:0] shang,    //商
    output [size_b - 1:0] remain    //余数
);

wire [size_a + size_b - 1:0] a_t[size_b:0];   //被除数缓存
wire [size_b - 1:0] b_t[size_b:0];   //被除数缓存
//wire [size_b+1:0] a_t[size_a + size_b - 1:0];   //被除数缓存
//wire b_t[size_b:0] b_t[size_b:0];   //除数缓存
    
assign remain = a_t[size_b ][size_a + size_b - 1  : size_a]; 
assign shang = a_t[size_b ][size_a - 1:0];

//assign  a_t[0] = (a[size_a - 1]) ? {{(size_b){1'b1}},a} : {{(size_b){1'b0}},a};
assign  a_t[0] = {{(size_b){1'b0}},a};

assign  b_t[0] = b;


generate
    genvar i;
    for (i = 0 ; i <size_b ; i = i+1) begin
        Div_8bit_Pipeline_cell # (
            .size_a(size_a),
            .size_b(size_b)
        )
        mult_div(
            .clk(clk),
            .rst_n(rst_n),
            .in_a(a_t[i]),
            .in_b(b_t[i]),
            .out_a(a_t[i+1]),
            .out_b(b_t[i+1])
        );
    end
endgenerate



endmodule



module Div_8bit_Pipeline_cell #(
    parameter size_a=8,
    parameter size_b=8
) (
    input clk,
    input rst_n,

    input [size_a + size_b-1:0] in_a,   //输入的被除数
    input [size_b - 1:0] in_b,   //除数

    output reg [size_b - 1:0] out_b,
    output reg [size_a + size_b-1:0] out_a  //输出的被除数（前面是余数，后面是商）最后分离即可
);

//先移位再运算，最终的结果不要移位


wire [size_a + size_b-1:0] b;
wire [size_a + size_b-1:0] tem_a;

assign b={in_b,{(size_a){1'b0}}};
assign tem_a = in_a<<1;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        out_a <= 0;
    end
    else if (((tem_a >> size_a)) >= (b >> size_a)) begin   //符合条件，作差移位
        out_a <= (tem_a - b + 1'b1);
        out_b <= in_b;
    end
    else begin
        out_a <= tem_a;
        out_b <= in_b;
    end
end
    
endmodule
