module AHB2FIFO_SD( 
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
  input sdcard_clk,
  output sdclk,
  inout  sdcmd,
  input  [3:0] sddat,
  output file_data_en,
  output [7:0]file_data,
  input file_resetn,
  output outen,
  output [7:0]outbyte,
  output reg[7:0]led,
  input fifo_resetn
);

wire rbusy;wire wait_to_read;wire rsector_done;wire [8:0]outaddr;
reg rstart;reg [31:0]rsector;reg [7:0]rsector_count;reg read_sd_en;wire  [31:0]read_sd_data;wire [7:0]rdusedw;
wire [3:0]card_stat;
wire [1:0]data_stat;
wire [1:0]card_type;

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


//数据周期数据传输

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
rstart<=1'b0;
else 
rstart<=(wr_en_reg&&addr_reg==0);


always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
rsector<=31'h0000_0800;
else if(wr_en_reg&&addr_reg==4)
rsector<=HWDATA[31:0]+2048;

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
rsector_count<=8'b0000_0000;
else if(wr_en_reg&&addr_reg==8)
rsector_count<=HWDATA[7:0];


always@(posedge HCLK)
if(read_en)
case(HADDR[7:0])
12:HRDATA<={28'd0,card_stat};
16:HRDATA<={30'd0,data_stat};
20:HRDATA<={30'd0,card_type};
24:HRDATA<={24'd0,rdusedw};
28:HRDATA<=read_sd_data;
endcase


reg [15:0]start_addr,end_addr,file_counter;reg file_enable;
always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
start_addr<=16'h0000;
else if(wr_en_reg&&addr_reg==32)
start_addr<=HWDATA[15:0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
end_addr<=16'hFFFF;
else if(wr_en_reg&&addr_reg==36)
end_addr<=HWDATA[15:0];

always@(posedge HCLK or negedge HRESETn)
if(!HRESETn)
file_enable<=0;
else if(wr_en_reg&&addr_reg==40)
file_enable<=HWDATA[0];


always@(posedge sdcard_clk or negedge HRESETn)
if(!HRESETn)
file_counter<=16'd0;
else if(outen&&file_counter==512*rsector_count-1)
file_counter<=16'd0;
else if(outen)
file_counter<=file_counter+1;

assign file_data_en=file_enable&&(file_counter>=start_addr)&&(file_counter<=end_addr)&&outen;
assign file_data=outbyte;

sd_sectors_high  u_sd_sector(
    // rstn active-low, 1:working, 0:reset
    .rstn(HRESETn),
    // clock
    .clk(sdcard_clk),
    // SDcard signals (connect to SDcard), this design do not use sddat1~sddat3.
    .sdclk(sdclk),
    .sdcmd(sdcmd),
    .sddat0(sddat[0]),// FPGA only read SDDAT signal but never drive it
    .sddat1(sddat[1]),// FPGA only read SDDAT signal but never drive it
    .sddat2(sddat[2]),// FPGA only read SDDAT signal but never drive it
    .sddat3(sddat[3]),// FPGA only read SDDAT signal but never drive it            
    // show card status
    .card_stat(card_stat),         // show the sdcard initialize status
    .card_type(card_type),         // 0=UNKNOWN    , 1=SDv1    , 2=SDv2  , 3=SDHCv2
    .data_stat(data_stat),
    // user read sector command interface (sync with clk)
    .rstart(rstart),           //读开始信号
    .rsector(rsector),          //读起始扇区  
    .rsector_count(rsector_count),    //读扇区数量
    .rbusy(),           //初始化未完成
    .wait_to_read(),           //可以读的状态
    .rsector_done(rsector_done),     //一个扇区读取完毕
    // sector data output interface (sync with clk)
    .outen(outen),             // when outen=1, a byte of sector content is read out from outbyte
    .outaddr(),           // outaddr from 0 to 511, because the sector size is 512
    .outbyte(outbyte)            // a byte of sector content
);

always@(*)
led={4'd0,card_stat[3:0]};

SD_ASNC_WRFIFO u_SD_ASNC_WRFIFO(
.wclk(sdcard_clk),
.rclk(HCLK),
.rstn(fifo_resetn&&file_resetn&&HRESETn),
.we(outen),
.re(read_en&&HADDR[7:0]==28),
.di(outbyte),
.do(read_sd_data),
.rdusedw(rdusedw)
 );

endmodule
