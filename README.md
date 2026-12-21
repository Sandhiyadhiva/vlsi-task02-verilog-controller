# Task 02: Write Verilog (simulated digital controller)

All data is fictional or synthetic.

## What this is
A small synthesizable Verilog module that implements the logic specified in Task 01:

`q <= (NOT reset) AND enable AND input_a AND input_b` on the rising clock edge.

All files are in one folder. `controller.v` is the design; `tb_controller.v`, `tb_powerup.v` and `vectors.mem` are the testbench; `validation-results.csv`, `sim-log.txt`, `synthesis-log.txt` and `waveform.vcd` are the evidence.

## Assumptions (from Task 01)
1. Single clock, rising edge, nominal 100 MHz in simulation.
2. Reset is synchronous, active-high, with priority over enable.
3. When enable = 0 the output goes to 0 (it does not hold).
4. Output is unknown (X) until the first clock edge with reset = 1, so reset must be applied at start-up. There is no `initial` value, to keep the code synthesizable.
5. Inputs are 1-bit and valid (0 or 1). X inputs are not handled specially; X propagates to the output.

## Workflow (original to output)
`practice-data.csv` -> `make_vectors.py` -> `vectors.mem` -> `tb_controller.v` drives `controller.v` in Icarus Verilog -> `sim-log.txt` -> `validation-results.csv`.

## Reproduce
Needs Python 3 and Icarus Verilog (`sudo apt install iverilog`). From this folder run: `bash run.sh`
View the waveform with GTKWave: `waveform.vcd`.
Optional synthesis check: `yosys -p "read_verilog controller.v; synth -top controller; stat"` (output saved in `synthesis-log.txt`).

## Validation (observed in simulation)
| ID | Case | Expected | Observed | Result |
|---|---|---|---|---|
| V1 | Normal input (reset=0, en=1, a=1, b=1) | 1 | 1 | PASS |
| V2 | Missing reset at power-up (before first edge) | X | X | PASS |
| V2b | After one reset edge | 0 | 0 | PASS |
| V3 | Constraint violation (input_b = X) | X | X | PASS |
| V4 | Reset priority (reset=1, all others 1) | 0 | 0 | PASS |

All 16 rows of `practice-data.csv` also matched (16/16, see `sim-log.txt`).
V2 and V3 confirm the design does not hide missing or invalid values: it shows X instead of a false 0 or 1.

## Limitations
- Functional simulation only. No timing analysis, place and route, or hardware test.
- The synthesis check only confirms the code is synthesizable in Yosys.
- Reset synchronizer and clock-domain crossing are not covered.
