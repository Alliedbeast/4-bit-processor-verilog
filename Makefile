SIM ?= iverilog
RUN ?= vvp

.PHONY: test clean

test:
	mkdir -p build
	@echo "========== ALU TEST =========="
	$(SIM) -g2012 -Wall -o build/alu_test rtl/alu.v tb/tb_alu.v
	$(RUN) build/alu_test
	@echo "========== REGISTER FILE TEST =========="
	$(SIM) -g2012 -Wall -o build/register_file_test rtl/register_file.v tb/tb_register_file.v
	$(RUN) build/register_file_test
	@echo "========== DATA MEMORY TEST =========="
	$(SIM) -g2012 -Wall -o build/data_memory_test rtl/data_memory.v tb/tb_data_memory.v
	$(RUN) build/data_memory_test
	@echo "========== CONTROL UNIT TEST =========="
	$(SIM) -g2012 -Wall -o build/control_unit_test rtl/control_unit.v tb/tb_control_unit.v
	$(RUN) build/control_unit_test
	@echo "========== INSTRUCTION MEMORY TEST =========="
	$(SIM) -g2012 -Wall -o build/instruction_memory_test rtl/instruction_memory.v tb/tb_instruction_memory.v
	$(RUN) build/instruction_memory_test
	@echo "========== PROCESSOR INTEGRATION TEST =========="
	$(SIM) -g2012 -Wall -o build/processor_sim rtl/*.v tb/tb_processor.v
	$(RUN) build/processor_sim

clean:
	rm -rf build
