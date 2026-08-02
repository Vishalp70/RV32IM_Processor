`timescale 1ns/1ps
module adder_32bit (
    input  [31:0] IN1,
    output [31:0] OUT
);

    assign OUT = IN1 + 32'd4;

endmodule
