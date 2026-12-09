`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/05/05 23:29:57
// Design Name: 
// Module Name: ramfifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module wrfifo#(
parameter DATA_WIDTH=32,
parameter DEPTH_WIDTH=9
)
(
input clkw,
input we,
input [DATA_WIDTH/2-1:0]di,
output [DEPTH_WIDTH-1:0]rdusedw,
input clkr,
input re,
output [DATA_WIDTH-1:0]dout,
input rstn
    );

reg counter;reg data_in_en;reg [DATA_WIDTH-1:0]data_in;
always@(posedge clkw or negedge rstn)
if(!rstn)
counter<=0;
else if(we)
counter<=!counter;

always@(posedge clkw or negedge rstn)
if(!rstn)
begin
data_in_en<=1'b0;
end
else if(we&&counter==0)
begin 
data_in_en<=1'b0;
data_in[DATA_WIDTH/2-1:0]<=di;
end
else if(we&&counter==1)
begin 
data_in_en<=1'b1;
data_in[DATA_WIDTH-1:DATA_WIDTH/2]<=di;
end
else
data_in_en<=1'b0;

    
    
reg [DEPTH_WIDTH-1:0]addra,addrb;
 ram_forfifo ram1( 
	.dia(data_in), 
    .addra(addra),
    .clka(clkw), 
    .wea(data_in_en),
	.dob(dout), 
    .addrb(addrb), 
    .clkb(clkr)
);  

always@(posedge clkw or negedge rstn)
if(!rstn)
addra<=0;
else if(data_in_en)
addra<=addra+1;

always@(posedge clkr or negedge rstn)
if(!rstn)
addrb<=0;
else if(re)
addrb<=addrb+1;

assign rdusedw=(addra-addrb);
endmodule

