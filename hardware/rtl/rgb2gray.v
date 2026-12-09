`timescale 1ns / 1ps
//最大值法，平均值法，加权平均法
//编号 max_RGB average_value  weighted_mean
module rgb2gray#(
parameter method="max_RGB"        //max_RGB average_value  weighted_mean
)(
input clk,
input rstn,
input [23:0]rgb888,
input rgb_en,
output reg[7:0]gray,
output reg gray_en                
);
generate
  if (method == "max_RGB") begin: method_max
//取最大值 
always@(posedge clk or negedge rstn)
if(!rstn)
begin 
gray<=8'd0;
gray_en<=1'd0;
end
else if(rgb_en)
begin
gray<=max(rgb888[23:16],rgb888[15:8],rgb888[7:0]);
gray_en<=1;
end
else  gray_en<=0;
 
function [7:0]max;
input [7:0]a,b,c;
begin
if(a>b&&a>c)
max=a;
else if(b>c)
max=b;
else max=c;
end
endfunction
   

//结束
end

else if (method == "average_value") begin: method_average
//取平均值  GRAY = (R+B+G)/3=��(R+B+G)*85��>>8

wire[9:0] sum = rgb888[23:16]+rgb888[15:8]+rgb888[7:0];
wire [15:0]gray_w=(sum << 6)+(sum << 4)+(sum << 2)+ sum;

always@(posedge clk or negedge rstn)
if(!rstn)
begin 
gray<=8'd0;
gray_en<=1'd0;
end
else if(rgb_en)
begin
gray<=gray_w>>8;
gray_en<=1;
end
else  gray_en<=0;
//结束
end

else if (method == "weighted_mean") begin: method_weighted
//加权平均   Gray = R*0.299+G*0.587+B*0.114=(R*77 + G*150 + B*29) >>8  
wire [15:0]red_x77=(rgb888[23:16]  << 6) + (rgb888[23:16]  << 3) + (rgb888[23:16]  << 2)+rgb888[23:16];
wire [15:0]green_x150 = (rgb888[15:8]<< 7) + (rgb888[15:8]<< 4) + (rgb888[15:8]<< 2) + (rgb888[15:8]<<1);
wire [15:0]blue_x29   = (rgb888[7:0] << 4) + (rgb888[7:0] << 3) + (rgb888[7:0] << 2)+rgb888[7:0];
//结束
wire [15:0]sum_rgb=red_x77+green_x150+blue_x29;

always@(posedge clk)
if(rgb_en)
begin
gray<=sum_rgb>>8;
end

always@(posedge clk)
gray_en<=rgb_en;
//结束
end
endgenerate

endmodule
