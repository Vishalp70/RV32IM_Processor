`timescale 1ns/1ps
module reg_file (
    input  [31:0] WRITE_DATA,
    output [31:0] DATA1,
    output [31:0] DATA2,
    input  [4:0]  WRITE_ADDRESS,
    input  [4:0]  DATA1_ADDRESS,
    input  [4:0]  DATA2_ADDRESS,
    input         WRITE_ENABLE,
    input         CLK,
    input         RESET
);

    reg [31:0] REGISTER[0:31];
    integer i;

    /* async read with write-through */
    assign DATA1 =
        (DATA1_ADDRESS == 0) ? 32'd0 :
        (WRITE_ENABLE && (WRITE_ADDRESS == DATA1_ADDRESS)) ? WRITE_DATA :
        REGISTER[DATA1_ADDRESS];

    assign DATA2 =
        (DATA2_ADDRESS == 0) ? 32'd0 :
        (WRITE_ENABLE && (WRITE_ADDRESS == DATA2_ADDRESS)) ? WRITE_DATA :
        REGISTER[DATA2_ADDRESS];

    /* sync write */
    always @(posedge CLK) begin
        if (RESET) begin
            for (i = 0; i < 32; i = i + 1)
                REGISTER[i] <= 32'd0;
        end
        else if (WRITE_ENABLE && (WRITE_ADDRESS != 0)) begin
            REGISTER[WRITE_ADDRESS] <= WRITE_DATA;
        end
    end

endmodule
