`timescale 1ns / 1ps
// timeunit: 1ns
// precision: 1ps

module testbench();
     localparam CLK_PERIOD = 37; // 1 / 27Mhz clock = 1 / 27000000 = 37ns. A 27Mhz clock has a 37ns period
     localparam BAUD_RATE = 115200;
     localparam BIT_PERIOD = 1_000_000_000 / BAUD_RATE;

     // Signals for the DUT
     reg clk = 0;
     reg reset = 0;
     reg [7:0] tx_data = 0;
     reg tx_data_valid = 0;
     wire tx_data_ready;
     wire tx_pin;

     // Signals for automatic verification
     reg  [7:0] expected_byte;
     reg  [7:0] received_byte;
     reg        byte_received_flag;
     integer    error_count = 0;

     // Clock generation
     always #(CLK_PERIOD / 2) clk = ~clk;

     // DUT instantiation (UART TX)
     top dut (
        .clk(clk),
        .reset(reset),
        .tx_data(tx_data),
        .tx_data_valid(tx_data_valid),
        .tx_data_ready(tx_data_ready),
        .tx_pin(tx_pin)
    );

    // Block to generate the VCD (still useful for debugging)
    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

    // =================================================================
    // Component #2: The UART Monitor (Our "Perfect Receiver")
    // This 'always' block acts as an ideal UART receiver.
    // It waits for the falling edge of the Start Bit and then samples
    // the tx_pin line in the middle of each bit period to reconstruct the byte.
    // =================================================================
    always @(negedge tx_pin) begin
        // The falling edge of tx_pin indicates a Start Bit
        // Wait for half a bit period to move to the middle of the Start Bit
        #(BIT_PERIOD / 2);

        // Loop to sample the 8 data bits
        for (integer i = 0; i < 8; i = i + 1) begin
            // Wait one full bit period to reach the middle of the next bit
            #(BIT_PERIOD);
            // Sample the pin and assemble the byte (LSB first)
            received_byte[i] = tx_pin;
        end

        // Wait for the Stop Bit
        #(BIT_PERIOD);
        // Signal that a byte has been completely received
        byte_received_flag = 1'b1;
    end

    // =================================================================
    // Component #1 and #3: The Stimulus Generator and Checker
    // This is the main sequence that sends a byte, waits for the receiver
    // to finish, and then compares the result.
    // =================================================================
    initial begin
        $display("--------------------------------------------------");
        $display("Starting SELF-CHECKING Simulation...");
        $display("--------------------------------------------------");




        // --- Reset phase ---
        //
        //
        reset = 1'b1;
        byte_received_flag = 1'b0;
        repeat (5)
        @(posedge clk);
        reset = 1'b0;




        // --- TEST CASE 1: Sending 'A' (0x41) ---
        //
        //
        expected_byte = 8'h41;
        $display("\nTEST 1: Sending byte 0x%h ('A')...", expected_byte);
        wait (tx_data_ready);
        @(posedge clk);
        tx_data <= expected_byte;
        tx_data_valid <= 1'b1;
        @(posedge clk);
        tx_data_valid <= 1'b0;

        // Wait for our Monitor to signal that the byte was received
        wait (byte_received_flag);
        $display("Monitor received byte 0x%h.", received_byte);

        // Compare the result
        if (received_byte === expected_byte) begin
            $display("-> RESULT: [PASSED]");
        end else begin
            $display("-> RESULT: [FAILED] - Expected: 0x%h, Received: 0x%h", expected_byte, received_byte);
            error_count = error_count + 1;
        end
        byte_received_flag = 1'b0; // Reset the flag for the next test




        // --- TEST CASE 2: Sending 0xAA ---
        //
        //
        expected_byte = 8'hAA;
        $display("\nTEST 2: Sending byte 0x%h...", expected_byte);
        wait (tx_data_ready);
        @(posedge clk);
        tx_data <= expected_byte;
        tx_data_valid <= 1'b1;
        @(posedge clk);
        tx_data_valid <= 1'b0;

        // Wait and verify
        wait (byte_received_flag);
        $display("Monitor received byte 0x%h.", received_byte);
        if (received_byte === expected_byte) begin
            $display("-> RESULT: [PASSED]");
        end else begin
            $display("-> RESULT: [FAILED] - Expected: 0x%h, Received: 0x%h", expected_byte, received_byte);
            error_count = error_count + 1;
        end
        byte_received_flag = 1'b0;




        // --- Final Summary ---
        //
        //
        $display("\n--------------------------------------------------");
        if (error_count == 0) begin
            $display("FINAL VERDICT: All tests passed!");
            end else begin
                $display("FINAL VERDICT: %0d test(s) failed.", error_count);
            end
        $display("--------------------------------------------------");

        $finish;
    end
endmodule