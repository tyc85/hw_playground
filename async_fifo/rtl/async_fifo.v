`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH = 16,
    parameter ADDR_WIDTH = 4
) (
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,

    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output reg  [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);
    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [ADDR_WIDTH:0] wr_bin;
    reg [ADDR_WIDTH:0] wr_gray;
    reg [ADDR_WIDTH:0] rd_bin;
    reg [ADDR_WIDTH:0] rd_gray;

    reg [ADDR_WIDTH:0] rd_gray_wr_sync_1;
    reg [ADDR_WIDTH:0] rd_gray_wr_sync_2;
    reg [ADDR_WIDTH:0] wr_gray_rd_sync_1;
    reg [ADDR_WIDTH:0] wr_gray_rd_sync_2;

    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] wr_bin_succ;
    wire [ADDR_WIDTH:0] wr_gray_succ;
    wire [ADDR_WIDTH:0] rd_bin_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    wire wr_fire;
    wire rd_fire;
    wire full_next;

    assign wr_fire = wr_en && !full;
    assign rd_fire = rd_en && !empty;

    assign wr_bin_succ  = wr_bin + {{ADDR_WIDTH{1'b0}}, 1'b1};
    assign wr_gray_succ = (wr_bin_succ >> 1) ^ wr_bin_succ;
    assign wr_bin_next  = wr_fire ? wr_bin_succ : wr_bin;
    assign wr_gray_next = wr_fire ? wr_gray_succ : wr_gray;
    assign rd_bin_next  = rd_bin + (rd_fire ? {{ADDR_WIDTH{1'b0}}, 1'b1} : {ADDR_WIDTH+1{1'b0}});
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            rd_gray_wr_sync_1 <= {ADDR_WIDTH+1{1'b0}};
            rd_gray_wr_sync_2 <= {ADDR_WIDTH+1{1'b0}};
        end else begin
            rd_gray_wr_sync_1 <= rd_gray;
            rd_gray_wr_sync_2 <= rd_gray_wr_sync_1;
        end
    end

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            wr_gray_rd_sync_1 <= {ADDR_WIDTH+1{1'b0}};
            wr_gray_rd_sync_2 <= {ADDR_WIDTH+1{1'b0}};
        end else begin
            wr_gray_rd_sync_1 <= wr_gray;
            wr_gray_rd_sync_2 <= wr_gray_rd_sync_1;
        end
    end

    assign full_next = (wr_gray_succ == {~rd_gray_wr_sync_2[ADDR_WIDTH:ADDR_WIDTH-1], rd_gray_wr_sync_2[ADDR_WIDTH-2:0]});
    assign full = full_next;
    assign empty = (rd_gray == wr_gray_rd_sync_2);

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin  <= {ADDR_WIDTH+1{1'b0}};
            wr_gray <= {ADDR_WIDTH+1{1'b0}};
        end else begin
            if (wr_fire) begin
                mem[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;
            end
            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;
        end
    end

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin  <= {ADDR_WIDTH+1{1'b0}};
            rd_gray <= {ADDR_WIDTH+1{1'b0}};
            rd_data <= {DATA_WIDTH{1'b0}};
        end else begin
            if (rd_fire) begin
                rd_data <= mem[rd_bin[ADDR_WIDTH-1:0]];
            end
            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;
        end
    end

endmodule
