# FPGA-Based AXI Interrupt Generator

## Project Overview

Designed and implemented a custom AXI-Lite interrupt generator using Verilog on the Zybo Z7-10 FPGA development board.

The system integrates programmable logic with the Zynq ARM processor, allowing interrupts to be generated, serviced, and cleared through an embedded C application and an interactive serial terminal.

## Hardware and Software

- Digilent Zybo Z7-10
- Xilinx Vivado 2023.1
- Xilinx Vitis 2023.1
- Verilog HDL
- Embedded C
- AXI4-Lite
- UART communication

## System Features

- Rising-edge event detection
- Level-triggered interrupt generation
- Interrupt enable and disable control
- Software-controlled interrupt clearing
- Generic Interrupt Controller (GIC) integration
- Interrupt counter
- Interactive serial terminal interface

## AXI Register Map

Base Address: `0x43C00000`

Interrupt ID: `61`

| Offset | Register | Description |
|--------|----------|-------------|
| 0x00 | FPGA_REV_REG | FPGA revision |
| 0x04 | INT_EN_REG | Interrupt enable |
| 0x08 | INT_CLR_REG | Interrupt clear |
| 0x0C | INT_STAT_REG | Interrupt status |
| 0x10 | GEN_INT_REG | Generate interrupt |
| 0x14 | SW_RST_REG | Software reset |

## Serial Terminal Controls

| Key | Function |
|-----|----------|
| 1 | Generate interrupt |
| 2 | Enable interrupts |
| 3 | Disable interrupts |
| 4 | Clear interrupt |
| 5 | Display registers and interrupt count |
| 6 | Clear interrupt counter |
| h | Display menu |

## Simulation and Hardware Results

The design was successfully verified through behavioral simulation, AXI-Lite simulation, and physical hardware testing.

| Test | Result |
|------|--------|
| Rising-edge detection | Passed |
| Interrupt generation | Passed |
| Interrupt clearing | Passed |
| Interrupt enable and disable | Passed |
| AXI read and write operations | Passed |
| Software reset | Passed |
| FPGA-to-ARM interrupt communication | Passed |
| Interactive serial terminal | Passed |

The AXI-Lite simulation completed with zero testbench errors. Physical hardware testing confirmed successful interrupt generation, servicing, clearing, and counting.

## Repository Structure

    FPGA-AXI-Interrupt-Generator/
    ├── rtl/
    │   ├── interrupt_generator.v
    │   ├── int_gen_axi_v1_0.v
    │   └── int_gen_axi_v1_0_S00_AXI.v
    ├── testbench/
    │   ├── tb_interrupt_generator.v
    │   └── tb_int_gen_axi_v1_0.v
    ├── software/
    │   └── helloworld.c
    ├── images/
    └── README.md

## Skills Demonstrated

- FPGA and digital logic design
- Verilog HDL
- AXI-Lite peripheral development
- Embedded systems programming
- Interrupt handling
- Hardware and software integration
- Simulation and hardware verification

## Academic Project

ECE 520/L - System-on-Chip Design

Lab 5: Interrupt Generator

## Project Demonstration

### Zynq SoC Block Design

![Block Design](images/block_design.png)

### Interrupt Generator Simulation

![Interrupt Waveform](images/interrupt_waveform.png)

### AXI-Lite Simulation

![AXI Simulation](images/axi_simulation.png)

### Physical Hardware Verification

![Hardware Test](images/hardware_test.png)

### Interactive Serial Terminal

![Interactive Menu](images/interactive_menu.png)
