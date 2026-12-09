module rdfifo_new#(
parameter DATA_WIDTH=32,
parameter DEPTH_WIDTH=9
)( 
input clkw,
input we,
input [DATA_WIDTH-1:0]di,
output [DEPTH_WIDTH-1:0]wrusedw,
input clkr,
input re,
output reg[DATA_WIDTH/2-1:0]dout,
input rstn
);

reg counter;reg data_out_en;wire [DATA_WIDTH-1:0]data_out;

always@(posedge clkr or negedge rstn)
if(!rstn)
counter<=0;
else if(re)
counter<=!counter;

always@(*)
if(counter==1) dout=data_out[DATA_WIDTH/2-1:0];
else dout=data_out[DATA_WIDTH-1:DATA_WIDTH/2];

reg [DEPTH_WIDTH-1:0]addra,addrb;
 ram_forfifo ram2( 
	.dia(di), 
    .addra(addra),
    .clka(clkw), 
    .wea(we),
	.dob(data_out), 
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
addrb<=0;
else if(re&&counter==1)
addrb<=addrb+1;

assign wrusedw=(addra-addrb);
endmodule