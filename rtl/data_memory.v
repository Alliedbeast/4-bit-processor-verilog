`timescale 1ns/1ps

module data_memory (
    input  wire       clk,
    input  wire       write_enable,
    input  wire [3:0] address,
    input  wire [3:0] write_data,
    output wire [3:0] read_data
);
    reg [3:0] memory [0:15];
    integer i;

    initial begin
        for (i = 0; i < 16; i = i + 1)
            memory[i] = 4'b0000;
    end

    assign read_data = memory[address];

    always @(posedge clk) begin
        if (write_enable)
            memory[address] <= write_data;
    end
endmodule
