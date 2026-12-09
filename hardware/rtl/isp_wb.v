`timescale 1ns / 1ps
//developed by xj
//while balance compute module
//use rgb[23:0]
module isp_wb                   
#(parameter H_SIZE=1920,
  parameter V_SIZE=1080,
  parameter picture_SIZE=H_SIZE*V_SIZE

)(
input clk,
input rstn, 
input rgb_en,
input [7:0]r_in,
input [7:0]g_in,
input [7:0]b_in,
output  reg RGB_en,
output  reg[7:0]r_out,
output  reg[7:0]g_out,
output  reg[7:0]b_out
    );
 reg [15:0]coeff_r,coeff_g,coeff_b;

reg [20:0]pixel_counter;  
reg [28:0]sum_r,sum_g,sum_b;
wire [15:0]max_avg_rgb;
wire [7:0]avg_r,avg_g,avg_b;
reg [23:0]data_r,data_g,data_b;

assign avg_r=sum_r>>21;//1920*1080=1024*2025近似看成1024*2048   2^^10*2^^11
assign avg_g=sum_g>>21;//1920*1080=1024*2025近似看成1024*2048
assign avg_b=sum_b>>21;//1920*1080=1024*2025近似看成1024*2048
assign max_avg_rgb=(max(avg_r,avg_g,avg_b)<<8);    
         
always@(posedge clk or negedge rstn)
if(!rstn)    
pixel_counter<=0;
else if(pixel_counter==picture_SIZE-1&&rgb_en)  
pixel_counter<=0;
else if(rgb_en) 
pixel_counter<=pixel_counter+1;

always@(posedge clk or negedge rstn)
if(!rstn)    
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
coeff_r<=16'h0100;
coeff_g<=16'h0100;
coeff_b<=16'h0100;
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
coeff_r<=(max_avg_rgb)/avg_r;
coeff_g<=(max_avg_rgb)/avg_g;
coeff_b<=(max_avg_rgb)/avg_b;
end
else if(rgb_en)
begin
sum_r<=sum_r+r_in;
sum_g<=sum_g+g_in; 
sum_b<=sum_b+b_in;
end


always@(posedge clk)
begin 
if(rgb_en)
data_r<=r_in*16'h0100;
data_g<=g_in*16'h0100;
data_b<=b_in*16'h0100;
end

always@(posedge clk)
begin
r_out<=(data_r[23:16]==0)?data_r[15:8]:8'hff;
g_out<=(data_g[23:16]==0)?data_g[15:8]:8'hff;
b_out<=(data_b[23:16]==0)?data_b[15:8]:8'hff;
end

reg reg1_en,reg2_en;
always@(posedge clk or negedge rstn)
if(!rstn)
begin 
reg1_en<=0;
reg2_en<=0;
RGB_en<=0;
end
else 
begin
reg1_en<=rgb_en;
reg2_en<=reg1_en;
RGB_en<=reg1_en;
end

function [7:0]max;         //寻找最大值的函数
input [7:0]a,b,c;
begin
if(a>b&&a>c)
max=a;
else if(b>c)
max=b;
else 
max=c;
end
endfunction
endmodule


