module rdfifo#(parameter DATA_WIDTH=32)(
input clkw,
input we,
input [DATA_WIDTH-1:0]di,
input clkr,
input re,
output [DATA_WIDTH/2-1:0]dout,
input rstn,
output [8:0]wrusedw
 );
reg [8:0]addra;reg [8:0]addrb;
reg counter;
wire [DATA_WIDTH-1:0]do;
rdfifo_ram rdfifo1( 
	.dia(di), 
    .addra(addra), 
    .clka(clkw), 
    .wea(we),
	.dob(do), 
    .addrb(addrb), 
    .clkb(clkr)
); 



always@(posedge clkw or negedge rstn)
if(!rstn)
addra<=0;
else if(we)
addra<=addra+1;

always@(posedge clkr or negedge rstn)
if(!rstn)
counter<=0;
else if(re)
counter<=counter+1;

always@(posedge clkr or negedge rstn)
if(!rstn)
addrb<=0;
else if(counter&re)
addrb<=addrb+1;

assign dout=counter?do[DATA_WIDTH-1:DATA_WIDTH/2]:do[DATA_WIDTH/2-1:0];
assign wrusedw=addra-addrb;

endmodule
