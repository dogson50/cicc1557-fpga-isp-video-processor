module test_new_read( 
input  wire  clk,
input  wire  RSTn,
inout  wire  SWDIO,  
input  wire  SWCLK,
output wire [7:0]seg,
output wire [3:0]cs,
input  wire  [3:0]row,
output wire  [3:0]col,
        
output sdclk,
inout sdcmd,
input [3:0]sddat,
output [7:0]led,

output HDMI_CLK_P,
output HDMI_D2_P,
output HDMI_D1_P,
output HDMI_D0_P,
output uart_tx0,
output cs_lcd,               //片选,恒为0
output wr,               //写信号
output rd,               //读信号，恒为1
output res,              //硬件复位，低有效
output rs,               //命令/数据选择
output [7:0]D,          //数据线
output  blk,               //背光源控制，控制亮度，这里设置恒为1
inout int,                //触摸中断
output  scl,
inout sda,
input S
);
assign led=int;
//------------------------------------------------------------------------------
// DEBUG IOBUF 
//------------------------------------------------------------------------------

wire SWDO;
wire SWDOEN;
wire SWDI;

assign SWDI = SWDIO;
assign SWDIO = (SWDOEN) ?  SWDO : 1'bz;

//------------------------------------------------------------------------------
// Interrupt
//------------------------------------------------------------------------------
wire key_flag;wire IRQ_RESET;wire [31:0] IRQ;wire cint;wire [3:0]key;wire nec_done;
keyboard#(
.fliter_time(20'd1000_000)   //20ms
)ukeyboard(
.clk(clk),
.rstn(RSTn),
.IRQ_RESET(IRQ_RESET),
.cint(cint),
.IRQ(IRQ),
.row(row),
.col(col),
.key_flag(key_flag),
.key(key),
.nec_done(nec_done)
    );






//assign interrupt_VGA = clear_finish_flag;


wire RXEV;
assign RXEV = 1'b0;
//------------------------------------------------------------------------------
// AHB
//------------------------------------------------------------------------------

wire [31:0] HADDR;
wire [ 2:0] HBURST;
wire        HMASTLOCK;
wire [ 3:0] HPROT;
wire [ 2:0] HSIZE;
wire [ 1:0] HTRANS;
wire [31:0] HWDATA;
wire        HWRITE;
wire [31:0] HRDATA;
wire        HRESP;
wire        HMASTER;
wire        HREADY;
//------------------------------------------------------------------------------
// RESET AND DEBUG
//------------------------------------------------------------------------------

wire SYSRESETREQ;
reg cpuresetn;

always @(posedge clk or negedge RSTn)begin
        if (~RSTn) cpuresetn <= 1'b0;
        else if (SYSRESETREQ) cpuresetn <= 1'b0;
        else cpuresetn <= 1'b1;
end

wire CDBGPWRUPREQ;
reg CDBGPWRUPACK;

always @(posedge clk or negedge RSTn)begin
        if (~RSTn) CDBGPWRUPACK <= 1'b0;
        else CDBGPWRUPACK <= CDBGPWRUPREQ;
end
//------------------------------------------------------------------------------
// Instantiate Cortex-M0 processor logic level
//------------------------------------------------------------------------------

cortexm0ds_logic u_logic (

        // System inputs
        .FCLK           (clk),           //FREE running clock 
        .SCLK           (clk),           //system clock
        .HCLK           (clk),           //AHB clock
        .DCLK           (clk),           //Debug clock
        .PORESETn       (RSTn),          //Power on reset
        .HRESETn        (cpuresetn),     //AHB and System reset
        .DBGRESETn      (RSTn),          //Debug Reset
        .RSTBYPASS      (1'b0),          //Reset bypass
        .SE             (1'b0),          // dummy scan enable port for synthesis

        // Power management inputs
        .SLEEPHOLDREQn  (1'b1),          // Sleep extension request from PMU
        .WICENREQ       (1'b0),          // WIC enable request from PMU
        .CDBGPWRUPACK   (CDBGPWRUPACK),  // Debug Power Up ACK from PMU

        // Power management outputs
        .CDBGPWRUPREQ   (CDBGPWRUPREQ),
        .SYSRESETREQ    (SYSRESETREQ),

        // System bus
        .HADDR          (HADDR[31:0]),
        .HTRANS         (HTRANS[1:0]),
        .HSIZE          (HSIZE[2:0]),
        .HBURST         (HBURST[2:0]),
        .HPROT          (HPROT[3:0]),
        .HMASTER        (HMASTER),
        .HMASTLOCK      (HMASTLOCK),
        .HWRITE         (HWRITE),
        .HWDATA         (HWDATA[31:0]),
        .HRDATA         (HRDATA[31:0]),
        .HREADY         (HREADY),
        .HRESP          (HRESP),

        // Interrupts
        .IRQ            (IRQ),          //Interrupt
        .NMI            (1'b0),         //Watch dog interrupt
        .IRQLATENCY     (8'h0),
        .ECOREVNUM      (28'h0),

        // Systick
        .STCLKEN        (1'b0),
        .STCALIB        (26'h0),

        // Debug - JTAG or Serial wire
        // Inputs
        .nTRST          (1'b1),
        .SWDITMS        (SWDI),
        .SWCLKTCK       (SWCLK),
        .TDI            (1'b0),
        // Outputs
        .SWDO           (SWDO),
        .SWDOEN         (SWDOEN),

        .DBGRESTART     (1'b0),

        // Event communication
        .RXEV           (RXEV),         // Generate event when a DMA operation completed.
        .EDBGRQ         (1'b0)          // multi-core synchronous halt request
);

//------------------------------------------------------------------------------
// AHBlite Interconncet
//------------------------------------------------------------------------------

wire            HSEL_P0;
wire    [31:0]  HADDR_P0;
wire    [2:0]   HBURST_P0;
wire            HMASTLOCK_P0;
wire    [3:0]   HPROT_P0;
wire    [2:0]   HSIZE_P0;
wire    [1:0]   HTRANS_P0;
wire    [31:0]  HWDATA_P0;
wire            HWRITE_P0;
wire            HREADY_P0;
wire            HREADYOUT_P0;
wire    [31:0]  HRDATA_P0;
wire            HRESP_P0;

wire            HSEL_P1;
wire    [31:0]  HADDR_P1;
wire    [2:0]   HBURST_P1;
wire            HMASTLOCK_P1;
wire    [3:0]   HPROT_P1;
wire    [2:0]   HSIZE_P1;
wire    [1:0]   HTRANS_P1;
wire    [31:0]  HWDATA_P1;
wire            HWRITE_P1;
wire            HREADY_P1;
wire            HREADYOUT_P1;
wire    [31:0]  HRDATA_P1;
wire            HRESP_P1;

wire            HSEL_P2;
wire    [31:0]  HADDR_P2;
wire    [2:0]   HBURST_P2;
wire            HMASTLOCK_P2;
wire    [3:0]   HPROT_P2;
wire    [2:0]   HSIZE_P2;
wire    [1:0]   HTRANS_P2;
wire    [31:0]  HWDATA_P2;
wire            HWRITE_P2;
wire            HREADY_P2;
wire            HREADYOUT_P2;
wire    [31:0]  HRDATA_P2;
wire            HRESP_P2;

wire            HSEL_P3;
wire    [31:0]  HADDR_P3;
wire    [2:0]   HBURST_P3;
wire            HMASTLOCK_P3;
wire    [3:0]   HPROT_P3;
wire    [2:0]   HSIZE_P3;
wire    [1:0]   HTRANS_P3;
wire    [31:0]  HWDATA_P3;
wire            HWRITE_P3;
wire            HREADY_P3;
wire            HREADYOUT_P3;
wire    [31:0]  HRDATA_P3;
wire            HRESP_P3;

wire            HSEL_P4;
wire    [31:0]  HADDR_P4;
wire    [2:0]   HBURST_P4;
wire            HMASTLOCK_P4;
wire    [3:0]   HPROT_P4;
wire    [2:0]   HSIZE_P4;
wire    [1:0]   HTRANS_P4;
wire    [31:0]  HWDATA_P4;
wire            HWRITE_P4;
wire            HREADY_P4;
wire            HREADYOUT_P4;
wire    [31:0]  HRDATA_P4;
wire            HRESP_P4;

wire            HSEL_P5;
wire    [31:0]  HADDR_P5;
wire    [2:0]   HBURST_P5;
wire            HMASTLOCK_P5;
wire    [3:0]   HPROT_P5;
wire    [2:0]   HSIZE_P5;
wire    [1:0]   HTRANS_P5;
wire    [31:0]  HWDATA_P5;
wire            HWRITE_P5;
wire            HREADY_P5;
wire            HREADYOUT_P5;
wire    [31:0]  HRDATA_P5;
wire            HRESP_P5;
                        
wire            HSEL_P6;       
wire    [31:0]  HADDR_P6;      
wire    [2:0]   HBURST_P6;     
wire            HMASTLOCK_P6;  
wire    [3:0]   HPROT_P6;      
wire    [2:0]   HSIZE_P6;      
wire    [1:0]   HTRANS_P6;     
wire    [31:0]  HWDATA_P6;     
wire            HWRITE_P6;     
wire            HREADY_P6;     
wire            HREADYOUT_P6;  
wire    [31:0]  HRDATA_P6;     
wire            HRESP_P6;      

wire            HSEL_P7;       
wire    [31:0]  HADDR_P7;      
wire    [2:0]   HBURST_P7;     
wire            HMASTLOCK_P7;  
wire    [3:0]   HPROT_P7;      
wire    [2:0]   HSIZE_P7;      
wire    [1:0]   HTRANS_P7;     
wire    [31:0]  HWDATA_P7;     
wire            HWRITE_P7;     
wire            HREADY_P7;     
wire            HREADYOUT_P7;  
wire    [31:0]  HRDATA_P7;     
wire            HRESP_P7;      
AHBlite_Interconnect Interconncet(
        .HCLK           (clk),
        .HRESETn        (cpuresetn),

        // CORE SIDE
        .HADDR          (HADDR),
        .HTRANS         (HTRANS),
        .HSIZE          (HSIZE),
        .HBURST         (HBURST),
        .HPROT          (HPROT),
        .HMASTLOCK      (HMASTLOCK),
        .HWRITE         (HWRITE),
        .HWDATA         (HWDATA),
        .HRDATA         (HRDATA),
        .HREADY         (HREADY),
        .HRESP          (HRESP),

        // P0
        .HSEL_P0        (HSEL_P0),
        .HADDR_P0       (HADDR_P0),
        .HBURST_P0      (HBURST_P0),
        .HMASTLOCK_P0   (HMASTLOCK_P0),
        .HPROT_P0       (HPROT_P0),
        .HSIZE_P0       (HSIZE_P0),
        .HTRANS_P0      (HTRANS_P0),
        .HWDATA_P0      (HWDATA_P0),
        .HWRITE_P0      (HWRITE_P0),
        .HREADY_P0      (HREADY_P0),
        .HREADYOUT_P0   (HREADYOUT_P0),
        .HRDATA_P0      (HRDATA_P0),
        .HRESP_P0       (HRESP_P0),

        // P1
        .HSEL_P1        (HSEL_P1),
        .HADDR_P1       (HADDR_P1),
        .HBURST_P1      (HBURST_P1),
        .HMASTLOCK_P1   (HMASTLOCK_P1),
        .HPROT_P1       (HPROT_P1),
        .HSIZE_P1       (HSIZE_P1),
        .HTRANS_P1      (HTRANS_P1),
        .HWDATA_P1      (HWDATA_P1),
        .HWRITE_P1      (HWRITE_P1),
        .HREADY_P1      (HREADY_P1),
        .HREADYOUT_P1   (HREADYOUT_P1),
        .HRDATA_P1      (HRDATA_P1),
        .HRESP_P1       (HRESP_P1),

        // P2
        .HSEL_P2        (HSEL_P2),
        .HADDR_P2       (HADDR_P2),
        .HBURST_P2      (HBURST_P2),
        .HMASTLOCK_P2   (HMASTLOCK_P2),
        .HPROT_P2       (HPROT_P2),
        .HSIZE_P2       (HSIZE_P2),
        .HTRANS_P2      (HTRANS_P2),
        .HWDATA_P2      (HWDATA_P2),
        .HWRITE_P2      (HWRITE_P2),
        .HREADY_P2      (HREADY_P2),
        .HREADYOUT_P2   (HREADYOUT_P2),
        .HRDATA_P2      (HRDATA_P2),
        .HRESP_P2       (HRESP_P2),

        // P3
        .HSEL_P3        (HSEL_P3),
        .HADDR_P3       (HADDR_P3),
        .HBURST_P3      (HBURST_P3),
        .HMASTLOCK_P3   (HMASTLOCK_P3),
        .HPROT_P3       (HPROT_P3),
        .HSIZE_P3       (HSIZE_P3),
        .HTRANS_P3      (HTRANS_P3),
        .HWDATA_P3      (HWDATA_P3),
        .HWRITE_P3      (HWRITE_P3),
        .HREADY_P3      (HREADY_P3),
        .HREADYOUT_P3   (HREADYOUT_P3),
        .HRDATA_P3      (HRDATA_P3),
        .HRESP_P3       (HRESP_P3),
        
        .HSEL_P4        (HSEL_P4),
        .HADDR_P4       (HADDR_P4),
        .HBURST_P4      (HBURST_P4),
        .HMASTLOCK_P4   (HMASTLOCK_P4),
        .HPROT_P4       (HPROT_P4),
        .HSIZE_P4       (HSIZE_P4),
        .HTRANS_P4      (HTRANS_P4),
        .HWDATA_P4      (HWDATA_P4),
        .HWRITE_P4      (HWRITE_P4),
        .HREADY_P4      (HREADY_P4),
        .HREADYOUT_P4   (HREADYOUT_P4),
        .HRDATA_P4      (HRDATA_P4),
        .HRESP_P4       (HRESP_P4),
        
        .HSEL_P5        (HSEL_P5),
        .HADDR_P5       (HADDR_P5),
        .HBURST_P5      (HBURST_P5),
        .HMASTLOCK_P5   (HMASTLOCK_P5),
        .HPROT_P5       (HPROT_P5),
        .HSIZE_P5       (HSIZE_P5),
        .HTRANS_P5      (HTRANS_P5),
        .HWDATA_P5      (HWDATA_P5),
        .HWRITE_P5      (HWRITE_P5),
        .HREADY_P5      (HREADY_P5),
        .HREADYOUT_P5   (HREADYOUT_P5),
        .HRDATA_P5      (HRDATA_P5),
        .HRESP_P5       (HRESP_P5),
        
        .HSEL_P6       (HSEL_P6       ),
    	.HADDR_P6      (HADDR_P6      ),
    	.HBURST_P6     (HBURST_P6     ),
    	.HMASTLOCK_P6  (HMASTLOCK_P6  ),
    	.HPROT_P6      (HPROT_P6      ),
    	.HSIZE_P6      (HSIZE_P6      ),
    	.HTRANS_P6     (HTRANS_P6     ),
    	.HWDATA_P6     (HWDATA_P6     ),
    	.HWRITE_P6     (HWRITE_P6     ),
    	.HREADY_P6     (HREADY_P6     ),
    	.HREADYOUT_P6  (HREADYOUT_P6  ),
    	.HRDATA_P6     (HRDATA_P6     ),
    	.HRESP_P6      (HRESP_P6      ),
        
    	.HSEL_P7       (HSEL_P7       ),
    	.HADDR_P7      (HADDR_P7      ),
    	.HBURST_P7     (HBURST_P7     ),
    	.HMASTLOCK_P7  (HMASTLOCK_P7  ),
    	.HPROT_P7      (HPROT_P7      ),
    	.HSIZE_P7      (HSIZE_P7      ),
    	.HTRANS_P7     (HTRANS_P7     ),
    	.HWDATA_P7     (HWDATA_P7     ),
    	.HWRITE_P7     (HWRITE_P7     ),
    	.HREADY_P7     (HREADY_P7     ),
    	.HREADYOUT_P7  (HREADYOUT_P7  ),
    	.HRDATA_P7     (HRDATA_P7     ),
    	.HRESP_P7      (HRESP_P7      )
  );
  //------------------------------------------------------------------------------
// AHB RAMCODE
//------------------------------------------------------------------------------

wire [31:0] RAMCODE_RDATA,RAMCODE_WDATA;
wire [12:0] RAMCODE_WADDR;
wire [12:0] RAMCODE_RADDR;
wire [3:0]  RAMCODE_WRITE;

AHBlite_Block_RAM #(
    .ADDR_WIDTH(13)
)RAMCODE_Interface(
        /* Connect to Interconnect Port 0 */
        .HCLK           (clk),
        .HRESETn        (cpuresetn),
        .HSEL           (HSEL_P0),
        .HADDR          (HADDR_P0),
        .HPROT          (HPROT_P0),
        .HSIZE          (HSIZE_P0),
        .HTRANS         (HTRANS_P0),
        .HWDATA         (HWDATA_P0),
        .HWRITE         (HWRITE_P0),
        .HRDATA         (HRDATA_P0),
        .HREADY         (HREADY_P0),
        .HREADYOUT      (HREADYOUT_P0),
        .HRESP          (HRESP_P0),
        .BRAM_WRADDR    (RAMCODE_WADDR),
        .BRAM_RDADDR    (RAMCODE_RADDR),
        .BRAM_RDATA     (RAMCODE_RDATA),
        .BRAM_WDATA     (RAMCODE_WDATA),
        .BRAM_WRITE     (RAMCODE_WRITE)
        /**********************************/
);

//------------------------------------------------------------------------------
// AHB RAMDATA
//------------------------------------------------------------------------------

wire [31:0] RAMDATA_RDATA;
wire [31:0] RAMDATA_WDATA;
wire [12:0] RAMDATA_WADDR;
wire [12:0] RAMDATA_RADDR;
wire [3:0]  RAMDATA_WRITE;


AHBlite_Block_RAM RAMDATA_Interface
(
        /* Connect to Interconnect Port 1 */
        .HCLK           (clk),
        .HRESETn        (cpuresetn),
        .HSEL           (HSEL_P1          ),
        .HADDR          (HADDR_P1         ),
        .HPROT          (HPROT_P1         ),
        .HSIZE          (HSIZE_P1         ),
        .HTRANS         (HTRANS_P1        ),
        .HWDATA         (HWDATA_P1        ),
        .HWRITE         (HWRITE_P1        ),
        .HRDATA         (HRDATA_P1        ),
        .HREADY         (HREADY_P1        ),
        .HREADYOUT      (HREADYOUT_P1     ),
        .HRESP          (HRESP_P1         ),
        .BRAM_WRADDR    (RAMDATA_WADDR),
        .BRAM_RDADDR    (RAMDATA_RADDR),
        .BRAM_WDATA     (RAMDATA_WDATA),
        .BRAM_RDATA     (RAMDATA_RDATA),
        .BRAM_WRITE     (RAMDATA_WRITE)
        /**********************************/
);

//------------------------------------------------------------------------------
// RAM
//------------------------------------------------------------------------------
 
Block_RAM #(
    .ADDR_WIDTH(13)
)RAM_CODE(
        .clka           (clk),
        .addra          (RAMCODE_WADDR),
        .addrb          (RAMCODE_RADDR),
        .dina           (RAMCODE_WDATA),
        .doutb          (RAMCODE_RDATA),
        .wea            (RAMCODE_WRITE)
);

Block_RAM RAM_DATA(
        .clka           (clk),
        .addra          (RAMDATA_WADDR),
        .addrb          (RAMDATA_RADDR),
        .dina           (RAMDATA_WDATA),
        .doutb          (RAMDATA_RDATA),
        .wea            (RAMDATA_WRITE)
);
wire [2:0]isp_mode;
wire [2:0]mode_mirror;
wire [1:0]mode_filter;
wire [3:0]mode_compare;
wire [10:0]sobel_threshold;
wire [9:0]Sa;
wire [7:0]radio;
wire [7:0]Ex;
AHB2ISP_CTRL uAHB2ISP_CTRL(
//AHBLITE接口
 //从设备选择信号
  .HSEL(HSEL_P5),
  //全局信号
  .HCLK(clk),
  .HRESETn(cpuresetn),
  //地址，控制和写信号
  .HREADY(HREADY_P5),
  .HADDR(HADDR_P5),
  .HTRANS(HTRANS_P5),
  .HWRITE(HWRITE_P5),
  .HSIZE(HSIZE_P5),
  .HWDATA(HWDATA_P5),
  
  //传输响应和读数据
  .HRESP(HRESP_P5),
  .HREADYOUT(HREADYOUT_P5), 
  .HRDATA(HRDATA_P5),
  .mode_mirror(mode_mirror),
  .mode_filter(mode_filter),
  .mode_compare(mode_compare),
  .sobel_threshold(sobel_threshold),
  .Sa(Sa),
  .radio(radio),
  .Ex(Ex)
  
);




 wire file_resetn; 
AHB2LCD U_AHB2LCD(
//AHBLITE接口
 //从设备选择信号
  .HSEL(HSEL_P2),
  //全局信号
  .HCLK(clk),
  .HRESETn(cpuresetn),
  //地址，控制和写信号
  .HREADY(HREADY_P2),
  .HADDR(HADDR_P2),
  .HTRANS(HTRANS_P2),
  .HWRITE(HWRITE_P2),
  .HSIZE(HSIZE_P2),
  .HWDATA(HWDATA_P2),
  
  //传输响应和读数据
  .HRESP(HRESP_P2),
  .HREADYOUT(HREADYOUT_P2), 
  .HRDATA(HRDATA_P2),
  .cs(cs_lcd),               //片选,恒为0
  .wr(wr),               //写信号
  .rd(rd),               //读信号，恒为1
  .res(res),              //硬件复位，低有效
  .rs(rs),               //命令/数据选择
  .D(D),          //数据线
  .blk(blk),               //背光源控制，控制亮度，这里设置恒为1
  .scl(scl),
  .sda(sda),
  .int(int),
  .cint(cint),
  .S(S),
  .done(nec_done)
);

wire [7:0]Y_max;
wire [7:0]Y_min;
wire [7:0]Cb_threshold_max;
wire [7:0]Cr_threshold_max;
wire [8:0]CrplusCb_max;
wire [7:0]Y_Cb_Cr_min;
wire fifo_resetn;
AHB2ISP_MR u_AHB2ISP_MR( 
//AHBLITE接口
 //从设备选择信号
  .HSEL(HSEL_P3),
  //全局信号
  .HCLK(clk),
  .HRESETn(cpuresetn),
  //地址，控制和写信号
  .HREADY(HREADY_P3),
  .HADDR(HADDR_P3),
  .HTRANS(HTRANS_P3),
  .HWRITE(HWRITE_P3),
  .HSIZE(HSIZE_P3),
  .HWDATA(HWDATA_P3),
  
  //传输响应和读数据
  .HRESP(HRESP_P3),
  .HREADYOUT(HREADYOUT_P3),
  .HRDATA(HRDATA_P3),
  .isp_mode(isp_mode),
  .file_resetn(file_resetn),
  .Y_max(Y_max),
  .Y_min(Y_min),
  .Cb_threshold_max(Cb_threshold_max),
  .Cr_threshold_max(Cr_threshold_max),
  .CrplusCb_max(CrplusCb_max),
  .Y_Cb_Cr_min(Y_Cb_Cr_min),
  .key(key),
  .fifo_resetn(fifo_resetn)    
);

//AHBLITE-->7段数码管接口
AHB7SEGDEC uAHB7SEGDEC(
//AHBLITE接口
 //从设备选择信号
  .HSEL(HSEL_P4),
  //全局信号
  .HCLK(clk),
  .HRESETn(cpuresetn),
  //地址，控制和写信号
  .HREADY(HREADY_P4),
  .HADDR(HADDR_P4),
  .HTRANS(HTRANS_P4[1:0]),
  .HWRITE(HWRITE_P4),
  .HSIZE(HSIZE_P4),
  .HWDATA(HWDATA_P4[31:0]),
  
  //传输响应和读数据
  .HRESP(HRESP_P4),
  .HREADYOUT(HREADYOUT_P4),
  .HRDATA(HRDATA_P4),
  
  //七段数码管接口信号
  .seg(seg),
  .cs(cs),
  .IRQ_RESET(IRQ_RESET)
);
wire file_data_en;wire [7:0]file_data;
wire outen;wire [7:0]outbyte;wire sdcard_clk;

wire sdram_clk;


AHB2FIFO_SD u_AHB2FIFO_SD( 
//AHBLITE接口
 //从设备选择信号
  .HSEL(HSEL_P7),
  //全局信号
  .HCLK(clk),
  .HRESETn(cpuresetn),
  //地址，控制和写信号
  .HREADY(HREADY_P7),
  .HADDR(HADDR_P7),
  .HTRANS(HTRANS_P7),
  .HWRITE(HWRITE_P7),
  .HSIZE(HSIZE_P7),
  .HWDATA(HWDATA_P7),
  
  //传输响应和读数据
  .HRESP(HRESP_P7),
  .HREADYOUT(HREADYOUT_P7),
  .HRDATA(HRDATA_P7),
  .sdcard_clk(sdcard_clk), 
  .sdclk(sdclk),
  .sdcmd(sdcmd),
  .sddat(sddat),
  .file_data_en(file_data_en),
  .file_data(file_data),
  .file_resetn(file_resetn),
  .outen(outen),
  .outbyte(outbyte),
  .led(),
  .fifo_resetn(fifo_resetn)
);


wire pxlclk_i;wire pxlclk_5x_i;wire isp_clk;


pll_SDRAM u_pll_SDRAM1(
  .refclk(clk),
  .reset(!cpuresetn),
  .extlock(),
  .clk0_out(sd_clk),
  .clk1_out(sdram_clk),
  .clk2_out(sdcard_clk),
  .clk3_out(isp_clk)  
);

wire [7:0]do;reg re;wire [8:0]rdusedw;

SD_TEST_FIFO u_SD_TEST_FIFO(
.wclk(sdcard_clk),
.rclk(isp_clk),
.rstn(file_resetn&&cpuresetn),
.we(file_data_en),
.re(re),
.di(file_data),
.do(do),
.rdusedw(rdusedw)
 );
 
always@(posedge isp_clk or cpuresetn)
if(!cpuresetn)
re<=0;
else if(rdusedw>=64)
re<=1;
else 
re<=0;


pll_HDMI pll_HDMI11(
  .refclk(clk),
  .reset(!cpuresetn),
  .extlock(),
  .clk0_out(pxlclk_i),
  .clk1_out(pxlclk_5x_i)
);
ISP_subsystem u_ISP_subsystem(
.clk(isp_clk),
.cpuresetn(file_resetn&&cpuresetn),
.HDMI_CLK_P(HDMI_CLK_P),
.HDMI_D2_P(HDMI_D2_P),
.HDMI_D1_P(HDMI_D1_P),
.HDMI_D0_P(HDMI_D0_P),                                                                                                                                                  
.file_data(do),
.file_data_en(re),
.isp_mode(isp_mode),
.pxlclk_i(pxlclk_i),
.pxlclk_5x_i(pxlclk_5x_i),
.sd_clk(sd_clk),
.sdram_clk(sdram_clk),
.uart_tx0(),
.Y_max(Y_max),
.Y_min(Y_min),
.Cb_threshold_max(Cb_threshold_max),
.Cr_threshold_max(Cr_threshold_max),
.CrplusCb_max(CrplusCb_max),
.Y_Cb_Cr_min(Y_Cb_Cr_min),
.Ex(Ex),
.mode_mirror(mode_mirror),
.mode_filter(mode_filter),
.mode_compare(mode_compare),
.sobel_threshold(sobel_threshold),
.Sa(Sa),
.radio(radio)    
 );

/*uart_tx #(
    .CLK_FREQ                  ( 100000000            ),    // clk is 100MHz
    .BAUD_RATE                 ( 115200               ),
    .PARITY                    ( "NONE"               ),
    .STOP_BITS                 ( 1                    ),
    .BYTE_WIDTH                ( 1                    ),
    .FIFO_EA                   ( 14                   ),
    .EXTRA_BYTE_AFTER_TRANSFER ( ""                   ),
    .EXTRA_BYTE_AFTER_PACKET   ( ""                   )
) u_uart_tx (
    .rstn                      ( cpuresetn               ),
    .clk                       ( sdcard_clk            ),
    .i_tready                  (                      ),
    .i_tvalid                  ( file_data_en              ),
    .i_tdata                   ( file_data             ),
    .i_tkeep                   ( 1'b1                 ),
    .i_tlast                   ( 1'b0                 ),
    .o_uart_tx                 ( uart_tx0              )
);
*/

endmodule
