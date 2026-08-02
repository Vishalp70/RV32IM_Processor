`timescale 1ns/1ps
module ex_mem_pipeline_reg (
    input  [4:0]  IN_INSTRUCTION,   // rd
    input  [31:0] IN_PC,
    input  [31:0] IN_ALU_RESULT,
    input  [31:0] IN_DATA2,          // store data
    input  [31:0] IN_IMMEDIATE,

    input  [3:0]  IN_READ_WRITE,
    input  [1:0]  IN_WB_SEL,
    input         IN_REG_WRITE_EN,

    input         CLK,
    input         RESET,
    input         BUSYWAIT,

    output reg [4:0]  OUT_INSTRUCTION,
    output reg [31:0] OUT_PC,
    output reg [31:0] OUT_ALU_RESULT,
    output reg [31:0] OUT_DATA2,
    output reg [31:0] OUT_IMMEDIATE,
    output reg [3:0]  OUT_READ_WRITE,
    output reg [1:0]  OUT_WB_SEL,
    output reg        OUT_REG_WRITE_EN
);

    always @(posedge CLK) begin
        if (RESET) begin
            OUT_INSTRUCTION   <= 5'd0;
            OUT_PC            <= 32'd0;
            OUT_ALU_RESULT    <= 32'd0;
            OUT_DATA2         <= 32'd0;
            OUT_IMMEDIATE     <= 32'd0;
            OUT_READ_WRITE    <= 4'd0;
            OUT_WB_SEL        <= 2'd0;
            OUT_REG_WRITE_EN  <= 1'b0;
        end
        else if (!BUSYWAIT) begin
            OUT_INSTRUCTION   <= IN_INSTRUCTION;
            OUT_PC            <= IN_PC;
            OUT_ALU_RESULT    <= IN_ALU_RESULT;
            OUT_DATA2         <= IN_DATA2;
            OUT_IMMEDIATE     <= IN_IMMEDIATE;
            OUT_READ_WRITE    <= IN_READ_WRITE;
            OUT_WB_SEL        <= IN_WB_SEL;
            OUT_REG_WRITE_EN  <= IN_REG_WRITE_EN;
        end
        // else: hold value on BUSYWAIT
    end

endmodule
