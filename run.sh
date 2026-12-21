#!/bin/bash
# Run from this folder: bash run.sh   (needs Python 3 and Icarus Verilog)
set -e
python3 make_vectors.py
iverilog -g2005 -Wall -o sim.vvp controller.v tb_controller.v
iverilog -g2005 -Wall -o sim_pu.vvp controller.v tb_powerup.v
{ vvp sim.vvp; vvp sim_pu.vvp; } | grep -v -E "VCD|finish" | tee sim-log.txt
python3 - <<'P'
import csv
tests=[l.strip().split(",",5) for l in open("sim-log.txt") if l.startswith("TEST,")]
with open("validation-results.csv","w",newline="") as f:
    w=csv.writer(f); w.writerow(["test_id","test_case","expected","observed","pass_fail","evidence"])
    for _,i,desc,e,o,r in sorted(tests,key=lambda t:t[1]): w.writerow([i,desc,e,o,r,"sim-log.txt"])
P
