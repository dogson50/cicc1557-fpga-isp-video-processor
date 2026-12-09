module AHB2LED(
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
  output wire HREADYOUT,
  output wire [31:0]HRDATA,
  
  //LED信号
  output  [7:0]LED
 );

//地址周期采样寄存器
reg rHSEL;
reg [31:0]rHADDR;
reg [1:0]rHTRANS;
reg rHWRITE;
reg [2:0]rHSIZE;

//地址周期采样
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
begin
rHSEL<=1'b0;
rHADDR<=32'h0000_0000;
rHTRANS<=2'b00;
rHWRITE<=1'b0;
rHSIZE<=3'b000;
end
else if(HREADY)
begin 
rHSEL<=HSEL;
rHADDR<=HADDR;
rHTRANS<=HTRANS;
rHWRITE<=HWRITE;
rHSIZE<=HSIZE;
end

//数据周期数据传输
reg [31:0]DATA;
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
DATA<=32'h0000_0000;
else if(rHSEL&rHWRITE&rHTRANS[1])
DATA<=HWDATA[31:0];

assign LED=DATA[7:0];
assign HREADYOUT=1'b1;
assign HRDATA=DATA;

endmodule
