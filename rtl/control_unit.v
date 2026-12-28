`timescale 1ns/1ps

module control_unit (
    input  wire [3:0] opcode,
    output reg        register_write,
    output reg        memory_write,
    output reg        memory_to_register,
    output reg        use_immediate,
    output reg        halt,
    output reg [2:0]  alu_operation
);
    always @* begin
        register_write     = 1'b0;
        memory_write       = 1'b0;
        memory_to_register = 1'b0;
        use_immediate      = 1'b0;
        halt               = 1'b0;
        alu_operation      = 3'b000;

        case (opcode)
            4'h1: begin register_write = 1'b1; use_immediate = 1'b1; end // LDI
            4'h2: begin register_write = 1'b1; alu_operation = 3'b110; end // MOV
            4'h3: begin register_write = 1'b1; alu_operation = 3'b000; end // ADD
            4'h4: begin register_write = 1'b1; alu_operation = 3'b001; end // SUB
            4'h5: begin register_write = 1'b1; alu_operation = 3'b010; end // AND
            4'h6: begin register_write = 1'b1; alu_operation = 3'b011; end // OR
            4'h7: begin register_write = 1'b1; alu_operation = 3'b100; end // XOR
            4'h8: begin register_write = 1'b1; memory_to_register = 1'b1; end // LOAD
            4'h9: begin memory_write = 1'b1; end // STORE
            4'hA: begin end // JMP, handled in processor
            4'hB: begin end // JZ, handled in processor
            4'hF: begin halt = 1'b1; end // HALT
            default: begin end // NOP / undefined opcode
        endcase
    end
endmodule
