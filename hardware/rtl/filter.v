module mirror(
 input clk,
 input rstn,
 input [23:0]rgb_in,
 input rgb_in_en,
 output reg[23:0]rgb_out,
 output  reg rgb_out_en,
 input  [1:0]mode_mirror    
 );
 reg [7:0]r,g,b;
 wire [8:0]r_256,g_256,b_256;reg r1_en,r2_en;


assign r_256={1'b1,r};
assign g_256={1'b1,g};
assign b_256={1'b1,b}; 
always@(posedge clk)
if(rgb_in_en)
begin
r<=rgb_in[23:16];
g<=rgb_in[15:8];
b<=rgb_in[7:0];
r1_en<=1;
end
else
r1_en<=0;


wire [7:0]night_r,night_g,night_b;
wire [7:0]black_gold_r,black_gold_g,black_gold_b;
wire [7:0]vintage_r,vintage_g,vintage_b;
wire [7:0]cn_red_r,cn_red_g,cn_red_b;

mirror_rom1 u_mirror_rom1( 
	.doa(night_r),
    .addra(r),
    .clka(clk), 
	.dob(night_g), 
    .addrb(g_256), 
    .clkb(clk) 
    );

mirror_rom2 u_mirror_rom2( 
	.doa(night_b),
    .addra(b),
    .clka(clk), 
	.dob(black_gold_r), 
    .addrb(r_256), 
    .clkb(clk) 
    );
    
mirror_rom3 u_mirror_rom3( 
	.doa(black_gold_g),
    .addra(g),
    .clka(clk), 
	.dob(black_gold_b), 
    .addrb(b_256), 
    .clkb(clk) 
    );


mirror_rom4 u_mirror_rom4( 
	.doa(vintage_r),
    .addra(r),
    .clka(clk), 
	.dob(vintage_g), 
    .addrb(g_256), 
    .clkb(clk) 
    );

mirror_rom5 u_mirror_rom5( 
	.doa(vintage_b),
    .addra(b),
    .clka(clk), 
	.dob(cn_red_r), 
    .addrb(r_256), 
    .clkb(clk) 
    );

mirror_rom6 u_mirror_rom6( 
	.doa(cn_red_g),
    .addra(g),
    .clka(clk), 
	.dob(cn_red_b), 
    .addrb(b_256), 
    .clkb(clk) 
    );

always@(posedge clk)
r2_en<=r1_en; //rom_en


always@(posedge clk)
if(r2_en)
begin
case(mode_mirror)
0:rgb_out<={night_r,night_g,night_b};
1:rgb_out<={black_gold_r,black_gold_g,black_gold_b};
2:rgb_out<={vintage_r,vintage_g,vintage_b};
3:rgb_out<={cn_red_r,cn_red_g,cn_red_b};
endcase
rgb_out_en<=1;
end
else 
rgb_out_en<=0;

endmodule
