module test_demosic(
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
output uart_tx0
);
 wire outen;
 wire [7:0]outbyte;
 wire Clk;
wire Clk_sft;
wire [143:0]pixel_data;
wire rd_flag;
wire row;wire col;
wire [23:0]rgb;
wire rgb_en;
wire [11:0]hcount;
wire [11:0]vcount;
wire [23:0]data_RGB;
wire [7:0]VGA_R;
wire [7:0]VGA_G;
wire [7:0]VGA_B;
reg [23:0]VGA_RGB;
wire VGA_HS;
wire VGA_VS;
wire VGA_BLK;
wire VGA_CLK;
wire pxlclk_i;
wire pxlclk_5x_i;
reg [23:0]data_in;
wire [15:0]rgb565;
wire data_w_en;
reg [11:0]hcounter;reg [11:0]vcounter;
wire [15:0]RGB565;
wire data_en;
wire rgb565_en;
wire sdram_init_done;
wire [23:0]rgb888;
wire rgb888_en;
wire [23:0]pre_RGB;
wire [23:0]rgb_wb;wire rgb_wb_en;
sd_file_reader #(
           
                                                        // For example, if you want to read a file named "HeLLo123.txt", this parameter can be "hello123.TXT", "HELLO123.txt" or "HEllo123.Txt"
           .CLK_DIV(3'd1) ,       // when clk =   0~ 25MHz , set CLK_DIV = 3'd1,
                                                        // when clk =  25~ 50MHz , set CLK_DIV = 3'd2,
                                                        // when clk =  50~100MHz , set CLK_DIV = 3'd3,
                                                        // when clk = 100~200MHz , set CLK_DIV = 3'd4,
                                                        // ......
           .SIMULATE(0)            // 0:normal use.         1:only for simulation
) sd_reader12 (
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
);


pll_SDRAM pll_hdmi14(
  .refclk(clk),
  .reset(!rstn),
  .extlock(),
  .clk0_out(Clk),
  .clk1_out(Clk_sft) 
);
  
demosaic#
(.H_SIZE(1936),
 .V_SIZE(1088)
) demosaic1(
.clk(clk),
.rstn(rstn),
.data_in(outbyte),
.data_in_en(outen),
.rgb888(rgb888),
.rgb565_en(rgb565_en),
.send_en(rgb888_en)
 );
   wire send_en; 
   
wire RGB_en;wire [23:0]RGB;
isp_wb                   
#(.H_SIZE(1920),
  .V_SIZE(1080)
  
)u_isp(
.clk(clk),
.rstn(rstn), 
.rgb_en(rgb565_en),
.r_in(rgb888[23:16]),
.g_in(rgb888[15:8]),
.b_in(rgb888[7:0]),
.RGB_en(RGB_en),
.r_out(RGB[23:16]),
.g_out(RGB[15:8]),
.b_out(RGB[7:0])
    );
 wire [7:0]Y;wire [7:0]Cb;wire [7:0]Cr;wire YCrCb_en;
wire [7:0]Y1,Cb1,Cr1;wire YCrCb1_en;wire rgb1_en;wire [23:0]rgb1; 
/*RGB2YCbCr u_RGB2YCbCr(
.clk(clk),
.rstn(rstn),
.rgb_en(rgb888_en),
.rgb(rgb888),
.Y(Y),
.Cb(Cb),
.Cr(Cr),
.YCbCr_en(YCbCr_en)
);

gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode1_Y(
.clk(clk),
.rstn(rstn),
.data_in(Y),
.data_in_en(YCbCr_en),
.data_out(Y1),
.data_out_en()                        //变成1932*1084
    );
/*gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1932),
.V_SIZE(1084)
)fliter_mode1_Cb(
.clk(clk),
.rstn(rstn),
.data_in(Cb),
.data_in_en(),
.data_out(Cb1),
.data_out_en()                        //变成1930*1082
    );
gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1932),
.V_SIZE(1084)
)fliter_mode1_Cr(
.clk(clk),
.rstn(rstn),
.data_in(Cr),
.data_in_en(),
.data_out(Cr1),
.data_out_en()                        //变成1930*1082
    );
YCbCr2RGB u_YCbCr2RGB(
.clk(clk),
.rstn(rstn),
.rgb_en(send_en),
.rgb(rgb1),
.Y(Y1),
.Cb(Cb1),
.Cr(Cr1),
.YCbCr_en(YCbCr1_en)
);*/

always@(posedge clk or negedge rstn)
if(!rstn)
hcounter<=0;
else if(hcounter==1932-1&&rgb_wb_en)
hcounter<=0;
else if(rgb_wb_en)  
hcounter<=hcounter+1;

always@(posedge clk or negedge rstn)
if(!rstn)
vcounter<=0;
else if(hcounter==1932-1&&rgb_wb_en&&vcounter==1084-1)
vcounter<=0;
else if(hcounter==1932-1&&rgb_wb_en)  
vcounter<=vcounter+1;

assign H_en=(hcounter>=6)&&(hcounter<1932-6);     //目的是变成1920  1080
assign V_en=(vcounter>=2)&&(vcounter<1084-2);
assign rgb1_en=H_en&&V_en&&rgb_wb_en;

reg [15:0]wr_data;reg wr_en;
always@(posedge clk)
begin
wr_data<={RGB[23:19],RGB[15:10],RGB[7:3]};
wr_en<=RGB_en;
end
 sdram2vga sdramu2(
    .clk(Clk)            ,//100Mhz
    .clk_ref(Clk_sft)        ,//sdram_clk 100Mhz -80 degrees
    .rst_n(rstn)          ,
    
    .wr_clk(clk)         ,
    .wr_en(RGB_en)          ,
    .wr_data({RGB[23:19],RGB[15:10],RGB[7:3]})        ,              //{rgb1[23:19],rgb1[15:10],rgb1[7:3]} {rgb_wb[23:19],rgb_wb[15:10],rgb_wb[7:3]}
    .wr_frame_sync()  ,//not use
  
    .rd_clk(pxlclk_i)         ,//VGA clk
    .rd_en(data_en)          ,//VGA RGB data valid
    .rd_data(RGB565) ,
    .sdram_init_done(sdram_init_done)        ,//to RGB565 output
    .rd_frame_sync(VGA_VS)  //vga frame sync: vga_vsync,仅用于上电等待2帧后开始VGA读FIFO的同步操作
   );
   

pll_HDMI pll_HDMI11(
  .refclk(clk),
  .reset(!rstn),
  .extlock(),
  .clk0_out(pxlclk_i),
  .clk1_out(pxlclk_5x_i)
);
VGA_1 VGA12(
.clk25m(pxlclk_i),
.rstn(rstn),
.data_in(data_RGB),
.hcount(hcount),
.vcount(vcount),
.VGA_HS(VGA_HS),
.VGA_VS(VGA_VS),
.VGA_R(VGA_R),
.VGA_G(VGA_G),
.VGA_B(VGA_B),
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