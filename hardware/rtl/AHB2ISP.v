module AHB2ISP#(
  parameter  START_BYTE=8'hff,
  parameter  STOP_BYTE=8'hee
 )(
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

  
  output reg     [16*8-1:0] file_name_r,
  output reg     [3:0] file_len_r
    ) ;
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
file_len_r<=4'h0;
else if(rHSEL&rHWRITE&rHTRANS[1]&&rHADDR[3:0]==4)
file_len_r<=HWDATA[3:0];

assign HREADYOUT=1'b1;
assign HRESP=1'b0;
assign HRDATA=file_len_r;


//数据周期数据传输
reg [1:0]state;reg done_flag;
localparam idle=0,wrtie=1,done=2;
always@(posedge HCLK or negedge HRESETn) 
if(~HRESETn) 
begin state<=idle;file_name_r<='d0;  end
else case(state)
idle:
  begin
  done_flag<=1'd0;
  if(rHSEL&rHWRITE&rHTRANS[1]&&rHADDR[3:0]==0&&HWDATA[7:0]==START_BYTE)
  begin state<=wrtie; file_name_r<='d0;                   end
  end
wrtie:
  begin
  if(rHSEL&rHWRITE&rHTRANS[1]&&rHADDR[3:0]==0&&HWDATA[7:0]==STOP_BYTE)
  state<=done;
  else if(rHSEL&rHWRITE&rHTRANS[1]&&rHADDR[3:0]==0)
  file_name_r<={file_name_r[15*8-1:0],HWDATA[7:0]};
  end
done:
  begin
  done_flag<=1'd1;state<=idle;
  end
endcase

endmodule 