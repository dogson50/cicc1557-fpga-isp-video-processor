`timescale 1ns / 1ps
module data_fliter#(                 //除去低字节
parameter DATA_WIDTH=8
)
(
input clk,
input rstn,
input [DATA_WIDTH-1:0]data_in,
input data_in_en,
output reg [DATA_WIDTH-1:0]data_out,
output reg data_out_en
);
localparam idle=0;
localparam reflash=1;
reg counter;reg state;
always@(posedge clk or negedge rstn)
if(!rstn)
counter<=0;
else if(data_in_en)
counter<=!counter;

always@(posedge clk or negedge rstn)
if(!rstn)
begin
state<=1'd0;
data_out_en<=1'b0;
end
else case(state)
idle:
begin
if(data_in_en&&counter==0)
begin 
data_out_en<=1'b1;
data_out<=data_in;
state<=reflash;
end
end
reflash:
begin
state<=idle;
data_out_en<=1'b0;
end
endcase

endmodule
