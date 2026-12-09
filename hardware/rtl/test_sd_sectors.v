module test_sd_sectors(
input clk,
input rstn,
output sdclk,
inout  sdcmd,
input  [3:0] sddat,
output [7:0]led,
output uart_tx0
 );
wire rbusy;wire wait_to_read;wire rsector_done;wire outen;wire [8:0]outaddr;wire [7:0]outbyte;
reg rstart;reg [31:0]rsector;


wire sd_clk;wire sdram_clk;wire sdctrl_clk;

pll_SDRAM u_pll_SDRAM1(
  .refclk(clk),
  .reset(!rstn),
  .extlock(),
  .clk0_out(sd_clk),
  .clk1_out(sdram_clk),
  .clk2_out()  
);

sd_sectors_high  u_sd_sector(
    // rstn active-low, 1:working, 0:reset
    .rstn(rstn),
    // clock
    .clk(sd_clk),
    // SDcard signals (connect to SDcard), this design do not use sddat1~sddat3.
    .sdclk(sdclk),
    .sdcmd(sdcmd),
    .sddat0(sddat[0]),// FPGA only read SDDAT signal but never drive it
    .sddat1(sddat[1]),// FPGA only read SDDAT signal but never drive it
    .sddat2(sddat[2]),// FPGA only read SDDAT signal but never drive it
    .sddat3(sddat[3]),// FPGA only read SDDAT signal but never drive it            
    // show card status
    .card_stat(led[3:0]),         // show the sdcard initialize status
    .card_type(led[5:4]),         // 0=UNKNOWN    , 1=SDv1    , 2=SDv2  , 3=SDHCv2
    // user read sector command interface (sync with clk)
    .rstart(rstart),           //读开始信号
    .rsector(rsector),          //读起始扇区  
    .rsector_count(2),       //读扇区数量
    .rbusy(rbusy),           //初始化未完成
    .wait_to_read(wait_to_read),           //可以读的状态
    .rsector_done(rsector_done),     //一个扇区读取完毕
    // sector data output interface (sync with clk)
    .outen(outen),             // when outen=1, a byte of sector content is read out from outbyte
    .outaddr(outaddr),           // outaddr from 0 to 511, because the sector size is 512
    .outbyte(outbyte)            // a byte of sector content
);

wire [7:0]do;reg re;wire [8:0]rdusedw;
SD_TEST_FIFO u_SD_TEST_FIFO(
.wclk(sd_clk),
.rclk(clk),
.rstn(rstn),
.we(outen),
.re(re),
.di(outbyte),
.do(do),
.rdusedw(rdusedw)
 );
 
always@(posedge clk or rstn)
if(!rstn)
re<=0;
else if(rdusedw>=64)
re<=1;
else 
re<=0;

uart_tx #(
    .CLK_FREQ                  ( 50000000            ),    // clk is 100MHz
    .BAUD_RATE                 ( 115200               ),
    .PARITY                    ( "NONE"               ),
    .STOP_BITS                 ( 1                    ),
    .BYTE_WIDTH                ( 1                    ),
    .FIFO_EA                   ( 14                   ),
    .EXTRA_BYTE_AFTER_TRANSFER ( ""                   ),
    .EXTRA_BYTE_AFTER_PACKET   ( ""                   )
) u_uart_tx (
    .rstn                      ( rstn               ),
    .clk                       ( clk            ),
    .i_tready                  (                      ),
    .i_tvalid                  ( re                ),
    .i_tdata                   ( do             ),
    .i_tkeep                   ( 1'b1                 ),
    .i_tlast                   ( 1'b0                 ),
    .o_uart_tx                 ( uart_tx0              )
);

always@(posedge sd_clk or negedge rstn)
if(!rstn)
rsector<=2048;
else if(rsector_done)
rsector<=rsector+1;


           
always@(posedge clk or negedge rstn)
if(!rstn)
begin
rstart<=1;
end
else if(rsector_done)
rstart<=0;



endmodule
