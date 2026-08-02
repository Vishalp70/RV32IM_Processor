`timescale 1ns/1ps
`include "encodings.v"

module control_unit (
    input  [6:0] OPCODE,
    input  [2:0] FUNCT3,
    input  [6:0] FUNCT7,

    output reg        OP1SEL_OUT,
    output reg        OP2SEL_OUT,
    output reg        REG_WRITE_EN_OUT,
    output reg [1:0]  WB_SEL_OUT,
    output reg [4:0]  ALUOP_OUT,
    output reg [2:0]  BRANCH_JUMP_OUT,
    output reg [2:0]  IMM_SEL_OUT,
    output reg [3:0]  READ_WRITE_OUT
);

always @(*) begin
    // ======================
    // DEFAULTS = NOP
    // ======================
    OP1SEL_OUT        = `DATA1;
    OP2SEL_OUT        = `DATA2;
    REG_WRITE_EN_OUT  = `REG_WRITE_EN_0;
    WB_SEL_OUT        = `ALU;
    ALUOP_OUT         = `ADD;
    BRANCH_JUMP_OUT   = `NO;
    IMM_SEL_OUT       = `I_SIGNED_TYPE;
    READ_WRITE_OUT    = `NO_RW;

    case (OPCODE)

        // ----------------------
        // LUI
        // ----------------------
        `LUI_OPCODE: begin
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            WB_SEL_OUT       = `IMM_WB;
            IMM_SEL_OUT      = `U_TYPE;
        end

        // ----------------------
        // AUIPC
        // ----------------------
        `AUIPC_OPCODE: begin
            OP1SEL_OUT       = `PC;
            OP2SEL_OUT       = `IMM;
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            ALUOP_OUT        = `ADD;
            IMM_SEL_OUT      = `U_TYPE;
        end

        // ----------------------
        // JAL
        // ----------------------
        `JAL_OPCODE: begin
            OP1SEL_OUT       = `PC;
            OP2SEL_OUT       = `IMM;
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            WB_SEL_OUT       = `PC_4;
            BRANCH_JUMP_OUT  = `J;
            IMM_SEL_OUT      = `J_TYPE;
        end

        // ----------------------
        // JALR
        // ----------------------
        `JALR_OPCODE: begin
            OP2SEL_OUT       = `IMM;
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            WB_SEL_OUT       = `PC_4;
            BRANCH_JUMP_OUT  = `J;
            IMM_SEL_OUT      = `I_SIGNED_TYPE;
        end

        // ----------------------
        // BRANCH
        // ----------------------
        `B_TYPE_OPCODE: begin
            OP1SEL_OUT  = `PC;
            OP2SEL_OUT  = `IMM;
            IMM_SEL_OUT = `B_TYPE;
            case (FUNCT3)
                3'b000: BRANCH_JUMP_OUT = `BEQ;
                3'b001: BRANCH_JUMP_OUT = `BNE;
                3'b100: BRANCH_JUMP_OUT = `BLT;
                3'b101: BRANCH_JUMP_OUT = `BGE;
                3'b110: BRANCH_JUMP_OUT = `BLTU;
                3'b111: BRANCH_JUMP_OUT = `BGEU;
                default: BRANCH_JUMP_OUT = `NO;
            endcase
        end

        // ----------------------
        // LOAD
        // ----------------------
        `LOAD_OPCODE: begin
            OP2SEL_OUT       = `IMM;
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            WB_SEL_OUT       = `MEM;
            ALUOP_OUT        = `ADD;
            IMM_SEL_OUT      = `I_SIGNED_TYPE;
            case (FUNCT3)
                3'b000: READ_WRITE_OUT = `LB;
                3'b001: READ_WRITE_OUT = `LH;
                3'b010: READ_WRITE_OUT = `LW;
                3'b100: READ_WRITE_OUT = `LBU;
                3'b101: READ_WRITE_OUT = `LHU;
                default: READ_WRITE_OUT = `NO_RW;
            endcase
        end

        // ----------------------
        // STORE
        // ----------------------
        `STORE_OPCODE: begin
            OP2SEL_OUT  = `IMM;
            ALUOP_OUT   = `ADD;
            IMM_SEL_OUT = `S_TYPE;
            case (FUNCT3)
                3'b000: READ_WRITE_OUT = `SB;
                3'b001: READ_WRITE_OUT = `SH;
                3'b010: READ_WRITE_OUT = `SW;
                default: READ_WRITE_OUT = `NO_RW;
            endcase
        end

        // ----------------------
        // I-TYPE ALU
        // ----------------------
        `I_TYPE_OPCODE: begin
            OP2SEL_OUT       = `IMM;
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            IMM_SEL_OUT      = `I_SIGNED_TYPE;
            case (FUNCT3)
                3'b000: ALUOP_OUT = `ADD;
                3'b010: ALUOP_OUT = `SLT;
                3'b011: ALUOP_OUT = `SLTU;
                3'b100: ALUOP_OUT = `XOR;
                3'b110: ALUOP_OUT = `OR;
                3'b111: ALUOP_OUT = `AND;
                3'b001: begin
                    ALUOP_OUT   = `SLL;
                    IMM_SEL_OUT = `I_SHIFT_TYPE;
                end
                3'b101: begin
                    IMM_SEL_OUT = `I_SHIFT_TYPE;
                    if (FUNCT7[5])
                        ALUOP_OUT = `SRA;
                    else
                        ALUOP_OUT = `SRL;
                end
                default: ALUOP_OUT = `ADD;
            endcase
        end

        // ----------------------
        // R-TYPE
        // ----------------------
        `R_TYPE_OPCODE: begin
            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            case (FUNCT7)
                7'b0000000: begin   // normal ALU
                    case (FUNCT3)
                        3'b000: ALUOP_OUT = `ADD;
                        3'b001: ALUOP_OUT = `SLL;
                        3'b010: ALUOP_OUT = `SLT;
                        3'b011: ALUOP_OUT = `SLTU;
                        3'b100: ALUOP_OUT = `XOR;
                        3'b101: ALUOP_OUT = `SRL;
                        3'b110: ALUOP_OUT = `OR;
                        3'b111: ALUOP_OUT = `AND;
                        default: ALUOP_OUT = `ADD;
                    endcase
                end
        
                7'b0100000: begin   // SUB, SRA
                    case (FUNCT3)
                        3'b000: ALUOP_OUT = `SUB;
                        3'b101: ALUOP_OUT = `SRA;
                        default: ALUOP_OUT = `SUB;
                    endcase
                end
        
                7'b0000001: begin   // MUL/DIV
                    case (FUNCT3)
                        3'b000: ALUOP_OUT = `MUL;
                        3'b001: ALUOP_OUT = `MULH;
                        3'b010: ALUOP_OUT = `MULHSU;
                        3'b011: ALUOP_OUT = `MULHU;
                        3'b100: ALUOP_OUT = `DIV;
                        3'b101: ALUOP_OUT = `DIVU;
                        3'b110: ALUOP_OUT = `REM;
                        3'b111: ALUOP_OUT = `REMU;
                        default: ALUOP_OUT = `MUL;
                    endcase
                end
                default:
                    ALUOP_OUT = `ADD;
            endcase
        end

        `PUF_CUSTOM_OPCODE: begin
            OP1SEL_OUT       = `DATA1;
            OP2SEL_OUT       = `DATA2;

            REG_WRITE_EN_OUT = `REG_WRITE_EN_1;
            WB_SEL_OUT       = `ALU;

            case (FUNCT3)
                3'b000: ALUOP_OUT = `ALU_APMUL;
                3'b001: ALUOP_OUT = `ALU_APMULH;
                default: ALUOP_OUT = `ADD;
            endcase
        end

        default: begin
            // NOP
        end
    endcase
end

endmodule
