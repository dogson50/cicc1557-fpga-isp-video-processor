`timescale 1ns / 1ps
module YCbCr2RGB(
output reg[23:0]rgb,
input [7:0]Y,
input [7:0]Cb,
input [7:0]Cr
    );
wire [15:0]Crx359=(Cr-128)*359;         //359/256
wire [15:0]Cbx88=(Cb-128)*88;           //88/256
wire [15:0]Crx183=(Cr-128)*183;         //183/256
wire [15:0]Cbx454=(Cb-128)*454;         //454/256

always@(*)
begin
rgb[23:16]=Y+(Crx359>>8);
rgb[15:8]=Y-((Cbx88+Crx183)>>8);
rgb[7:0]=Y+(Cbx454>>8);
end
endmodule

