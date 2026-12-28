`timescale 1ns/1ps

module tb_data_memory;

    reg clk;
    reg write_enable;
    reg [3:0] address;
    reg [3:0] write_data;
    wire [3:0] read_data;

    integer passed = 0;
    integer failed = 0;
    integer i;

    data_memory uut (
        .clk(clk),
        .write_enable(write_enable),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task check;
        input [3:0] expected;
        input [160*8-1:0] test_name;
        begin
            #1;
            if (read_data === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end else begin
                $display("FAIL: %0s | Expected=%h Got=%h",
                         test_name, expected, read_data);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        write_enable = 0;
        address = 0;
        write_data = 0;

        // Check initial memory contents
        for (i = 0; i < 16; i = i + 1) begin
            address = i;
            check(4'h0, "Initial memory is zero");
        end

        // Write and read address 1
        @(negedge clk);
        address = 4'h1;
        write_data = 4'hA;
        write_enable = 1;
        @(posedge clk);
        #1;
        write_enable = 0;
        check(4'hA, "Write and read address 1");

        // Write and read address 5
        @(negedge clk);
        address = 4'h5;
        write_data = 4'h7;
        write_enable = 1;
        @(posedge clk);
        #1;
        write_enable = 0;
        check(4'h7, "Write and read address 5");

        // Confirm address 1 retained its value
        address = 4'h1;
        check(4'hA, "Address 1 retains its value");

        // Check that writing is disabled
        @(negedge clk);
        address = 4'h1;
        write_data = 4'h3;
        write_enable = 0;
        @(posedge clk);
        #1;
        check(4'hA, "No write when write_enable is disabled");

        $display("--------------------------------");
        $display("DATA MEMORY: %0d PASSED, %0d FAILED",
                 passed, failed);

        if (failed == 0)
            $display("ALL DATA MEMORY TESTS PASSED");
        else
            $display("DATA MEMORY TESTS FAILED");

        $finish;
    end

endmodule
