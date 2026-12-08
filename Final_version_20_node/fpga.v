`timescale 1ns / 1ps

module fpga(clk,rst,rx,button,led,tx);
input clk,rst,rx,button;
output reg [3:0] led;
output tx;

parameter idle = 4'b0000, send = 4'b0001, send2 = 4'b0010, send3 = 4'b0011, last = 4'b0100, real_idle=4'b0101, take1=4'b0110, take2=4'b0111, stay=4'b1000;

    wire [19:0] new_space;
    wire [8:0] maxcut;
    wire real_done;
    reg [19:0] space;
    reg go;
    wire rst_n = ~ rst;
    wire top_rst = rst_n&go;

top top0(.clk(clk),.rst(top_rst),.cycle(),.real_done(real_done),.new_space(new_space),.maxcut(maxcut),.space(space));
    
    wire w_ready;
    reg w_valid;
    reg [7:0] w_dout;
    reg [3:0] state;
    reg [28:0] tx_buffer;
    
    wire r_ready;
    wire r_valid;
    wire [7:0] r_din;
    reg [1:0]btn;
    
    assign r_ready = (state ==real_idle) || (state==take1) || (state==take2);
    always @(posedge clk) btn <= {btn[0], button};

always @(posedge clk or negedge rst) begin
        if(!rst_n) begin
            state <= real_idle;
            led<=4'b0001;
            w_valid <= 1'b0;
            space <= 20'b0;
            go <= 1'b0;
        end 
        else begin
        case(state)
            real_idle : if(r_valid==1)begin
                space[19:12] <= r_din;
                led <=4'b0011;
                state <= take1;
            end
            take1 : if(r_valid==1)begin
                space[11:4] <= r_din;
                led <=4'b0111;
                state <= take2;
            end
            take2 : if(r_valid==1)begin
                space[3:0] <=r_din[3:0];
                led <=4'b1111;
                state <= stay;
            end
            stay : if(btn[1]==1'b1)begin
                    state <= idle;
                    led <=4'b1000;
                    go <= 1'b1;
            end
            idle : begin
                if(real_done == 1)begin
                    led <= 4'b0101;
                    tx_buffer <= {new_space, maxcut};
                    w_dout <= {3'b000, new_space[19:15]};
                    w_valid <= 1'b1;
                    state <= send;
                end
                else
                    w_valid <= 1'b0;
            end
            send : begin
                if(w_ready == 1'b1)begin
                    w_dout <= tx_buffer[23:16];
                    state <= send2;
                end
            end
            send2 : begin
                if(w_ready == 1'b1)begin
                    w_dout <= tx_buffer[15:8];
                    state <= send3;
                end
            end
            send3 : begin
                if(w_ready == 1'b1)begin
                    w_dout <= tx_buffer[7:0];
                    state <= last;
                end
            end
            last : begin
                if(w_ready==1'b1)begin
                    w_valid <= 0;
                    state <= last;
                end
            end
            default : state <= real_idle;
            endcase
        end
    end            



    uart_wrap wrap0(
    .clk(clk),
    .reset(!rst_n),
    .DataIn(w_dout),
    .DataIn_valid(w_valid),
    .DataIn_ready(w_ready),
    .DataOut(r_din),
    .DataOut_valid(r_valid),
    .DataOut_ready(r_ready),
    .uart_rx(rx),
    .uart_tx(tx) 
);

ila_0 ila(
.clk(clk),
.probe0(new_space),
.probe1(real_done),
.probe2(rst),
.probe3(tx),
.probe4(maxcut)
);

endmodule