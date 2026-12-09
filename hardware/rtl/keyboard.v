`timescale 1ns / 1ps
module keyboard#(
parameter fliter_time=20'd1000_000   //20ms
)(
input clk,
input rstn,
input IRQ_RESET,
input [3:0]row,
output reg [3:0]col,
output reg key_flag,
input cint,
input nec_done,
output [31:0]IRQ,
output reg [3:0]key
    );
localparam idle=3'd0;         //扫描是否按下    
localparam press_fliter=3'd1; //按下消抖
localparam read_row=3'd2;   //确定按下，但是还不知道哪里按下，开始扫描按下位置
localparam scan_col=3'd3;    //确定按下位置
localparam result_find=3'd4;     //返回结果
localparam wait_r=3'd5;          //松开滤波等待态
localparam release_fliter=3'd6;  //松开滤波


reg [2:0]state;reg [19:0]counter;reg [1:0]row_state;reg [1:0]col_state;
assign reach20ms=(counter==fliter_time-1);
assign row_ready=(row==4'b0111||row==4'b1011||row==4'b1101||row==4'b1110);
always@(posedge clk or negedge rstn)
if(!rstn)
begin
state<=idle;col<=4'b0000;
end
else case(state)
idle:
  begin
  col<=4'b0000;counter<=20'd0;key_flag<=1'd0;
  if(row_ready)
  state<=press_fliter;
  end
press_fliter:
  begin
  counter<=counter+1;
  if(!row_ready)
  state<=idle;
  else if(reach20ms)
  state<=read_row;
  end
read_row:
  begin
  case(row)
  4'b0111:begin   row_state<=2'd0;state<=scan_col;col<=4'b0111;           end
  4'b1011:begin   row_state<=2'd1;state<=scan_col;col<=4'b0111;           end
  4'b1101:begin   row_state<=2'd2;state<=scan_col;col<=4'b0111;           end
  4'b1110:begin   row_state<=2'd3;state<=scan_col;col<=4'b0111;           end
  endcase
  end

scan_col:
  begin
  col<={1'b1,col[3:1]};
  if(row_ready)
    begin
    case(col)
    4'b0111:begin  col_state<=2'd0;  state<=result_find;     end
    4'b1011:begin  col_state<=2'd1;  state<=result_find;     end
    4'b1101:begin  col_state<=2'd2;  state<=result_find;     end
    4'b1110:begin  col_state<=2'd3;  state<=result_find;     end
    endcase
    end
  end

result_find:
   begin
   key_flag<=1'd1;state<=wait_r;col<=4'b0000;  
   end
   
wait_r:
   begin
   counter<=20'd0;key_flag<=1'd0;
   if(!row_ready)
  state<=release_fliter;
   end
release_fliter:
  begin
  counter<=counter+1;
  if(row_ready)
  state<=wait_r;
  else if(reach20ms)
  begin state<=idle;  end
  end
endcase

reg [2:0]interrupt;

always@(posedge clk or negedge rstn)
if(!rstn)
key<=0;
else if(key_flag)
key<={col_state,row_state};


always@(posedge clk or negedge rstn)
if(!rstn)
interrupt<=3'd0;
else if(IRQ_RESET)
interrupt<=3'd0;
else if(cint)
interrupt<=3'b100;
else if(nec_done)
interrupt<=3'b010;
else if(key_flag)
interrupt<=3'b001;



assign IRQ={29'd0,interrupt};
endmodule
