`timescale 1ns/1ps

module tb_instruction_memory;

    reg [3:0] address;
    wire [11:0] instruction;

    integer passed = 0;
    integer failed = 0;
    integer i;

    reg [11:0] expected [0:15];

    instruction_memory #(
        .INIT_FILE("program.hex")
    ) uut (
        .address(address),
        .instruction(instruction)
    );

    task check;
        input [3:0] addr;
        input [11:0] expected_value;
        begin
            address = addr;
            #1;

            if (instruction === expected_value) begin
                $display("PASS: Address %0d = %03h", addr, instruction);
                passed = passed + 1;
            end else begin
                $display("FAIL: Address %0d | Expected=%03h Got=%03h",
                         addr, expected_value, instruction);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        expected[0]  = 12'h105;
        expected[1]  = 12'h143;
        expected[2]  = 12'h310;
        expected[3]  = 12'h410;
        expected[4]  = 12'h510;
        expected[5]  = 12'h610;
        expected[6]  = 12'h901;
        expected[7]  = 12'h8C1;
        expected[8]  = 12'h710;
        expected[9]  = 12'hB0B;
        expected[10] = 12'h189;
        expected[11] = 12'h2B0;
        expected[12] = 12'hF00;
        expected[13] = 12'hF00;
        expected[14] = 12'hF00;
        expected[15] = 12'hF00;

        for (i = 0; i < 16; i = i + 1)
            check(i[3:0], expected[i]);

        $display("--------------------------------");
        $display("INSTRUCTION MEMORY: %0d PASSED, %0d FAILED",
                 passed, failed);

        if (failed == 0)
            $display("ALL INSTRUCTION MEMORY TESTS PASSED");
        else
            $display("INSTRUCTION MEMORY TESTS FAILED");

        $finish;
    end

endmodule
