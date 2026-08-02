`timescale 1ns/1ps
module forwarding_unit (
    input  [4:0] RS1_ADDR_EX,
    input  [4:0] RS2_ADDR_EX,

    input  [4:0] RD_EX,
    input        REG_WRITE_EN_EX,

    input  [4:0] RD_WB,
    input        REG_WRITE_EN_WB,

    output wire forwardA_EX,
    output wire forwardB_EX,
    output wire forwardA_WB,
    output wire forwardB_WB
);

// EX → EX forwarding
assign forwardA_EX =
    REG_WRITE_EN_EX &&
    (RD_EX != 5'd0) &&
    (RD_EX == RS1_ADDR_EX);

assign forwardB_EX =
    REG_WRITE_EN_EX &&
    (RD_EX != 5'd0) &&
    (RD_EX == RS2_ADDR_EX);

// WB → EX forwarding
assign forwardA_WB =
    REG_WRITE_EN_WB &&
    (RD_WB != 5'd0) &&
    (RD_WB == RS1_ADDR_EX);

assign forwardB_WB =
    REG_WRITE_EN_WB &&
    (RD_WB != 5'd0) &&
    (RD_WB == RS2_ADDR_EX);

endmodule
