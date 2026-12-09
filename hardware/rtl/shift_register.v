`timescale 1ns / 1ps
module shift_register#(
     parameter DATA_WIDTH=8 ,
     parameter DATA_DEPTH=1920
 )
 ( input [DATA_WIDTH-1:0]d,   
   input ce,
   input clk,
   input rstn,
   output [DATA_WIDTH-1:0]q,
   output  q_en
   );
   reg[10:0]addr;reg start;
  
always@(posedge clk or negedge rstn)
if(!rstn)
addr<=0;
else if((addr==DATA_DEPTH-1)&&ce)
addr<=0;
else if(ce)
addr<=addr+1;
   

always@(posedge clk or negedge rstn)
if(!rstn)
start<=0;
else if((addr==DATA_DEPTH-1)&&ce)
start<=1;

assign q_en=start&&ce;

 /*blk_mem_gen_0 bram0(
  .clka(clk),    // input wire clka
  .wea(ce),      // input wire [0 : 0] wea
  .addra(addr),  // input wire [10 : 0] addra
  .dina(d),    // input wire [7 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(addr),  // input wire [10 : 0] addrb
  .doutb(q)  // output wire [7 : 0] doutb
); */  
    
 bram bram1( 
	.dia(d), 
    .addra(addr), 
    .clka(clk),
    .wea(ce),
	.dob(q), 
    .addrb(addr), 
    .oceb(1), 
    .clkb(clk), 
    .rstb(!rstn)
);   
endmodule