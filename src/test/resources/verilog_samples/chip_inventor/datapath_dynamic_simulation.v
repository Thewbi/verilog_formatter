

//  ---------- INLCUDED BLOCK: MUX4_32  ----------
module MUX4_32 (
  input [31:0] A, B, C, D,
  input [1:0] S,
  output reg [31:0] Z
);
  always @(*) begin
    case (S)
      2'b00: Z <= A;
      2'b01: Z <= B;
      2'b10: Z <= C;
      2'b11: Z <= D;
    endcase
  end
endmodule



//  ---------- INLCUDED BLOCK: MUX2_32  ----------
module MUX2_32 (
  input [31:0] A,
  input [31:0] B,
  input S,
  output [31:0] Z
);
  assign Z = (S) ? B : A;
endmodule



//  ---------- INLCUDED BLOCK: RISCV_CONTROL  ----------
module RISCV_CONTROL (
    input [31:0] i_Instruction,
    input i_Branch_Taken,
    output o_ALU_A_Sel,
    output o_ALU_B_Sel,
    output o_PC_Sel,
    output [2:0] o_Branch_Sel,
    output o_Reg_Write_Enable,
    output o_Mem_Write_Enable,
    output reg [2:0] o_ALU_Op,
    output reg [1:0] o_Write_Back_Sel
);
    /* Instruction Opcodes */
    localparam c_OPCODE_JAL        = 7'b1101111;
    localparam c_OPCODE_JALR       = 7'b1100111;
    localparam c_OPCODE_BRANCH     = 7'b1100011;
    localparam c_OPCODE_LOAD 	   = 7'b0000011;
    localparam c_OPCODE_STORE 	   = 7'b0100011;
    localparam c_OPCODE_ALU_IMM    = 7'b0010011;
    localparam c_OPCODE_ALU_REG    = 7'b0110011;

    /* ALU Operations */
    localparam c_ALU_OP_ADD    = 3'b000;
    localparam c_ALU_OP_SUB    = 3'b001;
    localparam c_ALU_OP_AND    = 3'b010;
    localparam c_ALU_OP_OR     = 3'b011;
    localparam c_ALU_OP_XOR    = 3'b100;

    /* Write-back Mux */
    localparam c_WRITE_BACK_ALU    = 2'b00;
    localparam c_WRITE_BACK_PC     = 2'b01;
    localparam c_WRITE_BACK_MEMORY = 2'b10;

    /* Instruction Fields */
    wire [6:0] w_Opcode  = (i_Instruction[6:0]);
    wire [2:0] w_Funct_3 = (i_Instruction[14:12]);
    wire [6:0] w_Funct_7 = (i_Instruction[31:25]);

    /* Instruction Type */
    wire w_Is_ALU_R_Type = (w_Opcode == c_OPCODE_ALU_REG);
    wire w_Is_ALU_I_Type = (w_Opcode == c_OPCODE_ALU_IMM);

    /* Select in the ALU 1º operand mux */
    assign o_ALU_A_Sel = (w_Opcode == c_OPCODE_JAL) || (w_Opcode == c_OPCODE_BRANCH);

    /* Select in the ALU 2º operand mux */
    assign o_ALU_B_Sel = (w_Opcode != c_OPCODE_ALU_REG);

    /* Enable writing to a register */
    assign o_Reg_Write_Enable = (w_Opcode != c_OPCODE_BRANCH) && (w_Opcode != c_OPCODE_STORE);

    /* Enable writing to the memory */
    assign o_Mem_Write_Enable = (w_Opcode == c_OPCODE_STORE);

    /* Select in the registers write back mux */
    always @ (*) begin
        case (w_Opcode)
            c_OPCODE_LOAD:
                o_Write_Back_Sel = c_WRITE_BACK_MEMORY;
            c_OPCODE_JAL, c_OPCODE_JALR:
                o_Write_Back_Sel = c_WRITE_BACK_PC;
            default:
                o_Write_Back_Sel = c_WRITE_BACK_ALU;
        endcase
    end

    /* Is instruction a conditional branch? */
    wire w_Is_Branch = (w_Opcode == c_OPCODE_BRANCH);

    /* Is instruction a inconditional jump? */
    wire w_Is_Jump = (w_Opcode == c_OPCODE_JAL) || (w_Opcode == c_OPCODE_JALR);

    /* Select in the PC input mux */
    assign o_PC_Sel = (i_Branch_Taken && w_Is_Branch) || w_Is_Jump;

    /* Select the ALU operation */
    always @ (*) begin
        if(w_Is_ALU_R_Type || w_Is_ALU_I_Type) begin
            case (w_Funct_3)
            	3'b000:
                    if(w_Is_ALU_R_Type && w_Funct_7[5])
                        o_ALU_Op = c_ALU_OP_SUB;
                    else
                        o_ALU_Op = c_ALU_OP_ADD;
            	3'b100:
                    o_ALU_Op = c_ALU_OP_XOR;
            	3'b110:
                    o_ALU_Op = c_ALU_OP_OR;
            	default:
                    o_ALU_Op = c_ALU_OP_AND;
            endcase
        end
        else begin
            o_ALU_Op = c_ALU_OP_ADD;
        end
    end

  	/* Select the branch condition */
    assign o_Branch_Sel = w_Funct_3;
endmodule



//  ---------- INLCUDED BLOCK: RISCV_ALU  ----------
/* ALU Operations */
`define c_ALU_OP_ADD    3'b000
`define c_ALU_OP_SUB    3'b001
`define c_ALU_OP_AND    3'b010
`define c_ALU_OP_OR     3'b011
`define c_ALU_OP_XOR    3'b100

module RISCV_ALU (
    input [31:0] i_Register_Rs_1,
    input [31:0] i_Register_Rs_2,
    input [31:0] i_PC_Output,
    input [31:0] i_Immediate,
    input [2:0] i_ALU_Op,
    input i_A_Sel,
    input i_B_Sel,
    output reg signed [31:0] o_Q
);
    wire signed [31:0] w_A_Mux;

    wire signed [31:0] w_B_Mux;

    assign w_A_Mux = (i_A_Sel) ? i_PC_Output : i_Register_Rs_1;

    assign w_B_Mux = (i_B_Sel) ? i_Immediate : i_Register_Rs_2;

    always @ (*) begin
        case (i_ALU_Op)
            `c_ALU_OP_SUB:    o_Q = w_A_Mux - w_B_Mux;
            `c_ALU_OP_AND:    o_Q = w_A_Mux & w_B_Mux;
            `c_ALU_OP_OR:     o_Q = w_A_Mux | w_B_Mux;
            `c_ALU_OP_XOR:    o_Q = w_A_Mux ^ w_B_Mux;
            default:          o_Q = w_A_Mux + w_B_Mux;
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: RISCV_IMM_GENERATOR  ----------
module RISCV_IMM_GENERATOR (
    input [31:0] i_Instruction,
    output reg [31:0] o_Immediate
);
    /* Instruction Opcodes */
    localparam c_OPCODE_JAL    = 7'b1101111;
    localparam c_OPCODE_BRANCH = 7'b1100011;
    localparam c_OPCODE_STORE  = 7'b0100011;

    wire [11:0] w_I_Type_Imm = i_Instruction[31:20];
    wire [11:0] w_S_Type_Imm = {i_Instruction[31:25], i_Instruction[11:7]};
    wire [12:0] w_B_Type_Imm = {i_Instruction[31], i_Instruction[7], i_Instruction[30:25], i_Instruction[11:8], 1'b0};
    wire [20:0] w_J_Type_Imm = {i_Instruction[31], i_Instruction[19:12], i_Instruction[20], i_Instruction[30:25], i_Instruction[24:21], 1'b0};

    always @ (*) begin
        case (i_Instruction[6:0])
            c_OPCODE_JAL:
                o_Immediate = $signed(w_J_Type_Imm);
            c_OPCODE_BRANCH:
                o_Immediate = $signed(w_B_Type_Imm);
            c_OPCODE_STORE:
                o_Immediate = $signed(w_S_Type_Imm);
            default:
                o_Immediate = $signed(w_I_Type_Imm);
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: RISCV_BRANCH_COMPARATOR  ----------
module RISCV_BRANCH_COMPARATOR (
    input signed [31:0] i_Reg_A,
    input signed [31:0] i_Reg_B,
    input [2:0] i_Branch_Sel,
    output reg o_Branch_Taken
);
    /* Branches */
    localparam c_BEQ = 3'b000;
    localparam c_BNE = 3'b001;
    localparam c_BLT = 3'b100;
    localparam c_BGE = 3'b101;

    wire w_Branch_Equal = (i_Reg_A == i_Reg_B);
    wire w_Branch_Less_Than = (i_Reg_A < i_Reg_B);

    always @ (*) begin
        case (i_Branch_Sel)
            c_BEQ:  o_Branch_Taken = w_Branch_Equal;
            c_BNE:  o_Branch_Taken = !w_Branch_Equal;
            c_BLT:  o_Branch_Taken = w_Branch_Less_Than;
            default: o_Branch_Taken = !w_Branch_Less_Than;
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: REGISTER_FILE  ----------
module REGISTER_FILE # (
    parameter p_DATA_MEM_SIZE = 2**10
)(
    input [31:0] i_Data_Rd,
    input [31:0] i_Instruction,
    input i_Write_Enable,
    input i_Clk,
    input i_Rst,
    output [31:0] o_Data_Rs_1,
    output [31:0] o_Data_Rs_2
);
    /* Constants */
    localparam c_SP_INDEX = 2;
    localparam c_GP_INDEX = 3;
    localparam c_GP_INITIAL_VALUE = 32'h1001_0000;
    localparam c_SP_INITIAL_VALUE = c_GP_INITIAL_VALUE + p_DATA_MEM_SIZE - 4;

    /* Instruction fields */
    wire [4:0] w_Select_Rd = i_Instruction[11:7];
    wire [4:0] w_Select_Rs_1 = i_Instruction[19:15];
    wire [4:0] w_Select_Rs_2 = i_Instruction[24:20];

    /* Registers Data */
    reg [31:0] r_Registers [0:31];

    integer i;
    always @(posedge i_Clk or posedge i_Rst) begin
        if(i_Rst) begin
            for(i = 0; i < 32; i = i + 1) begin
                case (i)
                    c_SP_INDEX: r_Registers[i] = c_SP_INITIAL_VALUE;
                    c_GP_INDEX: r_Registers[i] = c_GP_INITIAL_VALUE;
                    default:    r_Registers[i] = 32'h0;
                endcase
            end
        end
        else begin
            if(i_Write_Enable && w_Select_Rd != 5'h0) begin
                r_Registers[w_Select_Rd] = i_Data_Rd;
            end
        end
    end

    assign o_Data_Rs_1 = r_Registers[w_Select_Rs_1];

    assign o_Data_Rs_2 = r_Registers[w_Select_Rs_2];

endmodule



//  ---------- INLCUDED BLOCK: PROGRAM_COUNTER  ----------
module PROGRAM_COUNTER (
    input [31:0] i_Data,
    input i_Clk,
    input i_Rst,
    output [31:0] o_PC_Output,
    output [31:0] o_PC_Plus_4
);
    localparam c_PC_INITIAL_VALUE = 32'h0040_0000;

    /* Program Counter (PC) */
    reg [31:0] r_PC_Output;

    always @(posedge i_Clk or posedge i_Rst) begin
        if(i_Rst) begin
            r_PC_Output <= c_PC_INITIAL_VALUE;
        end
        else begin
          	r_PC_Output <= i_Data;
        end
    end

    assign o_PC_Output = r_PC_Output;

    assign o_PC_Plus_4 = r_PC_Output + 4;
endmodule



// ---------- INCLUDED IP: RISCV_REGISTER_FILE ----------


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RISCV_REGISTER_FILE (

  input wire i_PC_Sel,
  output wire [31:0] o_PC_Output,
  input wire i_Write_Enable,
  input wire [31:0] i_Instruction,
  output wire [31:0] o_Data_Rs_1,
  output wire [31:0] o_Data_Rs_2,
  input wire [31:0] i_ALU_Output,
  input wire [31:0] i_Memory_Data,
  input wire [1:0] i_Write_Back_Sel,
  input wire i_Clk,
  input wire i_Rst

);

//Internal Wires
 wire [31:0] w_1;
 wire [31:0] w_2;
 wire [31:0] w_3;

//Instances of Modules
REGISTER_FILE #(.p_DATA_MEM_SIZE(2**10)) blk2116_12 (
         .i_Write_Enable (i_Write_Enable),
         .i_Instruction (i_Instruction [31:0]),
         .o_Data_Rs_1 (o_Data_Rs_1 [31:0]),
         .o_Data_Rs_2 (o_Data_Rs_2 [31:0]),
         .i_Clk (i_Clk),
         .i_Rst (i_Rst),
         .i_Data_Rd (w_1)
     );

PROGRAM_COUNTER blk2117_13 (
         .o_PC_Output (o_PC_Output [31:0]),
         .i_Clk (i_Clk),
         .i_Rst (i_Rst),
         .i_Data (w_2),
         .o_PC_Plus_4 (w_3)
     );

MUX2_32 blk1779_14 (
         .S (i_PC_Sel),
         .B (i_ALU_Output [31:0]),
         .Z (w_2),
         .A (w_3)
     );

MUX4_32 blk1778_22 (
         .A (i_ALU_Output [31:0]),
         .C (i_Memory_Data [31:0]),
         .D (i_Memory_Data [31:0]),
         .S (i_Write_Back_Sel [1:0]),
         .Z (w_1),
         .B (w_3)
     );


endmodule



// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module top (

  input wire [31:0] i_Instruction,
  input wire i_Clk,
  input wire i_Rst,
  input wire [31:0] i_Memory_Data,
  output wire o_Write_Enable,
  output wire [31:0] o_Inst_Addr,
  output wire [31:0] o_Data_Addr,
  output wire [31:0] o_Memory_Data

);

//Internal Wires
 wire w_1;
 wire w_2;
 wire [31:0] w_3;
 wire [1:0] w_4;
 wire [31:0] w_7;
 wire [31:0] w_9;
 wire [31:0] w_13;
 wire [2:0] w_14;
 wire w_15;
 wire w_16;
 wire w_17;
 wire [2:0] w_18;
 wire [31:0] w_5;

//Interface Assigns
assign o_Inst_Addr [31:0] = w_5;
assign o_Data_Addr [31:0] = w_3;
assign o_Memory_Data [31:0] = w_9;

//Instances of Modules
RISCV_REGISTER_FILE blkProj17653_2 (
         .i_Instruction (i_Instruction [31:0]),
         .i_Clk (i_Clk),
         .i_Rst (i_Rst),
         .i_Memory_Data (i_Memory_Data [31:0]),
         .o_PC_Output (w_5),
         .o_Data_Rs_2 (w_9),
         .i_PC_Sel (w_1),
         .i_Write_Enable (w_2),
         .i_ALU_Output (w_3),
         .i_Write_Back_Sel (w_4),
         .o_Data_Rs_1 (w_7)
     );

RISCV_IMM_GENERATOR blk1948_4 (
         .i_Instruction (i_Instruction [31:0]),
         .o_Immediate (w_13)
     );

RISCV_BRANCH_COMPARATOR blk1962_5 (
         .i_Reg_A (w_7),
         .i_Reg_B (w_9),
         .i_Branch_Sel (w_14),
         .o_Branch_Taken (w_15)
     );

RISCV_CONTROL blk1944_6 (
         .i_Instruction (i_Instruction [31:0]),
         .o_Mem_Write_Enable (o_Write_Enable),
         .o_PC_Sel (w_1),
         .o_Reg_Write_Enable (w_2),
         .o_Write_Back_Sel (w_4),
         .o_Branch_Sel (w_14),
         .i_Branch_Taken (w_15),
         .o_ALU_A_Sel (w_16),
         .o_ALU_B_Sel (w_17),
         .o_ALU_Op (w_18)
     );

RISCV_ALU blk1946_15 (
         .o_Q (w_3),
         .i_PC_Output (w_5),
         .i_Register_Rs_1 (w_7),
         .i_Register_Rs_2 (w_9),
         .i_Immediate (w_13),
         .i_A_Sel (w_16),
         .i_B_Sel (w_17),
         .i_ALU_Op (w_18)
     );


endmodule
