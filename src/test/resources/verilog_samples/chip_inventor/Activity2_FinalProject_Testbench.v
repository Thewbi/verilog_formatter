module testbench();

reg clk = 0;
reg reset = 0;
reg uartRx = 0;
reg [7:0] fast_data_in = 0;
reg source_select = 0;
reg fast_data_valid = 0;
wire pwm_signal;

localparam CLK_PERIOD = 37; // 1 / 27Mhz clock = 1 / 27000000 = 37ns. A 27Mhz clock has a 37ns period
localparam BAUD_RATE = 115200;
localparam BIT_PERIOD = 1_000_000_000 / BAUD_RATE;

always
 #(CLK_PERIOD / 2) clk = ~clk;

 top ai45( .clk(clk), .reset(reset), .uartRx(uartRx), .fast_data_in(fast_data_in), .source_select(source_select), .fast_data_valid(fast_data_valid), .pwm_signal(pwm_signal));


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

// TASK: Fast Parallel Burst
task send_fast_burst(input integer num_bytes);
begin
    for (integer i = 0; i < num_bytes; i = i + 1) begin
        @(posedge clk);
        fast_data_in <= (i + 1) * 32; // Send 32, 64, 96, 128...
        fast_data_valid <= 1'b1;

        @(posedge clk);
        fast_data_valid <= 1'b0;
    end

    @(posedge clk);
    fast_data_valid <= 1'b0;
    fast_data_in <= 8'h00;
end
endtask

initial begin
    $display("\n[%t ns] - System is in RESET.", $time);
    #200

    reset <= 1'b1;
    $display("[%0t ns] - Reset released. System RUNNING.", $time);

    $display("\n[%0t ns] - Sending data via UART", $time);
    source_select = 0; // MUX selects UART
    transmit_byte(8'd32);
    transmit_byte(8'd96);
    transmit_byte(8'd160);
    $display("[%0t ns] - Data via UART sent", $time);

    #50_000; // Wait for consumption
    $display("\n[%t ns] - Observing PWM output variation", $time);

    $display("\n[%0t ns] - Sending data via Fast Data In", $time);
    source_select <= 1; // MUX selects fast data input
    @(posedge clk);
    send_fast_burst(4);
    $display("[%8t ns] - Data via Fast Data In sent", $time);

    #60_000; // Wait for consumption
    $display("\n[%0t ns] - Observing PWM output variation", $time);

    #1000 $finish;
end

//initial begin
//
//	#1000 $finish;
//
//end



initial begin

	$dumpfile("testbench.vcd");

	$dumpvars(0,testbench);

end



endmodule

