module wb_reflector
#(parameter H_SIZE=1920,
  parameter V_SIZE=1080
)(
input clk,
input rstn,
input rgb565_en, 
input rgb888_en,
input [7:0]r_in,
input [7:0]g_in,
input [7:0]b_in,
output  reg RGB_en,
output  reg[7:0]r_out,
output  reg[7:0]g_out,
output  reg[7:0]b_out,
input [7:0]Y_max,
input [7:0]Y_min,
input [7:0]Cb_threshold_max,
input [7:0]Cr_threshold_max,
input [8:0]CrplusCb_max,
input [7:0]Y_Cb_Cr_min
    );
 

  
wire [7:0]Y;wire signed[7:0]Cb,Cr; wire signed[8:0]CbplusCr=Cb+Cr;
wire [7:0]abs_Cb=(Cb[7]==1)?(~Cb[6:0]+1):(Cb[6:0]);
wire [7:0]abs_Cr=(Cr[7]==1)?(~Cr[6:0]+1):(Cr[6:0]);
wire [7:0]Y_Cb_Cr=Y-(abs_Cb+abs_Cr);
wire [8:0]abs_CbplusCr=(CbplusCr[8]==1)?(~CbplusCr[7:0]+1):(CbplusCr[7:0]);
 RGB2YCbCr u_RGB2YCbCr(
.rgb({r_in,g_in,b_in}),
.Y(Y),
.Cb(Cb),
.Cr(Cr)
);

    
    
localparam picture_SIZE=H_SIZE*V_SIZE;  
reg [20:0]pixel_counter; 
always@(posedge clk or negedge rstn)
if(!rstn)    
pixel_counter<=0;
else if(pixel_counter==picture_SIZE-1&&rgb565_en)  
pixel_counter<=0;
else if(rgb565_en) 
pixel_counter<=pixel_counter+1;

reg [28:0]sum_r,sum_g,sum_b;  reg [20:0]K;

always@(posedge clk or negedge rstn)
if(!rstn)    
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
K<=0;
end
else if(pixel_counter==picture_SIZE-1&&rgb565_en)
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
K<=0;
end
else if(rgb565_en)
begin
if((Y_Cb_Cr>Y_Cb_Cr_min)&&(abs_Cr<Cr_threshold_max)&&(abs_Cb<Cb_threshold_max)&&(abs_CbplusCr<CrplusCb_max)&&(Y>Y_min)&&(Y<Y_max))
begin
sum_r<=sum_r+r_in;
sum_g<=sum_g+g_in; 
sum_b<=sum_b+b_in;
K<=K+1;
end
end

assign start1=pixel_counter==picture_SIZE-1&&rgb565_en;wire done1;wire [7:0]avg_r;
divider_29_21  u_divider_29_21_r
  (
  .clk(clk),
  .denominator(K),
  .numerator(sum_r),
  .rst(!rstn),
  .start(start1),
  .done(done1),
  .quotient(avg_r),
  .remainder()
  );
wire [7:0]avg_g;
divider_29_21  u_divider_29_21_g
  (
  .clk(clk),
  .denominator(K),
  .numerator(sum_g),
  .rst(!rstn),
  .start(start1),
  .done(),
  .quotient(avg_g),
  .remainder()
  ); 
wire [7:0]avg_b;
divider_29_21  u_divider_29_21_b
  (
  .clk(clk),
  .denominator(K),
  .numerator(sum_b),
  .rst(!rstn),
  .start(start1),
  .done(),
  .quotient(avg_b),
  .remainder()
  );
  
  wire [15:0]result_r,result_g,result_b;wire [15:0]max_avg_rgb=max(avg_r,avg_g,avg_b)<<8;wire done2;
  
  divide_wb divide_r(
  .clk(clk),
  .denominator(avg_r),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
  .done(done2),
  .quotient(result_r),
  .remainder()
  );
divide_wb divide_g(
  .clk(clk),
  .denominator(avg_g),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
  .done(),
  .quotient(result_g),
  .remainder()
  ); 
  
divide_wb divide_b(
  .clk(clk),
  .denominator(avg_b),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
  .done(),
  .quotient(result_b),
  .remainder()
  ); 
reg [15:0]coeff_r,coeff_g,coeff_b;wire [23:0]data_r,data_g,data_b;
always@(posedge clk or negedge rstn)
if(!rstn)
begin
coeff_r<=16'h0100;
coeff_g<=16'h0100;
coeff_b<=16'h0100; 
end 
else if(done2)  
begin
coeff_r<=result_r;
coeff_g<=result_g;
coeff_b<=result_b; 
end

dsp_wb dsp_r( 
.p(data_r), 
.a(r_in), 
.b(coeff_r), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );

dsp_wb dsp_g( 
.p(data_g), 
.a(g_in), 
.b(coeff_g), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );

dsp_wb dsp_b( 
.p(data_b), 
.a(b_in), 
.b(coeff_b), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );


always@(posedge clk)  
begin
r_out<=(data_r[23:16]==0)?data_r[15:8]:8'hff;
g_out<=(data_g[23:16]==0)?data_g[15:8]:8'hff;
b_out<=(data_b[23:16]==0)?data_b[15:8]:8'hff;
end

reg r1_en,r2_en;
always@(posedge clk)
begin
r1_en<=rgb888_en;
r2_en<=r1_en;
RGB_en<=r1_en;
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
