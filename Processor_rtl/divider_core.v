`timescale 1ns/1ps

// Combinational 32-bit unsigned non-restoring divider.
// Unrolled (one subtractor/adder stage per bit, generate loop) so it
// drops into a single-cycle, fully-combinational ALU just like
// multiplier.v does for multiplication.
//
// Divisor = 0 is NOT special-cased here: with divisor = 0 the recurrence
// never goes negative, so quotient naturally comes out as all 1s and
// remainder naturally comes out as the original dividend. Signed
// divide-by-zero (-1 regardless of dividend sign) still needs to be
// special-cased by the caller, since this core only knows about
// unsigned magnitudes.
module divider_core (
    input  wire [31:0] dividend,
    input  wire [31:0] divisor,

    output wire [31:0] quotient,
    output wire [31:0] remainder
);

    // A[i] : running remainder, 33-bit two's complement (sign + 32 magnitude bits)
    // Q[i] : running quotient / shift register for the not-yet-consumed dividend bits
    wire signed [32:0] A [0:32];
    wire        [31:0] Q [0:32];

    assign A[0] = 33'sd0;
    assign Q[0] = dividend;

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : nr_stage
            // Shift the combined {A,Q} register left by one bit: the MSB
            // of Q slides into the LSB of A, A's old sign bit drops off.
            wire signed [32:0] shifted_A = {A[i][31:0], Q[i][31]};

            // Decide add vs. subtract using the *pre-shift* remainder sign.
            wire prev_neg = A[i][32];

            assign A[i+1] = prev_neg ? (shifted_A + $signed({1'b0, divisor}))
                                      : (shifted_A - $signed({1'b0, divisor}));

            // Quotient bit = 1 if the new remainder is non-negative.
            assign Q[i+1] = {Q[i][30:0], ~A[i+1][32]};
        end
    endgenerate

    // Non-restoring division only ever needs a final correction on the
    // remainder (the quotient bits chosen along the way are already right).
    wire signed [32:0] A_final = A[32][32] ? (A[32] + $signed({1'b0, divisor}))
                                            : A[32];

    assign quotient  = Q[32];
    assign remainder = A_final[31:0];

endmodule
