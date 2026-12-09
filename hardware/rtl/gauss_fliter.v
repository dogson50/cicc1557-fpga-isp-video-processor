`timescale 1ns / 1ps
module gauss_fliter#(
parameter DATA_WIDTH=8,
parameter H_SIZE=1934,
parameter V_SIZE=1086
)(
input clk,
input rstn,
input [DATA_WIDTH-1:0]data_in,
input data_in_en,
output reg[DATA_WIDTH-1:0]data_out,
output reg data_out_en
    );
     wire  [9*DATA_WIDTH-1:0]data_matrix; 
wire matrix_out_en;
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
  wire [DATA_WIDTH+3:0]sum=data_matrix[DATA_WIDTH-1:0]+(data_matrix[2*DATA_WIDTH-1:DATA_WIDTH]<<1)+
   data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH]+(data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]<<1)+
   (data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH]<<2)+
   (data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]<<1)+data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]+
   (data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]<<1)+data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH];  
   
always@(posedge clk)
    if(matrix_out_en)
    data_out<=(sum>>4);
    
    always@(posedge clk or negedge rstn)
    if(!rstn)
    data_out_en<='d0;
    else 
    data_out_en<=matrix_out_en;   
endmodule
