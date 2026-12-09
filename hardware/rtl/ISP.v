module ISP( 
input clk,
input rstn,
output sdclk,
inout sdcmd,
input [3:0]sddat,
output [7:0]led,
output LED,
output HDMI_CLK_P,
output HDMI_D2_P,
output HDMI_D1_P,
output HDMI_D0_P,
input [3:0]filename_len,                                                                                                                                                    
input [16*8-1:0]filename,
input [3:0]mode,
input pxlclk_i,
input pxlclk_5x_i,
input sd_clk,
input sdram_clk,
output uart_tx0
);
wire sdram_init_done;wire outen;wire [7:0]outbyte;

/*sd_file_reader #(
           
                                                        // For example, if you want to read a file named "HeLLo123.txt", this parameter can be "hello123.TXT", "HELLO123.txt" or "HEllo123.Txt"
           .CLK_DIV(3'd1) ,       // when clk =   0~ 25MHz , set CLK_DIV = 3'd1,
                                                        // when clk =  25~ 50MHz , set CLK_DIV = 3'd2,
                                                        // when clk =  50~100MHz , set CLK_DIV = 3'd3,
                                                        // when clk = 100~200MHz , set CLK_DIV = 3'd4,
                                                        // ......
           .SIMULATE(0)            // 0:normal use.         1:only for simulation
) u_sd_file_reader (
    // rstn active-low, 1:working, 0:reset
          .rstn(rstn&&sdram_init_done),
    // clock
          .clk(clk),
    // SDcard signals (connect to SDcard), this design do not use sddat1~sddat3.
          .sdclk(sdclk),
          .sdcmd(sdcmd),
          .sddat(sddat),            // FPGA only read SDDAT signal but never drive it
    // status output (optional for user)
          .card_stat(led[3:0]),         // show the sdcard initialize status
          .card_type(led[5:4]),         // 0=UNKNOWN    , 1=SDv1    , 2=SDv2  , 3=SDHCv2
          .filesystem_type(led[7:6]),   // 0=UNASSIGNED , 1=UNKNOWN , 2=FAT16 , 3=FAT32 
          .file_found(LED),        // 0=file not found, 1=file found
          .FILE_NAME_LEN(7)     , // length of FILE_NAME (in bytes). Since the length of "example.txt" is 11, so here is 11.
          .FILE_NAME("day.bin") , // file name to read, ignore upper and lower case
    // file content data output (sync with clk)
          .outen(outen),             // when outen=1, a byte of file content is read out from outbyte
          .outbyte(outbyte)            // a byte of file content
);*/
wire rgb565_en;wire rgb888_en;wire [23:0]rgb888;wire [15:0]rgb565;
wire data_en;wire VGA_HS,VGA_VS; wire [15:0]RGB565;
/*uart_tx #(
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
    .clk                       ( clk           ),
    .i_tready                  (                      ),
    .i_tvalid                  ( rgb565_en                ),
    .i_tdata                   ( rgb888[7:0]              ),
    .i_tkeep                   ( 1'b1                 ),
    .i_tlast                   ( 1'b0                 ),
    .o_uart_tx                 ( uart_tx0              )
);*/

demosaic#
(.H_SIZE(1936),
 .V_SIZE(1088)
) u_demosaic1(
.clk(clk),
.rstn(rstn),
.data_in(outbyte),
.data_in_en(outen),
.rgb888(rgb888),
.rgb565_en(rgb565_en),
.send_en(rgb888_en)
 );
wire VGA_BLK; 
 sdram2vga u_sdram1(
    .clk(sd_clk)            ,//100Mhz
    .clk_ref(sdram_clk)        ,//sdram_clk 100Mhz -80 degrees
    .rst_n(rstn)          ,
    
    .wr_clk(clk)         ,
    .wr_en(1)          ,
    .wr_data(16'hff00)        ,              //{rgb1[23:19],rgb1[15:10],rgb1[7:3]} {rgb_wb[23:19],rgb_wb[15:10],rgb_wb[7:3]}
    .wr_frame_sync()  ,//not use
  
    .rd_clk(pxlclk_i)         ,//VGA clk
    .rd_en(VGA_BLK)          ,//VGA RGB data valid
    .rd_data(RGB565) ,
    .sdram_init_done(sdram_init_done)        ,//to RGB565 output
    .rd_frame_sync(VGA_VS)  //vga frame sync: vga_vsync,仅用于上电等待2帧后开始VGA读FIFO的同步操作
   );
wire  [11:0]hcount,vcount; 
VGA_1 u_VGA(
.clk25m(pxlclk_i),
.rstn(rstn),
.data_in(),
.hcount(hcount),
.vcount(vcount),
.VGA_HS(VGA_HS),
.VGA_VS(VGA_VS),
.VGA_R(),
.VGA_G(),
.VGA_B(),
.VGA_BLK(VGA_BLK),
.data_en(data_en),
.VGA_CLK() );




hdmi_tx #(.FAMILY("EG4"))	//EF2、EF3、EG4、AL3、PH1
 u31_hdmi_tx
	(
		.pxlclk_i(pxlclk_i),
		.pxlclk_5x_i(pxlclk_5x_i),

		.RST_N (rstn),
		
		//VGA
		.VGA_HS (VGA_HS),
		.VGA_VS (VGA_VS),
		.VGA_DE (VGA_BLK),
		.VGA_RGB({RGB565[15:11],3'b000,RGB565[10:5],2'b00,RGB565[4:0],3'b000}), //{RGB565[15:11],3'b000,RGB565[10:5],2'b00,RGB565[4:0],3'b000}  {RGB565[7:0],RGB565[7:0],RGB565[7:0]}

		//HDMI
		.HDMI_CLK_P(HDMI_CLK_P),
		.HDMI_D2_P (HDMI_D2_P ),
		.HDMI_D1_P (HDMI_D1_P ),
		.HDMI_D0_P (HDMI_D0_P )	
		
	); 
endmodule





















