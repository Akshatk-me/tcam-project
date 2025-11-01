.PHONY: sim synth clean

SIM = sim/run_sim.sh
YOSYS = yosys

sim:
	@echo "Running simulation..."
	cd sim && ./run_sim.sh

synth:
	@echo "Running Yosys synth (generic)..."
	cd synth && ${YOSYS} synth.ys

clean:
	rm -f */*.vvp */*.vcd synth/tcam_synth.v synth/tcam_synth.json

