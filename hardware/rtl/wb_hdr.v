module wb_hdr              //白色块算法   灰度世界均值改成最大值   //实测效果不行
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


reg [23:0]data_r,data_g,data_b;reg [15:0]coeff_r,coeff_g,coeff_b;
wire start;

 wire [7:0]Y; wire signed[7:0]Cb,Cr; 
 RGB2YCbCr u_RGB2YCbCr(
.rgb({r_in,g_in,b_in}),
.Y(Y),
.Cb(Cb),
.Cr(Cr)
);    
//无法缓存一张图片,选择3*3矩阵尝试
wire [71:0]data_matrix_Y;wire [71:0]data_matrix_Cb;wire [71:0]data_matrix_Cr;
wire matrix_Y_en;
 matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_Y(.data_in(Y),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_Y),
   .data_out_en(matrix_Y_en),
   .row_col()
   ); 
  matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_Cb(.data_in(Cb),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_Cb),
   .data_out_en(),
   .row_col()
   ); 
matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_Cr(.data_in(Cr),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_Cr),
   .data_out_en(),
   .row_col()
   ); 
  //均值计算 
  wire signed[7:0]Cb_9=data_matrix_Cb[71:64];
  wire signed[7:0]Cb_8=data_matrix_Cb[63:56];
  wire signed[7:0]Cb_7=data_matrix_Cb[55:48];
  wire signed[7:0]Cb_6=data_matrix_Cb[47:40];
  wire signed[7:0]Cb_5=data_matrix_Cb[39:32];
  wire signed[7:0]Cb_4=data_matrix_Cb[31:24];
  wire signed[7:0]Cb_3=data_matrix_Cb[23:16];
  wire signed[7:0]Cb_2=data_matrix_Cb[15:8];
  wire signed[7:0]Cb_1=data_matrix_Cb[7:0];
  
  wire signed[7:0]Cr_9=data_matrix_Cr[71:64];
  wire signed[7:0]Cr_8=data_matrix_Cr[63:56];
  wire signed[7:0]Cr_7=data_matrix_Cr[55:48];
  wire signed[7:0]Cr_6=data_matrix_Cr[47:40];
  wire signed[7:0]Cr_5=data_matrix_Cr[39:32];
  wire signed[7:0]Cr_4=data_matrix_Cr[31:24];
  wire signed[7:0]Cr_3=data_matrix_Cr[23:16];
  wire signed[7:0]Cr_2=data_matrix_Cr[15:8];
  wire signed[7:0]Cr_1=data_matrix_Cr[7:0];
  
 wire signed[10:0]sum_Cb=Cb_9+Cb_8+Cb_7+Cb_6+Cb_4+Cb_3+Cb_2+Cb_1;
 wire signed [7:0]avg_Cb=(sum_Cb>>3); 
 wire signed[10:0]sum_Cr=Cr_9+Cr_8+Cr_7+Cr_6+Cr_4+Cr_3+Cr_2+Cr_1;
 wire signed [7:0]avg_Cr=(sum_Cr>>3);   
  
  wire signed [8:0]Cb5_avg=Cb_5-avg_Cb;
wire [8:0]abs_Cb5_avg=(Cb5_avg[8]==1)?(~Cb5_avg[7:0]+1):(Cb5_avg[7:0]);
  
  
  wire [11:0]sum_D_Cb= (abs(Cb_9-avg_Cb) +abs(Cb_8-avg_Cb) +abs(Cb_7-avg_Cb)+abs(Cb_6-avg_Cb)+
  abs(Cb_4-avg_Cb)+ abs(Cb_3-avg_Cb) +abs(Cb_2-avg_Cb) +abs(Cb_1-avg_Cb) );                                                                                                                                                 //Cb的绝对差
  wire [8:0]D_Cb=(sum_D_Cb>>3);
 wire [11:0]sum_D_Cr= (abs(Cr_9-avg_Cr) +abs(Cr_8-avg_Cr) +abs(Cr_7-avg_Cr)+abs(Cr_6-avg_Cr)+
  abs(Cr_4-avg_Cr)+ abs(Cr_3-avg_Cr) +abs(Cr_2-avg_Cr) +abs(Cr_1-avg_Cr) );                                                                                                                                                 //Cr的绝对差
  wire [8:0]D_Cr=(sum_D_Cr>>3);
  
wire signed[10:0]A_Db=Cb_5-(avg_Cb+sign_D(D_Cb,avg_Cb));
wire [10:0]B_Db=(A_Db[10]==1)?(~A_Db[9:0]+1):(A_Db[9:0]);
wire [10:0]Db_1p5=((D_Cb<<1)+D_Cb)>>1;  
  
wire signed[10:0]A_Dr=Cr_5-(((avg_Cr<<1)+avg_Cr)>>1+sign_D(D_Cr,avg_Cr));
wire [10:0]B_Dr=(A_Dr[10]==1)?(~A_Dr[9:0]+1):(A_Dr[9:0]);
wire [10:0]Dr_1p5=((D_Cr<<1)+D_Cr)>>1;  

wire [23:0]rgb;
YCbCr2RGB u_YCbCr2RGB(
.rgb(rgb),
.Y(data_matrix_Y[39:32]),
.Cb(data_matrix_Cb[39:32]),
.Cr(data_matrix_Cr[39:32])
    );
localparam picture_SIZE=(H_SIZE-2)*(V_SIZE-2);  
localparam [8:0]D_Cb_min=9'd1;
localparam [8:0]D_Cr_min=9'd4;
reg [21:0]pixel_counter; 
always@(posedge clk or negedge rstn)
if(!rstn)    
pixel_counter<=0;
else if(pixel_counter==picture_SIZE-1&&matrix_Y_en)  
pixel_counter<=0;
else if(matrix_Y_en) 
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
else if(pixel_counter==picture_SIZE-1&&matrix_Y_en)
begin
sum_r<=29'd0;
sum_g<=29'd0; 
sum_b<=29'd0;
K<=0;
end
else if(matrix_Y_en)
begin
if(abs_Cb5_avg<=1)
begin
sum_r<=sum_r+rgb[23:16];
sum_g<=sum_g+rgb[15:8]; 
sum_b<=sum_b+rgb[7:0];
K<=K+1;
end
end

assign start1=pixel_counter==picture_SIZE-1&&matrix_Y_en;wire done1;wire [7:0]avg_r;

divider_29_21  u_divider_29_21_r1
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
divider_29_21  u_divider_29_21_g1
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
divider_29_21  u_divider_29_21_b1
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
  
  divide_wb divide_r1(
  .clk(clk),
  .denominator(avg_r),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
  .done(done2),
  .quotient(result_r),
  .remainder()
  );
divide_wb divide_g1(
  .clk(clk),
  .denominator(avg_g),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
  .done(),
  .quotient(result_g),
  .remainder()
  ); 
  
divide_wb divide_b1(
  .clk(clk),
  .denominator(avg_b),
  .numerator(max_avg_rgb),
  .rst(!rstn),
  .start(done1),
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
else if(done2)  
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

function [8:0]abs;
 input signed[8:0]a;
 begin
abs=(a[8]==1)?(~a[7:0]+1):(a[7:0]);
 end
 endfunction
  
function signed[9:0]sign_D; 
 input [8:0]a;input signed[7:0]b; 
 begin
 if(b[7]==1)
 sign_D=-a;
 else if(b[6:0]==0)
 sign_D=0;
 else
 sign_D=a;
 end
 endfunction

endmodule