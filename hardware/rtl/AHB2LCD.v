module AHB2LCD(
//AHBLITE接口
 //从设备选择信号
  input wire HSEL,
  //全局信号
  input wire HCLK,
  input wire HRESETn,
  //地址，控制和写信号
  input wire HREADY,
  input wire [31:0]HADDR,
  input wire [1:0]HTRANS,
  input wire HWRITE,
  input wire [2:0]HSIZE,
  input wire [31:0]HWDATA,
  
  //传输响应和读数据
  output wire HRESP,
  output wire HREADYOUT, 
  output reg [31:0]HRDATA,
  output cs,               //片选,恒为0
  output reg wr,               //写信号
  output reg rd,               //读信号，恒为1
  output reg res,              //硬件复位，低有效
  output reg rs,               //命令/数据选择
  output reg [7:0]D,          //数据线
  output blk,             //背光源控制，控制亮度，这里设置恒为1
  output reg scl,
  inout sda,
  output reg out_en,
  inout int,
  output reg cint,
  input S,
  output wire done
);



assign cs=0;
assign blk=1;
assign HRESP=1'b0;
assign HREADYOUT = 1'b1;

wire write_en;
assign write_en = HSEL & HTRANS[1] & HWRITE & HREADY;

wire read_en;
assign read_en=HSEL&HTRANS[1]&(~HWRITE)&HREADY;

reg [7:0] addr_reg;
always@(posedge HCLK or negedge HRESETn) begin
  if(~HRESETn) addr_reg <= 8'h0;
  else if(read_en || write_en) addr_reg <= HADDR[7:0];
end

reg rd_en_reg;
always@(posedge HCLK or negedge HRESETn) begin
  if(~HRESETn) rd_en_reg <= 1'b0;
  else if(read_en) rd_en_reg <= 1'b1;
  else rd_en_reg <= 1'b0;
end

reg wr_en_reg;
always@(posedge HCLK or negedge HRESETn) begin
  if(~HRESETn) wr_en_reg <= 1'b0;
  else if(write_en) wr_en_reg <= 1'b1;
  else  wr_en_reg <= 1'b0;
end

reg osda,osda_en;
//数据周期数据传输
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
wr<=1'b1;
else if(wr_en_reg&&addr_reg==0)
wr<=HWDATA[0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
rd<=1'b1;
else if(wr_en_reg&&addr_reg==4)
rd<=HWDATA[0];


always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
rs<=1'b0;
else if(wr_en_reg&&addr_reg==8)
rs<=HWDATA[0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==12)
D<=HWDATA[7:0];


always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
scl<=1'd0;
else if(wr_en_reg&&addr_reg==16)
scl<=HWDATA[0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
osda<=1'd0;
else if(wr_en_reg&&addr_reg==20)
osda<=HWDATA[0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
osda_en<=1'd0;
else if(wr_en_reg&&addr_reg==24)
osda_en=HWDATA[0];


assign sda=osda_en?osda:1'bz;

reg [31:0]counter;reg counter_reset;reg counter_s;
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
initial_done<=1'd0;
else if(wr_en_reg&&addr_reg==28)
initial_done<=HWDATA[0];



always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
counter_reset<=1;
else if(wr_en_reg&&addr_reg==32)
counter_reset<=HWDATA[0];

always@(posedge HCLK  or negedge HRESETn)
if(!HRESETn)
counter_s<=0;
else if(wr_en_reg&&addr_reg==36)
counter_s<=HWDATA[0];



always@(posedge HCLK)
if(counter_reset)
counter<=0;
else if(counter_s)
counter<=counter+1;



reg oint;reg oint_en;//IIC地址0xBA(写)与0xBB（读）

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
oint<=0;
else if(wr_en_reg&&addr_reg==40)
oint<=HWDATA[0];


always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
oint_en<=1;
else if(wr_en_reg&&addr_reg==44)
oint_en<=HWDATA[0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
res<=1;
else if(wr_en_reg&&addr_reg==48)
res<=HWDATA[0];


assign int=oint_en?oint:1'bz;reg initial_done;

reg temp,temp1;
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
temp<=0;
else if(!oint_en)
temp<=int;

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
temp1<=0;
else 
temp1<=temp;

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
cint<=0;
else if(initial_done)
cint<=!temp&&temp1;

wire [15:0]data;wire [15:0]addr; 
always@(posedge HCLK)
if(read_en)
case(HADDR[7:0])
52:HRDATA<=sda;
56:HRDATA<=counter;
60:HRDATA<=data;
64:HRDATA<=addr;
default:HRDATA<=0;
endcase
 

ir_decode U_ir_decode(
	.clk(HCLK),
	.reset_n(HRESETn),
  
	.iIR(S),
  
	.dec_done(done),
	.ir_data(data),
	.ir_addr(addr)
);

endmodule
