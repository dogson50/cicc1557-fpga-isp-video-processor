module torgb565(
    input clk,
    input rstn,
    input outen,
    input [7:0]outbyte, 
    output reg rgb565_en,
    output [15:0]rgb565);

reg [23:0]rgb ;
reg [1:0]counter; 
always@(posedge clk or negedge rstn)
if(!rstn)
counter<=0;
else if(counter==2&&outen)
counter<=0;
else if(outen)
counter<=counter+1;

always@(posedge clk or negedge rstn)
if(!rstn)
begin
rgb565_en<=0;
end
else if(counter==0&&outen)
begin rgb[7:0]<=outbyte; rgb565_en<=0;end
else if(counter==1&&outen)
begin rgb[15:8]<=outbyte;rgb565_en<=0;end
else if(counter==2&&outen)
begin rgb[23:16]<=outbyte; rgb565_en<=1;end
else rgb565_en<=0;

assign rgb565={rgb[23:19],rgb[15:10],rgb[7:3]} ;
endmodule
