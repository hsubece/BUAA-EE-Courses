
module top_tb;

  // Parameters

parameter timeclk = 10;
parameter CLEAR = 8'b0001_1000;
parameter EQUAL = 8'b0001_0010;
parameter CONFIRM = 8'b0001_0001;


parameter DIVIDE    =       8'b0001_0001;
parameter MULTIPLIE =       8'b0010_0001;
parameter REDUCE    =       8'b0100_0001;
parameter ADD       =       8'b1000_0001;

  //Ports
  reg  clk;
  reg  rst_n;
  reg [7:0] keycode;
  wire [3:0] dig_sel_low;
  wire [7:0] dig_data_low;
  wire [3:0] dig_sel_high;
  wire [7:0] dig_data_high;

  top  top_inst (
    .clk(clk),
    .rst_n(rst_n),
    .keycode(keycode),
    .dig_sel_low(dig_sel_low),
    .dig_data_low(dig_data_low),
    .dig_sel_high(dig_sel_high),
    .dig_data_high(dig_data_high)
  );

  initial begin
    clk = 0;
    forever begin
        #(timeclk/2) clk = ~clk;
    end
end
initial begin
    rst_n = 1;
    #6 rst_n = 0;
    #2 rst_n = 1;
end
initial begin
    keycode = 0;

    //数据1
    #320  keycode = REDUCE;  //-
    #200  keycode = 0;
    
    #320  keycode = 8'b1000_1000;  //1
    #200  keycode = 0;

    #320  keycode = REDUCE;  //-
    #200  keycode = 0;


    #320  keycode = 8'b1000_0100;  //2
    #200  keycode = 0;

    #320  keycode = EQUAL;
    #500  keycode = 0;

    #320  keycode = 8'b0100_0001;  //-
    #200  keycode = 0;


    #320  keycode = 8'b0100_1000;  //4
    #200  keycode = 0;


    #320  keycode = CLEAR;
    #200  keycode = 0;
/******************************/
    //数据2
    #320  keycode = 8'b0100_1000;  //4
    #200  keycode = 0;

    #320  keycode = 8'b0010_0001;  //*
    #200  keycode = 0;

    #320  keycode = 8'b0100_0100;  //5
    #200  keycode = 0;

    #320  keycode = 8'b1000_0001;  //+
    #200  keycode = 0;

    #320  keycode = 8'b1000_0100;  //2
    #200  keycode = 0;

    #320  keycode = EQUAL;
    #200  keycode = 0;

    #320  keycode = CLEAR;
    #200  keycode = 0;
end
//always #5  clk = ! clk ;

endmodule


