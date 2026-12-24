module ALU (
    input signed [31:0] i_A,
    input signed [31:0] i_B,
  	input [2:0] i_Sel,
    output reg signed [31:0] o_Q
);
    localparam c_ALU_OP_ADD = 3'b000;
	localparam c_ALU_OP_SUB = 3'b001;
	localparam c_ALU_OP_AND = 3'b010;
	localparam c_ALU_OP_OR 	= 3'b011;
	localparam c_ALU_OP_XOR	= 3'b100;

    always @ (*) begin
        case (i_Sel)
            c_ALU_OP_SUB:     o_Q = i_A - i_B;
            c_ALU_OP_AND:     o_Q = i_A & i_B;
            c_ALU_OP_OR:      o_Q = i_A | i_B;
            c_ALU_OP_XOR:     o_Q = i_A ^ i_B;
            default:          o_Q = i_A + i_B;
        endcase
    end
endmodule