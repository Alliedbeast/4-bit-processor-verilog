# Architecture Notes

The processor is a 4-bit, single-cycle educational CPU. The instruction memory presents the instruction addressed by the program counter. The control unit decodes its opcode. The register file provides the selected register operands, the ALU performs arithmetic or logic, and the write-back selection chooses an immediate, memory value, or ALU result. Data-memory writes occur on the active clock edge.

The register-register instruction encoding is intentionally in-place because the 12-bit instruction has room for two 2-bit register selectors and a 4-bit immediate/address field: `RD = RD op RS`.

```mermaid
flowchart TD
    PC[Program Counter] --> IM[Instruction Memory]
    IM --> CU[Control Unit]
    IM --> RF[Register File]
    RF --> ALU[4-bit ALU]
    RF --> DM[Data Memory]
    ALU --> WB[Write-back Selection]
    DM --> WB
    CU --> WB
    WB --> RF
    CU --> PC
```
