module testbench();
    reg clk = 0;
    reg rst = 0;
    reg cpu_read = 0;
    reg cpu_write = 0;
    reg [11:0] addr = 0;
    reg mem_ready = 0;
    wire [7:0] cpu_rdata;
    wire cpu_stall;
    wire mem_read;
    wire mem_write;
    wire [11:0] mem_addr;
    reg [7:0] cpu_wdata = 0;
    reg [31:0] mem_data = 0;

    // Main memory RAM declaration
    reg [7:0] main_memory [4095:0];
    reg [7:0] random_data; // Random write data


// This section of code sets up the simulation environment
// by declaring a model for the main memory (main_memory)
// and a variable to populate that memory.
// The main part of the code implements signal mirroring for
// debugging. A generate for loop is used to create a visible
// copy (mirrored_value) of the internal visibility bits,
// while other lines mirror the contents of the first line
// of the cache memory - a technique similar to the one used in FIFO. project.
//
//

// Mirror cache valid bits for debugging
wire [7:0] mirrored_valid;
genvar j;
generate
    for (j = 0; j < 8; j = j + 1) begin: valid_mirror_loop
      assign mirrored_valid[j] = ai45.blk1955_15.valid_array[j];
    end
endgenerate // Mirror cache line 0 bytes for debugging

wire [7:0]  mirrored_byte0_line0;
wire [7:0]  mirrored_byte1_line0;
wire [7:0]  mirrored_byte2_line0;
wire [7:0]  mirrored_byte3_line0;
assign mirrored_byte0_line0 = ai45.blk1956_16.cache_memory[0][0];
assign mirrored_byte1_line0 = ai45.blk1956_16.cache_memory[0][1];
assign mirrored_byte2_line0 = ai45.blk1956_16.cache_memory[0][2];
assign mirrored_byte3_line0 = ai45.blk1956_16.cache_memory[0][3];

always
  #1 clk = ~clk;

  // this is the top-level module of the cache design (from files)
    top ai45(
        .clk(clk),
        .rst(rst),
        .cpu_read(cpu_read),
        .cpu_write(cpu_write),
        .addr(addr),
        .mem_ready(mem_ready),
        .cpu_rdata(cpu_rdata),
        .cpu_stall(cpu_stall),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_addr(mem_addr),
        .cpu_wdata(cpu_wdata),
        .mem_data(mem_data));

task memory_model;
    integer i;
    begin

        // Init main memory with random values
        for (i = 0; i < 4096; i = i + 1) begin
            main_memory[i] = $random % 256;
        end

        // Memory service loop
        forever @(posedge clk) begin

            if (mem_read) begin
                repeat (5)
                  @(posedge clk); // RAM latency
                    mem_data <= {main_memory[mem_addr+3],
                                main_memory[mem_addr+2],
                                main_memory[mem_addr+1],
                                main_memory[mem_addr]};
                    mem_ready <= 1;
                @(posedge clk);
                    mem_ready <= 0;
            end

            else if (mem_write) begin
                repeat (5)
                  @(posedge clk); // RAM latency
                    main_memory[mem_addr] <= cpu_wdata;
                    mem_ready <= 1;
                @(posedge clk);
                    mem_ready <= 0;
            end
        end
    end
endtask

task cpu_write_op;
    input [11:0] write_addr;
    input [7:0]  data;
    begin
        $display("\nTB: CPU Write | Addr: %h | Data: %h", write_addr, data);
        addr <= write_addr;
        cpu_wdata <= data;
        cpu_write <= 1;
        @(posedge clk);
        cpu_write <= 0; // Wait for stall during write-through
        if (cpu_stall) begin
            wait (cpu_stall == 0);
        end
        $display("TB: Write finished.");
    end
endtask

task cpu_read_op;
    input [11:0] read_addr;
    begin
        $display("TB: CPU Read | Addr: %h", read_addr);
        addr <= read_addr;
        cpu_read <= 1;
        @(posedge clk);
        cpu_read <= 0;

        // Wait if cache stalls the CPU
        if (cpu_stall) begin
            wait (cpu_stall == 0);
        end
        $display("TB: Read finished | Data: %h", cpu_rdata);
    end
endtask

initial begin
     memory_model();
end

initial begin
    // --- Test 1: Reset and Compulsory Miss ---
    $monitor("Time:%0t s|CPU Addr:%h|MEM Addr:%h|Stall:%b|Valid:%b",
        $time, addr, mem_addr, cpu_stall, mirrored_valid);
    $display("\n[TEST 1] Reset and Compulsory Miss");
    rst <= 1;
    #5;
    rst <= 0;
    #5
    // Tag=52, Index=0, Offset=2
    cpu_read_op(12'hA42);

    // --- Test 2: Read Hit ---
    $display("\n[TEST 2] Read Hit");
    repeat(2)
      @(posedge clk);
    // Tag=52, Index=0, Offset=1

    // --- Test 3: Conflict Miss ---
    cpu_read_op(12'hA41);
    $display("\n[TEST 3] Conflict Miss");
    repeat(2)
      @(posedge clk);
    // Tag=5A, Index=0, Offset=1

    // --- Test 4: Write Hit ---
    cpu_read_op(12'hB41);
    $display("\n[TEST 4] Write Hit");
    repeat(2)
      @(posedge clk);
    random_data = $random;
    // Tag=5A, Index=0, Offset=3
    cpu_write_op(12'hB43, random_data);

    // --- Test 5: Write Miss ---
    $display("\n[TEST 5] Write Miss");
    repeat(2)
      @(posedge clk);
    random_data = $random;
    // Tag=65, Index=6, Offset=1
    cpu_write_op(12'hCB9, random_data);

    #10 $finish;
end

initial begin
    $dumpfile("testbench.vcd");
    $dumpvars(0,testbench);
end

endmodule