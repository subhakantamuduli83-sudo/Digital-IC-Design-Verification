# Digital IC Design & Verification Portfolio (VLSI)

A collection of **8 Digital IC Design & Verification projects** implemented in **synthesizable IEEE 1364-2005 Verilog HDL** with self-checking testbenches, GTKWave waveform dump support (`$dumpfile` / `$dumpvars`), and simulation runners.

---

## 🛠 Toolchain & Tools Used
* **Editor**: Visual Studio Code (VS Code) with Verilog HDL / SystemVerilog extensions.
* **Simulator**: Icarus Verilog (`iverilog`, `vvp`).
* **Waveform Viewer**: GTKWave (`gtkwave`).
* **Automation**: Python (`run_simulations.py`).

---

## 📁 Repository Directory Structure

```
Digital IC Design & Verification/
│
├── 01_8bit_alu/                # Project 1: 8-Bit Arithmetic Logic Unit
│   ├── alu_8bit.v
│   └── tb_alu_8bit.v
│
├── 02_uart/                    # Project 2: UART Controller (TX, RX, Baud Gen)
│   ├── baud_gen.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   ├── uart_top.v
│   └── tb_uart_top.v
│
├── 03_spi/                     # Project 3: SPI Master & Slave Controller
│   ├── spi_master.v
│   ├── spi_slave.v
│   ├── spi_top.v
│   └── tb_spi_top.v
│
├── 04_i2c/                     # Project 4: I2C Master & EEPROM Slave Model
│   ├── i2c_master.v
│   ├── i2c_slave_model.v
│   └── tb_i2c_master.v
│
├── 05_fifo/                    # Project 5: Asynchronous Dual-Clock & Sync FIFO
│   ├── fifo_sync.v
│   ├── fifo_async.v
│   └── tb_fifo_async.v
│
├── 06_traffic_light/           # Project 6: Traffic Light Controller (FSM)
│   ├── traffic_light_controller.v
│   └── tb_traffic_light_controller.v
│
├── 07_vending_machine/         # Project 7: Vending Machine Controller (FSM)
│   ├── vending_machine.v
│   └── tb_vending_machine.v
│
├── 08_riscv_cpu/               # Project 8: Basic RISC-V CPU (RV32I Core)
│   ├── alu.v
│   ├── reg_file.v
│   ├── imm_gen.v
│   ├── control_unit.v
│   ├── instr_mem.v
│   ├── data_mem.v
│   ├── riscv_top.v
│   └── tb_riscv_top.v
│
├── run_simulations.py           # Automated simulation runner script
└── README.md                    # Project Hub & Architectural Documentation
```

---

## ⚡ How Each Project Works (Architectural Breakdown)

### 1. 8-Bit Arithmetic Logic Unit (ALU)
* **Location**: `01_8bit_alu/`
* **How it works**:
  - The ALU processes two 8-bit operands (`A` and `B`) based on a 4-bit selection code (`ALU_Sel`).
  - Supports 11 arithmetic and logical operations: `ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOT`, `SLL` (Shift Left Logic), `SRL` (Shift Right Logic), `SLT` (Set Less Than), `ROL` (Rotate Left), and `ROR` (Rotate Right).
  - Computes 4 status flags:
    - **Zero Flag (`Z`)**: Set to `1` when `ALU_Out == 0`.
    - **Carry Flag (`C`)**: Stores the MSB carry out or borrow bit for 8-bit addition/subtraction.
    - **Overflow Flag (`V`)**: Detects 2's complement signed overflow (`(A[7] == B[7]) && (ALU_Out[7] != A[7])`).
    - **Negative Flag (`N`)**: Set to `1` if the MSB `ALU_Out[7]` is `1`.

---

### 2. UART Controller (Universal Asynchronous Receiver-Transmitter)
* **Location**: `02_uart/`
* **How it works**:
  - **Baud Rate Generator (`baud_gen.v`)**: Divides system clock (e.g., 50MHz) into baud ticks (`tick_tx` for 1x baud rate, `tick_rx` for 16x oversampling baud rate).
  - **Transmitter FSM (`uart_tx.v`)**: Converts 8-bit parallel data into an 8N1 serial frame (1 Start bit LOW, 8 Data bits LSB-first, 1 Stop bit HIGH).
  - **Receiver FSM (`uart_rx.v`)**: Uses 16x oversampling to detect the falling edge of the Start bit, samples data bits accurately in the middle of each bit period (at sample count 7/15), and checks for framing errors.
  - **Loopback Verification**: `tb_uart_top.v` feeds `tx_serial` directly into `rx_serial` to verify packet transmission and receiver framing logic.

---

### 3. SPI Master & Slave Controller (Serial Peripheral Interface)
* **Location**: `03_spi/`
* **How it works**:
  - Full-duplex synchronous serial bus interface supporting **Mode 0, 1, 2, and 3** via configurable parameters `CPOL` (Clock Polarity) and `CPHA` (Clock Phase).
  - **Master (`spi_master.v`)**: Generates serial clock `SCLK`, active-low Chip Select `CS_N`, drives data out on `MOSI`, and samples incoming data on `MISO`.
  - **Slave (`spi_slave.v`)**: Synchronizes to `SCLK` and `CS_N`, shifting out its internal data on `MISO` while reading incoming bits on `MOSI`.
  - **Verification**: `tb_spi_top.v` runs full-duplex transfers where Master sends `0xA5` while Slave sends `0x3C` simultaneously.

---

### 4. I2C Master Controller (Inter-Integrated Circuit)
* **Location**: `04_i2c/`
* **How it works**:
  - Implements an open-drain bi-directional bus controller managing `SDA` (Serial Data) and `SCL` (Serial Clock) lines with external pull-up resistors.
  - Generates protocol sequences:
    - **START Condition**: `SDA` transitions HIGH to LOW while `SCL` is HIGH.
    - **STOP Condition**: `SDA` transitions LOW to HIGH while `SCL` is HIGH.
    - **Address & Data Phase**: Transmits 7-bit slave address + R/W bit, samples slave `ACK/NACK` bit on the 9th clock pulse.
  - Includes a behavioral EEPROM slave model (`i2c_slave_model.v`) to test byte write and memory read cycles.

---

### 5. Asynchronous Dual-Clock & Synchronous FIFO
* **Location**: `05_fifo/`
* **How it works**:
  - **Synchronous FIFO (`fifo_sync.v`)**: Single clock domain FIFO tracking head and tail pointers alongside element count.
  - **Asynchronous Dual-Clock FIFO (`fifo_async.v`)**: Transfers data safely between two completely independent, unsynchronized clock domains (`wr_clk` and `rd_clk`).
  - **Metastability Prevention**: Converts write and read pointers into **Gray Code** before passing them through **2-stage flip-flop synchronizers**.
  - **Full/Empty Detection**:
    - `empty` is asserted when synchronized Write Gray pointer equals Read Gray pointer.
    - `full` is asserted when Write Gray pointer matches Read Gray pointer with MSB inverted (`{~rd_gray_sync[MSB:MSB-1], rd_gray_sync[MSB-2:0]}`).

---

### 6. Traffic Light Controller (FSM)
* **Location**: `06_traffic_light/`
* **How it works**:
  - State machine managing traffic flow at an intersection with Main Street lights, Side Street lights, and Pedestrian signals.
  - **States**: `MAIN_GREEN` -> `MAIN_YELLOW` -> `SIDE_GREEN` -> `SIDE_YELLOW` -> `PED_WALK` -> `EMERGENCY`.
  - **Features**:
    - Programmable internal timers for signal durations.
    - Pedestrian button input (`pedestrian_req`) granting safe walk duration.
    - Emergency vehicle override input (`emergency_mode`) instantly turning all intersection lights RED to clear traffic safely.

---

### 7. Vending Machine Controller (FSM)
* **Location**: `07_vending_machine/`
* **How it works**:
  - Finite State Machine tracking deposited money balance and dispensing products.
  - **Inputs**: Coin pulse inputs for 5, 10, and 20 currency units; selection buttons for Item A (cost = 15) and Item B (cost = 25); refund cancel button.
  - **Outputs**: Pulse signals for `dispense_a` or `dispense_b`, current balance display, and exact change return (`change_val`).

---

### 8. Basic RISC-V CPU (Single-Cycle RV32I Core)
* **Location**: `08_riscv_cpu/`
* **How it works**:
  - Implementation of a single-cycle **RV32I RISC-V 32-bit Integer ISA Processor Core**.
  - **Sub-module Architecture**:
    1. **Program Counter (`PC`)**: Holds the current 32-bit byte address of the instruction.
    2. **Instruction Memory (`instr_mem.v`)**: ROM pre-loaded with machine code instructions.
    3. **Control Unit (`control_unit.v`)**: Decodes instruction opcode (`instr[6:0]`), `funct3`, and `funct7` bits to generate control signals (`reg_write`, `alu_src`, `mem_write`, `mem_to_reg`, `branch`, `jump`, `alu_control`).
    4. **Immediate Generator (`imm_gen.v`)**: Extracts and sign-extends 32-bit immediates for I-type, S-type, B-type, and J-type instructions.
    5. **Register File (`reg_file.v`)**: Contains 32 general-purpose 32-bit registers (`x0` hardwired to 0).
    6. **32-bit ALU (`alu.v`)**: Executes arithmetic, logical, shift, and comparison operations.
    7. **Data Memory (`data_mem.v`)**: RAM storage for Load (`LW`) and Store (`SW`) memory operations.

---

## 🚀 How to Run Simulations with Icarus Verilog & GTKWave

### 1. Run via Automated Python Script
```powershell
python run_simulations.py
```

### 2. Manual Command Line Steps (Per Project)

#### Project 1: 8-Bit ALU
```powershell
cd 01_8bit_alu
iverilog -o alu_sim.vvp alu_8bit.v tb_alu_8bit.v
vvp alu_sim.vvp
gtkwave alu_8bit.vcd
```

#### Project 2: UART Controller
```powershell
cd 02_uart
iverilog -o uart_sim.vvp baud_gen.v uart_tx.v uart_rx.v uart_top.v tb_uart_top.v
vvp uart_sim.vvp
gtkwave uart.vcd
```

#### Project 3: SPI Controller
```powershell
cd 03_spi
iverilog -o spi_sim.vvp spi_master.v spi_slave.v spi_top.v tb_spi_top.v
vvp spi_sim.vvp
gtkwave spi.vcd
```

#### Project 4: I2C Controller
```powershell
cd 04_i2c
iverilog -o i2c_sim.vvp i2c_master.v i2c_slave_model.v tb_i2c_master.v
vvp i2c_sim.vvp
gtkwave i2c.vcd
```

#### Project 5: Asynchronous FIFO
```powershell
cd 05_fifo
iverilog -o fifo_sim.vvp fifo_sync.v fifo_async.v tb_fifo_async.v
vvp fifo_sim.vvp
gtkwave fifo.vcd
```

#### Project 6: Traffic Light Controller
```powershell
cd 06_traffic_light
iverilog -o traffic_sim.vvp traffic_light_controller.v tb_traffic_light_controller.v
vvp traffic_sim.vvp
gtkwave traffic_light.vcd
```

#### Project 7: Vending Machine Controller
```powershell
cd 07_vending_machine
iverilog -o vending_sim.vvp vending_machine.v tb_vending_machine.v
vvp vending_sim.vvp
gtkwave vending_machine.vcd
```

#### Project 8: RISC-V CPU Core
```powershell
cd 08_riscv_cpu
iverilog -o riscv_sim.vvp alu.v reg_file.v imm_gen.v control_unit.v instr_mem.v data_mem.v riscv_top.v tb_riscv_top.v
vvp riscv_sim.vvp
gtkwave riscv_cpu.vcd
```
