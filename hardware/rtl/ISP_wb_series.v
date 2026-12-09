module ISP_wb_series(
input clk,
input cpuresetn,
output HDMI_CLK_P,
output HDMI_D2_P,
output HDMI_D1_P,
output HDMI_D0_P,
input [7:0]file_data,                                                                                                                                                    
input file_data_en,
input [3:0]isp_mode,
input pxlclk_i,
input pxlclk_5x_i,
input sd_clk,
input sdram_clk,
output uart_tx0 );

wire sdram_init_done;wire [23:0]rgb888;wire rgb565_en;wire rgb888_en;

 
wire data_en;wire [15:0]RGB565;wire VGA_VS;


demosaic#             //1936*1088
(.H_SIZE(1936),
 .V_SIZE(1088)
) u_demosaic(
.clk(clk),
.rstn(cpuresetn),
.data_in(file_data),
.data_in_en(file_data_en),
.rgb888(rgb888),
.rgb565_en(rgb565_en),
.send_en(rgb888_en)
 );
 
wire wb_white_en;wire [23:0]wb_white_data;
wb_white
#(.H_SIZE(1920),
  .V_SIZE(1080)
)u_wb_white(
.clk(clk),
.rstn(cpuresetn), 
.rgb_en(rgb565_en),
.r_in(rgb888[23:16]),
.g_in(rgb888[15:8]),
.b_in(rgb888[7:0]),
.RGB_en(wb_white_en),
.r_out(wb_white_data[23:16]),
.g_out(wb_white_data[15:8]),
.b_out(wb_white_data[7:0])
    );


wire VGA_BLK;
sdram2vga u_sdram(
    .clk(sd_clk)            ,//100Mhz
    .clk_ref(sdram_clk)        ,//sdram_clk 100Mhz -80 degrees
    .rst_n(cpuresetn)          ,
    
    .wr_clk(clk)         ,
    .wr_en(wb_white_en)          ,
    .wr_data({wb_white_data[23:19],wb_white_data[15:10],wb_white_data[7:3]})        ,              //{rgb1[23:19],rgb1[15:10],rgb1[7:3]} {rgb_wb[23:19],rgb_wb[15:10],rgb_wb[7:3]}
    .wr_frame_sync()  ,//not use
  
    .rd_clk(pxlclk_i)         ,//VGA clk
    .rd_en(VGA_BLK)          ,//VGA RGB data valid
    .rd_data(RGB565) ,
    .sdram_init_done(sdram_init_done)        ,//to RGB565 output
    .rd_frame_sync(VGA_VS)  //vga frame sync: vga_vsync,仅用于上电等待2帧后开始VGA读FIFO的同步操作
   );
reg [23:0]VGA_RGB;
always@(posedge pxlclk_i)
VGA_RGB<={RGB565[15:11],3'b000,RGB565[10:5],2'b00,RGB565[4:0],3'b000};

wire VGA_HS;
VGA_1 VGA(
.clk25m(pxlclk_i),
.rstn(cpuresetn),
.data_in(),
.hcount(),
.vcount(),
.VGA_HS(VGA_HS),
.VGA_VS(VGA_VS),
.VGA_R(),
.VGA_G(),
.VGA_B(),
.VGA_BLK(VGA_BLK),
.data_en(),
.VGA_CLK() );
   

hdmi_tx #(.FAMILY("EG4"))	//EF2、EF3、EG4、AL3、PH1
 u31_hdmi_tx
	(
		.pxlclk_i(pxlclk_i),
		.pxlclk_5x_i(pxlclk_5x_i),

		.RST_N (cpuresetn),
		
		//VGA
		.VGA_HS (VGA_HS),
		.VGA_VS (VGA_VS),
		.VGA_DE (VGA_BLK),
		.VGA_RGB(VGA_RGB), //{RGB565[15:11],3'b000,RGB565[10:5],2'b00,RGB565[4:0],3'b000}  {RGB565[7:0],RGB565[7:0],RGB565[7:0]}

		//HDMI
		.HDMI_CLK_P(HDMI_CLK_P),
		.HDMI_D2_P (HDMI_D2_P ),
		.HDMI_D1_P (HDMI_D1_P ),
		.HDMI_D0_P (HDMI_D0_P )	
		
	);                              

    
    
endmodule
