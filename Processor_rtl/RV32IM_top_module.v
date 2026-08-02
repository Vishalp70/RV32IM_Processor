`timescale 1ns/1ps
`include "encodings.v"

module RV32IM_top_module (

    input  wire        RESET,
    input  wire        CLK,
    input  wire        BUSY_WAIT,

    /* Instruction memory */
    input  wire [31:0] INST_MEM_READDATA,
    output wire [31:0] INST_MEM_ADDRESS,
    output wire        INST_MEM_READ,

    /* Data memory */
    input  wire [31:0] DATA_MEM_READDATA,
    output wire [31:0] DATA_MEM_WRITEDATA,
    output wire [31:0] DATA_MEM_ADDRESS,
    output wire        DATA_MEM_READ,
    output wire        DATA_MEM_WRITE,

    /* Interrupts */
    input wire         EXT_IRQ
);

////////////////////////////////////////////////////////////
// Inter-stage wires
////////////////////////////////////////////////////////////

// Stage1 → Stage2
wire [31:0] PC_EX;
wire [31:0] RS1_EX, RS2_EX;
wire [31:0] IMM_EX;
wire [4:0]  RD_EX;
wire [4:0]  RS1_ADDR_EX, RS2_ADDR_EX;
wire        OP1SEL_EX, OP2SEL_EX;
wire [4:0]  ALUOP_EX;
wire [2:0]  BRANCH_JUMP_EX;
wire [3:0]  READ_WRITE_EX;
wire [1:0]  WB_SEL_EX;
wire        REG_WRITE_EN_EX;

// Stage2 → Stage3
wire [31:0] ALU_OUT_MEM;
wire [31:0] RS2_MEM;
wire [31:0] IMM_MEM;
wire [4:0]  RD_MEM;
wire [3:0]  READ_WRITE_MEM;
wire [1:0]  WB_SEL_MEM;
wire        REG_WRITE_EN_MEM;
wire [31:0] PC_MEMWB;

// Branch control
wire PC_SEL;
wire [31:0] PC_BRANCH_TARGET;

// Writeback signals (Stage3 → Stage1 & Stage2)
wire [31:0] WB_DATA;
wire [4:0]  RD_WB;
wire        REG_WRITE_EN_WB;

////////////////////////////////////////////////////////////
// Stage 1 : IF + ID
////////////////////////////////////////////////////////////

stage1 s1 (
    .CLK(CLK),
    .RESET(RESET),
    .BUSY_WAIT(BUSY_WAIT),
    .EXT_IRQ(EXT_IRQ),

    .INST_MEM_READDATA(INST_MEM_READDATA),
    .INST_MEM_ADDRESS(INST_MEM_ADDRESS),
    .INST_MEM_READ(INST_MEM_READ),

    // Writeback inputs
    .WB_DATA(WB_DATA),
    .RD_WB(RD_WB),
    .REG_WRITE_EN_WB(REG_WRITE_EN_WB),

    // Branch from stage2
    .PC_SEL(PC_SEL),
    .PC_BRANCH_TARGET(PC_BRANCH_TARGET),

    // Outputs to stage2
    .PC_EX(PC_EX),
    .RS1_EX(RS1_EX),
    .RS2_EX(RS2_EX),
    .IMM_EX(IMM_EX),
    .RD_EX(RD_EX),
    .RS1_ADDR_EX(RS1_ADDR_EX),
    .RS2_ADDR_EX(RS2_ADDR_EX),
    .OP1SEL_EX(OP1SEL_EX),
    .OP2SEL_EX(OP2SEL_EX),
    .ALUOP_EX(ALUOP_EX),
    .BRANCH_JUMP_EX(BRANCH_JUMP_EX),
    .READ_WRITE_EX(READ_WRITE_EX),
    .WB_SEL_EX(WB_SEL_EX),
    .REG_WRITE_EN_EX(REG_WRITE_EN_EX)
);

////////////////////////////////////////////////////////////
// Stage 2 : EX + Forwarding + Branch
////////////////////////////////////////////////////////////

stage2 s2 (

    .CLK(CLK),
    .RESET(RESET),
    .BUSYWAIT(BUSY_WAIT),
    .PC_EX(PC_EX),
    .RS1_EX(RS1_EX),
    .RS2_EX(RS2_EX),
    .IMM_EX(IMM_EX),
    .RD_EX(RD_EX),
    .RS1_ADDR_EX(RS1_ADDR_EX),
    .RS2_ADDR_EX(RS2_ADDR_EX),
    .OP1SEL_EX(OP1SEL_EX),
    .OP2SEL_EX(OP2SEL_EX),
    .ALUOP_EX(ALUOP_EX),
    .BRANCH_JUMP_EX(BRANCH_JUMP_EX),
    .READ_WRITE_EX(READ_WRITE_EX),
    .WB_SEL_EX(WB_SEL_EX),
    .REG_WRITE_EN_EX(REG_WRITE_EN_EX),

    // WB forwarding
    .RD_WB(RD_WB),
    .REG_WRITE_EN_WB(REG_WRITE_EN_WB),
    .WB_DATA(WB_DATA),

    // Branch output
    .PC_SEL(PC_SEL),
    .PC_BRANCH_TARGET(PC_BRANCH_TARGET),

    // Outputs to stage3
    .ALU_OUT_MEM(ALU_OUT_MEM),
    .RS2_MEM(RS2_MEM),
    .IMM_MEM(IMM_MEM),
    .RD_MEM(RD_MEM),
    .READ_WRITE_MEM(READ_WRITE_MEM),
    .WB_SEL_MEM(WB_SEL_MEM),
    .REG_WRITE_EN_MEM(REG_WRITE_EN_MEM),
    .PC_MEMWB(PC_MEMWB)
);

////////////////////////////////////////////////////////////
// Stage 3 : MEM + WB
////////////////////////////////////////////////////////////

stage3 s3 (

    .ALU_OUT_MEM(ALU_OUT_MEM),
    .RS2_MEM(RS2_MEM),
    .IMM_MEM(IMM_MEM),
    .RD_MEM(RD_MEM),
    .READ_WRITE_MEM(READ_WRITE_MEM),
    .WB_SEL_MEM(WB_SEL_MEM),
    .REG_WRITE_EN_MEM(REG_WRITE_EN_MEM),
    .PC_MEMWB(PC_MEMWB),

    .DATA_MEM_READDATA(DATA_MEM_READDATA),

    .DATA_MEM_ADDRESS(DATA_MEM_ADDRESS),
    .DATA_MEM_WRITEDATA(DATA_MEM_WRITEDATA),
    .DATA_MEM_READ(DATA_MEM_READ),
    .DATA_MEM_WRITE(DATA_MEM_WRITE),

    .WB_DATA(WB_DATA),
    .RD_WB(RD_WB),
    .REG_WRITE_EN_WB(REG_WRITE_EN_WB)
);

endmodule
