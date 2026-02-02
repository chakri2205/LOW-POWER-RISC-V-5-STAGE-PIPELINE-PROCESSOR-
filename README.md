# LOW-POWER RISC-V 5-STAGE PIPELINED PROCESSOR

This repository contains a low-power Verilog implementation of a 5-stage pipelined RISC-V processor based on the RV32I instruction set architecture.  
The design focuses on reducing dynamic power consumption using RTL-level techniques such as Program Counter gating and pipeline register enable control, while maintaining a standard pipelined datapath.

---

## Processor Overview

- ISA: RISC-V RV32I  
- Pipeline Stages: Instruction Fetch (IF), Instruction Decode (ID), Execute (EX), Memory Access (MEM), Write Back (WB)  
- Data Width: 32-bit  
- HDL: Verilog  
- Target Flow: FPGA implementation using Vivado  

---

## Low-Power Design Techniques

The following low-power techniques are implemented at RTL level:

- Program Counter (PC) gating to prevent unnecessary instruction fetch
- Pipeline register enable control to reduce clock switching
- Control signal suppression during idle or inactive cycles
- Reduced switching activity across instruction fetch and datapath logic

These optimizations primarily target dynamic power, which dominates total on-chip power consumption.

---

## Project Structure

LOW-POWER-RISC-V-5-STAGE-PIPELINE-PROCESSOR-  
├── rtl/  
│   ├── lp_arithmetic_logic_unit.v  
│   ├── lp_control_unit.v  
│   ├── lp_instruction_fetch_unit.v  
│   ├── lp_instruction_memory_unit.v  
│   ├── lp_register_file_unit.v  
│   ├── LP_RISC-V_top.v  
│   └── lp_risc-v_tb.v  
│  
├── reports/  
│   ├── baseline_power_report.txt  
│   └── low_power_power_report.txt  
│  
├── docs/  
│   ├── schematic1.pdf  
│   ├── SIMULATION.png  
│   └── TOP_MODULE_bd.png  
│  
└── README.md  

---

## Power Analysis Methodology

Power analysis was performed using Vivado Power Analysis on the implemented netlist.  
Switching activity was derived from simulation-based and constraint-based estimation.

Two designs were evaluated:
1. Baseline 5-stage pipelined RISC-V processor (without power optimization)
2. Low-power 5-stage pipelined RISC-V processor (with PC gating and pipeline enable control)

---

## Power Comparison Results

### On-Chip Power Comparison

| Metric | Baseline Design | Low-Power Design | Improvement |
|------|---------------|-----------------|-------------|
| Total On-Chip Power | 3.867 W | 3.181 W | 17.7% reduction |
| Dynamic Power | 3.785 W | 3.102 W | 18.0% reduction |
| Signal Power | 2.396 W | 1.823 W | 23.9% reduction |
| Logic Power | 1.375 W | 1.258 W | 8.5% reduction |
| I/O Power | 0.014 W | 0.021 W | — |
| Static Power | 0.082 W | 0.079 W | 3.6% reduction |
| Junction Temperature | 43.5 °C | 40.2 °C | 3.3 °C reduction |

Significant reduction is observed in signal switching power due to Program Counter gating and pipeline register enable control.

---

## Power Reports

Detailed Vivado power reports are available in the `reports` directory:

- baseline_power_report.txt  
- low_power_power_report.txt  

These reports provide a complete breakdown of dynamic, logic, signal, and static power components.

---

## Baseline Design Reference

The baseline (non-optimized) 5-stage pipelined RISC-V processor used for power comparison is available at:

🔗 https://github.com/chakri2205/RISC-V-5-STAGE-PIPELINE-PROCESSOR-

This baseline design does not include low-power techniques such as Program Counter gating or pipeline register enable control and serves as a reference for evaluating power reduction.

---

## Simulation and Verification

- Module-level and top-level simulations were performed  
- Functional correctness verified using a dedicated RISC-V testbench  
- Waveforms and simulation snapshots are provided in the `docs` directory  

---

## Resource Utilization Summary

Low-power optimization was achieved without significant area overhead.

- Slice LUTs: ~449  
- Slice Registers: ~669  
- Modular RTL architecture preserved  

---

## Project Context

This project is developed as part of a BTech Final Year Project with focus on:

- RISC-V processor architecture  
- 5-stage pipelined CPU design  
- RTL-level low-power optimization  
- FPGA-based power analysis  

---

## Future Enhancements

- Hazard-aware clock gating  
- Operand isolation in ALU  
- Fine-grained clock gating techniques  
- RISC-V compliance testing  

---

## License

This project is intended for academic and research purposes.
