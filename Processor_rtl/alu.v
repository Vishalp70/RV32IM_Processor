`timescale 1ns/1ps
`include "encodings.v"

module alu (
    input  [31:0] DATA1,
    input  [31:0] DATA2,
    input  [4:0]  SELECT,
    output reg [31:0] RESULT
);

    wire [4:0] SHAMT = DATA2[4:0];

    wire signed [31:0] S_DATA1 = DATA1;
    wire signed [31:0] S_DATA2 = DATA2;

   // Signed extension
    wire signed [63:0] A_ext = {{32{DATA1[31]}}, DATA1};
    wire signed [63:0] B_ext = {{32{DATA2[31]}}, DATA2};

    // Unsigned extension
    wire [63:0] A_ext_u = {32'b0, DATA1};
    wire [63:0] B_ext_u = {32'b0, DATA2};

    // Products
    wire signed [63:0] PROD_SS = A_ext * B_ext;     // signed × signed

    wire signed [63:0] PROD_SU = $signed(A_ext) * $signed({32'b0, DATA2});
    wire        [63:0] PROD_UU = A_ext_u * B_ext_u; // unsigned × unsigned

    wire [31:0] MUL_LO   = PROD_SS[31:0];
    wire [31:0] MULH_SS  = PROD_SS[63:32];
    wire [31:0] MULH_SU  = PROD_SU[63:32];
    wire [31:0] MULH_UU  = PROD_UU[63:32];

    wire [31:0] apmul_lo;
    wire [31:0] apmul_hi;

    multiplier mult_inst(
        .data1(DATA1),
        .data2(DATA2),

        .product_lo(apmul_lo),
        .product_hi(apmul_hi)
    );

    wire [31:0] quotient_signed;
    wire [31:0] remainder_signed;
    wire [31:0] quotient_unsigned;
    wire [31:0] remainder_unsigned;

    divider div_inst(
        .dividend(DATA1),
        .divisor(DATA2),

        .quotient_signed(quotient_signed),
        .remainder_signed(remainder_signed),
        .quotient_unsigned(quotient_unsigned),
        .remainder_unsigned(remainder_unsigned)
    );

    always @(*) begin
        case (SELECT)

            `ADD:   RESULT = DATA1 + DATA2;
            `SUB:   RESULT = DATA1 - DATA2;

            `SLL:   RESULT = DATA1 << SHAMT;
            `SRL:   RESULT = DATA1 >> SHAMT;
            `SRA:   RESULT = S_DATA1 >>> SHAMT;

            `SLT:   RESULT = (S_DATA1 < S_DATA2) ? 32'd1 : 32'd0;
            `SLTU:  RESULT = (DATA1 < DATA2)     ? 32'd1 : 32'd0;

            `AND:   RESULT = DATA1 & DATA2;
            `OR:    RESULT = DATA1 | DATA2;
            `XOR:   RESULT = DATA1 ^ DATA2;

            `MUL:     RESULT = MUL_LO;
            `MULH:    RESULT = MULH_SS;
            `MULHSU:  RESULT = MULH_SU;
            `MULHU:   RESULT = MULH_UU;

            `DIV:   RESULT = quotient_signed;
            `DIVU:  RESULT = quotient_unsigned;

            `REM:   RESULT = remainder_signed;
            `REMU:  RESULT = remainder_unsigned;

            `ALU_APMUL: RESULT = apmul_lo;
            `ALU_APMULH: RESULT = apmul_hi;

            default: RESULT = 32'd0;
        endcase
    end

endmodule
