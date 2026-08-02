`timescale 1ns/1ps
module register_32bit (
    input  [31:0] IN,
    output reg [31:0] OUT,
    input         RESET,
    input         CLK,
    input         BUSYWAIT
);

    always @(posedge CLK) begin
        if (RESET)
            OUT <= 32'h1FFF_FFFC;   // Jump to SRAM
        else if (!BUSYWAIT)
            OUT <= IN;
    end

endmodule
