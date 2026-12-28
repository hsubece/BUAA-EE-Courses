
module Mult_8bit_Pipeline2 #(
    parameter size = 8
) (
    input clk,
    input rst_n,
    input [size-1:0]        a,  //被乘数
    input [size-1:0]        b,  //乘数
    output [2*size -1:0]    mul_out    //结果
);
    wire [2*size - 1:0] a_t[size:0];
    wire [size - 1:0]   b_t[size:0];
    wire [2*size - 1:0] mul_acc_t[size:0];
    
    assign a_t[0] = {{(size){1'b0}},a};
    assign b_t[0] = b;
    assign mul_acc_t[0] = {(2*size){1'b0}};

    generate
        genvar i;
        for(i=0;i<=size-1;i=i+1)
        begin:mult_shift_acc
          Mult_8bit_Pipeline_cell # (.size(size)) mult_cell(
            .clk(clk),
            .rst_n(rst_n),
            .a(a_t[i]),
            .b(b_t[i]),
            .mul_acc_in(mul_acc_t[i]),
            .a_shift(a_t[i+1]),
            .b_shift(b_t[i+1]),
            .mul_acc_out(mul_acc_t[i+1])
          );

        end
    endgenerate
    assign mul_out = mul_acc_t[size];
endmodule



module Mult_8bit_Pipeline_cell #(
    parameter size = 8
) (
    input clk,
    input rst_n,
    input [2*size-1:0]  a,
    input [size-1:0]    b,
    input [2*size-1:0]  mul_acc_in,
    output reg [2*size-1:0] a_shift, //被乘数移位后的值
    output reg [size-1:0] b_shift,//乘数移位后的值
    output reg [2*size-1:0] mul_acc_out//当前累加结果
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_shift  <='b0;
            b_shift  <='b0;
            mul_acc_out  <='b0;
        end
        else begin
            b_shift <= b>>1;
            a_shift <= a<<1;
            if(b[0])begin
                mul_acc_out <= mul_acc_in + a;
            end
            else begin
                mul_acc_out <= mul_acc_in;
            end
        end
    end
endmodule
