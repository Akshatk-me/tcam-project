#!/bin/bash
# sim/run_sim_gls.sh
set -e

# Path to your PDK (edit if different)
PDK_ROOT=/usr/local/share/pdk/sky130A

# Compile gate-level netlist + testbench + behavioral PDK models
iverilog -g2005 -o tcam_tb_gls.vvp \
  ../synth/tcam_synth.v \
  ../tb/tb_tcam16x32.v \
  $PDK_ROOT/libs.ref/sky130_fd_sc_hd/verilog/primitives.v \
  $PDK_ROOT/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v

# Run simulation
vvp tcam_tb_gls.vvp

# Optional: view waveform
# gtkwave tcam.vcd &

