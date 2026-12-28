`timescale 1ns/1ps

module tb_alu;

    reg [3:0] a, b;
    reg [2:0] operation;
    wire [3:0] result;
    wire carry;

    integer passed = 0;
    integer failed = 0;

    alu uut (
        .a(a),
        .b(b),
        .operation(operation),
        .result(result),
        .carry(carry)
    );

    task check;
        input [2:0] op;
        input [3:0] x, y, expected;
        input expected_carry;
        begin
            operation = op;
            a = x;
            b = y;
            #10;

            if (result === expected && carry === expected_carry) begin
                $display("PASS: operation=%b result=%h carry=%b",
                         op, result, carry);
                passed = passed + 1;
            end else begin
                $display("FAIL: operation=%b expected=%h/%b got=%h/%b",
                         op, expected, expected_carry, result, carry);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        check(3'b000, 4'h9, 4'h7, 4'h0, 1'b1);
        check(3'b001, 4'h3, 4'h5, 4'hE, 1'b1);
        check(3'b010, 4'hC, 4'hA, 4'h8, 1'b0);
        check(3'b011, 4'hC, 4'hA, 4'hE, 1'b0);
        check(3'b100, 4'hC, 4'hA, 4'h6, 1'b0);
        check(3'b101, 4'hC, 4'h0, 4'h3, 1'b0);
        check(3'b110, 4'hC, 4'h5, 4'h5, 1'b0);
        check(3'b111, 4'hC, 4'h5, 4'h0, 1'b0);

        $display("--------------------------------");
        $display("ALU TESTS: %0d PASSED, %0d FAILED",
                 passed, failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL ALU TESTS PASSED");
        else
            $display("ALU TESTS FAILED");

        $finish;
    end

endmodule
