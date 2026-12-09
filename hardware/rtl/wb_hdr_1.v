module wb_hdr_1
#(parameter H_SIZE=1920,
  parameter V_SIZE=1080
)(
input clk,
input rstn, 
input rgb565_en,
input rgb888_en,
input [23:0]rgb888,
output  reg RGB_en,
output  [7:0]r_out,
output  [7:0]g_out,
output  [7:0]b_out
    );
  wire [7:0]R,G,B;  wire RGB_en;
  
//无法缓存一张图片,选择3*3矩阵尝试
wire [71:0]data_matrix_R,data_matrix_G,data_matrix_B;
wire matrix_R_en,matrix_G_en,matrix_B_en;
 matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_R(.data_in(rgb888[23:16]),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_R),
   .data_out_en(matrix_R_en),
   .row_col()
   ); 
  matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_G(.data_in(rgb888[15:8]),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_G),
   .data_out_en(matrix_G_en),
   .row_col()
   ); 
matrix#(
      .DATA_WIDTH(8) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )matrix_B(.data_in(rgb888[7:0]),   
   .data_in_en(rgb_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix_B),
   .data_out_en(matrix_B_en),
   .row_col()
   ); 
  //均值计算 
 wire [10:0]sum_R=data_matrix_R[71:64]+data_matrix_R[63:56]+data_matrix_R[55:48]+data_matrix_R[47:40]+data_matrix_R[31:24]+data_matrix_R[23:16]+data_matrix_R[15:8]+data_matrix_R[7:0];
 wire  [7:0]avg_R=(sum_R>>3); 
 wire[10:0]sum_G=data_matrix_G[71:64]+data_matrix_G[63:56]+data_matrix_G[55:48]+data_matrix_G[47:40]+data_matrix_G[31:24]+data_matrix_G[23:16]+data_matrix_G[15:8]+data_matrix_G[7:0];
 wire [7:0]avg_G=(sum_G>>3);   
  
  
 function signed[7:0]abs_a_b;
 input signed[7:0]a,b;
 begin
 if(a>b)
 abs_a_b=a-b;
 else 
 abs_a_b=b-a;
 end
 endfunction
  
endmodule