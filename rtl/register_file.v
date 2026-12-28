`timescale 1ns/1ps

module register_file (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_enable,
    input  wire [1:0] read_address_a,
    input  wire [1:0] read_address_b,
    input  wire [1:0] write_address,
    input  wire [3:0] write_data,
    output wire [3:0] read_data_a,
    output wire [3:0] read_data_b
);
    reg [3:0] registers [0:3];
    integer i;

    assign read_data_a = registers[read_address_a];
    assign read_data_b = registers[read_address_b];

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 4; i = i + 1)
                registers[i] <= 4'b0000;
        end else if (write_enable) begin
            registers[write_address] <= write_data;
        end
    end
endmodule
