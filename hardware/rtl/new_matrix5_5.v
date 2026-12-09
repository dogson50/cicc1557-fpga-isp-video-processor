module new_matrix5_5#(
     parameter DATA_WIDTH=8,
     parameter H_SIZE=1934,
     parameter V_SIZE=1086
 )(input [3*DATA_WIDTH-1:0]rgb_in,   
   input rgb_in_en,
   input clk,
   input rstn,
   output reg[25*DATA_WIDTH-1:0]data_matrix_r,
   output reg[25*DATA_WIDTH-1:0]data_matrix_g,
   output reg[25*DATA_WIDTH-1:0]data_matrix_b,
   output reg data_out_en,
   output [1:0]row_col
   );
wire [3*DATA_WIDTH-1:0] r_data[4:0] ; wire  data_m_en;wire data_1_en,data_2_en,data_3_en;
 reg [10:0]hcounter;reg [10:0]vcounter;
 
 
 assign  r_data[4]=rgb_in; 
 
 shift_register_24bit#(
     .DATA_WIDTH(3*DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register1
 ( .d(rgb_in),   
   .ce(rgb_in_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[3]),
   .q_en(data_3_en)
   );
  shift_register_24bit#(
     .DATA_WIDTH(3*DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register2
 ( .d(r_data[3]),   
   .ce(data_3_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[2]),
   .q_en(data_2_en)
   ); 
shift_register_24bit#(
     .DATA_WIDTH(3*DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register3
 ( .d(r_data[2]),   
   .ce(data_2_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[1]),
   .q_en(data_1_en)
   );

 shift_register_24bit#(
     .DATA_WIDTH(3*DATA_WIDTH) ,
     .DATA_DEPTH(H_SIZE)
 )shift_register4
 ( .d(r_data[1]),   
   .ce(data_1_en),
   .clk(clk),
   .rstn(rstn),
   .q(r_data[0]),
   .q_en(data_m_en)
   );

 always@(posedge clk)
 if(data_m_en)
 begin
 data_matrix_r<={data_matrix_r[20*DATA_WIDTH-1:0],r_data[0][3*DATA_WIDTH-1:2*DATA_WIDTH],r_data[1][3*DATA_WIDTH-1:2*DATA_WIDTH],
 r_data[2][3*DATA_WIDTH-1:2*DATA_WIDTH],r_data[3][3*DATA_WIDTH-1:2*DATA_WIDTH],r_data[4][3*DATA_WIDTH-1:2*DATA_WIDTH]};
 
 data_matrix_g<={data_matrix_g[20*DATA_WIDTH-1:0],r_data[0][2*DATA_WIDTH-1:DATA_WIDTH],r_data[1][2*DATA_WIDTH-1:DATA_WIDTH],
 r_data[2][2*DATA_WIDTH-1:DATA_WIDTH],r_data[3][2*DATA_WIDTH-1:DATA_WIDTH],r_data[4][2*DATA_WIDTH-1:DATA_WIDTH]};
 
 data_matrix_b<={data_matrix_b[20*DATA_WIDTH-1:0],r_data[0][DATA_WIDTH-1:0],r_data[1][DATA_WIDTH-1:0],
 r_data[2][DATA_WIDTH-1:0],r_data[3][DATA_WIDTH-1:0],r_data[4][DATA_WIDTH-1:0]};
 end
 
 
 
 
always@(posedge clk or negedge rstn)    
if(!rstn)
hcounter<=0;
else if((hcounter==H_SIZE-1)&&rgb_in_en)   
hcounter<=0;
else if(rgb_in_en)
hcounter<=hcounter+1;

always@(posedge clk or negedge rstn)    
if(!rstn)
vcounter<=0;
else if((hcounter==H_SIZE-1)&&rgb_in_en&&(vcounter==V_SIZE-1))   
vcounter<=0;
else if((hcounter==H_SIZE-1)&&(rgb_in_en))
vcounter<=vcounter+1;

assign h_en=hcounter>=4;
assign v_en=vcounter>=4;

always@(posedge clk or negedge rstn)    
if(!rstn)
data_out_en<=0;
else if(h_en&&v_en)
data_out_en<=rgb_in_en;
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


