module FIFO_SD#(
parameter DATA_WIDTH=8)(
input clk,
input rstn,
input we,
input re,
input [DATA_WIDTH-1:0]di,
output[DATA_WIDTH-1:0]do,
output [9:0]rdusedw
 );





reg [9:0]addra,addrb;
sd_ram sd_ram1( 
	.dia(di), 
    .addra(addra), 
    .clka(clk), 
    .wea(we),
	.dob(do), 
    .addrb(addrb), 
    .clkb(clk)
);
always@(posedge clk or negedge rstn)
if(!rstn)
addra<=0;
else if(we)
addra<=addra+1;

always@(posedge clk or negedge rstn)
if(!rstn)
addrb<=0;
else if(re)
addrb<=addrb+1;

assign rdusedw=(addra-addrb);

endmodule
