`timescale 1ns/1ps
module stage2 (

    input wire CLK,
    input wire RESET,

    input wire [31:0] PC_EX,
    input wire [31:0] RS1_EX,
    input wire [31:0] RS2_EX,
    input wire [31:0] IMM_EX,
    input wire [4:0]  RD_EX,
    input wire [4:0]  RS1_ADDR_EX,
    input wire [4:0]  RS2_ADDR_EX,
    input wire        OP1SEL_EX,
    input wire        OP2SEL_EX,
    input wire [4:0]  ALUOP_EX,
    input wire [2:0]  BRANCH_JUMP_EX,
    input wire [3:0]  READ_WRITE_EX,
    input wire [1:0]  WB_SEL_EX,
    input wire        REG_WRITE_EN_EX,
    input wire BUSYWAIT,
     
    /* WB forwarding */
    input wire [4:0] RD_WB,
    input wire       REG_WRITE_EN_WB,
    input wire [31:0] WB_DATA,

    /* Outputs */
    output wire PC_SEL,
    output wire [31:0] PC_BRANCH_TARGET,

    output wire [31:0] ALU_OUT_MEM,
    output wire [31:0] RS2_MEM,
    output wire [31:0] IMM_MEM,
    output wire [4:0]  RD_MEM,
    output wire [3:0]  READ_WRITE_MEM,
    output wire [1:0]  WB_SEL_MEM,
    output wire        REG_WRITE_EN_MEM,
    output wire [31:0] PC_MEMWB
);

wire forwardA_EX, forwardB_EX, forwardA_WB, forwardB_WB;

forwarding_unit fwd_unit (
    .RS1_ADDR_EX(RS1_ADDR_EX),
    .RS2_ADDR_EX(RS2_ADDR_EX),
    .RD_EX(RD_MEM),
    .REG_WRITE_EN_EX(REG_WRITE_EN_MEM),
    .RD_WB(RD_WB),
    .REG_WRITE_EN_WB(REG_WRITE_EN_WB),
    .forwardA_EX(forwardA_EX),
    .forwardB_EX(forwardB_EX),
    .forwardA_WB(forwardA_WB),
    .forwardB_WB(forwardB_WB)
);

wire [31:0] ALU_SRC1 =
    forwardA_EX ? ALU_OUT_MEM :
    forwardA_WB ? WB_DATA :
                  RS1_EX;

wire [31:0] ALU_SRC2 =
    forwardB_EX ? ALU_OUT_MEM :
    forwardB_WB ? WB_DATA :
                  RS2_EX;

wire [31:0] ALU_IN1 = OP1SEL_EX ? PC_EX  : ALU_SRC1;
wire [31:0] ALU_IN2 = OP2SEL_EX ? IMM_EX : ALU_SRC2;
wire [31:0] ALU_OUT_EX;

alu alu_unit (
    .DATA1(ALU_IN1),
    .DATA2(ALU_IN2),
    .SELECT(ALUOP_EX),
    .RESULT(ALU_OUT_EX)
);

bj_detect bj (
    .BRANCH_JUMP(BRANCH_JUMP_EX),
    .DATA1(ALU_SRC1),
    .DATA2(ALU_SRC2),
    .PC_SEL_OUT(PC_SEL)
);

assign PC_BRANCH_TARGET = ALU_OUT_EX;

ex_mem_pipeline_reg pipe2 (
    .IN_INSTRUCTION(RD_EX),
    .IN_PC(PC_EX),
    .IN_ALU_RESULT(ALU_OUT_EX),
    .IN_DATA2(ALU_SRC2),
    .IN_IMMEDIATE(IMM_EX),
    .IN_READ_WRITE(READ_WRITE_EX),
    .IN_WB_SEL(WB_SEL_EX),
    .IN_REG_WRITE_EN(REG_WRITE_EN_EX),
    .CLK(CLK),
    .RESET(RESET),
    .BUSYWAIT(BUSYWAIT),

    .OUT_INSTRUCTION(RD_MEM),
    .OUT_PC(PC_MEMWB),
    .OUT_ALU_RESULT(ALU_OUT_MEM),
    .OUT_DATA2(RS2_MEM),
    .OUT_IMMEDIATE(IMM_MEM),
    .OUT_READ_WRITE(READ_WRITE_MEM),
    .OUT_WB_SEL(WB_SEL_MEM),
    .OUT_REG_WRITE_EN(REG_WRITE_EN_MEM)
);

endmodule
