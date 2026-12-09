module SD_ASNC_WRFIFO(
input wclk,
input rclk,
input rstn,
input we,
input re,
input [7:0]di,
output[31:0]do,
output [7:0]rdusedw
 );

reg [1:0]counter;reg [31:0]din;reg din_en; 

always@(posedge wclk or negedge rstn)
if(!rstn)
counter<=0;
else if(we)
counter<=counter+1;

always@(posedge wclk or negedge rstn)
if(!rstn)
begin
din_en<=0;
end
else if(counter==0&&we)
begin din[7:0]<=di; din_en<=0;end
else if(counter==1&&we)
begin din[15:8]<=di; din_en<=0;end
else if(counter==2&&we)
begin din[23:16]<=di; din_en<=0;end
else if(counter==3&&we)
begin din[31:24]<=di; din_en<=1;end
else din_en<=0;



reg [7:0]addra,addrb;
sd_ram sd_ram1( 
	.dia(din), 
    .addra(addra), 
    .clka(wclk), 
    .wea(din_en),
	.dob(do), 
    .addrb(addrb), 
    .clkb(rclk)
);
always@(posedge wclk or negedge rstn)
if(!rstn)
addra<=0;
else if(din_en)
addra<=addra+1;

always@(posedge rclk or negedge rstn)
if(!rstn)
addrb<=0;
else if(re)
addrb<=addrb+1;



assign rdusedw=(addra-addrb);

endmodule


