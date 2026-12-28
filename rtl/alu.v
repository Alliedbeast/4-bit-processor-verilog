`timescale 1ns/1ps

module alu (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [2:0] operation,
    output reg  [3:0] result,
    output reg        carry
);
    always @* begin
        result = 4'b0000;
        carry  = 1'b0;

        case (operation)
            3'b000: {carry, result} = {1'b0, a} + {1'b0, b}; // ADD
            3'b001: {carry, result} = {1'b0, a} - {1'b0, b}; // SUB; carry=borrow
            3'b010: result = a & b;
            3'b011: result = a | b;
            3'b100: result = a ^ b;
            3'b101: result = ~a;
            3'b110: result = b; // pass register B (MOV)
            default: result = 4'b0000;
        endcase
    end
endmodule
