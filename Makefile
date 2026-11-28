.PHONY: test compile gls

# cocotb is only needed for test_%; scoping these keeps other targets working on hosts without it
test_%: export LIBPYTHON_LOC = $(shell cocotb-config --libpython)
test_%: export PYGPI_PYTHON_BIN = $(shell cocotb-config --python-bin)
test_%: export GPI_USERS = $(LIBPYTHON_LOC);$(shell $(PYGPI_PYTHON_BIN) -m cocotb_tools.config --pygpi-entry-point)

test_%:
	make compile
	iverilog -o build/sim.vvp -s gpu -g2012 build/gpu.v
	COCOTB_TEST_MODULES=test.test_$* vvp -m $$( $${PYGPI_PYTHON_BIN} -m cocotb_tools.config --lib-name-path vpi icarus ) build/sim.vvp

# Plain Verilog testbench (no cocotb): make tb_matmul / tb_matadd, writes build/gpu.vcd
CLK_PERIOD ?= 10
THREADS ?= 7
MEM_DELAY ?= 1

tb_%:
	make compile
	iverilog -g2012 -o build/tb.vvp -s tb_gpu -DCLK_PERIOD=$(CLK_PERIOD) $(if $(filter matadd,$*),-DMATADD) build/gpu.v test/tb_gpu.v
	vvp build/tb.vvp +vcd

# Focused A2 regression: make tb_a2 THREADS=7 MEM_DELAY=8
tb_a2:
	make compile
	iverilog -g2012 -o build/tb_a2.vvp -s tb_a2 build/gpu.v test/tb_a2.v
	vvp build/tb_a2.vvp +threads=$(THREADS) +delay=$(MEM_DELAY)

# Gate-level sim of a DC netlist for PrimeTime power:
#   make gls NETLIST=runs/lh_2.55_final/out/gpu_netlist.v CLK_PERIOD=2.55 SAED=~/saed32/lib
# Writes build/gpu_gls.vcd. Zero-delay (no SDF), so PT sees functional toggles only.
# SAED points at a copy of SAED32_EDK/lib holding stdcell_*/verilog; missing Vt flavors are skipped.
SAED ?= /usr/local/synopsys/pdk/SAED32_EDK/lib
SAED_VLIB = $(wildcard $(SAED)/stdcell_rvt/verilog/saed32nm.v $(SAED)/stdcell_hvt/verilog/saed32nm_hvt.v $(SAED)/stdcell_lvt/verilog/saed32nm_lvt.v)
NETLIST ?= syn/runs/best_lh/out/gpu_netlist.v

# The cell models are copied through test/saed_xfix.awk (mux X-select rows, see that file)
GLS_VLIB = $(addprefix build/saed_models/,$(notdir $(SAED_VLIB)))

build/saed_models/%.v: test/saed_xfix.awk
	mkdir -p build/saed_models
	awk -f test/saed_xfix.awk $(filter %/$*.v,$(SAED_VLIB)) > $@

gls: $(GLS_VLIB)
	mkdir -p build
	iverilog -g2012 -o build/gls.vvp -s tb_gpu -DCLK_PERIOD=$(CLK_PERIOD) $(if $(MATADD),-DMATADD) \
		$(NETLIST) $(GLS_VLIB) test/tb_gpu.v
	vvp build/gls.vvp +vcd +vcdfile=build/gpu_gls.vcd

compile:
	mkdir -p build
	sv2v -w build/gpu.v src/*.sv
	echo '`timescale 1ns/1ns' > build/temp.v
	cat build/gpu.v >> build/temp.v
	mv build/temp.v build/gpu.v

compile_%:
	sv2v -w build/$*.v src/$*.sv

# TODO: Get gtkwave visualizaiton

show_%: %.vcd %.gtkw
	gtkwave $^
