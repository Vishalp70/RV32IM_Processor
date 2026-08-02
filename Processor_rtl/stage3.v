`timescale 1ns/1ps
`include "encodings.v"

module stage3 (

    input wire [31:0] ALU_OUT_MEM,
    input wire [31:0] RS2_MEM,
    input wire [31:0] IMM_MEM,
    input wire [4:0]  RD_MEM,
    input wire [3:0]  READ_WRITE_MEM,
    input wire [1:0]  WB_SEL_MEM,
    input wire        REG_WRITE_EN_MEM,
    input wire [31:0] PC_MEMWB,

    input wire [31:0] DATA_MEM_READDATA,

    output wire [31:0] DATA_MEM_ADDRESS,
    output wire [31:0] DATA_MEM_WRITEDATA,
    output wire        DATA_MEM_READ,
    output wire        DATA_MEM_WRITE,

    output wire [31:0] WB_DATA,
    output wire [4:0]  RD_WB,
    output wire        REG_WRITE_EN_WB
);

assign DATA_MEM_ADDRESS =
    (DATA_MEM_READ || DATA_MEM_WRITE) ? ALU_OUT_MEM : 32'd0;

assign DATA_MEM_WRITEDATA =
    DATA_MEM_WRITE ? RS2_MEM : 32'd0;

assign DATA_MEM_READ  = (READ_WRITE_MEM == `LB)  ||
                        (READ_WRITE_MEM == `LH)  ||
                        (READ_WRITE_MEM == `LW)  ||
                        (READ_WRITE_MEM == `LBU) ||
                        (READ_WRITE_MEM == `LHU);

assign DATA_MEM_WRITE = (READ_WRITE_MEM == `SB) ||
                        (READ_WRITE_MEM == `SH) ||
                        (READ_WRITE_MEM == `SW);

wire [31:0] PC4_WB;
adder_32bit pc4wb (.IN1(PC_MEMWB), .OUT(PC4_WB));

assign RD_WB = RD_MEM;
assign REG_WRITE_EN_WB = REG_WRITE_EN_MEM;

mux_4x1_32bit wb_mux (
    .IN0(ALU_OUT_MEM),
    .IN1(DATA_MEM_READDATA),
    .IN2(IMM_MEM),
    .IN3(PC4_WB),
    .OUT(WB_DATA),
    .SELECT(WB_SEL_MEM)
);

endmodule
