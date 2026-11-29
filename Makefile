.DEFAULT_GOAL := help
# One Makefile. Trim old GNU make's leading list whitespace without splitting
# interior path spaces (make's word functions would split the filename).
ROOT := $(shell file="$$(printf '%s' "$(MAKEFILE_LIST)" | sed 's/^[[:space:]]*//')"; cd -- "$$(dirname -- "$$file")" && pwd)
BUILD := $(ROOT)/build
.PHONY: help test compile gls check

# Design variant: baseline -> build/gpu.v, a1 -> build/gpu_a1.v, a2 -> build/gpu_a2.v, a3 -> build/gpu_a3.v, a12 -> build/gpu_a12.v, a123 -> build/gpu_a123.v
#   A1 (bypass WAIT for non-memory instructions) swaps rtl/scheduler.sv for rtl/scheduler_a1.sv.
#   A2 (merged DECODE/REQUEST) swaps core, decoder, lsu, registers and scheduler for their *_a2.sv files.
#   A3 (EXECUTE fused into UPDATE) swaps pc and scheduler for *_a3.sv and uses rtl/alu_a3.sv as the ALU.
#   A12 (A1+A2 together) uses core_a12, scheduler_a12, the A2 decoder/lsu/registers and the baseline pc/alu.
#   A123 (A1+A2+A3 together) uses core_a123, scheduler_a123, the A2 decoder/lsu/registers and the A3 pc/alu.
#   ALU is converted on its own and appended (see compile).
VARIANT ?= baseline
RTL_BASELINE := controller.sv core.sv dcr.sv decoder.sv dispatch.sv fetcher.sv gpu.sv \
	lsu.sv pc.sv registers.sv scheduler.sv
RTL_a1 := $(subst scheduler.sv,scheduler_a1.sv,$(RTL_BASELINE))
A2_SWAPPED := core.sv decoder.sv lsu.sv registers.sv scheduler.sv
A3_SWAPPED := pc.sv scheduler.sv
RTL_a3 := $(filter-out $(A3_SWAPPED),$(RTL_BASELINE)) $(A3_SWAPPED:.sv=_a3.sv)
RTL_a12 := controller.sv dcr.sv dispatch.sv fetcher.sv gpu.sv core_a12.sv scheduler_a12.sv \
	decoder_a2.sv lsu_a2.sv registers_a2.sv pc.sv
RTL_a123 := controller.sv dcr.sv dispatch.sv fetcher.sv gpu.sv core_a123.sv scheduler_a123.sv \
	decoder_a2.sv lsu_a2.sv registers_a2.sv pc_a3.sv
ALU := $(if $(filter a3 a123,$(VARIANT)),alu_a3,alu)
RTL_a2 := $(filter-out $(A2_SWAPPED),$(RTL_BASELINE)) $(A2_SWAPPED:.sv=_a2.sv)
ifeq ($(VARIANT),baseline)
RTL_SRCS := $(RTL_BASELINE)
GPU_V := $(BUILD)/gpu.v
else ifneq ($(filter $(VARIANT),a1 a2 a3 a12 a123),)
RTL_SRCS := $(RTL_$(VARIANT))
GPU_V := $(BUILD)/gpu_$(VARIANT).v
else
$(error unknown VARIANT '$(VARIANT)'; use baseline, a1, a2, a3, a12 or a123)
endif

help:
	@echo "Offline: make check | verification_vectors"
	@echo "Hardware (explicit opt-in): make compile | test_matadd | tb_matmul | gls  [VARIANT=baseline|a1|a2|a3|a12|a123]"
	@echo "A2 directed check: make tb_a2 THREADS=7 MEM_DELAY=8"
	@echo "See README.md, sim/README.md, syn/README.md and ptpx/README.md."

# cocotb is only needed for test_%; scoping these keeps other targets working on hosts without it
test_%: export LIBPYTHON_LOC = $(shell cocotb-config --libpython)
test_%: export PYGPI_PYTHON_BIN = $(shell cocotb-config --python-bin)
test_%: export GPI_USERS = $(LIBPYTHON_LOC);$(shell $(PYGPI_PYTHON_BIN) -m cocotb_tools.config --pygpi-entry-point)

test_%:
	$(MAKE) -C "$(ROOT)" compile VARIANT=$(VARIANT)
	iverilog -o "$(BUILD)/sim.vvp" -s gpu -g2012 "$(GPU_V)"
	cd "$(ROOT)" && COCOTB_TEST_MODULES=sim.legacy.test_$* vvp -m $$( $${PYGPI_PYTHON_BIN} -m cocotb_tools.config --lib-name-path vpi icarus ) "$(BUILD)/sim.vvp"

# Plain Verilog testbench (no cocotb): make tb_matmul / tb_matadd, writes build/gpu.vcd
CLK_PERIOD ?= 10

tb_%:
	$(MAKE) -C "$(ROOT)" compile VARIANT=$(VARIANT)
	iverilog -g2012 -o "$(BUILD)/tb.vvp" -s tb_gpu -DCLK_PERIOD=$(CLK_PERIOD) $(if $(filter matadd,$*),-DMATADD) "$(GPU_V)" "$(ROOT)/sim/legacy/tb_gpu.v"
	cd "$(ROOT)" && vvp "$(BUILD)/tb.vvp" +vcd

# Directed A2 check (merged DECODE/REQUEST), always built from VARIANT=a2:
#   make tb_a2 THREADS=7 MEM_DELAY=8     (threads 1..7, memory response delay 1..8 cycles)
THREADS ?= 7
MEM_DELAY ?= 1

tb_a2:
	$(MAKE) -C "$(ROOT)" compile VARIANT=a2
	iverilog -g2012 -o "$(BUILD)/tb_a2.vvp" -s tb_a2 "$(BUILD)/gpu_a2.v" "$(ROOT)/sim/legacy/tb_a2.v"
	cd "$(ROOT)" && vvp "$(BUILD)/tb_a2.vvp" +threads=$(THREADS) +delay=$(MEM_DELAY)

# Gate-level sim of a DC netlist for PrimeTime power:
#   make gls NETLIST=results/ss/runs/best_ss_lh_cg/out/gpu_netlist.v CLK_PERIOD=2.9 SAED=~/saed32/lib
# Writes build/gpu_gls.vcd. Zero-delay (no SDF), so PT sees functional toggles only.
# SAED points at a copy of SAED32_EDK/lib holding stdcell_*/verilog; missing Vt flavors are skipped.
SAED ?= /usr/local/synopsys/pdk/SAED32_EDK/lib
SAED_VLIB = $(wildcard $(SAED)/stdcell_rvt/verilog/saed32nm.v $(SAED)/stdcell_hvt/verilog/saed32nm_hvt.v $(SAED)/stdcell_lvt/verilog/saed32nm_lvt.v)
NETLIST ?= $(ROOT)/results/ss/runs/best_ss_lh_cg/out/gpu_netlist.v

# The cell models are copied through sim/saed_xfix.awk (mux X-select rows, see that file)
GLS_VLIB = $(addprefix $(BUILD)/saed_models/,$(notdir $(SAED_VLIB)))

$(BUILD)/saed_models/%.v: $(ROOT)/sim/saed_xfix.awk
	mkdir -p "$(BUILD)/saed_models"
	awk -f "$(ROOT)/sim/saed_xfix.awk" $(filter %/$*.v,$(SAED_VLIB)) > $@

gls: $(GLS_VLIB)
	mkdir -p "$(BUILD)"
	cd "$(ROOT)" && iverilog -g2012 -o build/gls.vvp -s tb_gpu -DCLK_PERIOD=$(CLK_PERIOD) $(if $(MATADD),-DMATADD) \
		"$(NETLIST)" $(GLS_VLIB) sim/legacy/tb_gpu.v
	cd "$(ROOT)" && vvp build/gls.vvp +vcd +vcdfile=build/gpu_gls.vcd

# The old recipe passed `-I rtl/*`, which made rtl/alu.sv an include directory and
# converted every other rtl/*.sv; ALU was converted separately and appended. The
# file list is now explicit so variant files (e.g. scheduler_a1.sv) are not swept in.
compile:
	mkdir -p "$(BUILD)"
	$(MAKE) -C "$(ROOT)" compile_$(ALU)
	sv2v -w "$(GPU_V)" $(addprefix "$(ROOT)/rtl/,$(addsuffix ",$(RTL_SRCS)))
	echo "" >> "$(GPU_V)"
	cat "$(BUILD)/$(ALU).v" >> "$(GPU_V)"
	echo '`timescale 1ns/1ns' > "$(BUILD)/temp.v"
	cat "$(GPU_V)" >> "$(BUILD)/temp.v"
	mv "$(BUILD)/temp.v" "$(GPU_V)"

compile_%:
	mkdir -p "$(BUILD)"
	sv2v -w "$(BUILD)/$*.v" "$(ROOT)/rtl/$*.sv"

# TODO: Get gtkwave visualizaiton

show_%: %.vcd %.gtkw
	gtkwave $^

# Midterm verification: generation/software checks do not invoke an HDL toolchain.
PYTHON ?= python3
VERIFY_ARGS ?=
.PHONY: verification_unit verification_vectors verification_rtl verification_netlist

verification_unit:
	cd "$(ROOT)" && $(PYTHON) -m unittest sim.test_suite -v

verification_vectors:
	cd "$(ROOT)" && $(PYTHON) -m sim.run --mode generate $(VERIFY_ARGS)

# Explicit opt-in only; uses supplied converted RTL/netlist, never regenerates it.
verification_rtl:
	cd "$(ROOT)" && $(PYTHON) -m sim.run --mode rtl $(VERIFY_ARGS)

verification_netlist:
	cd "$(ROOT)" && $(PYTHON) -m sim.run --mode netlist $(VERIFY_ARGS)

check:
	cd "$(ROOT)" && $(PYTHON) -m unittest sim.test_suite scripts.test_repository -v
