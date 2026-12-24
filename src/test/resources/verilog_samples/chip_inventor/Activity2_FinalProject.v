

//  ---------- INLCUDED BLOCK: inverterC  ----------
module inverterC(
A,
Q
);

//-----------Input Ports---------------
input A;

//-----------Output Ports---------------
output Q;

//-------------Code Start-----------------
assign Q = ! A;

endmodule




//  ---------- INLCUDED BLOCK: mux2  ----------
module mux2(
  input sel,
  input wire signed a, b,
  output reg signed o
);


  always @* begin
    if (sel) begin
      o = a;
    end else begin
      o = b;
    end
  end
endmodule



//  ---------- INLCUDED BLOCK: onetotwo  ----------
module onetotwo(in, out1, out2);
  input in;
  output out1, out2;
  wire i1, i2;
  assign i1 = !in;
  assign i2 = !in;
  assign out1 = !i1;
  assign out2 = !i2;
endmodule



//  ---------- INLCUDED BLOCK: uart_rx  ----------
`define clock_frequnecy 27_000_000

// Transmits a '1' or '0' ASCII character via UART according to the input bit.
// This variation transmits on the event of a change in the input bit.
module uart_rx #(parameter BAUD_RATE = 115200) (clk, uartRx, rxByte, byteReady);

	localparam DELAY_FRAMES = (`clock_frequnecy/BAUD_RATE);
	localparam HALF_DELAY_WAIT = (DELAY_FRAMES / 2);

	input clk;					// System clock
	input uartRx;				// The input for serial data
	//input reset;				// Reset - Used to clear the rxDone flag (meant to be set after reading the received byte)
	output reg [7:0] rxByte;	// The received byte is stored here
	output reg byteReady;		// Reception finished flag - goes low during reception and after reset is activated

	reg [3:0] rxState = 0;
	reg [12:0] rxCounter = 0;
	reg [7:0] dataIn = 0;
	reg [2:0] rxBitNumber = 0;

	localparam RX_STATE_IDLE = 0;
	localparam RX_STATE_START_BIT = 1;
	localparam RX_STATE_READ_WAIT = 2;
	localparam RX_STATE_READ = 3;
	localparam RX_STATE_STOP_BIT = 5;

	always @(posedge clk) begin
	    case (rxState)
	        RX_STATE_IDLE: begin
	            if (uartRx == 0) begin
	                rxState <= RX_STATE_START_BIT;
	                rxCounter <= 1;
	                rxBitNumber <= 0;
	                byteReady <= 0;
	            end
	        end
	        RX_STATE_START_BIT: begin
	            if (rxCounter == HALF_DELAY_WAIT) begin
	                rxState <= RX_STATE_READ_WAIT;
	                rxCounter <= 1;
	            end else
	                rxCounter <= rxCounter + 1;
	        end
	        RX_STATE_READ_WAIT: begin
	            rxCounter <= rxCounter + 1;
	            if ((rxCounter + 1) == DELAY_FRAMES) begin
	                rxState <= RX_STATE_READ;
	            end
	        end
	        RX_STATE_READ: begin
	            rxCounter <= 1;
	            dataIn <= {uartRx, dataIn[7:1]};
	            rxBitNumber <= rxBitNumber + 1;
	            if (rxBitNumber == 3'b111)
	                rxState <= RX_STATE_STOP_BIT;
	            else
	                rxState <= RX_STATE_READ_WAIT;
	        end
	        RX_STATE_STOP_BIT: begin
	            rxCounter <= rxCounter + 1;
	            if ((rxCounter + 1) == DELAY_FRAMES) begin
	                rxState <= RX_STATE_IDLE;
	                rxCounter <= 0;
	                rxByte <= dataIn;
	                byteReady <= 1;
	            end
	        end
	    endcase
	end

endmodule




//  ---------- INLCUDED BLOCK: mux2_8  ----------
// Write your modules here!
module mux2_8(input [7:0]A, input [7:0]B, input Se, output reg[7:0]Z);
  always @* begin
    if (Se == 1'b0)
      	Z = A;
    else
      	Z = B;
  end

endmodule



//  ---------- INLCUDED BLOCK: pwm_counter  ----------
// Counts continuously when 'enable' is high.
// Synchronously holds at 0 when 'enable' is low.
module pwm_counter (
    input wire clk,
    input wire enable, // Active-high enable
    output reg [7:0] count
);

    always @(posedge clk) begin
        if (!enable) begin
            count <= 0;
        end
        else begin
            count <= count + 1;
        end
    end

endmodule



//  ---------- INLCUDED BLOCK: pwm_pulse_generator  ----------
// Purely combinational logic for generating the PWM pulse.
module pwm_pulse_generator (
    input wire [7:0] count,
    input wire enable,
    input wire [7:0] duty_cycle,
    output wire pwm_signal
);

    // The output is the result of the comparison, gated by the enable signal.
    assign pwm_signal = enable & (count < duty_cycle);

endmodule



//  ---------- INLCUDED BLOCK: fifo_core  ----------
// Fixed size: 8 locations, 16-bit data width.
module fifo_core (
    input                       clk,
    input                       rst_n,
    input                       wr_en,
    input                       rd_en,
    input      [15:0]           din,
    input                       full,
    input                       empty,

    output reg [15:0]           dout,
    output reg [2:0]            wptr,
    output reg [2:0]            rptr
);

    // Memory is fixed to 8 locations of 16 bits each.
  reg [15:0] fifo[7:0];

    // Write logic: updates the write pointer and writes to memory
    always @(posedge clk) begin
      if (!rst_n) begin
            wptr <= 0;
        end else if (wr_en & !full) begin
            fifo[wptr] <= din;
            wptr <= wptr + 1;
        end
    end

    // Read logic: updates the read pointer and reads from memory
    always @(posedge clk) begin
      if (!rst_n) begin
            rptr <= 0;
        end else if (rd_en & !empty) begin
            dout <= fifo[rptr];
            rptr <= rptr + 1;
        end
    end

endmodule



//  ---------- INLCUDED BLOCK: fifo_status  ----------
// Block 2: Status Generation Logic (Full/Empty)
// Fixed for 3-bit pointers (depth of 8).
module fifo_status (
    input [2:0]                 wptr,
    input [2:0]                 rptr,
    output                      full,
    output                      empty
);

  assign full  = (wptr + 3'b1) == rptr;
  assign empty = wptr == rptr;

endmodule



//  ---------- INLCUDED BLOCK: data_flow_controller  ----------
module data_flow_controller (
    input wire clk,
    input wire reset, // Low-activity reset for the system

    // --- Status and Data Inputs ---
  	input wire [7:0] data_in,    	  // PWM Duty Cycle input
  	input wire       data_valid,      // PWM Duty Cycle Validation
  	input wire [7:0] pwm_count_in,    // From PWM: internal counter
    input wire [15:0] fifo_dout_in,   // From FIFO: the 16-bit read data
  	input wire       fifo_full,       // From FIFO: is full
  	input wire       fifo_empty,      // From FIFO: is empty

    // --- Control and Data Outputs ---
    output wire        fifo_wr_en,      // To FIFO: write enable
    output wire        fifo_rd_en,      // To FIFO: read enable
    output wire [15:0] fifo_din_out,    // To FIFO: 16-bit padded data
    output reg  [7:0]  pwm_duty_cycle   // To PWM: safe 8-bit data
);

        // --- Combinational Logic ---
    reg data_valid_prev; // Previous state of data_valid for edge detection.

    // Pad 8-bit data to 16-bit for the FIFO input.
    assign fifo_din_out = {8'h00, data_in};

    // Generate a single-cycle read pulse at the start of the PWM cycle.
    assign fifo_rd_en   = (pwm_count_in == 8'd0) & !fifo_empty;

    // Generate a single-cycle write pulse on the rising edge of data_valid.
    assign fifo_wr_en   = (data_valid && !data_valid_prev) & !fifo_full;

    // --- Sequential Logic ---
    reg read_in_progress; // Pipeline register for the FIFO read.

    always @(posedge clk) begin
        if (!reset) begin
            pwm_duty_cycle   <= 8'd0;
            read_in_progress <= 1'b0;
            data_valid_prev   <= 1'b0;
        end else begin
            // Store data_valid's current state for next cycle's edge detection.
            data_valid_prev <= data_valid;

            // Latch the read command to create a one-cycle delay.
            read_in_progress <= fifo_rd_en;

            // If a read was initiated on the previous cycle, capture the now-stable data.
            if (read_in_progress) begin
                pwm_duty_cycle <= fifo_dout_in[7:0];
            end
        end
    end

endmodule



//  ---------- INLCUDED BLOCK: onetotwo8  ----------
module onetotwo8(
    input wire [7:0] in,
    output wire [7:0] out1,
    output wire [7:0] out2
	);

	assign out1 = in;
	assign out2 = in;

endmodule



// ---------- INCLUDED IP: Module2_Activity3_PWM ----------


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module Module2_Activity3_PWM (

  input wire clk,
  input wire [7:0] duty_cycle,
  input wire enable,
  output wire pwm_signal,
  output wire [7:0] pwm_count

);

//Internal Wires
 wire [7:0] w_1;
 wire [7:0] w_2;

//Instances of Modules
pwm_counter blk1860_8 (
         .clk (clk),
         .enable (enable),
         .count (w_1)
     );

pwm_pulse_generator blk1861_9 (
         .duty_cycle (duty_cycle [7:0]),
         .enable (enable),
         .pwm_signal (pwm_signal),
         .count (w_2)
     );

onetotwo8 blk1978_14 (
         .out1 (pwm_count [7:0]),
         .in (w_1),
         .out2 (w_2)
     );


endmodule




// ---------- INCLUDED IP: Module2_Activity4_SynchronousFIFO ----------


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module Module2_Activity4_SynchronousFIFO (

  input wire clk,
  output wire [15:0] dout,
  input wire rst_n,
  input wire wr_en,
  input wire rd_en,
  input wire [15:0] din,
  output wire full,
  output wire empty

);

//Internal Wires
 wire w_1;
 wire w_2;
 wire [2:0] w_3;
 wire [2:0] w_4;
 wire w_5;
 wire w_6;

//Instances of Modules
fifo_core blk1885_1 (
         .clk (clk),
         .dout (dout [15:0]),
         .rst_n (rst_n),
         .wr_en (wr_en),
         .rd_en (rd_en),
         .din (din [15:0]),
         .full (w_1),
         .empty (w_2),
         .wptr (w_3),
         .rptr (w_4)
     );

fifo_status blk1886_2 (
         .wptr (w_3),
         .rptr (w_4),
         .full (w_5),
         .empty (w_6)
     );

onetotwo blk92_3 (
         .out1 (full),
         .out2 (w_1),
         .in (w_5)
     );

onetotwo blk92_10 (
         .out1 (empty),
         .out2 (w_2),
         .in (w_6)
     );


endmodule



// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module top (

  input wire clk,
  input wire reset,
  input wire uartRx,
  input wire [7:0] fast_data_in,
  input wire source_select,
  input wire fast_data_valid,
  output wire pwm_signal

);

//Internal Wires
 wire [7:0] w_1;
 wire w_2;
 wire w_3;
 wire [7:0] w_4;
 wire w_5;
 wire [7:0] w_6;
 wire [15:0] w_7;
 wire w_8;
 wire w_9;
 wire w_10;
 wire w_11;
 wire [15:0] w_12;
 wire [7:0] w_13;

//Instances of Modules
uart_rx blk118_22 (
         .clk (clk),
         .uartRx (uartRx),
         .rxByte (w_1),
         .byteReady (w_2)
     );

inverterC blk5_23 (
         .A (source_select),
         .Q (w_3)
     );

mux2_8 blk153_24 (
         .B (fast_data_in [7:0]),
         .Se (source_select),
         .A (w_1),
         .Z (w_4)
     );

mux2 blk44_25 (
         .b (fast_data_valid),
         .a (w_2),
         .sel (w_3),
         .o (w_5)
     );

data_flow_controller blk1977_26 (
         .clk (clk),
         .reset (reset),
         .data_in (w_4),
         .data_valid (w_5),
         .pwm_count_in (w_6),
         .fifo_dout_in (w_7),
         .fifo_full (w_8),
         .fifo_empty (w_9),
         .fifo_wr_en (w_10),
         .fifo_rd_en (w_11),
         .fifo_din_out (w_12),
         .pwm_duty_cycle (w_13)
     );

Module2_Activity4_SynchronousFIFO blkProj17328_27 (
         .clk (clk),
         .rst_n (reset),
         .dout (w_7),
         .full (w_8),
         .empty (w_9),
         .wr_en (w_10),
         .rd_en (w_11),
         .din (w_12)
     );

Module2_Activity3_PWM blkProj17293_28 (
         .clk (clk),
         .enable (reset),
         .pwm_signal (pwm_signal),
         .pwm_count (w_6),
         .duty_cycle (w_13)
     );


endmodule
