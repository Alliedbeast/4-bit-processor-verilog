`timescale 1ns/1ps

module processor #(
    parameter PROGRAM_FILE = "program.hex"
) (
    input  wire       clk,
    input  wire       reset,
    output reg  [3:0] program_counter,
    output reg        halted
);
    wire [11:0] instruction;
    wire [3:0] opcode = instruction[11:8];
    wire [1:0] rd     = instruction[7:6];
    wire [1:0] rs     = instruction[5:4];
    wire [3:0] field  = instruction[3:0];

    wire register_write;
    wire memory_write;
    wire memory_to_register;
    wire use_immediate;
    wire halt_instruction;
    wire [2:0] alu_operation;
    wire [3:0] register_a;
    wire [3:0] register_b;
    wire [3:0] alu_result;
    wire alu_carry;
    wire [3:0] memory_read_data;
    wire [3:0] register_write_data;
    reg zero_flag;

    instruction_memory #(.INIT_FILE(PROGRAM_FILE)) imem (
        .address(program_counter), .instruction(instruction)
    );

    control_unit control (
        .opcode(opcode), .register_write(register_write),
        .memory_write(memory_write), .memory_to_register(memory_to_register),
        .use_immediate(use_immediate), .halt(halt_instruction),
        .alu_operation(alu_operation)
    );

    register_file rf (
        .clk(clk), .reset(reset),
        .write_enable(register_write && !halted && !reset),
        .read_address_a(rd), .read_address_b(rs),
        .write_address(rd), .write_data(register_write_data),
        .read_data_a(register_a), .read_data_b(register_b)
    );

    alu arithmetic_logic_unit (
        .a(register_a), .b(register_b), .operation(alu_operation),
        .result(alu_result), .carry(alu_carry)
    );

    data_memory dmem (
        .clk(clk), .write_enable(memory_write && !halted && !reset),
        .address(field), .write_data(register_a), .read_data(memory_read_data)
    );

    assign register_write_data = use_immediate ? field :
                                 memory_to_register ? memory_read_data :
                                 alu_result;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            program_counter <= 4'b0000;
            halted          <= 1'b0;
            zero_flag       <= 1'b0;
        end else if (!halted) begin
            if (halt_instruction) begin
                halted <= 1'b1;
            end else if (opcode == 4'hA) begin
                program_counter <= field; // JMP
            end else if (opcode == 4'hB && zero_flag) begin
                program_counter <= field; // JZ
            end else begin
                program_counter <= program_counter + 1'b1;
            end

            if (opcode >= 4'h3 && opcode <= 4'h7)
                zero_flag <= (alu_result == 4'b0000);
        end
    end
endmodule
