`timescale 1ns / 1ps
module sobel#(
parameter DATA_WIDTH=8,
parameter H_SIZE=1934,
parameter V_SIZE=1086
)(
input clk,
input rstn,
input [10:0]threshold,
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
   
 reg data_in_valid_dly1; 

 always @(posedge clk or negedge rstn) 
 if(!rstn) 
 data_in_valid_dly1<=0; 
 else 
 data_in_valid_dly1<=matrix_out_en;
 
  always @(posedge clk or negedge rstn) 
 if(!rstn) 
 data_out_en<=0; 
 else 
 data_out_en<=data_in_valid_dly1;
   
 reg [DATA_WIDTH+1:0] Gx_absolute; //high bit expansion 2bit 
reg [DATA_WIDTH+1:0] Gy_absolute; //high bit expansion 2bit   
assign Gx_is_positive = (data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH] + data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH]*2 +data_matrix[1*DATA_WIDTH-1:0] ) >= 
(data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]*2*2 + data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]*2); 
assign Gy_is_positive = (data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]*2 + data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH]) >= 
(data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH] + data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]*2 + data_matrix[1*DATA_WIDTH-1:0]); 

 always @(posedge clk) begin 
 if(matrix_out_en) begin    
   if(Gx_is_positive) 
 Gx_absolute <= 
 (data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH] + data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH]*2 +data_matrix[1*DATA_WIDTH-1:0] )-
(data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]*2*2 + data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]*2); 
 else 
 Gx_absolute <=
(data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[8*DATA_WIDTH-1:7*DATA_WIDTH]*2*2 + data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH]*2)-
(data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH] + data_matrix[2*DATA_WIDTH-1:1*DATA_WIDTH]*2 +data_matrix[1*DATA_WIDTH-1:0] ); 
 end 
end 

always @(posedge clk) begin 
 if(matrix_out_en) begin    
   if(Gy_is_positive) 
 Gy_absolute <= 
 (data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]*2 + data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH])-
(data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH] + data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]*2 + data_matrix[1*DATA_WIDTH-1:0]);
 else 
 Gy_absolute <=
(data_matrix[7*DATA_WIDTH-1:6*DATA_WIDTH] + data_matrix[4*DATA_WIDTH-1:3*DATA_WIDTH]*2 + data_matrix[1*DATA_WIDTH-1:0])-
(data_matrix[9*DATA_WIDTH-1:8*DATA_WIDTH] + data_matrix[6*DATA_WIDTH-1:5*DATA_WIDTH]*2 + data_matrix[3*DATA_WIDTH-1:2*DATA_WIDTH]);
 end 
end 

//---------------------------------------------------- 
//result 
//---------------------------------------------------- 
always@(posedge clk) begin 
 if(data_in_valid_dly1) begin 
 data_out <= ((Gx_absolute+Gy_absolute)>threshold) ? 8'd255 : 8'd0; 
 end 
end 
endmodule
