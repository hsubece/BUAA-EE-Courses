module gray2bin #(parameter width = 4) (
    input  [width-1:0] gray_value,
    output [width-1:0] bin_value
);
    genvar i;
    assign bin_value[width-1] = gray_value[width-1];  
    generate
        for (i = width-2; i >= 0; i = i - 1) begin : gray_to_bin
            assign bin_value[i] = bin_value[i+1] ^ gray_value[i];
        end
    endgenerate
endmodule
