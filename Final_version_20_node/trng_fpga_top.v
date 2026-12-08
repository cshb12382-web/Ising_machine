`timescale 1ns / 1ps

module trng_fpga_top(clk200_p,clk200_n,rst,led);
input clk200_p, clk200_n, rst;
output [7:0]led;
wire locked;
wire clk;
clk_wiz_0 clk_wiz_00(.clk_in1_p(clk200_p), .clk_in1_n(clk200_n),.clk_out1(clk),.locked(locked));
wire [6:0] rnd;
top_of_top top_of_top0(.clk(clk),.rst(rst),.out(rnd));
assign led = {locked,rnd};

ila_0 ila(
.clk(clk),
.probe0(rst),
.probe1(rnd)
);


endmodule
