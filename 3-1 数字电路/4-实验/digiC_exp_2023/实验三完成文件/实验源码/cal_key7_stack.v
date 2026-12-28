/*
dataout:输出
*/

//状态机：
//空闲状态：检测是否有输入，有则进入数据1状态
//数据1状态：输入为数字域时记录，为确定时切换为操作符状态
//操作符状态：输入为数字域时记录，为确定时切换为输出2状态
//数据2状态：输入为数字域时记录，为等于时切换为空闲状态并输出结果；
//清零按键：0001_1000；等于按键：0001_0010；确认按钮:0001_0001
//key输入，result输出(17位)
module cal (
    input clk,
    input rst_n,
    input [7:0] keycode,
    input flag_stack,
    output reg [16:0] dataout,
    output reg flag_fushu //input1若输入负数的标记用
);

//清零按键：0001_1000；等于按键：0001_0010；确认按钮:0001_0001
    parameter CLEAR     =       8'b0001_1000;
    parameter EQUAL     =       8'b0001_0010;
    parameter CONFIRM   =       8'b0001_0001;

    parameter DIVIDE    =       8'b0001_0001;
    parameter MULTIPLIE =       8'b0010_0001;
    parameter REDUCE    =       8'b0100_0001;
    parameter ADD       =       8'b1000_0001;


localparam 
    idle        =   4'd0,   //清零用,只负责显示，跳转前完成存储
    input1      =   4'd1,   //完成存储和计算
    input2      =   4'd2,   //完成存储和计算 
    show        =   4'd3,    //负责显示，计算在input中完成
    load      =   4'd4,    //继续显示部分
    stack_pro   =   4'd5
;
//状态机参量
reg [3:0] state_n;
reg  [3:0] state_c;
wire idle_input1 ;

wire input1_input2;
wire input1_show;   //第一次就按等号的情况 
wire input1_idle;

wire input2_show;
wire input2_input2;
wire input2_idle;
wire input2_load;
wire input2_stack_pro;

wire stack_pro_load;
reg flag_stack_pro_cal; //为1计算为0不算

reg flag_toinput2;
reg flag_toshow;
wire load_input2;
wire load_show;
wire load_stack_pro;

wire show_input2;
wire show_idle;



//输入参量，已包含符号位，栈
reg [8:0] data0;
reg [8:0] data1;
reg [3:0] op_data_loadtem;

reg [3:0] op_data[7:0];
reg [16:0] dat_tem[7:0];
reg [7:0]top_dat;
reg [7:0]top_op;
//键盘参量
reg [7:0] key_data2;
reg [7:0] key_data;
reg [2:0] key_op;


/*零、定义接口模块*/

/**/reg [15:0]data0_modu_add;
reg [15:0]data1_modu_add;
wire [15:0]dataout_modu_add;
wire CO_modu_add;
//加法块
adder_16  adder_16_inst (
    .A(data0_modu_add),
    .B(data1_modu_add),
    .CI(0),
    .S(dataout_modu_add),
    .CO(CO_modu_add)
  );
/*adder_8bit  adder_8bit_inst (
    .CI(0),
    .A(data0_modu_add),
    .B(data1_modu_add),
    .S(dataout_modu_add)
);*/

//乘法块
reg [16:0]data0_modu_mul;
reg [16:0]data1_modu_mul;
wire [17:0]dataout_modu_mul;
Mult_8bit_Pipeline2 # (
    .size(17)
  )
  Mult_8bit_Pipeline2_inst (
    .clk(clk),
    .rst_n(rst_n),
    .a(data0_modu_mul),
    .b(data1_modu_mul),
    .mul_out(dataout_modu_mul)
  );

///除法块 
reg [7:0]data0_modu_div;
reg [7:0]data1_modu_div;
wire [7:0]dataout_modu_div;

Div_8bit_Pipeline # (
    .size_a(8'd8),
    .size_b(8'd8)
  )
  Div_8bit_Pipeline_inst (
    .clk(clk),
    .rst_n(rst_n),
    .a(data0_modu_div),
    .b(data1_modu_div),
    .shang(dataout_modu_div)
  );

/*一 先是按键读取*/
//flag为1时说明有数据输入，此时才读数据

reg flag;
reg flag_dat;   //挖到数字键时为1
reg flag_op;
reg [7:0] pre_keycode;
wire pressed;

assign pressed = (8'b0000_0000 == keycode) ? 0:1;

//异步时钟
always @(negedge clk or negedge rst_n) begin
    if (!rst_n) begin
        flag <= 0;
        key_data <= 0;
        pre_keycode <= 0;
    end
    else begin
        if(flag)begin   //上一次检测时按下了 
          flag <= 0;
          key_data <= 0;
          pre_keycode <= keycode;
        end
        else  begin
            if (pressed && pre_keycode != keycode)begin
              flag  <= 1;
              key_data <= key_data2;
              pre_keycode <= keycode;
            end
            else begin
              flag <= 0;
              key_data <= 0;
              pre_keycode <= keycode;
            end
        end

    end
end



//译码keycode对应的数字（仅对数字键和符号键有效）

always @(*) begin
    case (keycode)
        8'b1000_1000:begin key_data2 = 1; flag_dat = 1;key_op = 0; flag_op = 0; end
        8'b1000_0100:begin key_data2 = 2; flag_dat = 1;key_op = 0; flag_op = 0; end 
        8'b1000_0010:begin key_data2 = 3;  flag_dat = 1;key_op = 0; flag_op = 0; end

        8'b0100_1000:begin key_data2 = 4;  flag_dat = 1;key_op = 0; flag_op = 0; end
        8'b0100_0100:begin key_data2 = 5;  flag_dat = 1;key_op = 0; flag_op = 0; end
        8'b0100_0010:begin key_data2 = 6;  flag_dat = 1;key_op = 0; flag_op = 0; end
        
        8'b0010_1000:begin key_data2 = 7;  flag_dat = 1;key_op = 0; flag_op = 0; end
        8'b0010_0100:begin key_data2 = 8;  flag_dat = 1;key_op = 0; flag_op = 0; end
        8'b0010_0010:begin key_data2 = 9; flag_dat = 1;key_op = 0; flag_op = 0; end

        8'b0001_0100:begin key_data2 = 0; flag_dat = 1;key_op = 0; flag_op = 0; end

        ADD:         begin key_data2 = 0; flag_dat = 0;key_op = 1; flag_op = 1; end
        REDUCE:      begin key_data2 = 0; flag_dat = 0;key_op = 2; flag_op = 1; end
        MULTIPLIE:   begin key_data2 = 0; flag_dat = 0;key_op = 3; flag_op = 1; end
        DIVIDE:      begin key_data2 = 0; flag_dat = 0;key_op = 4; flag_op = 1; end
        EQUAL:       begin key_data2 = 0; flag_dat = 0;key_op = 7; flag_op = 1; end

        default: begin key_data2 = 0; flag_dat = 0;key_op = 0; flag_op = 0; end
    endcase
end

/*二 状态机*/

//第一段，现态转换
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin   //修改后的复位
        state_c <= idle;
    end
    else begin
        state_c <= state_n;
    end
end

//第二段，转移条件判断
always @(*) begin
    case (state_c)
        idle:
            begin
              if(idle_input1) begin
                state_n = input1;
              end
              else begin
                state_n = state_c;
              end

            end 
        input1:
            begin
              if(input1_input2)begin
                state_n = input2;
              end
              else if (input1_idle) begin
                state_n = idle;
              end
              else if (input1_show) begin
                state_n = show;
              end
              else begin
                state_n = state_c;
              end
            end
        input2:
            begin
                if(input2_idle)begin
                  state_n = idle;
                end
                //else if (input2_show | input2_input2) begin
                else if (input2_load) begin
                    state_n = load; //先进load稳定输出结果再进行下一步操作
                end
                else if (input2_stack_pro) begin
                    state_n = stack_pro;
                end
                else begin
                    state_n = state_c;
                end
            end
        stack_pro:
            begin
                if(stack_pro_load)begin
                  state_n = load;
                end
                else begin
                  state_n = state_c;
                end
            end
        load:
            begin
              if(load_input2) begin
                state_n = input2;
              end
              else if (load_show) begin
                state_n = show;
              end
              else if (load_stack_pro) begin
                state_n = stack_pro;
              end
              else begin
                state_n = state_c;
              end
            end
        show:
            begin
              if (show_idle) begin
                state_n = idle;
              end
              else if (show_input2) begin
                state_n = input2;
              end
              else begin
                state_n = state_c;
              end
            end
            default:state_n = idle; 
    endcase
end

//第三段，转移条件设定
reg [31:0] cnt_load;
reg flag_input2_dat;  //扩展四输入两个负数用。为0说明还没有输入过数字，此时的符号键是无效的

//assign  idle_input1     = (state_c == idle   && flag) && flag_dat;     //当按下数字键时才发生转变 
assign  idle_input1      = (state_c == idle   && flag) && (flag_dat || (flag_op && keycode == REDUCE));     //当按下数字键或者减号时时才发生转变 

assign  input1_input2    = (state_c == input1 && flag) && flag_op;   //当按下符号键时才发生转变
assign  input1_show      = (state_c == input1 && flag) && keycode == EQUAL;     //当按下=时才发生转变
assign  input1_idle      = (state_c == input1 && flag) && keycode == CLEAR;     //当按下清零键时才发生转变

assign  input2_show      = (state_c == input2 && flag) && keycode == EQUAL && flag_input2_dat;     //当按下=键时才发生转变
assign  input2_input2    = (state_c == input2 && flag) && flag_op && keycode != EQUAL && flag_input2_dat ;   //当按下非=符号键时才发生转变
assign  input2_idle      = (state_c == input2 && flag) && keycode == CLEAR;     //当按下清零键时或者出现除以0情况要强制跳转(flag_wrong)时才发生转变

assign  input2_load      = (state_c == input2 && flag) && (input2_input2 | input2_show) && (!flag_stack); 
assign  input2_stack_pro = (state_c == input2 && flag) && ((keycode == EQUAL || flag_op && keycode != EQUAL) && flag_input2_dat) && (flag_stack);

assign stack_pro_load    = state_c == stack_pro ;

assign  load_input2      = (cnt_load >= 10)            && flag_toinput2;
assign  load_show        = (cnt_load >= 10)            && flag_toshow && (1 == top_dat);
assign  load_stack_pro   = (cnt_load >= 10)            && flag_toshow && (1 != top_dat);

assign  show_input2      = (state_c == show   && flag) && flag_op && keycode != EQUAL;   //当按下非=符号键时才发生转变
assign  show_idle        = (state_c == show   && flag) && keycode == CLEAR;        //按下清零键时发生转变

//第四段,根据各个状态输出用 由于检测到按键时立即转移了所以这里应该就不用判断了直接加就好
//这里同时控制data1,op_data,data2,dataout,opout五个变量，有bug再说吧，就按前面那个顺序来控制
//注意清零和保持，已赋值的保持，未赋值的清零
reg flag_idle_clear;    //idle时显示清零用
reg [16:0] data0_tem;
reg [16:0] data1_tem;
reg [16:0] show_tem;    

reg [16:0] dat_load_1;
reg [8:0]  dat_load_2;
reg [3:0]  op_load;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        data0 <= 0;
        data1 <= 0;
        dataout <= 0;
        show_tem <= 0;
        //dat_tem <= 0;
        //op_data <= 4'b0;
        reset_stack();
        flag_fushu <= 0;
        flag_input2_dat <= 0;
        dat_load_1 <= 0;
        dat_load_2 <= 0;
         op_load <= 0;
         flag_stack_pro_cal <= 0;
    end
    else begin
      case (state_c)    //状态机要根据现态state_c来判断 ,其余状态保持
        idle : begin    //空闲状态应该只在开始和清零有，这会的空闲状态只显示0并且全部清零
            data0 <= (idle_input1) ?  key_data : data0; //要转至下一状态时存入此刻按下的数
            //op_data <= 4'b0;
            //dat_tem <= 0;
            data1 <= 0;
            dataout <= 0;
            show_tem <= 0;
            reset_stack();
            flag_fushu <= (idle_input1 && keycode == REDUCE) ?  1 : 0;
            flag_stack_pro_cal <= 0;
        end 
        input1 : begin  //input1状态下只有data1有变化
            data0 <= (flag_dat && flag) ? data0*10 + key_data : data0 ;
            dataout <= (input1_idle) ?  0 : data0 ; //显示实时输入
            op_data[0] <= (input1_input2) ? key_op : op_data[0];
            top_op <= (input1_input2) ? 1 : 0;
            //op_data <= (input1_input2) ? key_op : op_data;
            flag_fushu <= flag_fushu ;
            if(input1_input2) begin  //状态转换了，记好存入的数
                data0_tem <=(flag_fushu)? (~data0+1): data0; //状态要转移了，这个数输入完成了就保存
                //dat_tem <= data0; 
                dat_tem[0] <=(flag_fushu)? (~data0+1): data0;
                top_dat = 1;
                //push_dat((flag_fushu)? (~data0+1): data0);
                flag_fushu <= 0 ;
                flag_input2_dat <= 0;
              end
            else if (input1_show) begin
                data0_tem <= (flag_fushu)? (~data0+1): data0; //状态要转移了，这个数输入完成了就保存
                //dat_tem <= data0;   //要输出显示的数据先暂存在这里，表明已完成计算
                dat_tem[0] <= (flag_fushu)? (~data0+1): data0;
                top_dat = 1;
                //push_dat((flag_fushu)? (~data0+1): data0);
                flag_fushu <= 0 ;
            end
        end
        input2 : begin  //input1状态下只有data1有变化
            if(!flag_input2_dat && ( flag && flag_op && keycode == REDUCE))begin  //此时按了负数键
              flag_fushu <= ~flag_fushu;
            end
            if(flag && flag_dat)begin
              flag_input2_dat <= 1;
            end
            flag_toinput2 <= 0;
            //task_dataout_set(.dat_tem(dat_tem), .data1(data1), .op_data(op_data), .show_tem(show_tem));
            //task_dataout_set(.dat_tem(dat_tem), .data1((flag_fushu)? (~data1+1): data1), .op_data(op_data), .show_tem(show_tem));
            data1 <= (flag_dat && flag) ? data1*10 + key_data : data1; ///改进过后只要有数就读 
            dataout <= (input2_idle) ?  0 : data1 ; //显示实时输入
            if(input2_show) begin   //这里的三个操作好像是相同的
                data1 <= (flag_fushu)? (~data1+1): data1;
                flag_toshow = 1;
                op_data_loadtem <= key_op;
                cnt_load <= 0;
                flag_input2_dat <= 0;
                flag_fushu <= 0 ;

                dat_load_1 <= dat_tem[0];
                dat_load_2 <= data1;
                op_load <= op_data[0];
            end
            else if (input2_input2) begin
                data1 <= (flag_fushu)? (~data1+1): data1;
                flag_toinput2 <= 1;
                op_data_loadtem <= key_op;
                cnt_load <= 0;
                flag_input2_dat <= 0;
                flag_fushu <= 0 ;

                dat_load_1 <= dat_tem[0];
                dat_load_2 <= data1;
                op_load <= op_data[0];
            end
            else if (input2_stack_pro) begin

                data1 <= (flag_fushu)? (~data1+1): data1;
                flag_toshow = 1;
                op_data_loadtem <= key_op;
                cnt_load <= 0;
                flag_input2_dat <= 0;
                flag_fushu <= 0 ;

            end
        end 
        stack_pro : begin
          if(flag_toinput2)begin  //完成入栈操作即可
              if(op_data[top_op - 1]>2 || (0 < op_data_loadtem && op_data_loadtem<= 2) )begin
                //此时要进行计算
                dat_load_1 <= dat_tem[top_dat - 1];
                dat_load_2 <= data1;
                op_load <= op_data[top_op - 1] ;
                flag_stack_pro_cal <= 1;
              end
              else begin //不计算只入栈
                push_dat(data1);
                push_op(op_data_loadtem);
                flag_stack_pro_cal <= 0;
              end
          end
          else if (flag_toshow) begin //要完成清栈操作，top为1时不计算，直接进入 
                dat_load_1 <= dat_tem[top_dat - 1];
                dat_load_2 <= data1;
                op_load <= op_data[top_op - 2] ;
                flag_stack_pro_cal <= 1;
          end
        end
        load : begin
            //保持dat_tem和data1不变，结束时才清零
          cnt_load = (cnt_load >=10) ? cnt_load :cnt_load + 1;
          if(flag_stack)begin
            if(flag_stack_pro_cal)begin //计算并入栈
                if(flag_toinput2)begin
                    task_dataout_set(.dat_tem(dat_load_1), .data1(dat_load_2), .op_data(op_load), .show_tem(show_tem));
                    if(cnt_load >=10) begin //完成计算入栈
                      dat_tem[top_dat -1 ] = show_tem;
                      op_data[top_op - 1]  = op_data_loadtem;
                      if(load_show | load_input2)begin  //此时的输出才是稳定输出
                        
                        data1 <= 0;
                        
                      end
                    end   
                end
                else begin
                    task_dataout_set(.dat_tem(dat_load_1), .data1(dat_load_2), .op_data(op_load), .show_tem(show_tem));
                    if(cnt_load >=10) begin //完成计算入栈
                      dat_tem[top_dat -2 ] = show_tem;
                      top_dat = top_dat - 1;
                      op_data[top_op - 1]  = 0;
                      top_op = top_op - 1;
                      if(load_show | load_input2)begin  //此时的输出才是稳定输出
                   
                        data1 <= 0;
                       
                    end
                    end  
                end
                                         
            end
          end
          else begin
            task_dataout_set(.dat_tem(dat_load_1), .data1(dat_load_2), .op_data(op_load), .show_tem(show_tem));
            
            if(load_show | load_input2)begin  //此时的输出才是稳定输出
                dat_tem[0] <= show_tem;
                data1 <= 0;
                op_data[0] <= op_data_loadtem;
            end
          end
            
        end
        show : begin
            flag_toinput2 <= 0;
            dataout <= show_tem;
            if(show_input2) begin //要继续输入了，保存输入的符号,结果存入dat_tem
                data1 <= 0;
                op_data[0] <= key_op;
                dat_tem[0] <= show_tem;
            end
        end
        default: ;
      endcase
    end
end


task task_dataout_set(
  input   [16:0]  dat_tem,
  input   [8:0]   data1,
  input   [3:0]   op_data,
  output  [16:0] show_tem
);
begin
    case (op_data)  //符号位判断
        3'd0: begin //空闲
          show_tem = 0;
        end
        3'd1: begin //加法
            data0_modu_add = dat_tem[15:0];
            //data1_modu_add = (data1[8]) ? ({8'h0,~data1[7:0]}) + 1 : {8'hFF,~data1[7:0]} + 1;
            data1_modu_add = (data1[8]) ? ({8'hFF,data1[7:0]})  : {8'h0,data1[7:0]} ;
            //data1_modu_add = {8'b0,data1[7:0]};
            //show_tem[15:0] =  dataout_modu_add;
            //show_tem[16] = dataout_modu_add[15];
            show_tem <= {dataout_modu_add[15],dataout_modu_add};
            //show_tem[15:0] = (CO_modu_add ^ dat_tem[16]) ? ~dataout_modu_add+1 : dataout_modu_add;
            
        end
        3'd2: begin //减法
            data0_modu_add = dat_tem[15:0];
            //data1_modu_add = {8'b0,data1[7:0]};
            data1_modu_add = (data1[8]) ? ({8'h0,~data1[7:0]}) + 1 : {8'hFF,~data1[7:0]} + 1;
            //show_tem[15:0] =  dataout_modu_add;
            //show_tem[16] = dataout_modu_add[15];
            show_tem <= {dataout_modu_add[15],dataout_modu_add};
            //show_tem[16] = !CO_modu_add && dat_tem[16];
            //show_tem[15:0] = (CO_modu_add ^ dat_tem[16]) ? ~dataout_modu_add+1 : dataout_modu_add;
            
        end
        3'd3: begin //乘法
            data0_modu_mul = dat_tem;
            //data1_modu_mul = data1;
            //data1_modu_add = (data1[8]) ? ({8'h0,data1[7:0]})  : {8'hFF,data1[7:0]} ;
            data1_modu_mul = (data1[8]) ? ({8'hFF,data1[7:0]})  : {8'h0,data1[7:0]} ;
            show_tem <= dataout_modu_mul;
        end
        3'd4: begin //除法
            //先分类，分四种类，正/正，负/正（商+1转负），正/负（商转负），负/负（商+1）
            
            //全部转正输入  
            data0_modu_div = (dat_tem[16]) ? ~dat_tem+1 : dat_tem;
            data1_modu_div = (data1[8]) ? ~data1+1 : data1;

            //根据情况输出
            case ({dat_tem[16],data1[8]})
              2'b00:begin // 正/正
                show_tem <=  dataout_modu_div;
              end 
              2'b01:begin // 正/负（商转负）
                show_tem <=  ~dataout_modu_div + 1;
              end
              2'b10:begin // 负/正（商+1）
                show_tem <=  ~(dataout_modu_div + 1)+ 1;
              end
              2'b11:begin // 负/负（商+1转负）
                show_tem <=   dataout_modu_div + 1;
              end  
              default: show_tem <= 0;
            endcase

        end
        3'd7: begin //等于
          show_tem =  dat_tem;
        end
        default: show_tem =  5; //随便写的一个数
    endcase
end

endtask

task push_dat(
  input [16:0] dat
);
  begin
    dat_tem[top_dat] <= dat;
    top_dat <= top_dat + 1;
  end

endtask

task push_op(
  input [2:0] op
);
  begin
    op_data[top_op] <= op;
    top_op <= top_op + 1;
  end
endtask

task reset_stack();
integer i;
begin
  for (i = 0; i < 8; i = i + 1) begin
    op_data[i] <= 0;
    dat_tem[i] <= 0;
  end
  top_dat <= 0;
  top_op <= 0;
end

endtask
endmodule
