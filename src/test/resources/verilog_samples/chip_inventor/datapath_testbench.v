// Edit file > hdl.v
// insert:
// wire w_5[31:0]

module INST_MEM (
    input [31:0] i_Address,
    output reg [31:0] o_Instruction
);
    always @(*) begin
        case (i_Address)
            32'h400000: o_Instruction = 32'h00300293;
            32'h400004: o_Instruction = 32'h00400313;
            32'h400008: o_Instruction = 32'h0051a023;
            32'h40000c: o_Instruction = 32'h0061a223;
            32'h400010: o_Instruction = 32'h0001a503;
            32'h400014: o_Instruction = 32'h0041a583;
            32'h400018: o_Instruction = 32'h00b50533;
            32'h40001c: o_Instruction = 32'h0000006f;
            default: o_Instruction = 32'h0;
        endcase
    end
endmodule

module DATA_MEM (
    input [31:0] i_Data,
    input [31:0] i_Address,
    input i_Write_Enable,
    input i_Clk,
    output [31:0] o_Data
);
    /* 1KB SRAM */
    reg [31:0] r_Contents [0:1023];

    /* Synchronous Write */
    always @(posedge i_Clk) begin
        if (i_Write_Enable) begin
            r_Contents[i_Address[9:0]] <= i_Data;
        end
    end

    /* Asynchronous Read */
    assign o_Data = r_Contents[i_Address[9:0]];
endmodule


module testbench();

reg [31:0] i_Instruction; // = 0;
reg i_Clk = 0;
reg i_Rst = 0;
reg [31:0] i_Memory_Data; // = 0;
wire o_Write_Enable;
wire [31:0] o_Inst_Addr;
wire [31:0] o_Data_Addr;
wire [31:0] o_Memory_Data;






top ai45(
    .i_Instruction(i_Instruction),
    .i_Clk(i_Clk),
    .i_Rst(i_Rst),
    .i_Memory_Data(i_Memory_Data),
    .o_Write_Enable(o_Write_Enable),
    .o_Inst_Addr(o_Inst_Addr),
    .o_Data_Addr(o_Data_Addr),
    .o_Memory_Data(o_Memory_Data)
);

INST_MEM inst_mem (
    .i_Address(o_Inst_Addr),
    .o_Instruction(i_Instruction)
);

DATA_MEM data_mem (
    .i_Data(o_Memory_Data),
    .i_Address(o_Data_Addr),
    .i_Write_Enable(o_Write_Enable),
    .i_Clk(i_Clk),
    .o_Data(i_Memory_Data)
);

always #2 i_Clk = ~ i_Clk;

initial begin
    i_Rst = 1'b1;
    i_Rst = #2 1'b0;
	#1000 $finish;
end



initial begin

	$dumpfile("testbench.vcd");

	$dumpvars(0,testbench);

end



endmodule

