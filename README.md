# RV32IM Pipelined Processor with AHB-Lite Interface

A 32-bit RISC-V (**RV32IM**) processor core implemented in Verilog, featuring a pipelined datapath, data forwarding, hazard/branch handling, an M-extension multiplication/division unit, and an **AHB-Lite master interface** for memory transactions.

---

## Features

- **RV32IM ISA Support:** Implements the 32-bit base integer instruction set (`RV32I`) and the standard multiplication/division extension (`M`).
- **Pipelined Architecture:** Multi-stage pipeline organized into dedicated stages (`stage1`, `stage2`, `stage3`) with inter-stage pipeline registers (`id_ex_pipeline_reg`, `ex_mem_pipeline_reg`).
- **Data Forwarding:** Includes a dedicated forwarding unit (`forwarding_unit.v`) to resolve data hazards and minimize pipeline stalls.
- **Branch & Jump Detection:** Dedicated control flow unit (`bj_detect.v`) for handling branches and jumps.
- **M-Extension Arithmetic:** Integrated hardware multiplier (`multiplier.v`) and divider (`divider.v`, `divider_core.v`).
- **AHB Master Interface:** Built-in bus interface (`RV32IM_AHB_MASTER.v`) for connecting the processor core to AHB-compatible memory or peripherals.
- **Immediate Generation & Control:** Full instruction decoding (`encodings.v`, `control_unit.v`) and immediate generation (`immediate_generate.v`)[cite: 1].

---

## Repository Structure

```text
.
├── Processor_rtl/
│   ├── RV32IM_top_module.v      # Top-level processor integration
│   ├── RV32IM_AHB_MASTER.v      # AHB master bus interface
│   ├── stage1.v                 # Pipeline stage 1
│   ├── stage2.v                 # Pipeline stage 2
│   ├── stage3.v                 # Pipeline stage 3
│   ├── id_ex_pipeline_reg.v     # ID/EX pipeline register
│   ├── ex_mem_pipeline_reg.v    # EX/MEM pipeline register
│   ├── control_unit.v           # Main control unit
│   ├── encodings.v              # RV32IM opcode/instruction encodings
│   ├── forwarding_unit.v        # Data forwarding logic
│   ├── bj_detect.v              # Branch and jump detection
│   ├── alu.v                    # 32-bit Arithmetic Logic Unit
│   ├── adder_32bit.v            # 32-bit adder
│   ├── multiplier.v             # Hardware multiplier (M-extension)
│   ├── divider.v                # Hardware divider wrapper (M-extension)
│   ├── divider_core.v           # Divider core logic
│   ├── immediate_generate.v     # Immediate value generator
│   ├── reg_file.v               # 32x32-bit register file
│   ├── register_32bit.v         # 32-bit register module
│   ├── mux_2x1_32bit.v          # 2-to-1 32-bit multiplexer
│   └── mux_4x1_32bit.v          # 4-to-1 32-bit multiplexer
├── results/                     # Simulation waveforms and output screenshots
└── README.md
