`timescale 1ns/1ps
`include "encodings.v"

module stage1 (
    input  wire        CLK,
    input  wire        RESET,
    input  wire        BUSY_WAIT,

    /* Instruction memory */
    input  wire [31:0] INST_MEM_READDATA,
    output wire [31:0] INST_MEM_ADDRESS,
    output wire        INST_MEM_READ,

    /* Writeback inputs */
    input  wire [31:0] WB_DATA,
    input  wire [4:0]  RD_WB,
    input  wire        REG_WRITE_EN_WB,

    /* From EX stage */
    input  wire        PC_SEL,
    input  wire [31:0] PC_BRANCH_TARGET,

    /* Outputs to Stage2 */
    output wire [31:0] PC_EX,
    output wire [31:0] RS1_EX,
    output wire [31:0] RS2_EX,
    output wire [31:0] IMM_EX,
    output wire [4:0]  RD_EX,
    output wire [4:0]  RS1_ADDR_EX,
    output wire [4:0]  RS2_ADDR_EX,
    output wire        OP1SEL_EX,
    output wire        OP2SEL_EX,
    output wire [4:0]  ALUOP_EX,
    output wire [2:0]  BRANCH_JUMP_EX,
    output wire [3:0]  READ_WRITE_EX,
    output wire [1:0]  WB_SEL_EX,
    output wire        REG_WRITE_EN_EX,
    input  wire         EXT_IRQ
);

assign INST_MEM_READ = !RESET;

//////////////////////////////////////////////////////
// PC logic
//////////////////////////////////////////////////////

wire [31:0] PC, PC4, PC_NEXT, NORMAL_PC_NEXT;
wire FLUSH = PC_SEL | EXT_IRQ;

adder_32bit pc_add (.IN1(PC), .OUT(PC4));

mux_2x1_32bit pc_mux (
    .IN0(PC4),
    .IN1(PC_BRANCH_TARGET),
    .OUT(NORMAL_PC_NEXT),
    .SELECT(PC_SEL)
);

assign PC_NEXT = EXT_IRQ ? `IRQ_VECTOR : NORMAL_PC_NEXT;

register_32bit pc_reg (
    .IN(PC_NEXT),
    .OUT(PC),
    .CLK(CLK),
    .RESET(RESET),
    .BUSYWAIT(BUSY_WAIT)
);

assign INST_MEM_ADDRESS = PC;

//////////////////////////////////////////////////////
// Decode
//////////////////////////////////////////////////////

wire [31:0] RS1, RS2, IMM;
wire OP1SEL, OP2SEL, REG_WRITE_EN_ID;
wire [1:0] WB_SEL_ID;
wire [4:0] ALUOP_ID;
wire [2:0] BRANCH_JUMP_ID;
wire [3:0] READ_WRITE_ID;
wire [2:0] IMM_SEL;

reg_file rf (
    .WRITE_DATA(WB_DATA),
    .DATA1(RS1),
    .DATA2(RS2),
    .WRITE_ADDRESS(RD_WB),
    .DATA1_ADDRESS(INST_MEM_READDATA[19:15]),
    .DATA2_ADDRESS(INST_MEM_READDATA[24:20]),
    .WRITE_ENABLE(REG_WRITE_EN_WB),
    .CLK(CLK),
    .RESET(RESET)
);

immediate_generate immgen (
    .IN(INST_MEM_READDATA[31:7]),
    .OUT(IMM),
    .IMM_SEL(IMM_SEL)
);

control_unit ctrl (
    .OPCODE(INST_MEM_READDATA[6:0]),
    .FUNCT3(INST_MEM_READDATA[14:12]),
    .FUNCT7(INST_MEM_READDATA[31:25]),
    .OP1SEL_OUT(OP1SEL),
    .OP2SEL_OUT(OP2SEL),
    .REG_WRITE_EN_OUT(REG_WRITE_EN_ID),
    .WB_SEL_OUT(WB_SEL_ID),
    .ALUOP_OUT(ALUOP_ID),
    .BRANCH_JUMP_OUT(BRANCH_JUMP_ID),
    .IMM_SEL_OUT(IMM_SEL),
    .READ_WRITE_OUT(READ_WRITE_ID)
);

wire [4:0] RD_SAFE =
    (BRANCH_JUMP_ID != `NO) ? 5'd0 :
                               INST_MEM_READDATA[11:7];
id_ex_pipeline_reg pipe1 (
    .IN_INSTRUCTION(RD_SAFE),
    .IN_RS1(INST_MEM_READDATA[19:15]),
    .IN_RS2(INST_MEM_READDATA[24:20]),
    .IN_PC(PC),
    .IN_DATA1(RS1),
    .IN_DATA2(RS2),
    .IN_IMMEDIATE(IMM),
    .IN_DATA1ALUSEL(OP1SEL),
    .IN_DATA2ALUSEL(OP2SEL),
    .IN_ALU_OP(ALUOP_ID),
    .IN_BRANCH_JUMP(BRANCH_JUMP_ID),
    .IN_READ_WRITE(READ_WRITE_ID),
    .IN_WB_SEL(WB_SEL_ID),
    .IN_REG_WRITE_EN(REG_WRITE_EN_ID),
    .CLK(CLK),
    .RESET(RESET),
    .BUSYWAIT(BUSY_WAIT),
    .FLUSH(FLUSH),

    .OUT_INSTRUCTION(RD_EX),
    .OUT_PC(PC_EX),
    .OUT_DATA1(RS1_EX),
    .OUT_DATA2(RS2_EX),
    .OUT_RS1(RS1_ADDR_EX),
    .OUT_RS2(RS2_ADDR_EX),
    .OUT_IMMEDIATE(IMM_EX),
    .OUT_DATA1ALUSEL(OP1SEL_EX),
    .OUT_DATA2ALUSEL(OP2SEL_EX),
    .OUT_ALU_OP(ALUOP_EX),
    .OUT_BRANCH_JUMP(BRANCH_JUMP_EX),
    .OUT_READ_WRITE(READ_WRITE_EX),
    .OUT_WB_SEL(WB_SEL_EX),
    .OUT_REG_WRITE_EN(REG_WRITE_EN_EX)
);

endmodule
