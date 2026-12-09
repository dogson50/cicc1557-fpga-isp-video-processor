module auto_gamma
#(parameter H_SIZE=1920,
  parameter V_SIZE=1080
)
(
input clk,
input rstn,
input [23:0]rgb,//来自白平衡之后
input rgb_en,
input [7:0]Ex,   //亮度期望值
output reg [23:0]gamma_rgb,
output reg  gamma_en
 );
//第一步，求均值
localparam picture_SIZE=H_SIZE*V_SIZE;  
reg [20:0]pixel_counter; 
always@(posedge clk or negedge rstn)
if(!rstn)    
pixel_counter<=0;
else if(pixel_counter==picture_SIZE-1&&rgb_en)  
pixel_counter<=0;
else if(rgb_en) 
pixel_counter<=pixel_counter+1;

reg [28:0]sum_r,sum_g,sum_b;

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
sum_r<=sum_r+rgb[23:16];
sum_g<=sum_g+rgb[15:8]; 
sum_b<=sum_b+rgb[7:0];
end

reg [7:0] avg_r,avg_g,avg_b;reg avg_en;
always@(posedge clk)
if(pixel_counter==picture_SIZE-1&&rgb_en)
begin
avg_r<=sum_r>>21;
avg_g<=sum_g>>21; 
avg_b<=sum_b>>21;
avg_en<=1;
end
else
avg_en<=0;

reg [7:0]Y;reg Y_en;

wire [15:0]red_x77=(avg_r  << 6) + (avg_r  << 3) + (avg_r  << 2)+avg_r;
wire [15:0]green_x150 = (avg_g<< 7) + (avg_g<< 4) + (avg_g<< 2) + (avg_g<<1);
wire [15:0]blue_x29   = (avg_b << 4) + (avg_b << 3) + (avg_b << 2)+avg_b;
//结束
wire [15:0]sum_rgb=red_x77+green_x150+blue_x29;

always@(posedge clk)
if(avg_en)
begin
Y<=sum_rgb>>8;
Y_en<=1;
end
else  Y_en<=0;

wire [11:0]log1_Y,log1_Ex;reg log1_Y_en;
always@(posedge clk)
log1_Y_en<=Y_en;

GAMMA_1 u1_GAMMA( 
.doa(log1_Y), 
.addra(Y), 
.clka(clk), 
.dob(log1_Ex), 
.addrb(Ex), 
.clkb(clk) );
reg [19:0]log1_Ex_s;
always@(posedge clk)
log1_Ex_s<=(log1_Ex<<8)-log1_Ex;

wire done;wire [19:0]result;
divide_gamma u_divide_gamma(
  .clk(clk),
  .denominator(log1_Y),
  .numerator(log1_Ex_s),
  .rst(!rstn),
  .start(log1_Y_en),
  .done(done),
  .quotient(result),
  .remainder()
  );
 
 reg [10:0]YY;
always@(posedge clk)
if(done)
YY<=result[10:0];
 
 wire [11:0]log2_r,log2_g,log2_b;reg log2_en;wire [22:0]data_r,data_g,data_b;

 always@(posedge clk)
 log2_en<=rgb_en; 


GAMMA_1 u2_GAMMA(   
.doa(log2_r), //round(511*(1-log10(r)./log10(255)))
.addra(rgb[23:16]), 
.clka(clk), 
.dob(log2_g), //round(511*(1-log10(g)./log10(255)))
.addrb(rgb[15:8]), 
.clkb(clk) );
 
GAMMA_1 u3_GAMMA(   
.doa(log2_b), //round(511*(1-log10(b)./log10(255)))
.addra(rgb[7:0]), 
.clka(clk), 
.dob(), 
.addrb(), 
.clkb() );

DSP_GAMMA U_dsp_r( 
.p(data_r), //20
.a(YY),  //11位，3+8 
.b(log2_r), //9
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );



DSP_GAMMA U_dsp_g( 
.p(data_g), 
.a(YY), 
.b(log2_g), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );

DSP_GAMMA U_dsp_b( 
.p(data_b), 
.a(YY), 
.b(log2_b), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );


reg r1_en,r2_en;
always@(posedge clk) 
begin
r1_en<=rgb_en;
r2_en<=r1_en;  //dsp之后
end 


reg [22:0]DATA_R,DATA_G,DATA_B;reg DATA_en;
always@(posedge clk)
if(r2_en)
begin
DATA_R<=data_r[22:0];
DATA_G<=data_g[22:0];
DATA_B<=data_b[22:0];
end

always@(posedge clk)
DATA_en<=r2_en;

wire [7:0]pre_r,pre_g,pre_b;reg pre_en;
gamma_f11 finally_GAMMA1( 
.doa(pre_r), 
.addra(data_r[18:8]), 
.clka(clk), 
.dob(pre_g), 
.addrb(data_g[18:8]), 
.clkb(clk) );
gamma_f11 finally_GAMMA2( 
.doa(pre_b), 
.addra(data_b[18:8]), 
.clka(clk), 
.dob(), 
.addrb(), 
.clkb() );
reg [22:0]data;
always@(posedge clk)
data<=(YY<<12)-(YY<<1);

always@(posedge clk)
gamma_en<=DATA_en;

always@(posedge clk)
if(DATA_en)
begin
if(DATA_R==data) 
gamma_rgb[23:16]<=0;
else if(DATA_R[22:8]>=2295) 
gamma_rgb[23:16]<=0;
else if(DATA_R[22:19]==0) 
gamma_rgb[23:16]<=pre_r;
else 
gamma_rgb[23:16]<=1;
end


always@(posedge clk)
if(DATA_en)
begin
if(DATA_G==data) 
gamma_rgb[15:8]<=0;
else if(DATA_G[22:8]>=2295) 
gamma_rgb[15:8]<=0;
else if(DATA_G[22:19]==0) 
gamma_rgb[15:8]<=pre_g;
else 
gamma_rgb[15:8]<=1;
end

always@(posedge clk)
if(DATA_en)
begin
if(DATA_B==data) 
gamma_rgb[7:0]<=0;
else if(DATA_B[22:8]>=2295) 
gamma_rgb[7:0]<=0;
else if(DATA_B[22:19]==0) 
gamma_rgb[7:0]<=pre_b;
else 
gamma_rgb[7:0]<=1;
end


endmodule
