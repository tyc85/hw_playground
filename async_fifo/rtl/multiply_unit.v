`timescale 1ns/1ps

module multiply_unit #(
    parameter IN_WIDTH = 8
) (
    input  wire [IN_WIDTH-1:0] a,
    input  wire [IN_WIDTH-1:0] b,
    output wire [(2*IN_WIDTH)-1:0] y
);
    assign y = a * b;
endmodule
