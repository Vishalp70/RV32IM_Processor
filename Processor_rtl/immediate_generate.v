`timescale 1ns/1ps
`include "encodings.v"

module immediate_generate(
    input  [24:0] IN,       // instruction[31:7]
    input  [2:0]  IMM_SEL,  // immediate type select
    output reg [31:0] OUT   // generated immediate
);

    wire [31:0] U_OUT, J_OUT, B_OUT, I_SIGN_OUT, I_UNSIGN_OUT, S_OUT, I_SHIFT_OUT;

    // --------------------------------------------------
    // U-type immediate (LUI, AUIPC)
    // imm = instr[31:12] << 12
    // --------------------------------------------------
    assign U_OUT = {IN[24:5], 12'b0};

    // --------------------------------------------------
    // J-type immediate (JAL)
    // imm[20|10:1|11|19:12] << 1
    // --------------------------------------------------
    assign J_OUT = {
        {11{IN[24]}},     // sign extension
        IN[24],           // imm[20]
        IN[12:5],         // imm[10:1]
        IN[13],           // imm[11]
        IN[23:14],        // imm[19:12]
        1'b0              // LSB = 0
    };

    // --------------------------------------------------
    // B-type immediate (branches)
    // imm[12|10:5|4:1|11] << 1
    // --------------------------------------------------
    assign B_OUT = {
        {19{IN[24]}},     // sign extension
        IN[24],           // imm[12]
        IN[0],            // imm[11]
        IN[23:18],        // imm[10:5]
        IN[4:1],          // imm[4:1]
        1'b0              // LSB = 0
    };

    // --------------------------------------------------
    // I-type signed immediate (ADDI, LW, etc.)
    // imm = sign-extended instr[31:20]
    // --------------------------------------------------
    assign I_SIGN_OUT = {{20{IN[24]}}, IN[24:13]};

    // --------------------------------------------------
    // I-type unsigned immediate (e.g. logical immediates)
    // imm = zero-extended instr[31:20]
    // --------------------------------------------------
    assign I_UNSIGN_OUT = {20'b0, IN[24:13]};

    // --------------------------------------------------
    // S-type immediate (stores)
    // imm[11:5|4:0]
    // --------------------------------------------------
    assign S_OUT = {
        {20{IN[24]}},     // sign extension
        IN[24],           // imm[11]
        IN[23:18],        // imm[10:5]
        IN[4:0]           // imm[4:0]
    };

    // --------------------------------------------------
    // Shift immediate (SLLI, SRLI, SRAI)
    // shamt is always unsigned
    // --------------------------------------------------
    assign I_SHIFT_OUT = {27'b0, IN[17:13]};

    // --------------------------------------------------
    // Output MUX
    // --------------------------------------------------
    always @(*) begin
        OUT = 32'd0;  // default safe value
        case (IMM_SEL)
            `U_TYPE:           OUT = U_OUT;
            `J_TYPE:           OUT = J_OUT;
            `S_TYPE:           OUT = S_OUT;
            `B_TYPE:           OUT = B_OUT;
            `I_SIGNED_TYPE:    OUT = I_SIGN_OUT;
            `I_SHIFT_TYPE:     OUT = I_SHIFT_OUT;
            `I_UNSIGNED_TYPE:  OUT = I_UNSIGN_OUT;
            default:           OUT = 32'd0;
        endcase
    end

endmodule
