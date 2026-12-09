module wb_white               //白色块算法   灰度世界均值改成最大值   //实测效果不行
#(parameter H_SIZE=1920,
  parameter V_SIZE=1080
)(
input clk,
input rstn, 
input rgb_en,
input [7:0]r_in,
input [7:0]g_in,
input [7:0]b_in,
output  reg RGB_en,
output  [7:0]r_out,
output  [7:0]g_out,
output  [7:0]b_out
    );
localparam picture_SIZE=H_SIZE*V_SIZE;  
reg [20:0]pixel_counter; 
wire [15:0]max_max_rgb;assign max_max_rgb=(max(max_R,max_G,max_B)<<8);
reg [7:0]max_R,max_G,max_B;
reg [23:0]data_r,data_g,data_b;
wire start;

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
max_R<=8'd0;
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
max_R<=8'd0; 
end
else if(rgb_en)
begin
if(max_R<r_in)  max_R<=r_in;
end

always@(posedge clk or negedge rstn)
if(!rstn)    
begin
max_G<=8'd0;
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
max_G<=8'd0; 
end
else if(rgb_en)
begin
if(max_G<g_in)  max_G<=g_in;
end

always@(posedge clk or negedge rstn)
if(!rstn)    
begin
max_B<=8'd0;
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
max_B<=8'd0; 
end
else if(rgb_en)
begin
if(max_B<b_in)  max_B<=b_in;
end




assign start=pixel_counter==picture_SIZE-1&&rgb_en;wire done;wire [15:0]result_r,result_g,result_b;
reg [15:0]coeff_r,coeff_g,coeff_b;

divide_wb divide_r(
  .clk(clk),
  .denominator(max_R),
  .numerator(max_max_rgb),
  .rst(!rstn),
  .start(start),
  .done(done),
  .quotient(result_r),
  .remainder()
  );
divide_wb divide_g(
  .clk(clk),
  .denominator(max_G),
  .numerator(max_max_rgb),
  .rst(!rstn),
  .start(start),
  .done(),
  .quotient(result_g),
  .remainder()
  );
  
divide_wb divide_b(
  .clk(clk),
  .denominator(max_B),
  .numerator(max_max_rgb),
  .rst(!rstn),
  .start(start),
  .done(),
  .quotient(result_b),
  .remainder()
  );

always@(posedge clk or negedge rstn)
if(!rstn)
begin
coeff_r<=16'h01FF;
coeff_g<=16'h0100;
coeff_b<=16'h01FF; 
end 
else if(done)  
begin
coeff_r<=result_r;
coeff_g<=result_g;
coeff_b<=result_b; 
end

always@(posedge clk)
begin
data_r<=coeff_r*r_in;
data_g<=coeff_g*g_in;
data_b<=coeff_b*b_in;
end


assign r_out=(data_r[23:16]==0)?data_r[15:8]:8'hff;
assign g_out=(data_g[23:16]==0)?data_g[15:8]:8'hff;
assign b_out=(data_b[23:16]==0)?data_b[15:8]:8'hff;



always@(posedge clk or negedge rstn)
if(!rstn)
begin 
RGB_en<=0;
end
else 
begin
RGB_en<=rgb_en;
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
