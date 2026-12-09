module AHB7SEGDEC(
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
  output wire [31:0]HRDATA,
  
  //七段数码管接口信号
  output reg [7:0]seg,
  output reg[3:0]cs,
  output reg IRQ_RESET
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
always@(posedge HCLK)
if(rHSEL&rHWRITE&rHTRANS[1]&&rHADDR[3:0]==0)
DATA<=HWDATA[31:0];

//数据周期数据传输

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
IRQ_RESET<=1'b0;
else
IRQ_RESET<=rHSEL&rHWRITE&rHTRANS[1]&&(rHADDR[3:0]==4);



assign HRESP=1'b0;
assign HREADYOUT=1'b1;
assign HRDATA=DATA;

reg [19:0]counter;reg [1:0]cnt;

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
counter<=0;
else if(counter==10_000-1)
counter<=0;
else 
counter<=counter+1;

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
cnt<=0;
else if(counter==10_000-1)
cnt<=cnt+1;

always@(posedge HCLK)
case(cnt)
2'd0:cs<=4'b1110;
2'd1:cs<=4'b1101;
2'd2:cs<=4'b1011;
2'd3:cs<=4'b0111;
endcase

reg [3:0]led_data;
always@(posedge HCLK)
case(cnt)
2'd0:led_data<=DATA[3:0];
2'd1:led_data<=DATA[7:4];
2'd2:led_data<=DATA[11:8];
2'd3:led_data<=DATA[15:12];
endcase

always@(*)
case(led_data)          //共阴极数码管
4'h0:seg=8'b0011_1111;
4'h1:seg=8'b0000_0110;
4'h2:seg=8'b0101_1011;
4'h3:seg=8'b0100_1111;
4'h4:seg=8'b0110_0110;
4'h5:seg=8'b0110_1101;
4'h6:seg=8'b0111_1101;
4'h7:seg=8'b0000_0111;
4'h8:seg=8'b0111_1111;
4'h9:seg=8'b0110_1111;
4'ha:seg=8'b0111_0111;
4'hb:seg=8'b0111_1100;
4'hc:seg=8'b0011_1001;
4'hd:seg=8'b0101_1110;
4'he:seg=8'b0111_1001;
4'hf:seg=8'b0111_0001;
endcase

endmodule
