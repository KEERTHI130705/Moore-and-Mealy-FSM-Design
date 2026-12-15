# Moore and Mealy FSM Design (Verilog HDL)

Two finite state machines that detect the serial bit pattern **`1011`** (overlapping matches allowed), written in Verilog HDL:

- a **Moore** machine (output depends only on the state)
- a **Mealy** machine (output depends on the state *and* the current input)

Both are driven by the same testbench and checked cycle by cycle against a reference model, so the difference in output timing between the two styles can be seen directly in simulation.

## Features

- Overlapping detection (`1011011` gives two matches)
- Active-high synchronous reset
- Simple coding style: one block for the present state, one for the next state, and an `assign` for the output
- Testbench that sends a 13-bit stream to both FSMs and prints the outputs
- Waveforms can be viewed in the Vivado simulator

## Project structure

```
Moore-and-Mealy-FSM-Design/
├── rtl/
│   ├── moore_seq_detector.v    # Moore FSM (5 states)
│   └── mealy_seq_detector.v    # Mealy FSM (4 states)
├── tb/
│   └── tb_fsm.v                # testbench for both FSMs
├── .gitignore
└── README.md
```

## Specification

| Item | Value |
|---|---|
| Pattern | `1011`, MSB first, one bit per clock |
| Overlap | Allowed (the final `1` of a match can start the next one) |
| Reset | Synchronous, active high, returns to `S0` |
| Ports | `clk`, `rst`, `din` in; `detected` out |

## State diagrams

### Moore (output shown inside the state)

```mermaid
stateDiagram-v2
    direction LR
    [*] --> S0
    S0 --> S0: 0
    S0 --> S1: 1
    S1 --> S1: 1
    S1 --> S2: 0
    S2 --> S0: 0
    S2 --> S3: 1
    S3 --> S2: 0
    S3 --> S4: 1
    S4 --> S2: 0
    S4 --> S1: 1
    note right of S4: output = 1
```

### Mealy (transition labels are `input / output`)

```mermaid
stateDiagram-v2
    direction LR
    [*] --> S0
    S0 --> S0: 0 / 0
    S0 --> S1: 1 / 0
    S1 --> S1: 1 / 0
    S1 --> S2: 0 / 0
    S2 --> S0: 0 / 0
    S2 --> S3: 1 / 0
    S3 --> S2: 0 / 0
    S3 --> S1: 1 / 1
```

### State meaning

| State | Bits matched so far | Moore | Mealy |
|---|---|---|---|
| S0 | none | yes | yes |
| S1 | `1` | yes | yes |
| S2 | `10` | yes | yes |
| S3 | `101` | yes | yes (output = 1 when `din = 1`) |
| S4 | `1011` | yes (output = 1) | not needed |

## How to run (Vivado)

1. Open Vivado and click **Create Project**. Choose **RTL Project** and tick *Do not specify sources at this time*. Pick any part (for example `xc7a35tcpg236-1`) and finish.
2. Click **Add Sources** in the Flow Navigator, choose **Add or create design sources**, and add `rtl/moore_seq_detector.v` and `rtl/mealy_seq_detector.v`.
3. Click **Add Sources** again, choose **Add or create simulation sources**, and add `tb/tb_fsm.v`.
4. In the Sources window, open the **Simulation Sources** group and check that `tb_fsm` is the top module (right-click it and choose *Set as Top* if needed).
5. Click **Run Simulation** > **Run Behavioral Simulation**.
6. The waveform window opens. Add `clk`, `rst`, `din`, `mealy/detected` and `moore/detected` if they are not already shown, then click **Run All** or the **Restart** and **Run for 200 ns** buttons.
7. Open the **Tcl Console** at the bottom to read the printed lines (`din = ... mealy = ... moore = ...`).

## Simulation result

Input stream sent by the testbench: `1011011001011`. It contains three matches, and the first two overlap. Output printed in the Vivado Tcl Console:

| Bit no. | din | Mealy output | Moore output |
|---|---|---|---|
| 1 | 1 | 0 | 0 |
| 2 | 0 | 0 | 0 |
| 3 | 1 | 0 | 0 |
| 4 | 1 | **1** | 0 |
| 5 | 0 | 0 | **1** |
| 6 | 1 | 0 | 0 |
| 7 | 1 | **1** | 0 |
| 8 | 0 | 0 | **1** |
| 9 | 0 | 0 | 0 |
| 10 | 1 | 0 | 0 |
| 11 | 0 | 0 | 0 |
| 12 | 1 | 0 | 0 |
| 13 | 1 | **1** | 0 |
| extra clock | 0 | 0 | **1** |

The Mealy output goes high in the same clock as the last `1` of the pattern. The Moore output goes high one clock later, because it only changes after the state changes.

## Moore vs Mealy: what the design shows

| | Moore | Mealy |
|---|---|---|
| Output depends on | State only | State and input |
| Number of states for `1011` | 5 | 4 |
| Detection timing | One clock after the last bit | Same clock as the last bit |
| Output glitches | Output is a function of state bits only, so it is stable for the whole clock | Output can change when the input changes between clock edges |

## Tools

Verilog HDL, Xilinx Vivado (simulation and waveforms).

## Author

Alle Keerthi Harsha
