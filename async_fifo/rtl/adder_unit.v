`timescale 1ns/1ps

module adder_unit #(
    parameter DATA_WIDTH = 16
) (
    input  wire [DATA_WIDTH-1:0] lhs,
    input  wire [DATA_WIDTH-1:0] rhs,
    output wire [DATA_WIDTH-1:0] sum
);
    assign sum = lhs + rhs;
endmodule
