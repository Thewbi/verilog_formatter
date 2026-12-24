`timescale 1ns / 1ps

module testbench();

    // Test Parameters
    localparam CLK_PERIOD = 37; // Clock period ~37ns (for 27MHz)
    localparam BAUD_RATE = 115200;
    localparam BIT_PERIOD = 1_000_000_000 / BAUD_RATE; // Bit duration in ns

    // Signals to connect to the DUT
    reg clk = 0;
    reg uartRx = 1; // UART line starts in IDLE state (logic high)
    wire [7:0] rxByte;
    wire byteReady;

    // Clock Generation
    always #(CLK_PERIOD / 2)
        clk = ~clk;

    // DUT Instantiation
    top dut (
        .clk(clk),
        .uartRx(uartRx),
        .rxByte(rxByte),
        .byteReady(byteReady)
    );

    // Block to generate the VCD file for debugging
    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

    // Task to "draw" the waveform of a byte on the uartRx line
    task transmit_byte(input [7:0] data);
    begin
        // 1. Start Bit
        uartRx <= 1'b0;
        #(BIT_PERIOD);

        // 2. 8 Data Bits (LSB first)
        for (integer i = 0; i < 8; i = i + 1) begin
            uartRx <= data[i];
            #(BIT_PERIOD);
        end

        // 3. Stop Bit
        uartRx <= 1'b1;
        #(BIT_PERIOD);
    end
    endtask

    // Main Test Sequence
    initial begin
        $display("--------------------------------------------------");
        $display("Starting UART Receiver Simulation...");
        $display("--------------------------------------------------");

        // --- TEST CASE: Sending the letter 'A' (0x41) ---

        // Call the task to generate the waveform for 'A'
        transmit_byte(8'h41);

        // Wait for the receiver to signal completion (byteReady)
        wait (byteReady == 1'b1);
        $display("[%0t ns] Receiver signaled byte ready!", $time);

        // Check if the received byte is correct
        if (rxByte === 8'h41) begin
            $display("-> RESULT: [PASSED] - Expected byte: 0x41, Received: 0x%h", rxByte);
        end else begin
            $display("-> RESULT: [FAILED] - Expected byte: 0x41, Received: 0x%h", rxByte);
        end

        #(CLK_PERIOD * 10); // Extra wait

        $display("--------------------------------------------------");
        $display("Simulation finished!");
        $display("--------------------------------------------------");

        $finish;
    end
endmodule