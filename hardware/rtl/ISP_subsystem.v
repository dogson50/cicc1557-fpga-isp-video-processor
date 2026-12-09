module ISP_subsystem(
input clk,
input cpuresetn,
output HDMI_CLK_P,
output HDMI_D2_P,
output HDMI_D1_P,
output HDMI_D0_P,
input [7:0]file_data,                                                                                                                                                    
input file_data_en,
input [2:0]isp_mode,
input pxlclk_i,
input pxlclk_5x_i,
input sd_clk,
input sdram_clk,
output uart_tx0,
input [7:0]Y_max,
input [7:0]Y_min,
input [7:0]Cb_threshold_max,
input [7:0]Cr_threshold_max,
input [8:0]CrplusCb_max,
input [7:0]Y_Cb_Cr_min,
input[2:0]mode_mirror,
input[1:0]mode_filter,
input[3:0]mode_compare,
input[10:0] sobel_threshold,
input[9:0] Sa,
input[7:0] radio,
input [7:0]Ex
 );
wire sdram_init_done;wire [23:0]rgb888;wire rgb565_en;wire rgb888_en;
wire [23:0]laplace_rgb_out;wire laplace_rgb_out_en;
wire [23:0]SA_RGB;wire SA_en;
 
wire data_en;wire [15:0]RGB565;wire VGA_VS;

wire [23:0]gamma_RGB;wire gamma_en;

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
reg [15:0]demosaic_rgb565;reg demosaic_en;
always@(posedge clk)
begin
demosaic_rgb565<={rgb888[23:19],rgb888[15:10],rgb888[7:3]};
demosaic_en<=rgb565_en;
end

 wire RGB_en;wire [23:0]RGB;
wb_reflector              //1934*1086                  
#(.H_SIZE(1920),
  .V_SIZE(1080)
  
)u_wb_reflector(
.clk(clk),
.rstn(cpuresetn), 
.rgb565_en(rgb565_en),
.rgb888_en(rgb888_en),
.r_in(rgb888[23:16]),
.g_in(rgb888[15:8]),
.b_in(rgb888[7:0]),
.RGB_en(RGB_en),
.r_out(RGB[23:16]),
.g_out(RGB[15:8]),
.b_out(RGB[7:0]),         //1934*1086   
.Y_max(Y_max),
.Y_min(Y_min),
.Cb_threshold_max(Cb_threshold_max),
.Cr_threshold_max(Cr_threshold_max),
.CrplusCb_max(CrplusCb_max),
.Y_Cb_Cr_min(Y_Cb_Cr_min)    
    );

reg [23:0]gamma_RGB1;reg gamma1_en;    
always@(posedge clk)
gamma_RGB1<=gamma_RGB;
always@(posedge clk)
gamma1_en<=gamma_en;

 wire [23:0]mirror_rgb;wire mirror_en;   
 mirror u_mirror(
 .clk(clk),
 .rstn(cpuresetn),
 .rgb_in(gamma_RGB),
 .rgb_in_en(gamma_en),
 .rgb_out(mirror_rgb),
 .rgb_out_en(mirror_en),
 .mode_mirror(mode_mirror)    
 );

    
 //isp_mode[0]选择1934*1086的数据源为解码之后的或者白平衡之后   
reg [10:0]hcounter_0,vcounter_0;
always@(posedge clk or negedge cpuresetn)
if(!cpuresetn)
hcounter_0<=0;
else if(hcounter_0==1934-1&&RGB_en)
hcounter_0<=0;
else if(RGB_en)  
hcounter_0<=hcounter_0+1;

always@(posedge clk or negedge cpuresetn)
if(!cpuresetn)
vcounter_0<=0;
else if(hcounter_0==1934-1&&RGB_en&&vcounter_0==1086-1)
vcounter_0<=0;
else if(hcounter_0==1934-1&&RGB_en)  
vcounter_0<=vcounter_0+1;

assign H_en_0=(hcounter_0>=7)&&(hcounter_0<1934-7);     //目的是变成1920  1080
assign V_en_0=(vcounter_0>=3)&&(vcounter_0<1086-3);   

assign mode0_en=H_en_0&&V_en_0&&RGB_en;
      
reg [23:0]wb_RGB_f;reg wb_RGB_f_en;
always@(posedge clk)
wb_RGB_f<=RGB;

always@(posedge clk)
wb_RGB_f_en<=mode0_en;

reg [23:0]run_RGB;reg run_RGB_en;
always@(posedge clk)
run_RGB<=RGB;

always@(posedge clk)
run_RGB_en<=RGB_en;

 wire [23:0]gauss_RGB;wire gauss_en;

gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode1_R(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[23:16]),
.data_in_en(run_RGB_en),
.data_out(gauss_RGB[23:16]),
.data_out_en()                        //变成1932*1084
    );
gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode1_G(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[15:8]),
.data_in_en(run_RGB_en),
.data_out(gauss_RGB[15:8]),
.data_out_en()                        //变成1932*1084
    );
gauss_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode1_B(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[7:0]),
.data_in_en(run_RGB_en),
.data_out(gauss_RGB[7:0]),
.data_out_en(gauss_en)                        //变成1932*1084
    );
    
 wire [23:0]median_RGB;wire median_en;    
median_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode2_R(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[23:16]),
.data_in_en(run_RGB_en),
.data_out(median_RGB[23:16]),
.data_out_en()                        //变成1932*1084
    );
median_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode2_G(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[15:8]),
.data_in_en(run_RGB_en),
.data_out(median_RGB[15:8]),
.data_out_en()                        //变成1932*1084
    );
median_fliter#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)fliter_mode2_B(
.clk(clk),
.rstn(cpuresetn),
.data_in(run_RGB[7:0]),
.data_in_en(run_RGB_en),
.data_out(median_RGB[7:0]),
.data_out_en(median_en)                        //变成1932*1084
    );    

wire [7:0]gray;wire gray_en;wire [7:0]sobel_gray;wire sobel_gray_en;
rgb2gray#(
.method("weighted_mean")        //max_RGB average_value  weighted_mean
)  u_rgb2gray(
.clk(clk),
.rstn(cpuresetn),
.rgb888(run_RGB),
.rgb_en(run_RGB_en),
.gray(gray),
.gray_en(gray_en)                
);

sobel#(
.DATA_WIDTH(8),
.H_SIZE(1934),
.V_SIZE(1086)
)u_sobel(
.clk(clk),
.rstn(cpuresetn),
.threshold(sobel_threshold),
.data_in(gray),
.data_in_en(gray_en),
.data_out(sobel_gray),
.data_out_en(sobel_gray_en)
    );

 reg [23:0]RGB_1;reg  send_en_1;

always@(posedge clk)
case(mode_filter)
0:RGB_1<=gauss_RGB;
1:RGB_1<=median_RGB;
2:RGB_1<={sobel_gray,sobel_gray,sobel_gray};
3:RGB_1<=laplace_rgb_out;
endcase

always@(posedge clk or negedge cpuresetn)
if(!cpuresetn)
send_en_1<=0;
else case(mode_filter)
0:send_en_1<=gauss_en;
1:send_en_1<=median_en;
2:send_en_1<=sobel_gray_en;
3:send_en_1<=laplace_rgb_out_en;
endcase
 
 
   
 reg [11:0]hcounter_1,vcounter_1;
always@(posedge clk or negedge cpuresetn)
if(!cpuresetn)
hcounter_1<=0;
else if(hcounter_1==1932-1&&send_en_1)
hcounter_1<=0;
else if(send_en_1)  
hcounter_1<=hcounter_1+1;

always@(posedge clk or negedge cpuresetn)
if(!cpuresetn)
vcounter_1<=0;
else if(hcounter_1==1932-1&&send_en_1&&vcounter_1==1084-1)
vcounter_1<=0;
else if(hcounter_1==1932-1&&send_en_1)  
vcounter_1<=vcounter_1+1;

assign H_en_1=(hcounter_1>=6)&&(hcounter_1<1932-6);     //目的是变成1920  1080
assign V_en_1=(vcounter_1>=2)&&(vcounter_1<1084-2);

reg filter_en;reg [23:0]filter_rgb;
always@(posedge clk)
filter_en<=H_en_1&&V_en_1&&send_en_1;
always@(posedge clk)
filter_rgb<=RGB_1;
 //laplace
 
laplace#(
   .DATA_WIDTH(8),
   .H_SIZE(1934),//变1930*1082
   .V_SIZE(1086)
)u_laplace(
.clk(clk),
.rstn(cpuresetn),
.rgb_in(run_RGB),
.rgb_in_en(run_RGB_en),
.laplace_rgb(laplace_rgb_out),
.laplace_rgb_en(laplace_rgb_out_en),
.radio(radio)
    );






reg [23:0]wb_RGB_f1;reg wb_RGB_f1_en;
always@(posedge clk)
wb_RGB_f1<=wb_RGB_f;
always@(posedge clk)
wb_RGB_f1_en<=wb_RGB_f_en;


auto_gamma uauto_gamma
(
.clk(clk),
.rstn(cpuresetn),
.rgb(wb_RGB_f),//来自白平衡之后
.rgb_en(wb_RGB_f_en),
.Ex(Ex),   //亮度期望值
.gamma_rgb(gamma_RGB),
.gamma_en(gamma_en)
 );  

 SA USA( 
.clk(clk),
.rstn(cpuresetn),
.rgb_in(gamma_RGB),
.rgb_in_en(gamma_en),
.rgb_out(SA_RGB),
.rgb_out_en(SA_en),
.Sa(Sa) 
); 

wire [15:0]rgb565_bmp;wire rgb565_bmp_en;
torgb565 u_torgb(
    .clk(clk),
    .rstn(cpuresetn),
    .outen(file_data_en),
    .outbyte(file_data), 
    .rgb565_en(rgb565_bmp_en),
    .rgb565(rgb565_bmp)
    );
reg [15:0]RGB0,RGB1; reg EN0,EN1;  
 always@(posedge clk)
 begin
 case(mode_compare)
 0:begin//白平衡和解码
   RGB0<=demosaic_rgb565;
   RGB1<={wb_RGB_f1[23:19],wb_RGB_f1[15:10],wb_RGB_f1[7:3]};
   EN0<=demosaic_en;
   EN1<=wb_RGB_f1_en;
   end
 1:begin//白平衡和亮度
   RGB0<={wb_RGB_f1[23:19],wb_RGB_f1[15:10],wb_RGB_f1[7:3]};
   RGB1<={gamma_RGB1[23:19],gamma_RGB1[15:10],gamma_RGB1[7:3]};
   EN0<=wb_RGB_f1_en;
   EN1<=gamma1_en;   
   end
 2:begin//白平衡和laplpace
   RGB0<={wb_RGB_f1[23:19],wb_RGB_f1[15:10],wb_RGB_f1[7:3]};
   RGB1<={filter_rgb[23:19],filter_rgb[15:10],filter_rgb[7:3]};
   EN0<=wb_RGB_f1_en;
   EN1<=filter_en;   
   end
 3:begin//白平衡和饱和度调节
   RGB0<={wb_RGB_f1[23:19],wb_RGB_f1[15:10],wb_RGB_f1[7:3]};
   RGB1<={SA_RGB[23:19],SA_RGB[15:10],SA_RGB[7:3]};
   EN0<=wb_RGB_f1_en;
   EN1<=SA_en;   
   end
 
 default:begin

   end
 endcase
 end   
    
    
wire  [15:0]compare_rgb;wire  compare_en;  
compare2 u_compare(//对比模式
.clk(clk),
.rstn(cpuresetn),
.RGB0(RGB0),//解码
.RGB1(RGB1),//白平衡
.EN0(EN0),
.EN1(EN1),
.display_rgb(compare_rgb),
.display_en(compare_en)
);
 reg [15:0]wr_data;reg wr_data_en;
 always@(posedge clk or cpuresetn)
 if(!cpuresetn)
 wr_data_en<=0;
 else case(isp_mode)
3'b000:wr_data_en<=demosaic_en;        //解码
3'b001:wr_data_en<=wb_RGB_f_en;        //白平衡
3'b010:wr_data_en<=gamma1_en;      //白平衡之后gamma
3'b011:wr_data_en<=filter_en;       //高斯，中值，sobel,lapalace
3'b100:wr_data_en<=SA_en;           //SA
3'b101:wr_data_en<=mirror_en; 
3'b110:wr_data_en<=compare_en;
3'b111: wr_data_en<=rgb565_bmp_en; 

 default:wr_data_en<=mode0_en;
 endcase
 
always@(posedge clk)
case(isp_mode)
3'b000 :wr_data<=demosaic_rgb565;
3'b001 :wr_data<={wb_RGB_f[23:19],wb_RGB_f[15:10],wb_RGB_f[7:3]};
3'b010 :wr_data<={gamma_RGB1[23:19],gamma_RGB1[15:10],gamma_RGB1[7:3]};
3'b011 :wr_data<={filter_rgb[23:19],filter_rgb[15:10],filter_rgb[7:3]};
3'b100:wr_data<={SA_RGB[23:19],SA_RGB[15:10],SA_RGB[7:3]};
3'b101:wr_data<={mirror_rgb[23:19],mirror_rgb[15:10],mirror_rgb[7:3]};
3'b110:wr_data<=compare_rgb;
3'b111: wr_data<=rgb565_bmp;
 default:wr_data<={RGB[23:19],RGB[15:10],RGB[7:3]};
 endcase
 
 

wire VGA_BLK;
sdram2vga sdramu3(
    .clk(sd_clk)            ,//100Mhz
    .clk_ref(sdram_clk)        ,//sdram_clk 100Mhz -80 degrees
    .rst_n(cpuresetn)          ,
    
    .wr_clk(clk)         ,
    .wr_en(wr_data_en)          ,
    .wr_data(wr_data)        ,              //{rgb1[23:19],rgb1[15:10],rgb1[7:3]} {rgb_wb[23:19],rgb_wb[15:10],rgb_wb[7:3]}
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
.data_en(data_en),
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

