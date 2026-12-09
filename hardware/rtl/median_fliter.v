`timescale 1ns / 1ps
//By xj
//中值滤波
module median_fliter#(
parameter DATA_WIDTH=8,
parameter H_SIZE=1934,
parameter V_SIZE=1086
)(
input clk,
input rstn,
input [DATA_WIDTH-1:0]data_in,
input data_in_en,
output [DATA_WIDTH-1:0]data_out,
output data_out_en
    );
  
wire  [9*DATA_WIDTH-1:0]data_matrix; 
wire matrix_out_en;
wire [DATA_WIDTH-1:0]data0_max,data1_max,data2_max,data0_mid,data1_mid,data2_mid,data0_min,data1_min,data2_min;
wire data1_en,data2_en;
wire [DATA_WIDTH-1:0]max_max,mid_max,min_max,max_mid,mid_mid,min_mid,max_min,mid_min,min_min;

 matrix#(
      .DATA_WIDTH(DATA_WIDTH) ,
      .H_SIZE(H_SIZE),
      .V_SIZE(V_SIZE)
 )
 matrix0(.data_in(data_in),   
   .data_in_en(data_in_en),
   .clk(clk),
   .rstn(rstn),
   .data_matrix(data_matrix),
   .data_out_en(matrix_out_en),
   .row_col()
   ); 
 
    
 sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_line0( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(matrix_out_en), 
 .data0_in(data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH]), 
 .data1_in(data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]), 
 .data2_in(data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]), 
 
 .data_max_out(data0_max), 
 .data_mid_out(data0_mid), 
 .data_min_out(data0_min), 
 .data_out_valid(data1_en) 
); 
  
   sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_line1( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(matrix_out_en), 
 .data0_in(data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]), 
 .data1_in(data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH]), 
 .data2_in(data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]), 
 
 .data_max_out(data1_max), 
 .data_mid_out(data1_mid), 
 .data_min_out(data1_min), 
 .data_out_valid() 
); 

 sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_line2( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(matrix_out_en), 
 .data0_in(data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH]), 
 .data1_in(data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH]), 
 .data2_in(data_matrix[1*DATA_WIDTH-1:0]), 
 
 .data_max_out(data2_max), 
 .data_mid_out(data2_mid), 
 .data_min_out(data2_min), 
 .data_out_valid() 
); 

   sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_max( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(data1_en), 
 .data0_in(data0_max), 
 .data1_in(data1_max), 
 .data2_in(data2_max), 
 
 .data_max_out(max_max), 
 .data_mid_out(mid_max), 
 .data_min_out(min_max), 
 .data_out_valid(data2_en) 
); 

 sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_mid( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(data1_en), 
 .data0_in(data0_mid), 
 .data1_in(data1_mid), 
 .data2_in(data2_mid), 
 
 .data_max_out(max_mid), 
 .data_mid_out(mid_mid), 
 .data_min_out(min_mid), 
 .data_out_valid() 
); 

 sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_min( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(data1_en), 
 .data0_in(data0_min), 
 .data1_in(data1_min), 
 .data2_in(data2_min), 
 
 .data_max_out(max_min), 
 .data_mid_out(mid_min), 
 .data_min_out(min_min), 
 .data_out_valid() 
);

 sort3 
#( 
  .DATA_WIDTH (DATA_WIDTH)
) 
sort_finally( 
 .clk(clk), //pixel clk 
 .reset_p(!rstn), 
 .data_in_valid(data2_en), 
 .data0_in(max_min), 
 .data1_in(mid_mid), 
 .data2_in(min_max), 
 
 .data_max_out(), 
 .data_mid_out(data_out), 
 .data_min_out(), 
 .data_out_valid(data_out_en) 
);
endmodule