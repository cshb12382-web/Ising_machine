module kc705_top(
    input        clk200_p,
    input        clk200_n,
    input        rst,
    input        rx,
    output       tx,
    output [7:0] led
);
    wire clk;      // 100 MHz, 기존 코드의 clk
    wire locked;

    clk_wiz_0 u_clk (
        .clk_in1_p (clk200_p),
        .clk_in1_n (clk200_n),
        .clk_out1  (clk),
        .locked    (locked)
    );

    fpga u_fpga (.clk(clk), .rst(rst), .rx(rx), .tx(tx), .led(led));   // 기존 코드 그대로
endmodule