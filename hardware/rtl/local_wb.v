`timescale 1ns / 1ps
module local_wb#(
parameter DATA_WIDTH=8,
parameter H_SIZE=1934,
parameter V_SIZE=1086
)(
input clk,
input rstn,
input [3*DATA_WIDTH-1:0]data_in,
input data_in_en,
output reg[3*DATA_WIDTH-1:0]data_out,
output reg data_out_en
    );
wire  [9*DATA_WIDTH-1:0]data_matrix_R,data_matrix_G,data_matrix_B; 
wire matrix_out_en;
 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix0(.data_in(data_in[DATA_WIDTH-1:0]),   
   .data_in_en(data_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_B),
   .data_out_en(matrix_out_en),
   .row_col()
   ); 
   
 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix1(.data_in(data_in[2*DATA_WIDTH-1:DATA_WIDTH]),   
   .data_in_en(data_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_G),
   .data_out_en(),
   .row_col()
   );   
 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix2(.data_in(data_in[3*DATA_WIDTH-1:2*DATA_WIDTH]),   
   .data_in_en(data_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_R),
   .data_out_en(),
   .row_col()
   ); 
wire [DATA_WIDTH+3:0]sum_R=data_matrix_R[9*DATA_WIDTH-1:8*DATA_WIDTH]+data_matrix_R[8*DATA_WIDTH-1:7*DATA_WIDTH]+
data_matrix_R[7*DATA_WIDTH-1:6*DATA_WIDTH]+data_matrix_R[6*DATA_WIDTH-1:5*DATA_WIDTH]+
data_matrix_R[5*DATA_WIDTH-1:4*DATA_WIDTH]+data_matrix_R[4*DATA_WIDTH-1:3*DATA_WIDTH]+
data_matrix_R[3*DATA_WIDTH-1:2*DATA_WIDTH]+data_matrix_R[2*DATA_WIDTH-1:DATA_WIDTH]+
data_matrix_R[DATA_WIDTH-1:0];
wire [DATA_WIDTH+3:0]sum_G= data_matrix_G[9*DATA_WIDTH-1:8*DATA_WIDTH]+data_matrix_G[8*DATA_WIDTH-1:7*DATA_WIDTH]+
data_matrix_G[7*DATA_WIDTH-1:6*DATA_WIDTH]+data_matrix_G[6*DATA_WIDTH-1:5*DATA_WIDTH]+
data_matrix_G[5*DATA_WIDTH-1:4*DATA_WIDTH]+data_matrix_G[4*DATA_WIDTH-1:3*DATA_WIDTH]+
data_matrix_G[3*DATA_WIDTH-1:2*DATA_WIDTH]+data_matrix_G[2*DATA_WIDTH-1:DATA_WIDTH]+
data_matrix_G[DATA_WIDTH-1:0];
wire [DATA_WIDTH+3:0]sum_B= data_matrix_B[9*DATA_WIDTH-1:8*DATA_WIDTH]+data_matrix_B[8*DATA_WIDTH-1:7*DATA_WIDTH]+
data_matrix_B[7*DATA_WIDTH-1:6*DATA_WIDTH]+data_matrix_B[6*DATA_WIDTH-1:5*DATA_WIDTH]+
data_matrix_B[5*DATA_WIDTH-1:4*DATA_WIDTH]+data_matrix_B[4*DATA_WIDTH-1:3*DATA_WIDTH]+
data_matrix_B[3*DATA_WIDTH-1:2*DATA_WIDTH]+data_matrix_B[2*DATA_WIDTH-1:DATA_WIDTH]+
data_matrix_B[DATA_WIDTH-1:0];
wire [DATA_WIDTH-1:0]avg_R=sum_R/9;
wire [DATA_WIDTH-1:0]avg_G=sum_G/9;
wire [DATA_WIDTH-1:0]avg_B=sum_B/9;

reg [DATA_WIDTH+7:0] max_avg_rgb;

always@(posedge clk or negedge rstn)
if(!rstn)
max_avg_rgb<=0;
else if(matrix_out_en)
begin
if((avg_R>avg_G)&(avg_R>avg_B))
max_avg_rgb<=(avg_R<<8);
else if(avg_G>avg_B)
max_avg_rgb<=(avg_G<<8);
else 
max_avg_rgb<=(avg_B<<8);
end


reg [15:0]coeff_r,coeff_g,coeff_b;
always@(*)
begin
if(avg_R==0||avg_G==0||avg_B==0)
begin
coeff_r=16'h0100;
coeff_g=16'h0100;
coeff_b=16'h0100;
end
else 
begin
coeff_r=((max_avg_rgb)/avg_R);
coeff_g=((max_avg_rgb)/avg_G);
coeff_b=((max_avg_rgb)/avg_B);
end
end

reg[23:0]data_r,data_g,data_b;
always@(posedge clk or negedge rstn)
if(!rstn)
begin
data_r<=0;
data_g<=0;
data_b<=0;
end
else if(reg1_en)begin
data_r<=(((data_matrix_R[5*DATA_WIDTH-1:4*DATA_WIDTH])*coeff_r)>>8);
data_g<=(((data_matrix_G[5*DATA_WIDTH-1:4*DATA_WIDTH])*coeff_g)>>8);
data_b<=(((data_matrix_B[5*DATA_WIDTH-1:4*DATA_WIDTH])*coeff_b)>>8);
end




reg reg1_en,reg2_en;
 
always@(posedge clk or negedge rstn)
if(!rstn)
reg1_en<=0;
else 
reg1_en<=matrix_out_en;

always@(posedge clk or negedge rstn)
if(!rstn)
reg2_en<=0;
else 
reg2_en<=reg1_en;  

always@(posedge clk or negedge rstn)
if(!rstn)
data_out_en<=0;
else 
data_out_en<=reg2_en;

always@(posedge clk or negedge rstn)
if(!rstn)
data_out<='d0;
else if(reg2_en)
begin
data_out[3*DATA_WIDTH-1:2*DATA_WIDTH]<=8'h80;
data_out[2*DATA_WIDTH-1:DATA_WIDTH]<=8'hfe;
data_out[DATA_WIDTH-1:0]<=8'hfd;
end


  

endmodule
