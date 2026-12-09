module demosaic#
(parameter H_SIZE=1936,
 parameter V_SIZE=1088
)(
input clk,
input rstn,
input [7:0]data_in,
input data_in_en,
output [23:0]rgb888,
output rgb565_en,
output send_en
 );
wire [7:0]data;
wire data_en;


data_fliter#(                 //除去低字节
.DATA_WIDTH(8)
)
data_fliter1(
.clk(clk),
.rstn(rstn),
.data_in(data_in),
.data_in_en(data_in_en),
.data_out(data),
.data_out_en(data_en)
);

 matrix_rgb#(
.DATA_WIDTH(8),
.H_SIZE(H_SIZE),
.V_SIZE(V_SIZE)
)matrix_rgb(
.clk(clk),
.rstn(rstn),
.data_in(data),
.data_in_en(data_en),
.rgb(rgb888),
.rgb_en(send_en)
    ); 
    
reg [10:0]hcounter,vcounter;
always@(posedge clk or negedge rstn)
if(!rstn)
hcounter<=0;
else if(hcounter==H_SIZE-3&&send_en)
hcounter<=0;
else if(send_en)  
hcounter<=hcounter+1;

always@(posedge clk or negedge rstn)
if(!rstn)
vcounter<=0;
else if(hcounter==H_SIZE-3&&send_en&&vcounter==V_SIZE-3)
vcounter<=0;
else if(hcounter==H_SIZE-3&&send_en)  
vcounter<=vcounter+1;

assign H_en=(hcounter>=7)&&(hcounter<=H_SIZE-10);     //目的是变成1920  1080
assign V_en=(vcounter>=3)&&(vcounter<=V_SIZE-6);


assign rgb565_en=H_en&&V_en&&send_en;
endmodule
