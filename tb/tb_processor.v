`timescale 1ns/1ps

module tb_processor;
    reg clk = 1'b0;
    reg reset = 1'b1;
    wire [3:0] program_counter;
    wire halted;
    integer cycles;

    processor #(.PROGRAM_FILE("program.hex")) dut (
        .clk(clk), .reset(reset),
        .program_counter(program_counter), .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/processor.vcd");
        $dumpvars(0, tb_processor);

        #12 reset = 1'b0;
        cycles = 0;
        while (!halted && cycles < 40) begin
            @(posedge clk);
            cycles = cycles + 1;
        end
        #1;

        if (!halted)
            $fatal(1, "FAIL: processor did not halt within 40 cycles");
        if (dut.rf.registers[0] !== 4'd0)
            $fatal(1, "FAIL: R0 expected 0, got %0d", dut.rf.registers[0]);
        if (dut.rf.registers[1] !== 4'd3)
            $fatal(1, "FAIL: R1 expected 3, got %0d", dut.rf.registers[1]);
        if (dut.rf.registers[2] !== 4'd3)
            $fatal(1, "FAIL: R2 expected 3, got %0d", dut.rf.registers[2]);
        if (dut.rf.registers[3] !== 4'd3)
            $fatal(1, "FAIL: R3 expected 3, got %0d", dut.rf.registers[3]);
        if (dut.dmem.memory[1] !== 4'd3)
            $fatal(1, "FAIL: memory[1] expected 3, got %0d", dut.dmem.memory[1]);

        $display("PASS: processor halted and all register/memory checks passed in %0d cycles", cycles);
        $display("R0=%0d R1=%0d R2=%0d R3=%0d MEM[1]=%0d",
                 dut.rf.registers[0], dut.rf.registers[1],
                 dut.rf.registers[2], dut.rf.registers[3], dut.dmem.memory[1]);
        $finish;
    end
endmodule
