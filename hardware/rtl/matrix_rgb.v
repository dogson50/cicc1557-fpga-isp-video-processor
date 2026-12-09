`timescale 1ns / 1ps
module matrix_rgb#(
parameter DATA_WIDTH=8,
parameter H_SIZE=1936,
parameter V_SIZE=1088
)(
input clk,
input rstn,
input [DATA_WIDTH-1:0]data_in,
input data_in_en,
output  reg [23:0]rgb,
output reg rgb_en
    );
wire  [9*DATA_WIDTH-1:0]data_matrix; wire [1:0]row_col; 
wire data_out_en;
wire [DATA_WIDTH+1:0]data1,data2;wire [DATA_WIDTH:0]data3,data4;
 reg r1;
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
   .data_out_en(data_out_en),
   .row_col(row_col)
   ); 
   
 assign data1=data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]+
 data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]+
 data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]+
 data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH];//上下左右
 
 assign data2=data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH]+
 data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]+
 data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH]+
 data_matrix[1*DATA_WIDTH-1:0];//最边缘
 
 assign data3=data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]+data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH];//上下
 
 assign data4=data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]+data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH];//左右
 
 
 always@(posedge clk or negedge rstn)
 if(!rstn)
 rgb_en<=0;
 else 
 rgb_en<=data_out_en;
 
 always@(posedge clk)
 if(data_out_en)
 begin
 case(row_col)
 2'b00://Gb
 begin         
 rgb[23:16]<= (data3)>>1;                            
 rgb[15:8]<=data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH];
 rgb[7:0]<=(data4)>>1;
 end
 2'b01://R
 begin
 rgb[23:16]<=data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH];                    
 rgb[15:8]<=data1>>2;
 rgb[7:0]<=data2>>2;
 end
 
 2'b10://B
 begin
 rgb[23:16]<= (data2)>>2;                   
 rgb[15:8]<=(data1)>>2;
 rgb[7:0]<=data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH];
 end
 
 2'b11://Gr
 begin
 rgb[23:16]<= (data4)>>1;                               
 rgb[15:8]<=data_matrix[5*DATA_WIDTH-1:4*DATA_WIDTH];
 rgb[7:0]<=(data3)>>1;
 end
 endcase
 end

   
 
 
 
 endmodule
