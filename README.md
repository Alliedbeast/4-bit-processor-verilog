# 4-bit Processor in Verilog

A small 4-bit processor designed in Verilog HDL and verified with a self-checking simulation testbench. The project is intentionally modular so the datapath, control logic, memories, and processor execution can be studied separately.

## Architecture

- **Word size:** 4 bits
- **Instruction width:** 12 bits
- **Registers:** Four general-purpose 4-bit registers (`R0`–`R3`)
- **Program counter:** 4 bits (up to 16 instruction locations)
- **Instruction memory:** 16 × 12 bits, initialized from `program.hex`
- **Data memory:** 16 × 4 bits
- **Execution:** One instruction per clock cycle (single-cycle control)

### Main modules

| File | Responsibility |
|---|---|
| `rtl/alu.v` | 4-bit arithmetic and logic operations |
| `rtl/register_file.v` | Four registers, two asynchronous read ports and one synchronous write port |
| `rtl/data_memory.v` | 16-word data memory with asynchronous read and synchronous write |
| `rtl/instruction_memory.v` | 16-word instruction ROM loaded from a hex file |
| `rtl/control_unit.v` | Opcode decoding and control-signal generation |
| `rtl/processor.v` | Integrates the datapath and controls instruction execution |
| `tb/tb_processor.v` | Self-checking testbench and VCD waveform generation |

## Instruction format

Each instruction is 12 bits:

```text
 11          8 7       6 5       4 3                   0
+--------------+---------+---------+---------------------+
|    OPCODE    |   RD    |   RS    |   IMMEDIATE / ADDR  |
+--------------+---------+---------+---------------------+
```

For register-register arithmetic and logic, operations are in-place: `RD = RD op RS`. `LDI` loads the low four bits into `RD`; `LOAD` reads data memory at the low-nibble address into `RD`; `STORE` writes `RD` to that address.

| Opcode | Mnemonic | Operation |
|---:|---|---|
| `1` | `LDI` | `RD = immediate` |
| `2` | `MOV` | `RD = RS` |
| `3` | `ADD` | `RD = RD + RS` (4-bit result) |
| `4` | `SUB` | `RD = RD - RS` (4-bit result) |
| `5` | `AND` | `RD = RD AND RS` |
| `6` | `OR` | `RD = RD OR RS` |
| `7` | `XOR` | `RD = RD XOR RS` |
| `8` | `LOAD` | `RD = MEM[address]` |
| `9` | `STORE` | `MEM[address] = RD` |
| `A` | `JMP` | `PC = address` |
| `B` | `JZ` | Jump if the zero flag is set |
| `F` | `HALT` | Stop processor execution |

The zero flag is updated by `ADD`, `SUB`, `AND`, `OR`, and `XOR`. `JZ` checks the most recently updated zero flag. Unassigned opcodes behave as no-operations.

## Run the simulation

The recommended environment is a GitHub Codespace or Linux environment with Icarus Verilog installed.

```bash
sudo apt update
sudo apt install -y iverilog
mkdir -p build
iverilog -g2012 -Wall -o build/processor_sim rtl/*.v tb/tb_processor.v
vvp build/processor_sim
```

A successful run prints a `PASS` message and creates `build/processor.vcd` for waveform inspection. Open the VCD with GTKWave where a graphical display is available:

```bash
gtkwave build/processor.vcd
```

Run the commands from the repository root so `$readmemh` can locate `program.hex`.

## Test program

`program.hex` exercises immediate loads, arithmetic/logic, store, load, a conditional `JZ` branch, move, and halt. The testbench checks the final values of all four registers and data-memory location 1. It also checks that the processor halts within the cycle limit.

## Scope and limitations

This is an educational 4-bit processor model, not a production CPU or a physical chip. The current version uses a compact in-place two-register instruction format, a simple zero flag, and a small fixed memory. The testbench is the acceptance check; the design should not be considered validated until it compiles and passes in the target simulator.

## Repository workflow

Development and testing should happen on `develop`. Merge or promote to `main` only after simulation passes and the implementation has been reviewed.
