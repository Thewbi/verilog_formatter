`timescale 1ns / 1ps
module testbench();

    // Test Parameters
    localparam CLK_PERIOD = 37; // Clock period of ~37ns (for 27MHz)

    // Signals to connect to the DUT (top)
    reg clk = 0;
    reg reset = 0;
    reg [7:0] tx_data = 0;
    reg tx_data_valid = 0;
    wire tx_data_ready;
    wire [7:0] rxByte;
    wire byteReady;

    // Clock Generation
    always #(CLK_PERIOD / 2) clk = ~clk;

    // DUT Instantiation
    top dut (
        .clk(clk),
        .reset(reset),
        .tx_data(tx_data),
        .tx_data_valid(tx_data_valid),
        .tx_data_ready(tx_data_ready),
        .rxByte(rxByte),
        .byteReady(byteReady)
    );

    // Block to generate the VCD file
    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

    // Main Test Sequence
    initial begin
        $display("--------------------------------------------------");
        $display("Starting UART System Integration Simulation...");
        $display("--------------------------------------------------");

        // 1. Reset Phase
        reset = 1'b1;
        repeat (5) @(posedge clk);
        reset = 1'b0;
        $display("[%0t ns] Reset released.", $time);


        // --- TEST CASE: Sending 'A' (0x41) and verifying reception ---

        // 2. Wait for the transmitter to become ready
        wait (tx_data_ready == 1'b1);
        $display("[%0t ns] Transmitter ready. Sending byte 0x41 ('A')...", $time);

        // 3. Send the 'start' pulse with the data
        @(posedge clk);
        tx_data <= 8'h41;
        tx_data_valid <= 1'b1;

        @(posedge clk);
        tx_data_valid <= 1'b0;

        // 4. Wait for the receiver to signal a received byte
        wait (byteReady == 1'b1);
        $display("[%0t ns] Receiver signaled byte ready!", $time);

        // 5. Check if the received byte matches the transmitted one
        if (rxByte === 8'h41) begin
            $display("-> RESULT: [PASSED] - Sent byte: 0x41, Received: 0x%h", rxByte);
        end else begin
            $display("-> RESULT: [FAILED] - Sent byte: 0x41, Received: 0x%h", rxByte);
        end

        #(CLK_PERIOD * 10);

        $display("--------------------------------------------------");
        $display("Simulation finished!");
        $display("--------------------------------------------------");

        $finish;
    end

endmodule
