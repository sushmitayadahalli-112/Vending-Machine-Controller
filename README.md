# Vending Machine Controller (Verilog HDL)

A synthesizable **Moore Finite State Machine (FSM)**-based Vending Machine Controller implemented in **Verilog-2001**, complete with an independent self-checking testbench, FSM state & system block diagrams, simulation scripts, and verified waveform/log outputs.

---

## 1. Design Specifications

| Parameter | Specification |
| :--- | :--- |
| **Product Price** | ₹20 |
| **Accepted Coins** | ₹5 (`2'b01`), ₹10 (`2'b10`) |
| **No Coin / Invalid Coin** | `2'b00` (Idle), `2'b11` (Invalid — safely ignored, balance preserved) |
| **FSM Architecture** | 6-State Moore FSM (glitch-free outputs depending strictly on `current_state`) |
| **Reset Type** | Active-high synchronous reset (`rst`) |
| **Change Handling** | Returns ₹5 change (`change_5 = 1`) if ₹10 is inserted at ₹15 (total ₹25) |
| **Hardware Verification Status** | Verified in RTL simulation (**Xilinx Vivado Simulator 2014.4**). *Not synthesized or tested on physical FPGA hardware.* |

---

## 2. Port Interface

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 bit | System clock (rising-edge triggered) |
| `rst` | Input | 1 bit | Active-high synchronous reset (returns FSM to `S_0`, `balance = 0`) |
| `coin_in` | Input | 2 bits | `2'b00`: None, `2'b01`: ₹5, `2'b10`: ₹10, `2'b11`: Invalid (ignored) |
| `dispense` | Output | 1 bit | High for 1 clock cycle when total reaches ₹20 or ₹25 |
| `change_5` | Output | 1 bit | High for 1 clock cycle alongside `dispense` when total reaches ₹25 |
| `balance` | Output | 5 bits | Current accumulated balance in Rupees (`0`, `5`, `10`, `15`, `20`, `25`) |

---

## 3. Architecture & Diagrams

- **FSM State Diagram & State Transition Table**: [docs/fsm_state_diagram.md](docs/fsm_state_diagram.md)
- **System Block Diagram**: [docs/system_block_diagram.md](docs/system_block_diagram.md)

### State Summary
1. `S_0` (`3'd0`): ₹0 inserted — `dispense = 0`, `change_5 = 0`
2. `S_5` (`3'd1`): ₹5 inserted — `dispense = 0`, `change_5 = 0`
3. `S_10` (`3'd2`): ₹10 inserted — `dispense = 0`, `change_5 = 0`
4. `S_15` (`3'd3`): ₹15 inserted — `dispense = 0`, `change_5 = 0`
5. `S_DISP_20` (`3'd4`): ₹20 reached — `dispense = 1`, `change_5 = 0` (returns unconditionally to `S_0` on next clock)
6. `S_DISP_25` (`3'd5`): ₹25 reached — `dispense = 1`, `change_5 = 1` (returns unconditionally to `S_0` on next clock)

---

## 4. Directory Structure

```text
Vending-Machine-Controller/
├── rtl/
│   └── vending_machine.v         # Synthesizable Moore FSM RTL module
├── tb/
│   └── vending_machine_tb.v      # Independent self-checking Verilog testbench
├── docs/
│   ├── fsm_state_diagram.md      # Mermaid & ASCII FSM state diagram + transition table
│   └── system_block_diagram.md   # Mermaid & ASCII system block diagram + pinout
├── scripts/
│   ├── run_sim.bat               # Windows batch script (Vivado xsim)
│   ├── run_sim.ps1               # PowerShell script (auto-detects iverilog or Vivado)
│   ├── run_sim.sh                # Bash script (iverilog or Vivado)
│   └── xsim_run.tcl              # Vivado xsim Tcl batch commands
├── sim/
│   ├── vending_machine.vcd       # Generated VCD waveform file
│   └── simulation_log.txt        # Captured Vivado xsim simulation output
├── .gitignore
└── README.md
```

---

## 5. Simulation Instructions

### Option A: Windows PowerShell (Auto-detects Vivado `xsim` or `iverilog`)
```powershell
cd Vending-Machine-Controller
powershell -ExecutionPolicy Bypass -File scripts/run_sim.ps1
```

### Option B: Windows Command Prompt (Xilinx Vivado Simulator)
```bat
cd Vending-Machine-Controller
scripts\run_sim.bat
```

### Option C: Icarus Verilog (Linux / macOS / MSYS2 / Git Bash)
```bash
cd Vending-Machine-Controller
iverilog -g2001 -o sim/vending_machine_tb.vvp rtl/vending_machine.v tb/vending_machine_tb.v
vvp sim/vending_machine_tb.vvp
```

### Viewing Waveforms
Open `sim/vending_machine.vcd` using **GTKWave**, **Surfer**, or any VCD-compatible waveform viewer to inspect `clk`, `rst`, `coin_in`, `current_state`, `next_state`, `balance`, `dispense`, and `change_5`.

---

## 6. Expected Results vs. Verified Simulation Results

### Expected Behavior (Design Specification)
| Test Scenario | Input Sequence | Expected `dispense` | Expected `change_5` | Expected Peak `balance` | Post-Vend State |
| :--- | :--- | :---: | :---: | :---: | :---: |
| Power-on / Mid-transaction reset | `rst = 1` | `0` | `0` | `Rs. 0` | `S_0` (`Rs. 0`) |
| Insufficient payment + idle hold | `5`, `None`, `10`, `None` | `0` | `0` | `Rs. 15` | `S_15` (`Rs. 15`) |
| Exact payment (`10+10`, `5+5+5+5`, `10+5+5`, `5+5+10`, `5+10+5`) | Total = ₹20 | `1` (1 cycle) | `0` | `Rs. 20` | `S_0` (`Rs. 0`) |
| Extra payment (`10+5+10`, `5+10+10`, `5+5+5+10`) | Total = ₹25 | `1` (1 cycle) | `1` (1 cycle) | `Rs. 25` | `S_0` (`Rs. 0`) |
| Invalid coin encoding | `coin_in = 2'b11` | `0` | `0` | Unchanged | Previous state preserved |

### Verified Results (Executed Simulation)
- **Simulator Used**: Xilinx Vivado Simulator `xsim v2014.4 (64-bit)`
- **Total Assertions Checked**: **44 PASSED, 0 FAILED** (across 11 test cases)
- **Simulation End Time**: `466 ns` (`$finish` at `tb/vending_machine_tb.v:284`)
- **Generated Artifacts**:
  - Full log: [sim/simulation_log.txt](sim/simulation_log.txt)
  - VCD waveform: [sim/vending_machine.vcd](sim/vending_machine.vcd)

Excerpt from `sim/simulation_log.txt`:
```text
--- Test Case 7: Extra Payment (10 + 5 + 10 = Rs.25, Change Rs.5) ---
[PASS] t=256 ns | Insert Rs.10 (Total Rs.10) | disp=0 chg5=0 bal=Rs.10
[PASS] t=266 ns | Insert Rs.5 (Total Rs.15) | disp=0 chg5=0 bal=Rs.15
[PASS] t=276 ns | Insert Rs.10 -> Rs.25 (Dispense + Rs.5 Change) | disp=1 chg5=1 bal=Rs.25
[PASS] t=286 ns | Auto-return to Idle | disp=0 chg5=0 bal=Rs.0

=================================================================
 Simulation Summary: 44 PASSED, 0 FAILED
=================================================================
 ALL TESTS PASSED SUCCESSFULLY.
```

> **Note**: Only RTL behavioral simulation was executed. Physical FPGA synthesis, timing closure, and board-level testing were not performed.
