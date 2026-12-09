module sdram2vga(
    input   wire             clk            ,//100Mhz
    input   wire             clk_ref        ,//sdram_clk 100Mhz -80 degrees
    input   wire             rst_n          ,
    //GDATA CMOS 
    input   wire             wr_clk         ,
    input   wire             wr_en          ,
    input   wire    [15 :  0]wr_data        ,
    input   wire             wr_frame_sync  ,//not use
  
    //GDATA VGA 
    input   wire             rd_clk         ,//VGA clk
    input   wire             rd_en          ,//VGA RGB data valid
    output  wire    [15 :  0]rd_data        ,//to RGB565 output
    input   wire             rd_frame_sync,  //vga frame sync: vga_vsync,仅用于上电等待2帧后开始VGA读FIFO的同步操作
    output sdram_init_done
   );

parameter ROW_SAVE2SDRAM=4050;
wire sdram_cs_n;
wire sdram_ras_n ;  //SDRAM 行有效
wire sdram_cas_n;   //SDRAM 列有效
wire sdram_cke;     //SDRAM 时钟有效
wire sdram_we_n ;   //SDRAM 写有效
wire[1:0] sdram_ba;  //SDRAM Bank地址
wire [10:0] sdram_addr; //SDRAM 行/列地址
wire [31:0] sdram_data; //SDRAM 数据
reg wr_bank;reg rd_bank;

wire [31:0]sdram_din,sdram_dout;
wire [8:0]rdusedw,wrusedw;
reg [11:0]wr_row_addr,rd_row_addr;
wire sdram_wr_ack,sdram_rd_ack;
reg wr_sdram_request,rd_sdram_request;
reg	       wr_ack_r1;                    //sdram写响应寄存器      
reg	       wr_ack_r2;                    
reg        rd_ack_r1;                    //sdram读响应寄存器      
reg	       rd_ack_r2;   

//检测下降沿
assign write_done_flag = wr_ack_r2   & ~wr_ack_r1;	
assign read_done_flag  = rd_ack_r2   & ~rd_ack_r1;

//寄存sdram写响应信号,用于捕获sdram_wr_ack下降沿
always @(posedge clk_ref or negedge rst_n) begin
	if(!rst_n) begin
		wr_ack_r1 <= 1'b0;
		wr_ack_r2 <= 1'b0;
    end
	else begin
		wr_ack_r1 <= sdram_wr_ack;
		wr_ack_r2 <= wr_ack_r1;		
    end
end	

//寄存sdram读响应信号,用于捕获sdram_rd_ack下降沿
always @(posedge clk_ref or negedge rst_n) begin
	if(!rst_n) begin
		rd_ack_r1 <= 1'b0;
		rd_ack_r2 <= 1'b0;
    end
	else begin
		rd_ack_r1 <= sdram_rd_ack;
		rd_ack_r2 <= rd_ack_r1;
    end
end	





always@(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        wr_row_addr     <= 12'd0;
        wr_bank<= 1'b0;
    end else if(write_done_flag)begin/*negedge of wr_sdram_busy*/
        if(wr_row_addr == ROW_SAVE2SDRAM - 1)begin//写完规定行数
            wr_row_addr <= 12'd0;
            wr_bank<= !wr_bank;
        end else begin
            wr_row_addr <= wr_row_addr + 1'd1;
            wr_bank<= wr_bank;
        end
    end
end





always@(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        rd_row_addr     <= 12'd0;
        rd_bank    <= 1'b1;
    end else if(read_done_flag)begin/*negedge of rd_sdram_busy*/
        if(rd_row_addr == ROW_SAVE2SDRAM - 1)begin//写完规定行数
            rd_row_addr <= 12'd0;
            rd_bank<=(rd_bank==wr_bank)?!rd_bank:rd_bank;
        end else begin
            rd_row_addr <= rd_row_addr + 1'd1;
            rd_bank<= rd_bank;
        end
    end
end
//sdram 读写请求信号产生模块
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		wr_sdram_request <= 0;
		rd_sdram_request <= 0;
	end
	else if(sdram_init_done) begin       //SDRAM初始化完成后才能响应读写请求
                                         //优先执行写操作，防止写入SDRAM中的数据丢失
		if(rdusedw >= 9'd256) begin   //若写端口FIFO中的数据量达到了写突发长度
			wr_sdram_request <= 1;		     //发出写sdarm请求
			rd_sdram_request <= 0;		     
		end
		else if((wrusedw < 9'd256)    //若读端口FIFO中的数据量小于读突发长度，
                 ) begin //同时sdram读使能信号为高
			wr_sdram_request <= 0;		     
			rd_sdram_request <= 1;		     //发出读sdarm请求
		end
		else begin
			wr_sdram_request <= 0;
			rd_sdram_request <= 0;
		end
	end
	else begin
		wr_sdram_request <= 0;
		rd_sdram_request <= 0;
	end
end


reg vga_access_allow;
reg [1:0]buff2;
always@(posedge rd_clk or negedge rst_n)begin
    if(!rst_n)  buff2   <= 2'd0;
    else        buff2   <= {buff2[0],rd_frame_sync};
end
reg [1:0]frame_cnt;
always@(posedge rd_clk or negedge rst_n)begin
    if(!rst_n)begin
        frame_cnt <= 2'd0;
        vga_access_allow <= 0;
    end else if(buff2 == 2'b10)begin
        frame_cnt <= frame_cnt + 1'd1;
        if(frame_cnt == 2'd1)//VGA 上电后的第3帧开始读FIFO
            vga_access_allow <= 1;
        else
            vga_access_allow <= vga_access_allow;
    end else begin
        frame_cnt <= frame_cnt;
    end
end



//例化写端口FIFO
wrfifo	wrfifo(
    //用户接口
	.clkw		(wr_clk),		     //写时钟
	.we		(wr_en),		     //写请求
	.di		(wr_data),			     //写数据
    
    //sdram接口
	.clkr		(clk_ref),			     //读时钟
	.re		(sdram_wr_ack),		     //读请求
	.dout			(sdram_din),		     //读数据

	.rdusedw	(rdusedw),			     //FIFO中的数据量
	.rstn		(rst_n)  //异步清零信号
    );	
    
 
 //例化读端口FIFO
rdfifo_new	rdfifo(
	//sdram接口
	.clkw		(clk_ref),       	     //写时钟
	.we		(sdram_rd_ack),  	     //写请求
	.di		(sdram_dout),  		     //写数据
    
	//用户接口
	.clkr		(rd_clk),              //读时钟
	.re		(rd_en&&vga_access_allow),     	     //读请求
	.dout			(rd_data),			     //读数据

	.wrusedw	(wrusedw),        	     //FIFO中的数据量
	.rstn		(rst_n)  //异步清零信号   
    );   
    
//SDRAM控制器
sdram_controller u_sdram_controller(
	.clk				(clk),			//sdram 控制器时钟
	.rst_n				(rst_n),			//系统复位
    
	//SDRAM 控制器写端口	
	.sdram_wr_req		(wr_sdram_request), 	//sdram 写请求
	.sdram_wr_ack		(sdram_wr_ack), 	//sdram 写响应
	.sdram_wr_addr		({wr_bank,wr_row_addr,8'h0}), 	//sdram 写地址
	.sdram_wr_burst		(9'd256),		    //写sdram时数据突发长度
	.sdram_din  		(sdram_din),    	//写入sdram中的数据
    
    //SDRAM 控制器读端口
	.sdram_rd_req		(rd_sdram_request), 	//sdram 读请求
	.sdram_rd_ack		(sdram_rd_ack),		//sdram 读响应
	.sdram_rd_addr		({rd_bank,rd_row_addr,8'h0}), 	//sdram 读地址
	.sdram_rd_burst		(9'd256),		    //读sdram时数据突发长度
	.sdram_dout		    (sdram_dout),   	//从sdram中读出的数据
    
	.sdram_init_done	(sdram_init_done),	//sdram 初始化完成标志

	//SDRAM 芯片接口
	.sdram_cke			(sdram_cke),		//SDRAM 时钟有效
	.sdram_cs_n			(sdram_cs_n),		//SDRAM 片选
	.sdram_ras_n		(sdram_ras_n),		//SDRAM 行有效	
	.sdram_cas_n		(sdram_cas_n),		//SDRAM 列有效
	.sdram_we_n			(sdram_we_n),		//SDRAM 写有效
	.sdram_ba			(sdram_ba),			//SDRAM Bank地址
	.sdram_addr			(sdram_addr),		//SDRAM 行/列地址
	.sdram_data			(sdram_data)		//SDRAM 数据	
    );
    
 SDRAM sdram1
(
	.clk(clk_ref),        //SDRAM 芯片时钟
	.ras_n(sdram_ras_n),    //SDRAM 行有效
	.cas_n(sdram_cas_n),    //SDRAM 列有效
	.we_n(sdram_we_n),      //SDRAM 写有效
	.addr(sdram_addr),      //SDRAM 行/列地址
	.ba(sdram_ba),      	//SDRAM Bank地址
	.dq(sdram_data),		//SDRAM 数据
	.cs_n(sdram_cs_n),  	//SDRAM 片选
	.dm0(0),
	.dm1(0),
	.dm2(0),
	.dm3(0),
	.cke(sdram_cke)  //SDRAM 时钟有效
);   
endmodule