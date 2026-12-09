module wb_grey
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
output  reg[7:0]g_out,
output  [7:0]b_out
    );
  localparam picture_SIZE=H_SIZE*V_SIZE;  
  wire start;
  reg [15:0]coeff_r,coeff_b;
  reg [23:0]data_r,data_b;
reg [20:0]pixel_counter; 
wire [7:0]avg_r,avg_b;
  
reg [28:0]sum_r,sum_g,sum_b;  

assign avg_r=sum_r>>21;//1920*1080=1024*2025近似看成1024*2048   2^^10*2^^11
assign avg_b=sum_b>>21;//1920*1080=1024*2025近似看成1024*2048  

wire [15:0]max_avg_rgb;
assign max_avg_rgb=sum_g>>13;  
    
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
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
end
else if(rgb_en)
begin
sum_r<=sum_r+r_in;
sum_g<=sum_g+g_in; 
sum_b<=sum_b+b_in;
end

assign start=pixel_counter==picture_SIZE-1&&rgb_en;wire done;wire [15:0]result_r,result_b;

divide_wb divide_r(
  .clk(clk),
  .denominator(avg_r),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(start),
  .done(done),
  .quotient(result_r),
  .remainder()
  );

  
divide_wb divide_b(
  .clk(clk),
  .denominator(avg_b),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(start),
  .done(),
  .quotient(result_b),
  .remainder()
  ); 
  
always@(posedge clk or negedge rstn)
if(!rstn)
begin
coeff_r<=16'h0100;
coeff_b<=16'h0100; 
end 
else if(done)  
begin
coeff_r<=result_r;
coeff_b<=result_b; 
end

always@(posedge clk)
begin
data_r<=coeff_r*r_in;
data_b<=coeff_b*b_in;
g_out<=g_in;
end


assign r_out=(data_r[23:16]==0)?data_r[15:8]:8'hff;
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


endmodule
