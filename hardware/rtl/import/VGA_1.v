
//1920*1080
//?? 7 ???????????????????????? 6 ??????????
//`define Resolution_480x272 1 //??? 9MHz
//`define Resolution_640x480 1 //??? 25.175MHz
//`define Resolution_800x480 1 //??? 33MHz
//`define Resolution_800x600 1 //??? 40MHz
//`define Resolution_1024x768 1 //??? 65MHz
//`define Resolution_1280x720 1 //??? 74.25MHz
`define Resolution_1920x1080 1 //??? 148.5MHz
//????????????
`ifdef Resolution_480x272
`define H_Total_Time 12'd525
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd2
`define H_Sync_Time 12'd41
`define H_Back_Porch 12'd2
`define H_Left_Border 12'd0
`define V_Total_Time 12'd286
`define V_Bottom_Border 12'd0
`define V_Front_Porch 12'd2
`define V_Sync_Time 12'd10
`define V_Back_Porch 12'd2
`define V_Top_Border 12'd0
`elsif Resolution_640x480
`define H_Total_Time 12'd800
`define H_Right_Border 12'd8
`define H_Front_Porch 12'd8
`define H_Sync_Time 12'd96
`define H_Back_Porch 12'd40
`define H_Left_Border 12'd8
`define V_Total_Time 12'd525
`define V_Bottom_Border 12'd8
`define V_Front_Porch 12'd2
`define V_Sync_Time 12'd2
`define V_Back_Porch 12'd25
`define V_Top_Border 12'd8
`elsif Resolution_800x480
`define H_Total_Time 12'd1056
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd40
`define H_Sync_Time 12'd128
`define H_Back_Porch 12'd88
`define H_Left_Border 12'd0
`define V_Total_Time 12'd525
`define V_Bottom_Border 12'd8
`define V_Front_Porch 12'd2
`define V_Sync_Time 12'd2
`define V_Back_Porch 12'd25
`define V_Top_Border 12'd8
`elsif Resolution_800x600
`define H_Total_Time 12'd1056
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd40
`define H_Sync_Time 12'd128
`define H_Back_Porch 12'd88
`define H_Left_Border 12'd0
`define V_Total_Time 12'd628
`define V_Bottom_Border 12'd0
`define V_Front_Porch 12'd1
`define V_Sync_Time 12'd4
`define V_Back_Porch 12'd23
`define V_Top_Border 12'd0
`elsif Resolution_1024x768
`define H_Total_Time 12'd1344
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd24
`define H_Sync_Time 12'd136
`define H_Back_Porch 12'd160
`define H_Left_Border 12'd0
`define V_Total_Time 12'd806
`define V_Bottom_Border 12'd0
`define V_Front_Porch 12'd3
`define V_Sync_Time 12'd6
`define V_Back_Porch 12'd29
`define V_Top_Border 12'd0
`elsif Resolution_1280x720
`define H_Total_Time 12'd1650
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd110
`define H_Sync_Time 12'd40
`define H_Back_Porch 12'd220
`define H_Left_Border 12'd0
`define V_Total_Time 12'd750
`define V_Bottom_Border 12'd0
`define V_Front_Porch 12'd5
`define V_Sync_Time 12'd5
`define V_Back_Porch 12'd20
`define V_Top_Border 12'd0
`elsif Resolution_1920x1080
`define H_Total_Time 12'd2200
`define H_Right_Border 12'd0
`define H_Front_Porch 12'd88
`define H_Sync_Time 12'd44
`define H_Back_Porch 12'd148
`define H_Left_Border 12'd0
`define V_Total_Time 12'd1125
`define V_Bottom_Border 12'd0
`define V_Front_Porch 12'd4
`define V_Sync_Time 12'd5
`define V_Back_Porch 12'd36
`define V_Top_Border 12'd0
`endif
`timescale 1ns/1ns
module VGA_1(
clk25m,
rstn,
data_in,
hcount,
vcount,
VGA_HS,
VGA_VS,
VGA_R,
VGA_G,
VGA_B,
VGA_BLK,
data_en,
VGA_CLK );
input clk25m;
input rstn;
input [23:0] data_in;
output [11:0] hcount;
output [11:0] vcount;
output data_en;
output reg VGA_HS;
output reg VGA_VS;
output reg [7:0]VGA_R;
output reg [7:0]VGA_G;
output reg [7:0]VGA_B;
output  VGA_BLK; 
output VGA_CLK;
wire hcount_ov;
wire vcount_ov;
//----------------???????----------------
reg [11:0] hcount_r; //??????
reg [11:0] vcount_r; //??????
assign VGA_CLK = ~clk25m;
parameter hdat_begin = `H_Sync_Time + `H_Back_Porch +
`H_Left_Border - 1'b1;
parameter hdat_end = `H_Total_Time - `H_Right_Border -
`H_Front_Porch - 1'b1;
parameter vdat_begin = `V_Sync_Time + `V_Back_Porch +
`V_Top_Border - 1'b1;
parameter vdat_end = `V_Total_Time - `V_Bottom_Border -
`V_Front_Porch - 1'b1; 
assign hcount = VGA_BLK?(hcount_r - hdat_begin):12'd0;
assign vcount = VGA_BLK?(vcount_r - vdat_begin):12'd0;
//???
assign hcount_ov = (hcount_r >= `H_Total_Time - 1);
always@(posedge clk25m or negedge rstn)
if(!rstn)
hcount_r <= 0;
else if(hcount_ov)
hcount_r <= 0;
else
hcount_r <= hcount_r + 1'b1;
//???
assign vcount_ov = (vcount_r >= `V_Total_Time - 1);
always@(posedge clk25m or negedge rstn)
if(!rstn)
vcount_r <= 0;
else if(hcount_ov) begin
if(vcount_ov)
vcount_r <= 0;
else
vcount_r <= vcount_r + 1'd1;
end
else
vcount_r <= vcount_r;


assign VGA_BLK = ((hcount_r >= hdat_begin)&&(hcount_r <hdat_end))&&((vcount_r >= vdat_begin)&&(vcount_r < vdat_end));
assign data_en = ((hcount_r >= hdat_begin-1)&&(hcount_r <hdat_end-1))&&((vcount_r >= vdat_begin)&&(vcount_r < vdat_end));

always@(posedge clk25m) begin
VGA_HS <= (hcount_r > `H_Sync_Time - 1);
VGA_VS <= (vcount_r > `V_Sync_Time - 1);
{VGA_R,VGA_G,VGA_B} <= (VGA_BLK)?data_in:1'd0;
end
endmodule