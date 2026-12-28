`timescale 1ns/1ps

module instruction_memory #(
    parameter INIT_FILE = "program.hex"
) (
    input  wire [3:0]  address,
    output wire [11:0] instruction
);
    reg [11:0] memory [0:15];
    integer i;

    initial begin
        for (i = 0; i < 16; i = i + 1)
            memory[i] = 12'hF00; // HALT in unused locations
        $readmemh(INIT_FILE, memory);
    end

    assign instruction = memory[address];
endmodule
