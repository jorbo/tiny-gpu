# Tiny-GPU: CS 220 project

An educational two-core, four-lane-per-core SIMD GPU used to evaluate synthesis
and control-FSM optimizations. Team 6: Jordan Ayvazian, Shane Zimmerman, Svetlana
Nosova. The preserved [architecture and ISA documentation](docs/architecture.md)
describes the original tiny-gpu design and matrix kernels.

## Current status

- **Final project results:** start with
  [docs/final/test_overview.md](docs/final/test_overview.md), a plain-language summary of
  every test run, the re-test, the final numbers, and where the data is.
- Six designs, all on branch `final-project`: baseline, A1, A2, A3, A1+A2 and A1+A2+A3
  (`make compile VARIANT=baseline|a1|a2|a3|a12|a123`; table below).
- **Verification:** every design passes all 3,490 regression cases (midterm 1,039 + A1,
  A2 and A3 suites of 817 each) at RTL and on its synthesized netlist. Each design saves
  exactly the cycles its state-machine change predicts (`sim/compare_cycles.py`).
- **Final PPA (round 4 of the re-test,
  [results/retest/README.md](results/retest/README.md)), SS 0.75 V / 125 °C:**
  - baseline 2.20 ns / 46,227 µm² / matmul 1,080 ns
  - all six designs close at 2.15-2.20 ns; that difference is within noise, so compare
    at equal clock
  - A1+A2+A3 (lowest latency and energy): 2.20 ns, +2.4% area, +2.1% power, matmul
    latency -24.0%, energy -22.4%, EDP -41.1%; matadd -9.0% / -7.8%
  - matmul latency at equal clock: A1 -7.3%, A2 and A3 -8.4%, A1+A2 -15.7%
  - area and power differences of a few percent are within synthesis spread
- **Round 1** numbers (`results/a1/` … `results/a123/`) are kept for the record. Their
  area and power were distorted by a synthesis-script flaw that the re-test found and
  fixed (`syn/dc_synth.tcl`, `INCR_REAL_CONSTRAINTS` and `INCR_SETUP_ONLY`).
- The midterm baseline (SS clock-gated run at 2.90 ns under `results/ss/`, 877
  pulse-width violations) predates the two RTL bug fixes and the final flow. Midterm
  material is in `docs/midterm/`, and historical TT results in `results/tt/`.

## Design variants

| Variant | RTL files | Converted netlist input | Change |
|---|---|---|---|
| baseline | `rtl/*.sv` except the `*_a1`, `*_a2`, `*_a3`, `*_a12` and `*_a123` files | `build/gpu.v` | Midterm baseline with the two bug fixes. |
| A1 | baseline with `rtl/scheduler.sv` replaced by `rtl/scheduler_a1.sv` | `build/gpu_a1.v` | Non-memory instructions skip WAIT (REQUEST→EXECUTE). |
| A2 | baseline with `core`, `decoder`, `lsu`, `registers`, `scheduler` replaced by their `rtl/*_a2.sv` files | `build/gpu_a2.v` | DECODE and REQUEST merged into one state (one cycle saved per instruction). |
| A3 | baseline with `alu`, `pc`, `scheduler` replaced by their `rtl/*_a3.sv` files | `build/gpu_a3.v` | EXECUTE fused into UPDATE: ALU result and next PC are combinational (one cycle saved per instruction, longer ALU-to-register path). |
| A12 | `core_a12`, `scheduler_a12`, A2 `decoder`/`lsu`/`registers`, baseline `pc`/`alu` | `build/gpu_a12.v` | A1+A2 together: FETCH → DECODE → (WAIT only for LDR/STR) → EXECUTE → UPDATE. |
| A123 | `core_a123`, `scheduler_a123`, A2 `decoder`/`lsu`/`registers`, A3 `pc`/`alu` | `build/gpu_a123.v` | A1+A2+A3 together: FETCH → DECODE → (WAIT only for LDR/STR) → UPDATE. |

Select with `VARIANT=baseline|a1|a2|a3|a12|a123` on `make compile`, `tb_%`, and `test_%`, and with
`VARIANT=a1|a2|a3|a12|a123` for `syn/sweep.sh` (see `syn/README.md`). `make tb_a2 THREADS=<1..7> MEM_DELAY=<1..8>`
runs the directed A2 check (`sim/legacy/tb_a2.v`). A1, A2 and A3 are separate variants; A12
combines A1+A2 and A123 all three. The A1, A2 and A3 test suites and the cycle comparison
(`sim/compare_cycles.py --variant a1|a2|a3|a12|a123`) are described in
[sim/README.md](sim/README.md). Results: `results/a1/` (baseline and A1), `results/a2/`, `results/a3/`,
`results/a12/`, `results/a123/`; the six-way comparison and recommendation are in
[results/README.md](results/README.md#final-project-results-optimizations-a1-a3-and-their-combinations).

## Repository layout

| Directory | Contents |
|---|---|
| `rtl/` | Baseline SystemVerilog (midterm design plus two bug fixes) and the variant files `*_a1`, `*_a2`, `*_a3`, `*_a12`, `*_a123`. |
| `sim/` | New regression suite; original Verilog/cocotb tests in `sim/legacy/`. |
| `sw/` | Independent architectural reference. |
| `syn/` | Design Compiler synthesis, constraints, and period sweep. |
| `ptpx/` | PrimeTime power/ECO; capacitance/SRAM diagnostics in `diagnostics/`. |
| `scripts/` | Flow scripts (`post_synth.sh`, `select_period.sh`, `power.sh`, `netlist_shards.sh`), portable Tcl paths and repository checks. |
| `results/` | Final-project results (`a1/` … `a123/` round 1, `retest/` rounds 2-4 with the final numbers), midterm SS baseline, TT/legacy archives, relocation checksums. |
| `docs/` | `final/test_overview.md` (final-project test summary), architecture, midterm report/presentation/assignment PDF, figures, wave-view settings, development notes. |
| `build/` | Disposable newly generated outputs, ignored by git. |

The [migration index](results/migration.json) records old/new paths and SHA-256
hashes for 320 preserved files, including RTL and historical evidence. Original
flow scripts are retained under `results/tt/flow_snapshot/`; original report/log/
netlist contents still contain their historical paths and are not rewritten.

## Offline setup and checks

Python 3.9+ and the standard library are sufficient. No install or virtual
environment is necessary. Run from the repository root; pass an explicit interpreter
as shown if several Python environments are installed.

```bash
make check PYTHON=/usr/bin/python3
make verification_vectors PYTHON=/usr/bin/python3
```

`check` runs software-reference/generator/runner tests and repository layout
checks. It never runs HDL tools.
Vector generation creates a new timestamped directory under `build/verification/`
with the midterm suite's 1,039 instances, all initially `not_run` (`--suite all` gives
all 3,490). See [sim/README.md](sim/README.md)
for all families, seeds, expected results, and optional execution modes.

## Hardware tools and reproduction

On the RHEL 8 lab server, Icarus Verilog 12.0 was built from source into
`~/.local` (with GNU gperf 3.1, also built locally); add `~/.local/bin` to `PATH`. The
prebuilt sv2v v0.0.13 binary needs glibc 2.34+, so `~/bin/sv2v` is a wrapper that runs
it inside an Ubuntu 22.04 Apptainer image (`apptainer pull ubuntu2204.sif
docker://ubuntu:22.04`).

Hardware commands require separately installed `sv2v`, Icarus Verilog/`vvp`, and
the course-provided SAED32 models. Synthesis and power need licensed Synopsys
tools and `.db` libraries. PDKs are external dependencies, not committed/exported.
Record actual tool versions on the execution host. Legacy cocotb tests target
cocotb 2.x; the compatibility commit records cocotb 2.0.1/Python 3.13.

```bash
# Requires sv2v; creates a fresh converted RTL input.
make compile

# Legacy functional kernels (cocotb), or plain Verilog kernel TB.
make test_matadd
make test_matmul
make tb_matmul CLK_PERIOD=2.9
make tb_matadd CLK_PERIOD=2.9

# Midterm suite (default): 1,039/1,039 at RTL.
python3 -m sim.run --mode rtl --rtl build/gpu.v --period 2.9
# Full final suite (midterm + A1 + A2 + A3): 3,490/3,490 for every design.
python3 -m sim.run --mode rtl --suite all --rtl build/gpu_a123.v --period 2.9
```

The preserved pre-fix converted RTL is `results/tt/inputs/gpu.v`; the fixed
converted artifact used for the recorded regression is
`results/verification/gpu.v` (fresh `sv2v` conversion). Use an explicit `--rtl` argument to test a
snapshot without regenerating it. Do not confuse either with a fresh conversion
of the current RTL. Legacy logs go to
`build/logs/`; generated VCDs stay in `build/`. The old kernel TB and the new
regression responder use different memory timing, so their cycle counts are not
directly comparable.

See [syn/README.md](syn/README.md) for DC flags (including the three final-flow switches) and frequency search and
[ptpx/README.md](ptpx/README.md) for ECO, period-matched activity, and PrimeTime.
Maintained Tcl scripts locate inputs relative to this repository, independent of
the caller's working directory. A relative `RUN_DIR` is repository-relative.
The maintained flows default to the SS corner; pass `CORNER=tt0p78v25c` only to replay the exploratory TT runs.

## Results and server handoff

This section describes the midterm SS import. The final-project results and how to
reproduce them are in [results/retest/README.md](results/retest/README.md) and
[docs/final/test_overview.md](docs/final/test_overview.md).

The SS evidence has been imported into `results/ss/` with its exact flow
snapshot, run logs, constraints, library names, and tool versions; the payload
hashes are recorded in `results/ss/migration.json`. Future runs should use a new
unique `build/` directory while iterating, then be imported under a new
`results/ss/<run-id>/`. Never overwrite a TT run or rename TT data as SS.
[results/ss/README.md](results/ss/README.md) records the selected run and its
caveats. No server changes are performed by local commands.
