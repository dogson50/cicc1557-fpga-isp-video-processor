module SA( 
input clk,
input rstn,
input [23:0]rgb_in,
input rgb_in_en,
output reg[23:0]rgb_out,
output reg rgb_out_en,
input [9:0]Sa
);
reg [7:0]max_rgb;

always@(posedge clk)
max_rgb<=max(rgb_in[23:16],rgb_in[15:8],rgb_in[7:0]);    

reg [7:0]r,g,b;reg rgb_en;
always@(posedge clk)
begin
r<=rgb_in[23:16];g<=rgb_in[15:8];b<=rgb_in[7:0];rgb_en<=rgb_in_en;
end

wire [17:0]data_r,data_g,data_b;
DSP_SA dsp_SA_R( 
.p(data_r), 
.a(rgb_in[23:16]), 
.b(Sa), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );


DSP_SA dsp_SA_G( 
.p(data_g), 
.a(rgb_in[15:8]), 
.b(Sa), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );

DSP_SA dsp_SA_B( 
.p(data_b), 
.a(rgb_in[7:0]), 
.b(Sa), 
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );//延迟两个周期




wire [18:0]data_0=(r<<8)+data_g;
wire [18:0]data_1=(r<<8)+data_b;
wire [18:0]data_2=(g<<8)+data_r;
wire [18:0]data_3=(g<<8)+data_b;
wire [18:0]data_4=(b<<8)+data_r;
wire [18:0]data_5=(b<<8)+data_g;

reg [18:0]R,G,B;
always@(posedge clk)
begin
if(r==max_rgb)
begin
R<=(r<<8);

if(data_0>=data_r)
G<=data_0-data_r;
else G<=0;

if(data_1>=data_r)
B<=data_1-data_r;
else B<=0;

end
else if(g==max_rgb)
begin

if(data_2>=data_g)
R<=data_2-data_g;
else R<=0;

G<=(g<<8);

if(data_3>=data_g)
B<=data_3-data_g;
else B<=0;

end
else 
begin

if(data_4>=data_b)
R<=data_4-data_b;
else R<=0;

if(data_5>=data_b)
G<=data_5-data_b;
else G<=0;

B<=(b<<8);
end
end



reg r1_en;
always@(posedge clk)
begin
r1_en<=rgb_en;
rgb_out_en<=r1_en;
if(R[18:16]==0)
rgb_out[23:16]<=R[15:8];
else rgb_out[23:16]<=255;

if(G[18:16]==0)
rgb_out[15:8]<=G[15:8];
else rgb_out[15:8]<=255;

if(B[18:16]==0)
rgb_out[7:0]<=B[15:8];
else rgb_out[7:0]<=255;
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
