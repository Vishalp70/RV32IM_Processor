`timescale 1ns/1ps
`include "encodings.v"
module id_ex_pipeline_reg (
    input  [4:0]  IN_INSTRUCTION,     // rd
    input  [4:0] IN_RS1,
    input  [4:0] IN_RS2,
    input  [31:0] IN_PC,
    input  [31:0] IN_DATA1,
    input  [31:0] IN_DATA2,
    input  [31:0] IN_IMMEDIATE,

    input         IN_DATA1ALUSEL,
    input         IN_DATA2ALUSEL,

    input  [4:0]  IN_ALU_OP,
    input  [2:0]  IN_BRANCH_JUMP,
    input  [3:0]  IN_READ_WRITE,
    input  [1:0]  IN_WB_SEL,
    input         IN_REG_WRITE_EN,

    input         CLK,
    input         RESET,
    input         BUSYWAIT,
    input         FLUSH,

    output reg [4:0]  OUT_INSTRUCTION,
    output reg [31:0] OUT_PC,
    output reg [31:0] OUT_DATA1,
    output reg [31:0] OUT_DATA2,
    output reg [4:0] OUT_RS1,
    output reg [4:0] OUT_RS2,
    output reg [31:0] OUT_IMMEDIATE,

    output reg        OUT_DATA1ALUSEL,
    output reg        OUT_DATA2ALUSEL,

    output reg [4:0]  OUT_ALU_OP,
    output reg [2:0]  OUT_BRANCH_JUMP,
    output reg [3:0]  OUT_READ_WRITE,
    output reg [1:0]  OUT_WB_SEL,
    output reg        OUT_REG_WRITE_EN
);

    always @(posedge CLK) begin
        if (RESET) begin
            OUT_INSTRUCTION   <= 5'd0;
            OUT_PC            <= 32'd0;
            OUT_DATA1         <= 32'd0;
            OUT_DATA2         <= 32'd0;
            OUT_IMMEDIATE     <= 32'd0;
            OUT_DATA1ALUSEL   <= 1'd0;
            OUT_DATA2ALUSEL   <= 1'd0;
            OUT_ALU_OP        <= 5'd0;
            OUT_BRANCH_JUMP   <= `NO;
            OUT_READ_WRITE    <= 4'd0;
            OUT_WB_SEL        <= 2'd0;
            OUT_REG_WRITE_EN  <= 1'b0;
            OUT_RS1           <= 5'd0;
            OUT_RS2           <= 5'd0;
        end
        else if (FLUSH) begin
            OUT_INSTRUCTION   <= 5'd0; // NOP
            OUT_PC            <= 32'd0;
            OUT_DATA1         <= 32'd0;
            OUT_DATA2         <= 32'd0;
            OUT_IMMEDIATE     <= 32'd0;
            OUT_DATA1ALUSEL   <= 1'd0;
            OUT_DATA2ALUSEL   <= 1'd0;
            OUT_ALU_OP        <= 5'd0;
            OUT_BRANCH_JUMP   <= `NO;
            OUT_READ_WRITE    <= 4'd0;
            OUT_WB_SEL        <= 2'd0;
            OUT_REG_WRITE_EN  <= 1'b0;
            OUT_RS1           <= 5'd0;
            OUT_RS2           <= 5'd0;
        end
        else if (!BUSYWAIT) begin
            OUT_INSTRUCTION   <= IN_INSTRUCTION;
            OUT_PC            <= IN_PC;
            OUT_DATA1         <= IN_DATA1;
            OUT_DATA2         <= IN_DATA2;
            OUT_IMMEDIATE     <= IN_IMMEDIATE;
            OUT_DATA1ALUSEL   <= IN_DATA1ALUSEL;
            OUT_DATA2ALUSEL   <= IN_DATA2ALUSEL;
            OUT_ALU_OP        <= IN_ALU_OP;
            OUT_BRANCH_JUMP   <= IN_BRANCH_JUMP;
            OUT_READ_WRITE    <= IN_READ_WRITE;
            OUT_WB_SEL        <= IN_WB_SEL;
            OUT_REG_WRITE_EN  <= IN_REG_WRITE_EN;
            OUT_RS1 <= IN_RS1;
            OUT_RS2 <= IN_RS2;
        end
    end

endmodule
