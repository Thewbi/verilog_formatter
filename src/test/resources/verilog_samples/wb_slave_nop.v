module wb_slave_nop (
    input wire rst_i,
    input wire clk_i,
    input wire stb_i,
    output wire ack_o,
    input wire cyc_i
);

    // I believe it doesn't get any simpler than this
    assign ack_o = stb_i;

endmodule