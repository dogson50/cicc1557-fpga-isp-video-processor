module wb_retinex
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
reg [20:0]pixel_counter; 
wire [7:0]avg_r,avg_b;wire [15:0]avg_r2,avg_b2;
  
reg [28:0]sum_r,sum_g,sum_b; reg [36:0]sum_r2,sum_g2,sum_b2;

assign avg_r=sum_r>>21;
assign avg_b=sum_b>>21;

assign avg_r2=sum_r2>>21;
assign avg_b2=sum_b2>>21;


wire [15:0]avg_g=sum_g>>13;
wire [23:0]avg_g2=sum_g2>>13;
reg [7:0]max_R,max_G,max_B;  

reg [23:0]A1_r,B1_r; wire [23:0]sub_A1_B1_r=abs_a_b(A1_r,B1_r); 
reg [23:0]C1_r,D1_r; wire [23:0]sub_C1_D1_r=abs_a_b(C1_r,D1_r);
reg [15:0]reg_avg_g;reg [15:0]reg_avg_r2,reg_avg_b2;reg [7:0]reg_avg_r,reg_avg_b;
reg [15:0]E1_r;wire [15:0]F1_r=reg_avg_g-E1_r; 
reg start1;reg start2;


reg [23:0]A2_b,B2_b; wire [23:0]sub_A2_B2_b=abs_a_b(A2_b,B2_b); 
reg [23:0]C2_b,D2_b; wire [23:0]sub_C2_D2_b=abs_a_b(C2_b,D2_b);
reg [15:0]E2_b;wire [15:0]F2_b=reg_avg_g-E2_b; 

always@(posedge clk or negedge rstn)
if(!rstn)
start1<=0;
else start1<=pixel_counter==picture_SIZE-1&&rgb_en;
//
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
sum_r2<=37'd0;
sum_g2<=37'd0;
sum_b2<=37'd0;
max_R<=8'd0;
max_G<=8'd0;
max_B<=8'd0;
A1_r<=24'd0;
B1_r<=24'd0;
C1_r<=24'd0;
D1_r<=24'd0;
A2_b<=24'd0;
B2_b<=24'd0;
C2_b<=24'd0;
D2_b<=24'd0;
reg_avg_g<=16'd0;
reg_avg_r2<=16'd0;
reg_avg_b2<=16'd0;
reg_avg_r<=8'd0;
reg_avg_b<=8'd0;
end
else if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
sum_r2<=37'd0;
sum_g2<=37'd0;
sum_b2<=37'd0;
max_R<=8'd0;
max_G<=8'd0;
max_B<=8'd0;
A1_r<=max_R*avg_g;             //r m1分子
B1_r<=(max_G<<8)*avg_r;
C1_r<=avg_r2*max_R;
D1_r<=avg_r*max_R*max_R;
A2_b<=max_B*avg_g;
B2_b<=(max_G<<8)*avg_b;
C2_b<=avg_b2*max_B;
D2_b<=avg_b*max_B*max_B;
reg_avg_g<=avg_g;
reg_avg_r2<=avg_r2;
reg_avg_b2<=avg_b2;
reg_avg_r<=avg_r;
reg_avg_b<=avg_b;
end
else if(rgb_en)
begin
sum_r<=sum_r+r_in;
sum_g<=sum_g+g_in; 
sum_b<=sum_b+b_in;
sum_r2<=sum_r2+r_in*r_in;
sum_g2<=sum_g2+g_in*g_in;
sum_b2<=sum_b2+b_in*b_in;
if(max_R<r_in)  max_R<=r_in;
if(max_G<g_in)  max_G<=g_in;
if(max_B<b_in)  max_B<=b_in;
end


wire done1;wire [23:0]result_1_R;wire done2;wire [15:0]result_2_R;
divider_24_24 u_divider_24_24_R1
  (
  .clk(clk),
  .denominator(sub_C1_D1_r),
  .numerator(sub_A1_B1_r),
  .rst(!rstn),
  .start(start1),
  .done(done1),
  .quotient(result_1_R),
  .remainder()
  );
  reg [23:0]m_r;reg [15:0]n_r;

always@(posedge clk or negedge rstn)
if(!rstn)     
m_r<=24'd0;
else if(done1)
m_r<=result_1_R;

always@(posedge clk or negedge rstn)
if(!rstn)     
E1_r<=16'd0;
else if(done1)
E1_r<=result_1_R*reg_avg_r2;
 
divider_16_8 u_divider_16_8_R1
  (
  .clk(clk),
  .denominator(reg_avg_r),
  .numerator(F1_r),
  .rst(!rstn),
  .start(done1),
  .done(done2),
  .quotient(result_2_R),
  .remainder()
  );
 
always@(posedge clk or negedge rstn)
if(!rstn)     
n_r<=24'd0;
else if(done2)
n_r<=result_2_R; 
 
reg [23:0]data_r;
always@(posedge clk or negedge rstn)
if(!rstn)   
data_r<=0;
else if(rgb_en)
data_r<=m_r*r_in*r_in+n_r*r_in;




wire [23:0]result_1_B;wire [15:0]result_2_B;
divider_24_24 u_divider_24_24_B1
  (
  .clk(clk),
  .denominator(sub_C2_D2_b),
  .numerator(sub_A2_B2_b),
  .rst(!rstn),
  .start(start1),
  .done(),
  .quotient(result_1_B),
  .remainder()
  );
  reg [23:0]m_b;reg [15:0]n_b;

always@(posedge clk or negedge rstn)
if(!rstn)     
m_b<=24'd0;
else if(done1)
m_b<=result_1_B;

always@(posedge clk or negedge rstn)
if(!rstn)     
E2_b<=16'd0;
else if(done1)
E2_b<=result_1_B*reg_avg_b2;
 
divider_16_8 u_divider_16_8_B1
  (
  .clk(clk),
  .denominator(reg_avg_b),
  .numerator(F2_b),
  .rst(!rstn),
  .start(done1),
  .done(),
  .quotient(result_2_B),
  .remainder()
  );
 
always@(posedge clk or negedge rstn)
if(!rstn)     
n_b<=24'd0;
else if(done2)
n_b<=result_2_B; 
 
reg [23:0]data_b;
always@(posedge clk or negedge rstn)
if(!rstn)   
data_b<=0;
else if(rgb_en)
data_b<=m_b*b_in*b_in+n_b*b_in;

always@(posedge clk or negedge rstn)
if(!rstn)   
g_out<=0;
else if(rgb_en)
g_out<=g_in;


always@(posedge clk or negedge rstn)
if(!rstn)   
RGB_en<=0;
else 
RGB_en<=rgb_en;

assign r_out=(data_r[23:16]==0)?data_r[15:8]:8'hff;
assign b_out=(data_b[23:16]==0)?data_b[15:8]:8'hff;

function [23:0]abs_a_b;
input [23:0]a,b;
begin
if(a>b)
abs_a_b=a-b;
else
abs_a_b=b-a;
end
endfunction

endmodule
