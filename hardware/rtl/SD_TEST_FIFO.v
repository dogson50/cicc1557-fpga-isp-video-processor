module SD_TEST_FIFO(
input wclk,
input rclk,
input rstn,
input we,
input re,
input [7:0]di,
output[7:0]do,
output [8:0]rdusedw);

reg [8:0]addra,addrb;
RAM_SD SD_ram1( 
	.dia(di), 
    .addra(addra), 
    .clka(wclk), 
    .wea(we),
	.dob(do), 
    .addrb(addrb), 
    .clkb(rclk)
);
always@(posedge wclk or negedge rstn)
if(!rstn)
addra<=0;
else if(we)
addra<=addra+1;

always@(posedge rclk or negedge rstn)
if(!rstn)
addrb<=0;
else if(re)
addrb<=addrb+1;



assign rdusedw=(addra-addrb);


endmodule
