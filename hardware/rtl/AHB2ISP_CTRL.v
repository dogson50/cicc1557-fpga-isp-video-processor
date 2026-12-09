module AHB2ISP_CTRL(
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
  output reg[1:0]mode_mirror,
  output reg[1:0]mode_filter,
  output reg[3:0]mode_compare,
  output reg[10:0] sobel_threshold,
  output reg[9:0] Sa,
  output reg[7:0] radio,
  output reg[7:0]Ex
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


always@(posedge HCLK)
if(wr_en_reg&&addr_reg==0)
mode_mirror<=HWDATA[2:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==4)
mode_filter<=HWDATA[1:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==8)
mode_compare<=HWDATA[3:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==12)
sobel_threshold<=HWDATA[10:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==16)
Sa<=HWDATA[9:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==20)
radio<=HWDATA[7:0];

always@(posedge HCLK)
if(wr_en_reg&&addr_reg==24)
Ex<=HWDATA[7:0];

endmodule
