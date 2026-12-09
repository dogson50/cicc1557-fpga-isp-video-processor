module compare2#(
parameter H_SIZE=1920
)(
input clk,
input rstn,
input [15:0]RGB0,
input [15:0]RGB1,
input EN0,
input EN1,
output reg[15:0]display_rgb,
output reg display_en
);

reg counter0,counter1;reg [15:0]rgb0,rgb1;reg rgb0_en,rgb1_en;reg [9:0]counter;
reg [10:0]addra0,addrb0;
reg [10:0]addra1,addrb1;
wire [15:0]data_out0,data_out1;


always@(posedge clk or negedge rstn)
if(!rstn)
counter0<=0;
else if(EN0)
counter0<=counter0+1;

always@(posedge clk or negedge rstn)
if(!rstn)
begin
rgb0_en<=0;
end
else if(EN0&&counter0==0)
begin
rgb0<=RGB0;rgb0_en<=1;
end
else rgb0_en<=0;

always@(posedge clk or negedge rstn)
if(!rstn)
counter1<=0;
else if(EN1)
counter1<=counter1+1;

always@(posedge clk or negedge rstn)
if(!rstn)
begin
rgb1_en<=0;
end
else if(EN1&&counter1==0)
begin
rgb1<=RGB1;rgb1_en<=1;
end
else rgb1_en<=0;

ram1024 ram0( 
	.dia(rgb0), 
    .addra(addra0), 
    .clka(clk), 
    .wea(rgb0_en),
	.dob(data_out0), 
    .addrb(addrb0), 
    .clkb(clk)
);

ram1024 ram1( 
	.dia(rgb1), 
    .addra(addra1), 
    .clka(clk), 
    .wea(rgb1_en),
	.dob(data_out1), 
    .addrb(addrb1), 
    .clkb(clk)
);
always@(posedge clk or negedge rstn)
if(!rstn)
addra0<=0;
else if(rgb0_en)
addra0<=addra0+1;

always@(posedge clk or negedge rstn)
if(!rstn)
addra1<=0;
else if(rgb1_en)
addra1<=addra1+1;

wire [10:0] data0=(addra0-addrb0);wire [10:0] data1=(addra1-addrb1);
reg [2:0]state;

localparam SHIFT=0;
localparam WAIT0=1;
localparam BROST0=2;
localparam WAIT1=3;
localparam BROST1=4;
always@(posedge clk or negedge rstn)
if(!rstn)
begin
state<=SHIFT;
addrb0<=0;
addrb1<=0;
display_en<=0;
end
else case(state)
SHIFT:

begin 
 if(addra0==H_SIZE/2-1&&rgb0_en)
  begin
   state<=WAIT0;addrb0<=addrb0+1;display_rgb<=rgb0;display_en<=1;
  end

 else if(rgb0_en)
  begin
   addrb0<=addrb0+1;display_rgb<=rgb0;display_en<=1;
  end
 else display_en<=0;

end

WAIT0:
begin
display_en<=0;
if(data1>=H_SIZE/2)
begin
state<=BROST0;counter<=0;display_rgb<=data_out1;addrb1<=addrb1+1;
end
end

BROST0:
begin
display_en<=1;
display_rgb<=data_out1;
counter<=counter+1;
if(counter==H_SIZE/2)
 begin
 display_en<=0;state<=WAIT1;
 end
else if(counter==H_SIZE/2-1) 
addrb1<=addrb1;
else addrb1<=addrb1+1;
end

WAIT1:
begin
if(data0>=H_SIZE/2)
begin
state<=BROST1;counter<=0;display_rgb<=data_out0;addrb0<=addrb0+1;
end
end

BROST1:
begin
display_en<=1;
display_rgb<=data_out0;
counter<=counter+1;
if(counter==H_SIZE/2)
 begin
 display_en<=0;state<=WAIT0;
 end
else if(counter==H_SIZE/2-1) 
addrb0<=addrb0; 
else addrb0<=addrb0+1;
end

endcase

endmodule
