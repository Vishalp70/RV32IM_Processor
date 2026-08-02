`timescale 1ns/1ps
`include "encodings.v"

module bj_detect (
    input  [2:0]  BRANCH_JUMP,
    input  [31:0] DATA1,
    input  [31:0] DATA2,
    output        PC_SEL_OUT
);

    // Comparator outputs
    wire eq;
    wire sign_lt;
    wire unsign_lt;

    assign eq        = (DATA1 == DATA2);
    assign sign_lt   = ($signed(DATA1) < $signed(DATA2));
    assign unsign_lt = (DATA1 < DATA2);

    // Individual branch conditions
    wire beq, bne, jmp, blt, bge, bltu, bgeu;

    assign beq  = (BRANCH_JUMP == `BEQ)  &  eq;
    assign bne  = (BRANCH_JUMP == `BNE)  & ~eq;
    assign jmp  = (BRANCH_JUMP == `J);              // always take jump

    assign blt  = (BRANCH_JUMP == `BLT)  &  sign_lt;
    assign bge  = (BRANCH_JUMP == `BGE)  & ~sign_lt;

    assign bltu = (BRANCH_JUMP == `BLTU) &  unsign_lt;
    assign bgeu = (BRANCH_JUMP == `BGEU) & ~unsign_lt;

    // Final PC select
    assign PC_SEL_OUT = beq | bne | jmp | blt | bge | bltu | bgeu;

endmodule
