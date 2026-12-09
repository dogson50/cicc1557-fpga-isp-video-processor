`timescale 1ns / 1ps
module RGB2YCbCr(
input [23:0]rgb,
output reg [7:0]Y,
output reg signed[7:0]Cb,
output reg signed[7:0]Cr   
);

wire [15:0]red_x77=(rgb[23:16]  << 6) + (rgb[23:16]  << 3) + (rgb[23:16]  << 2)+rgb[23:16];
wire [15:0]green_x150 = (rgb[15:8]<< 7) + (rgb[15:8]<< 4) + (rgb[15:8]<< 2) + (rgb[15:8]<<1);
wire [15:0]blue_x29   = (rgb[7:0] << 4) + (rgb[7:0] << 3) + (rgb[7:0] << 2)+rgb[7:0];

wire [15:0]red_x43=(rgb[23:16]  << 5) + (rgb[23:16]  << 3) + (rgb[23:16]  << 1)+rgb[23:16];
wire [15:0]green_x85 = (rgb[15:8]<< 6) + (rgb[15:8]<< 4) + (rgb[15:8]<< 2) + (rgb[15:8]);
 
wire [15:0]green_x107 = (rgb[15:8]<< 6) + (rgb[15:8]<< 5) + (rgb[15:8]<< 3) + (rgb[15:8]<<1)+rgb[15:8]; 
wire [15:0]blue_x21   = (rgb[7:0] << 4) + (rgb[7:0] << 2) + rgb[7:0];
always@(*)
begin
Y=(red_x77+green_x150+blue_x29)>>8;
Cb=128+(rgb[7:0]>>1)-((red_x43+green_x85)>>8);
Cr=128+(rgb[23:16]>>1)-((green_x107+blue_x21)>>8);
end

endmodule
