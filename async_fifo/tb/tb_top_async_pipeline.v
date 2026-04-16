`timescale 1ns/1ps

module tb_top_async_pipeline;
    localparam IN_WIDTH = 8;

    reg clk_mul;
    reg clk_add;
    reg rst_n;

    wire [2*IN_WIDTH-1:0] add_result;
    wire fifo_full;
    wire fifo_empty;
    wire add_valid;

    top_async_pipeline #(
        .IN_WIDTH(IN_WIDTH),
        .FIFO_ADDR_WIDTH(4)
    ) dut (
        .clk_mul(clk_mul),
        .clk_add(clk_add),
        .rst_n(rst_n),
        .add_result(add_result),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .add_valid(add_valid)
    );

    initial begin
        clk_mul = 1'b0;
        forever #5 clk_mul = ~clk_mul; // 100 MHz
    end

    initial begin
        clk_add = 1'b0;
        forever #7 clk_add = ~clk_add; // ~71.4 MHz
    end

    initial begin
        rst_n = 1'b0;
        #40;
        rst_n = 1'b1;
    end

    initial begin
        $dumpfile("sim/waves.vcd");
        $dumpvars(0, tb_top_async_pipeline);
    end

    integer valid_count;
    initial begin
        valid_count = 0;
        #2000;
        if (valid_count < 10) begin
            $display("ERROR: expected at least 10 valid outputs, got %0d", valid_count);
            $finish;
        end
        $display("PASS: observed %0d valid outputs", valid_count);
        $finish;
    end

    always @(posedge clk_add) begin
        if (add_valid) begin
            valid_count <= valid_count + 1;
            $display("[%0t] add_result=%0d full=%0b empty=%0b", $time, add_result, fifo_full, fifo_empty);
        end
    end

endmodule
