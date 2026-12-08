`timescale 1ns / 1ps
(*ALLOW_COMBINATIONAL_LOOPS = "TRUE", KEEP = "TRUE" *)
module trng2(clk,rst,ro_out);
input clk,rst;
output reg ro_out;

(*DONT_TOUCH = "TRUE", KEEP = "TRUE" *) wire [6:0] node;

assign #1 node[0] = ~node[6];
assign #1 node[1] = ~node[0];
assign #1 node[2] = ~node[1];
assign #1 node[3] = ~node[2];
assign #1 node[4] = ~node[3];
assign #1 node[5] = ~node[4];
assign #1 node[6] = ~node[5];

always @ (posedge clk or negedge rst)begin
if(!rst)
    ro_out <= 1'b0;
else begin
    ro_out <= node[0];
end
end
initial begin
force node[0] = 1'b0;
#10
release node[0];
end

endmodule
