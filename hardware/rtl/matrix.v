`timescale 1ns / 1ps
module matrix#(
     parameter DATA_WIDTH=8 ,
     parameter H_SIZE=1936,
     parameter V_SIZE=1088
 )(input [DATA_WIDTH-1:0]data_in,   
   input data_in_en,
   input clk,
   input rstn,
   output reg[9*DATA_WIDTH-1:0]data_matrix,
   output reg data_out_en,
   output [1:0]row_col
   );
 wire [DATA_WIDTH-1:0] r_data [2:0]; wire  q_en;wire data_m_en;
 reg [10:0]hcounter;reg [10:0]vcounter;
 
 
 assign  r_data[2]=data_in; 
    
shift_register#(
     .DATA_WIDTH(DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register1
 ( .d(data_in),   
   .ce(data_in_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[1]),
   .q_en(q_en)
   );
   
 shift_register#(
     .DATA_WIDTH(DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register2
 ( .d(r_data[1]),   
   .ce(q_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[0]),
   .q_en(data_m_en)
   );
   
 always@(posedge clk)
 if(data_m_en)
 data_matrix<={data_matrix[6*DATA_WIDTH-1:0],r_data[0],r_data[1],r_data[2]};
 
always@(posedge clk or negedge rstn)    
if(!rstn)
hcounter<=0;
else if((hcounter==H_SIZE-1)&&data_in_en)   
hcounter<=0;
else if(data_in_en)
hcounter<=hcounter+1;

always@(posedge clk or negedge rstn)    
if(!rstn)
vcounter<=0;
else if((hcounter==H_SIZE-1)&&data_in_en&&(vcounter==V_SIZE-1))   
vcounter<=0;
else if((hcounter==H_SIZE-1)&&(data_in_en))
vcounter<=vcounter+1;

assign h_en=hcounter>=2;
assign v_en=vcounter>=2;

always@(posedge clk or negedge rstn)    
if(!rstn)
data_out_en<=0;
else if(h_en&&v_en)
data_out_en<=data_in_en;
else 
data_out_en<=0;


reg [15:0]counter;
//检测计数
always@(posedge clk or negedge rstn)
if(!rstn)
counter<=0;
else if(data_out_en)
counter<=counter+1;

assign row_col={hcounter[0],!vcounter[0]};//代表中心
endmodule
