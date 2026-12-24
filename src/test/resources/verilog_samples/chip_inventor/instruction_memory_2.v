module INST_MEM (
    input [31:0] i_Address,
    output reg [31:0] o_Instruction
);
    always @(*) begin
        case (i_Address)
            32'h400000: o_Instruction = 32'h00f00513;
            32'h400004: o_Instruction = 32'hffb50593;
            32'h400008: o_Instruction = 32'h00b50633;
            32'h40000c: o_Instruction = 32'h40a586b3;
            32'h400010: o_Instruction = 32'h00b572b3;
            32'h400014: o_Instruction = 32'h00b56333;
            32'h400018: o_Instruction = 32'h00b543b3;
            32'h40001c: o_Instruction = 32'h00f5fe13;
            32'h400020: o_Instruction = 32'h00f5ee93;
            32'h400024: o_Instruction = 32'h00f5cf13;
            32'h400028: o_Instruction = 32'h0000006f;
            default: o_Instruction = 32'h0;
        endcase
    end
endmodule
