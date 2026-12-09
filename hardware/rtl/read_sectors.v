//编写此文件依据为sdio2.0
//最后更新日期：5月8号
//编写者：肖俊
//参考：github与知乎 wangxuan95大佬的编写思路，做的工作主要是修改完善以适应自己的系统
module sd_sectors # (
    parameter [2:0] CLK_DIV = 3'd1,     // when clk =   0~ 25MHz , set CLK_DIV = 3'd1,
                                        // when clk =  25~ 50MHz , set CLK_DIV = 3'd2,
                                        // when clk =  50~100MHz , set CLK_DIV = 3'd3,
                                        // when clk = 100~200MHz , set CLK_DIV = 3'd4,
                                        // ......
    parameter       SIMULATE = 0
) (
    // rstn active-low, 1:working, 0:reset
    input  wire         rstn,
    // clock
    input  wire         clk,
    // SDcard signals (connect to SDcard), this design do not use sddat1~sddat3.
    output wire         sdclk,
    inout               sdcmd,
    input  wire         sddat0,// FPGA only read SDDAT signal but never drive it
    input  wire         sddat1,// FPGA only read SDDAT signal but never drive it
    input  wire         sddat2,// FPGA only read SDDAT signal but never drive it
    input  wire         sddat3,// FPGA only read SDDAT signal but never drive it            
    // show card status
    output wire [ 3:0]  card_stat,         // show the sdcard initialize status
    output reg  [ 1:0]  card_type,         // 0=UNKNOWN    , 1=SDv1    , 2=SDv2  , 3=SDHCv2
    output wire [1:0]   data_stat,
    // user read sector command interface (sync with clk)
    input  wire         rstart,           //读开始信号
    input  wire [31:0]  rsector,          //读起始扇区  
    input  wire [7:0]   rsector_count,    //读扇区数量
    output wire         rbusy,           //初始化未完成
    output wire         wait_to_read,           //可以读的状态
    output wire          rsector_done,     //一个扇区读取完毕
    // sector data output interface (sync with clk)
    output reg          outen,             // when outen=1, a byte of sector content is read out from outbyte
    output reg  [ 8:0]  outaddr,           // outaddr from 0 to 511, because the sector size is 512
    output reg  [ 7:0]  outbyte            // a byte of sector content
);
localparam [1:0] UNKNOWN = 2'd0,      // SD card type
                 SDv1    = 2'd1,
                 SDv2    = 2'd2,
                 SDHCv2  = 2'd3;
 localparam [15:0] FASTCLKDIV = (16'd1 << CLK_DIV) ;
localparam [15:0] SLOWCLKDIV = FASTCLKDIV * (SIMULATE ? 16'd5 : 16'd48);
reg        start  = 1'b0;
reg [15:0] precnt = 0;
reg [ 5:0] cmd    = 0;
reg [31:0] arg    = 0;
reg [15:0] clkdiv = SLOWCLKDIV;



wire       busy, done, timeout, syntaxe;
wire[31:0] resparg;

reg        sdv1_maybe = 1'b0;
reg [ 2:0] cmd8_cnt   = 0;
reg [15:0] rca = 0;
reg [31:0] ridx   = 0;

localparam [3:0] CMD0      = 4'd0,            
                 CMD8      = 4'd1,
                 CMD55_41  = 4'd2,
                 ACMD41    = 4'd3,
                 CMD2      = 4'd4,
                 CMD3      = 4'd5,
                 CMD7      = 4'd6,
                 CMD55_6   = 4'd7,
                 ACMD6     = 4'd8,
                 CMD16     = 4'd9,
                 WAIT      = 4'd10,             //传输态            官方定义
                 CMD17     = 4'd11,
                 CMD18     = 4'd12,
                 READING   = 4'd13,             //sending data state 官方定义
                 CMD12     = 4'd14;


reg [3:0] sdcmd_stat = CMD0;

reg        sdclkl = 1'b0;
localparam [1:0] RWAIT    = 2'd0,               //等待数据接受的状态，一旦四dat线拉低，进入接收状态，不处于sending data state那么就严格待在这个状态
                 RDURING  = 2'd1,               //接收状态，接收一个块的数据
                 RTAIL    = 2'd2,               //有效数据块后面存在CRC校验码，可加入校验，这里我选择不校验（若较真可以加上）
                 RTIMEOUT = 2'd3;               //超时状态，也就是说一定时间内SD卡并未在数据线上响应
reg [1:0] sddat_stat = RWAIT;
reg [7:0]counter_sector=0;
//标记点，数据接收计数以及返回初始化完成和读操作完成标准信号
//
assign rbusy=sdcmd_stat<=9;
assign wait_to_read=sdcmd_stat==WAIT;


assign card_stat = sdcmd_stat;    //卡状态即cmd状态
assign data_stat=sddat_stat;

//发送命令的子模块
sdcmd_ctrl u_sdcmd_ctrl (
    .rstn        ( rstn         ),
    .clk         ( clk          ),
    .sdclk       ( sdclk        ),
    .sdcmd       ( sdcmd        ),
    .clkdiv      ( clkdiv       ),
    .start       ( start        ),
    .precnt      ( precnt       ),
    .cmd         ( cmd          ),
    .arg         ( arg          ),
    .busy        ( busy         ),
    .done        ( done         ),
    .timeout     ( timeout      ),
    .syntaxe     ( syntaxe      ),
    .resparg     ( resparg      )
);

task set_cmd;
    input [ 0:0] _start;
    input [15:0] _precnt;
    input [ 5:0] _cmd;
    input [31:0] _arg;
//task automatic set_cmd(input _start, input[15:0] _precnt='0, input[5:0] _cmd='0, input[31:0] _arg='0 );
begin
    start  <= _start;
    precnt <= _precnt;
    cmd    <= _cmd;
    arg    <= _arg;
end
endtask

always @ (posedge clk or negedge rstn)
    if(~rstn) begin
        set_cmd(0,0,0,0);
        clkdiv      <= SLOWCLKDIV;
        rca         <= 0;
        sdv1_maybe  <= 1'b0;
        card_type   <= UNKNOWN;
        sdcmd_stat  <= CMD0;
        cmd8_cnt    <= 0;
    end else begin
        set_cmd(0,0,0,0);
        if(sdcmd_stat == READING) begin
            if(sddat_stat==RTIMEOUT) begin
                if(rsector_count==1)
                sdcmd_stat <= CMD17;
                else if(rsector_count>=2)
                sdcmd_stat <= CMD18;
            end 
            else if((counter_sector==rsector_count-1)&&rsector_done&&rsector_count==1)       //扇区
                    sdcmd_stat <= WAIT;
            else if(counter_sector==rsector_count-1&&rsector_done)  
                    sdcmd_stat <= CMD12;               
        end 
        else if(sdcmd_stat==WAIT)
        begin
          if(rstart&&rsector_count==1) 
             sdcmd_stat <= CMD17;  
           else if(rstart&&rsector_count>=0)
            sdcmd_stat <= CMD18; 
        end
               
        else if(~busy) begin
            case(sdcmd_stat)
                CMD0    :   set_cmd(1, (SIMULATE?512:64000),  0,  'h00000000);
                CMD8    :   set_cmd(1,                 512 ,  8,  'h000001aa);
                CMD55_41:   set_cmd(1,                 512 , 55,  'h00000000);
                ACMD41  :   set_cmd(1,                 256 , 41,  'h40100000);
                CMD2    :   set_cmd(1,                 256 ,  2,  'h00000000);
                CMD3    :   set_cmd(1,                 256 ,  3,  'h00000000);
                CMD7    :   set_cmd(1,                 256 ,  7, {rca,16'h0});
                CMD55_6 :   set_cmd(1,                 512 , 55, {rca,16'h0});
                ACMD6   :   set_cmd(1,                 256 ,  6,  'h00000002);
                CMD16   :   set_cmd(1, (SIMULATE?512:64000), 16,  'h00000200);
                CMD17   :   set_cmd(1, 96, 17, (card_type==SDHCv2) ? rsector : (rsector<<9) );
                CMD18   :   set_cmd(1, 96, 18, (card_type==SDHCv2) ? rsector : (rsector<<9) );
                CMD12   :   set_cmd(1, 96, 12, 'h00000000);        
            endcase
        end else if(done) begin
            case(sdcmd_stat)
                CMD0    :   sdcmd_stat <= CMD8;
                CMD8    :   if(~timeout && ~syntaxe && resparg[7:0]==8'haa) begin
                                sdcmd_stat <= CMD55_41;
                            end else if(timeout) begin
                                cmd8_cnt <= cmd8_cnt + 3'd1;
                                if (cmd8_cnt == 3'b111) begin
                                    sdv1_maybe <= 1'b1;
                                    sdcmd_stat <= CMD55_41;
                                end
                            end
                CMD55_41:   if(~timeout && ~syntaxe)
                                sdcmd_stat <= ACMD41;
                ACMD41  :   if(~timeout && ~syntaxe && resparg[31]) begin
                                card_type <= sdv1_maybe ? SDv1 : (resparg[30] ? SDHCv2 : SDv2);
                                sdcmd_stat <= CMD2;
                            end else begin
                                sdcmd_stat <= CMD55_41;
                            end
                CMD2    :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= CMD3;
                CMD3    :   if(~timeout && ~syntaxe) begin
                                rca <= resparg[31:16];
                                sdcmd_stat <= CMD7;
                            end
                CMD7    :   if(~timeout && ~syntaxe) begin
                                clkdiv  <= FASTCLKDIV;
                                sdcmd_stat <=CMD55_6;
                            end
                CMD55_6 :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= ACMD6;  
                ACMD6   :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= CMD16;                     
                CMD16   :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= WAIT;                    
                CMD17   :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= READING;                       
                CMD18   :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= READING;   
                CMD12   :   if(~timeout && ~syntaxe)
                                sdcmd_stat <= WAIT;                
            endcase
        end
    end

always @ (posedge clk or negedge rstn)
    if(~rstn) begin
        outen   <= 1'b0;
        outaddr <= 0;
        outbyte <= 0;
        sdclkl  <= 1'b0;
        sddat_stat <= RWAIT;
        ridx    <= 0;
    end else begin
        outen   <= 1'b0;
        outaddr <= 0;
        sdclkl  <= sdclk;
        if(sdcmd_stat!=READING) begin
            sddat_stat <= RWAIT;
            ridx   <= 0;
        end else if(~sdclkl & sdclk) begin              //检测下降沿
            case(sddat_stat)
                RWAIT   : begin
                    if(~sddat0&&~sddat1&&~sddat2&&~sddat3) begin
                        sddat_stat <= RDURING;
                        ridx   <= 0;
                    end else begin
                        if(ridx > 1000000)      // according to SD datasheet, 1ms is enough to wait for DAT result, here, we set timeout to 1000000 clock cycles = 80ms (when SDCLK=12.5MHz)
                            sddat_stat <= RTIMEOUT;
                        ridx   <= ridx + 1;
                    end
                end
                RDURING : begin
                    outbyte[3'd7 - 4*ridx[0]] <= sddat3;
                    outbyte[3'd6 - 4*ridx[0]] <= sddat2;
                    outbyte[3'd5 - 4*ridx[0]] <= sddat1;
                    outbyte[3'd4 - 4*ridx[0]] <= sddat0;
                    if(ridx[0] == 1'd1) begin
                        outen  <= 1'b1;
                        outaddr<= ridx[9:1];
                    end
                    if(ridx >= 512*2-1) begin
                        sddat_stat <= RTAIL;
                        ridx   <= 0; 
                    end else begin
                        ridx   <= ridx + 1;
                    end
                end
                RTAIL   : begin
                    ridx   <= ridx + 1;
                    if (ridx >= 17-1)
                        begin
                        sddat_stat <= RWAIT; 
                        ridx<=0;
                        end                   
                end
            endcase
        end
    end


assign asyn_done=(sddat_stat==RTAIL&&ridx==17-1);

reg asyn_done1;
always@(posedge clk)
asyn_done1<=asyn_done;

assign rsector_done=!asyn_done1&&asyn_done;

always@(posedge clk or negedge rstn)
if(~rstn) 
counter_sector<=0;
else if(sdcmd_stat==READING)
begin
if((counter_sector==rsector_count-1)&&rsector_done)
counter_sector<=0;
else if(rsector_done)
counter_sector<=counter_sector+1;
end
else counter_sector<=0;



endmodule