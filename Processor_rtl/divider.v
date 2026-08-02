`timescale 1ns/1ps

// RISC-V-compliant division unit built on the non-restoring divider_core.
// Provides signed and unsigned quotient/remainder in one shot so the ALU
// can select whichever one the current instruction (DIV/DIVU/REM/REMU)
// needs.
module divider (
    input  wire [31:0] dividend,
    input  wire [31:0] divisor,

    output wire [31:0] quotient_signed,
    output wire [31:0] remainder_signed,
    output wire [31:0] quotient_unsigned,
    output wire [31:0] remainder_unsigned
);

    wire div_by_zero = (divisor == 32'd0);

    // ---------------- Unsigned path (DIVU / REMU) ----------------
    wire [31:0] q_u, r_u;

    divider_core core_unsigned (
        .dividend(dividend),
        .divisor(divisor),
        .quotient(q_u),
        .remainder(r_u)
    );

    // The core already returns all-1s / dividend on divide-by-zero, but
    // keep it explicit here to match the RISC-V spec directly.
    assign quotient_unsigned  = div_by_zero ? 32'hFFFF_FFFF : q_u;
    assign remainder_unsigned = div_by_zero ? dividend      : r_u;

    // ---------------- Signed path (DIV / REM) ----------------
    wire dividend_neg = dividend[31];
    wire divisor_neg  = divisor[31];

    wire [31:0] dividend_mag = dividend_neg ? (~dividend + 32'd1) : dividend;
    wire [31:0] divisor_mag  = divisor_neg  ? (~divisor  + 32'd1) : divisor;

    wire [31:0] q_mag, r_mag;

    divider_core core_signed (
        .dividend(dividend_mag),
        .divisor(divisor_mag),
        .quotient(q_mag),
        .remainder(r_mag)
    );

    wire quotient_neg = dividend_neg ^ divisor_neg;

    wire [31:0] q_s = quotient_neg ? (~q_mag + 32'd1) : q_mag;
    wire [31:0] r_s = dividend_neg ? (~r_mag + 32'd1) : r_mag;
    // Note: overflow (INT_MIN / -1) needs no special case: |INT_MIN| =
    // 32'h8000_0000 is its own negative, so q_s comes out to INT_MIN and
    // r_s comes out to 0 automatically.

    assign quotient_signed  = div_by_zero ? 32'hFFFF_FFFF : q_s;
    assign remainder_signed = div_by_zero ? dividend      : r_s;

endmodule
