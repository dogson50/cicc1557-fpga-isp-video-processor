module AHB2ISP_MR(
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
  output reg [2:0]isp_mode,
  output reg file_resetn,
  output reg[7:0]Y_max,
  output reg[7:0]Y_min,
  output reg[7:0]Cb_threshold_max,
  output reg[7:0]Cr_threshold_max,
  output reg[8:0]CrplusCb_max,
  output reg[7:0]Y_Cb_Cr_min,
  input [3:0]key,
  output reg fifo_resetn    
);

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

reg wr_en_reg;
always@(posedge HCLK or negedge HRESETn) begin
  if(~HRESETn) wr_en_reg <= 1'b0;
  else if(write_en) wr_en_reg <= 1'b1;
  else  wr_en_reg <= 1'b0;
end

reg rd_en_reg;
always@(posedge HCLK or negedge HRESETn) begin
  if(~HRESETn) rd_en_reg <= 1'b0;
  else if(read_en) rd_en_reg <= 1'b1;
  else rd_en_reg <= 1'b0;
end

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
isp_mode<=3'b111;
else if(wr_en_reg&&addr_reg==0)
isp_mode<=HWDATA[2:0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
file_resetn<=1'b1;
else if(wr_en_reg&&addr_reg==4)
file_resetn<=HWDATA[0];



always@(posedge HCLK)
if(wr_en_reg&&addr_reg==8)
Y_max<=HWDATA[7:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==12)
Y_min<=HWDATA[7:0];


always@(posedge HCLK)
if(wr_en_reg&&addr_reg==16)
Cb_threshold_max<=HWDATA[7:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==20)
Cr_threshold_max<=HWDATA[7:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==24)
CrplusCb_max<=HWDATA[8:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==28)
Y_Cb_Cr_min<=HWDATA[7:0];


reg [7:0]lcdplay_status;
always@(posedge HCLK)
if(wr_en_reg&&addr_reg==32)
lcdplay_status<=HWDATA[7:0];

reg stop;
always@(posedge HCLK)
if(wr_en_reg&&addr_reg==36)
stop<=HWDATA[0];

reg reflash;
always@(posedge HCLK)
if(wr_en_reg&&addr_reg==40)
reflash<=HWDATA[0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==44)
fifo_resetn<=HWDATA[0];

always@(posedge HCLK)
if(read_en)
case(HADDR[7:0])
48:HRDATA<={29'b0,isp_mode};
52:HRDATA<={31'b0,file_resetn};
56:HRDATA<={32'd0,key};
60:HRDATA<=lcdplay_status;
64:HRDATA<=stop;
68:HRDATA<=reflash;
default:HRDATA<=0;
endcase
endmodule