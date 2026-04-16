`timescale 1ns/1ps

module top_async_pipeline #(
    parameter IN_WIDTH = 8,
    parameter FIFO_ADDR_WIDTH = 4
) (
    input  wire                     clk_mul,
    input  wire                     clk_add,
    input  wire                     rst_n,
    output wire [2*IN_WIDTH-1:0]    add_result,
    output wire                     fifo_full,
    output wire                     fifo_empty,
    output wire                     add_valid
);
    localparam DATA_WIDTH = 2 * IN_WIDTH;

    reg [IN_WIDTH-1:0] mul_a;
    reg [IN_WIDTH-1:0] mul_b;

    wire [DATA_WIDTH-1:0] product;
    wire [DATA_WIDTH-1:0] fifo_rd_data;

    reg                   wr_en;
    reg                   rd_en;
    reg [DATA_WIDTH-1:0]  add_const;
    reg [DATA_WIDTH-1:0]  add_lhs_reg;
    reg                   add_valid_reg;

    multiply_unit #(
        .IN_WIDTH(IN_WIDTH)
    ) u_multiply_unit (
        .a(mul_a),
        .b(mul_b),
        .y(product)
    );

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(FIFO_ADDR_WIDTH)
    ) u_async_fifo (
        .wr_clk(clk_mul),
        .wr_rst_n(rst_n),
        .wr_en(wr_en),
        .wr_data(product),
        .full(fifo_full),
        .rd_clk(clk_add),
        .rd_rst_n(rst_n),
        .rd_en(rd_en),
        .rd_data(fifo_rd_data),
        .empty(fifo_empty)
    );

    adder_unit #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_adder_unit (
        .lhs(add_lhs_reg),
        .rhs(add_const),
        .sum(add_result)
    );

    assign add_valid = add_valid_reg;

    always @(posedge clk_mul or negedge rst_n) begin
        if (!rst_n) begin
            mul_a <= 8'd1;
            mul_b <= 8'd3;
            wr_en <= 1'b0;
        end else begin
            wr_en <= !fifo_full;
            if (!fifo_full) begin
                mul_a <= mul_a + 8'd1;
                mul_b <= mul_b + 8'd2;
            end
        end
    end

    always @(posedge clk_add or negedge rst_n) begin
        if (!rst_n) begin
            rd_en        <= 1'b0;
            add_const    <= 16'd7;
            add_lhs_reg  <= {DATA_WIDTH{1'b0}};
            add_valid_reg <= 1'b0;
        end else begin
            rd_en <= !fifo_empty;
            if (!fifo_empty) begin
                add_lhs_reg <= fifo_rd_data;
                add_valid_reg <= 1'b1;
            end else begin
                add_valid_reg <= 1'b0;
            end
        end
    end

endmodule
