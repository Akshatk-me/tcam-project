#!/bin/bash
# sim/run_sim.sh
set -e
iverilog -g2005 -o tcam_tb.vvp ../rtl/tcam16x32.v ../tb/tb_tcam16x32.v
vvp tcam_tb.vvp
# view waveform if desired (uncomment line below)
# gtkwave tcam.vcd &

