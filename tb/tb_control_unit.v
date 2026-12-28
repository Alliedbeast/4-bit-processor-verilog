`timescale 1ns/1ps

module tb_control_unit;

    reg [3:0] opcode;

    wire register_write;
    wire memory_write;
    wire memory_to_register;
    wire use_immediate;
    wire halt;
    wire [2:0] alu_operation;

    integer passed = 0;
    integer failed = 0;

    control_unit uut (
        .opcode(opcode),
        .register_write(register_write),
        .memory_write(memory_write),
        .memory_to_register(memory_to_register),
        .use_immediate(use_immediate),
        .halt(halt),
        .alu_operation(alu_operation)
    );

    task check;
        input [3:0] op;
        input expected_rw;
        input expected_mw;
        input expected_mtr;
        input expected_imm;
        input expected_halt;
        input [2:0] expected_alu;
        input [80*8-1:0] test_name;

        begin
            opcode = op;
            #1;

            if (
                register_write === expected_rw &&
                memory_write === expected_mw &&
                memory_to_register === expected_mtr &&
                use_immediate === expected_imm &&
                halt === expected_halt &&
                alu_operation === expected_alu
            ) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                $display("  Actual: RW=%b MW=%b MTR=%b IMM=%b HALT=%b ALU=%b",
                    register_write, memory_write, memory_to_register,
                    use_immediate, halt, alu_operation);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        check(4'h0, 0,0,0,0,0,3'b000, "NOP");
        check(4'h1, 1,0,0,1,0,3'b000, "LDI");
        check(4'h2, 1,0,0,0,0,3'b110, "MOV");
        check(4'h3, 1,0,0,0,0,3'b000, "ADD");
        check(4'h4, 1,0,0,0,0,3'b001, "SUB");
        check(4'h5, 1,0,0,0,0,3'b010, "AND");
        check(4'h6, 1,0,0,0,0,3'b011, "OR");
        check(4'h7, 1,0,0,0,0,3'b100, "XOR");
        check(4'h8, 1,0,1,0,0,3'b000, "LOAD");
        check(4'h9, 0,1,0,0,0,3'b000, "STORE");
        check(4'hA, 0,0,0,0,0,3'b000, "JMP");
        check(4'hB, 0,0,0,0,0,3'b000, "JZ");
        check(4'hF, 0,0,0,0,1,3'b000, "HALT");
        check(4'hC, 0,0,0,0,0,3'b000, "Undefined opcode C");
        check(4'hD, 0,0,0,0,0,3'b000, "Undefined opcode D");
        check(4'hE, 0,0,0,0,0,3'b000, "Undefined opcode E");

        $display("--------------------------------");
        $display("CONTROL UNIT: %0d PASSED, %0d FAILED",
                 passed, failed);

        if (failed == 0)
            $display("ALL CONTROL UNIT TESTS PASSED");
        else
            $display("CONTROL UNIT TESTS FAILED");

        $finish;
    end

endmodule
