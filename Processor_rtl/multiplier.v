`timescale 1ns/1ps

module multiplier (
    input  wire [31:0] data1,
    input  wire [31:0] data2,

    output wire [31:0] product_lo,
    output wire [31:0] product_hi
);

wire [63:0] product;

assign product = data1 * data2;

assign product_lo = product[31:0];
assign product_hi = product[63:32];

endmodule
