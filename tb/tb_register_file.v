`timescale 1ns/1ps

module tb_register_file;

    reg clk, reset, write_enable;
    reg [1:0] read_address_a, read_address_b, write_address;
    reg [3:0] write_data;
    wire [3:0] read_data_a, read_data_b;

    integer passed = 0;
    integer failed = 0;

    register_file uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .read_address_a(read_address_a),
        .read_address_b(read_address_b),
        .write_address(write_address),
        .write_data(write_data),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    always #5 clk = ~clk;

    task check;
        input [3:0] actual, expected;
        input [8*30-1:0] test_name;
        begin
            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end else begin
                $display("FAIL: %0s expected=%h got=%h",
                         test_name, expected, actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        write_enable = 0;
        read_address_a = 0;
        read_address_b = 0;
        write_address = 0;
        write_data = 0;

        #12;
        reset = 0;
        #2;

        read_address_a = 0;
        #1;
        check(read_data_a, 4'h0, "Reset R0");

        write_enable = 1;
        write_address = 0;
        write_data = 4'hA;
        @(posedge clk);
        #1;

        write_address = 1;
        write_data = 4'h5;
        @(posedge clk);
        #1;

        write_address = 2;
        write_data = 4'hC;
        @(posedge clk);
        #1;

        write_address = 3;
        write_data = 4'h3;
        @(posedge clk);
        #1;

        write_enable = 0;
        read_address_a = 0;
        read_address_b = 1;
        #1;
        check(read_data_a, 4'hA, "Read R0");
        check(read_data_b, 4'h5, "Read R1");

        read_address_a = 2;
        read_address_b = 3;
        #1;
        check(read_data_a, 4'hC, "Read R2");
        check(read_data_b, 4'h3, "Read R3");

        $display("-------------------------------");
        $display("REGISTER FILE: %0d PASSED, %0d FAILED",
                 passed, failed);
        $display("-------------------------------");

        if (failed == 0)
            $display("ALL REGISTER FILE TESTS PASSED");
        else
            $display("REGISTER FILE TESTS FAILED");

        $finish;
    end

endmodule
