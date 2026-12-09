

module laplace#(
    parameter DATA_WIDTH=8,
     parameter H_SIZE=1936,
     parameter V_SIZE=1088
)(
input clk,
input rstn,
input [23:0]rgb_in,
input rgb_in_en,
output reg[23:0]laplace_rgb,
output reg laplace_rgb_en,
input [7:0]radio

    );
  wire  [9*8-1:0]data_matrix_r,data_matrix_g,data_matrix_b;wire data_matrix_en;  
 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix_r(.data_in(rgb_in[23:16]),   
   .data_in_en(rgb_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_r),
   .data_out_en(data_matrix_en),
   .row_col()
   ); 
 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix_g(.data_in(rgb_in[15:8]),   
   .data_in_en(rgb_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_g),
   .data_out_en(),
   .row_col()
   ); 
   matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix_b(.data_in(rgb_in[7:0]),   
   .data_in_en(rgb_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_b),
   .data_out_en(),
   .row_col()
   );   
wire [9:0]r_m=(data_matrix_r[5*8-1:4*8]<<2);
wire [9:0]r_p=data_matrix_r[2*8-1:1*8]+data_matrix_r[4*8-1:3*8]+data_matrix_r[6*8-1:5*8]+data_matrix_r[8*8-1:7*8];

wire [9:0]g_m=(data_matrix_g[5*8-1:4*8]<<2);
wire [9:0]g_p=data_matrix_g[2*8-1:1*8]+data_matrix_g[4*8-1:3*8]+data_matrix_g[6*8-1:5*8]+data_matrix_g[8*8-1:7*8];

wire [9:0]b_m=(data_matrix_b[5*8-1:4*8]<<2);
wire [9:0]b_p=data_matrix_b[2*8-1:1*8]+data_matrix_b[4*8-1:3*8]+data_matrix_b[6*8-1:5*8]+data_matrix_b[8*8-1:7*8];

reg sign_r,sign_g,sign_b;reg [11:0]lap1_r,lap1_g,lap1_b;reg [7:0]old1_r,old1_g,old1_b;reg r1_en;
always@(posedge clk)
if(data_matrix_en)
begin
r1_en<=1;
old1_r<=data_matrix_r[5*8-1:4*8];
old1_g<=data_matrix_g[5*8-1:4*8];
old1_b<=data_matrix_b[5*8-1:4*8];

if(r_m>r_p)
begin
sign_r=0;
lap1_r=r_m-r_p;
end
else
begin
sign_r=1;
lap1_r=r_p-r_m;
end

if(g_m>g_p)
begin
sign_g=0;
lap1_g=g_m-g_p;
end
else
begin
sign_g=1;
lap1_g=g_p-g_m;
end

if(b_m>b_p)
begin
sign_b=0;
lap1_b=b_m-b_p;
end
else
begin
sign_b=1;
lap1_b=b_p-b_m;
end
end
else 
r1_en<=0;//延迟1个

 
 
 
 reg [7:0]r,g,b;reg r2_en;reg sign1_r,sign1_g,sign1_b;
 always@(posedge clk)
 begin
 r<=old1_r;
 g<=old1_g;
 b<=old1_b;
 sign1_r<=sign_r;
 sign1_g<=sign_g;
 sign1_b<=sign_b;
 r2_en<=r1_en;
 end
 
 

 
 
wire [19:0]data_r,data_g,data_b;
DSP_Laplace DSP_laplace_r( 
.p(data_r), //三个
.a(radio), 
.b(lap1_r), //一个
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );


DSP_Laplace DSP_laplace_g( 
.p(data_g), //三个
.a(radio), 
.b(lap1_g), //一个
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );


DSP_Laplace DSP_laplace_b( 
.p(data_b), //三个
.a(radio), 
.b(lap1_b), //一个
.cea(1), 
.ceb(1), 
.cepd(1), 
.clk(clk), 
.rstan(rstn), 
.rstbn(rstn), 
.rstpdn(rstn) );

reg [12:0]DATA_R,DATA_G,DATA_B;reg RGB_EN;
always@(posedge clk)
if(r2_en)
begin
RGB_EN<=1;
if(sign1_r==0)
DATA_R<=r+(data_r>>8);
else DATA_R<=r-(data_r>>8);
if(sign1_g==0)
DATA_G<=g+(data_g>>8);
else DATA_G<=g-(data_g>>8);
if(sign1_b==0)
DATA_B<=b+(data_b>>8);
else DATA_B<=b-(data_b>>8);
end
else RGB_EN<=0;


always@(posedge clk)
if(RGB_EN)
begin
laplace_rgb_en<=1;
if(DATA_R[12:8]==0)
laplace_rgb[23:16]<=DATA_R[7:0];
else laplace_rgb[23:16]<=255;

if(DATA_G[12:8]==0)
laplace_rgb[15:8]<=DATA_G[7:0];
else laplace_rgb[15:8]<=255;

if(DATA_B[12:8]==0)
laplace_rgb[7:0]<=DATA_B[7:0];
else laplace_rgb[7:0]<=255;

end
else laplace_rgb_en<=0;
   
      
 
    
endmodule



