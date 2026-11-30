# Final project: what we tested, what we found, and where the data is

An overview for the team. It explains what was run, in what order, why there was a
re-test, what the final numbers are, and where every piece of evidence lives. The
detailed reports it points to are:

- [`results/README.md`](../../results/README.md): the results index, round 1, and the
  review findings
- [`results/retest/README.md`](../../results/retest/README.md): rounds 2 and 3, with
  the final numbers
- `results/<design>/README.md`: per-design detail (round 1)

## TL;DR

- **Six designs were compared:** baseline, A1, A2, A3, A1+A2 and A1+A2+A3.
- **Correctness:** all six pass all 3,490 test cases, in RTL simulation and in
  gate-level simulation of the synthesized netlist. Each one saves exactly the number of
  cycles its state-machine change predicts.
- **Three measurement rounds.** The first round's area and power numbers turned out to
  be unreliable: a flaw in our synthesis script made Design Compiler bloat some runs at
  random. We found the flaw, fixed it, and re-ran everything. **Round 3 is final.**
- **Best overall: A1+A2+A3.** matmul kernel latency -20.7%, energy -20.8%, energy-delay
  product -37.2% against the baseline, at baseline area (+0.9%) and power (-0.1%).
- **Best single optimization: A3.** -14.3% latency and -12.1% energy at baseline area.
  It is also, together with A2, the best on the memory-heavy matadd kernel.

## The designs

The GPU's scheduler walks every instruction through a sequence of states. The baseline
uses six: **FETCH → DECODE → REQUEST → WAIT → EXECUTE → UPDATE**. Each optimization
removes states, so each instruction takes fewer clock cycles.

| Design | What it changes | States per instruction | RTL files (`rtl/`) | Build |
|---|---|---|---|---|
| Baseline | (midterm design with two bug fixes) | 6 | `*.sv` | `make compile` |
| A1 | Skip WAIT unless the instruction is a load/store | 5 (non-memory) / 6 | `scheduler_a1.sv` | `VARIANT=a1` |
| A2 | Merge REQUEST into DECODE: read registers and start memory requests one cycle earlier | 5 | `{core,decoder,lsu,registers,scheduler}_a2.sv` | `VARIANT=a2` |
| A3 | Merge EXECUTE into UPDATE: the ALU result and next PC become combinational | 5 | `{alu,pc,scheduler}_a3.sv` | `VARIANT=a3` |
| A1+A2 | Both | 4 (non-memory) / 5 | `core_a12.sv`, `scheduler_a12.sv` + A2 files | `VARIANT=a12` |
| A1+A2+A3 | All three | 3 (non-memory) / 4 | `core_a123.sv`, `scheduler_a123.sv` + A2 and A3 files | `VARIANT=a123` |

All variant files live side by side on branch `final-project`, so there is no branch
switching: `make compile VARIANT=<name>` picks the files.

## What we measure, and with what

| Measurement | Question it answers | How | Depends on synthesis? |
|---|---|---|---|
| **Functional verification** | Does it still compute the right answer? | `sim/tb_regression.v` runs 3,490 generated programs; each result is checked against the Python golden model `sw/golden.py`. Run on RTL and on the gate-level netlist. | No (RTL); yes (netlist run) |
| **Cycle-exact check** | Does it save exactly the cycles it should? | `sim/compare_cycles.py --variant <design>` compares each case's cycle count against the baseline run of the same case | No |
| **Cycles per kernel** | How many clock cycles do matmul/matadd take? | `sim/legacy/tb_gpu.v` (the two real kernels) | No |
| **Maximum clock (period)** | How fast can it be clocked? | Design Compiler at the worst-case corner (SS 0.75 V, 125 °C), then PrimeTime signoff after ECO; shortest clean period wins | Yes |
| **Area** | How big is it? | PrimeTime / DC cell area | Yes |
| **Power** | How much power does it draw? | Gate-level simulation of 20 back-to-back kernel launches, then PrimeTime averages over the kernel windows | Yes |
| **Latency, energy, EDP** | What does a kernel cost end to end? | latency = cycles × period; energy = power × latency; EDP = energy × latency | Yes |

The test suite (3,490 cases):

- midterm families R01-R10 (random) and C01-C10 (corner cases): 1,039
- A1_01-A1_10: 817
- A2_01-A2_10: 817
- A3_01-A3_10: 817

Each family's goal and expected result is in the tables in
[`sim/README.md`](../../sim/README.md). Each optimization's ten families target the
paths it changes, and every design is run against all four suites.

## How the testing went

### Round 1: initial test

**What was run:**

- Each optimization on its own branch. Binary-search synthesis sweeps (5-7 periods per
  design).
- PrimeTime signoff, with the pulse-width and port-buffering ECO added for A2.
- Power at 1, 5 and 20 launches.
- Later, all six designs merged, and RTL plus netlist regressions on the full 3,490-case
  suite.

**Result:**

- All verification passed.
- The tables suggested A3 cost about +6% area and +5-7% power, and that A1+A2 came at
  baseline area.

**Data:**

- `results/a1/` (baseline and A1), `results/a2/`, `results/a3/`, `results/a12/`,
  `results/a123/`
- Six-way round-1 tables: [`results/README.md`](../../results/README.md#round-1-initial-test)

### Independent review

**What was done:**

- Every number in the round-1 tables was recomputed from the raw report files: all
  correct.
- The verification manifests were decompressed and re-checked: all claims hold.
- It found the real problem: **Design Compiler produced either a lean (~46.5k µm²) or a
  bloated (~49-53k µm²) netlist, apparently at random.**
  - Baseline, A1, A2 and A1+A2 happened to be lean at their chosen periods.
  - A3 and A1+A2+A3 never were.
  - So round-1 area and power comparisons mostly measured luck.

**It also found several report errors,** all now corrected:

- a wrong matadd prediction
- the sweep described as exhaustive when it is a binary search
- A3's speed limit never tested below 2.35 ns
- stale text in several places

**Data:**

- [`results/retest/round1_flop_modes.csv`](../../results/retest/round1_flop_modes.csv)
- [`results/retest/pt_eco_recheck/`](../../results/retest/pt_eco_recheck/)
- The "What the review found" section in
  [`results/README.md`](../../results/README.md#what-the-review-found-why-there-is-a-round-2)

### Round 2: first fix attempt

**What was run:**

- The bloated runs contained 1,000-2,000 "synchronous set/reset" flops
  (`DFFSSRX1_LVT`), so we forbade that cell (`NO_SSR=1`).
- All six designs on a fixed grid of 11 clock periods (2.10-2.60 ns): 66 synthesis
  runs.

**Result:**

- The flops disappeared, but the bloat did not.
- The per-run table showed the actual cause. Our script `syn/dc_synth.tcl`
  over-tightens timing by 3% during optimization, then runs a "keep re-compiling until
  clean" loop that **checked against the over-tightened target**.
- Whenever the first compile fell even slightly short of that stricter target, which is
  close to random from period to period, DC ran up to three extra re-compiles that
  upsized everything.
- All 54 runs that took that path were bloated; all 12 that did not were lean.

**Data:**

- [`results/retest/round2_nossr/round2_runs.csv`](../../results/retest/round2_nossr/round2_runs.csv)

### Round 3: fixed flow (final)

**What was run:**

- The same 66-run grid with the loop fixed (`INCR_REAL_CONSTRAINTS=1`: re-compiles only
  for real violations). The flop ban was kept, so only one setting changed from round 2.
- Each design's clock chosen by `scripts/select_period.sh`: shortest grid period that
  passes DC and then signs off clean in PrimeTime (the same rule as round 1).
- 20-launch power.
- The full 3,490-case suite on each new netlist.

**Result:**

- All six chosen netlists are lean, first-compile results, so they are now directly
  comparable.
- All verification passed again: 3,490/3,490 on each netlist, netlist cycles equal to
  RTL cycles, 0 cycle-rule violations.

**Data:**

- [`results/retest/README.md`](../../results/retest/README.md)
- `results/retest/round3/` (runs, sweeps, selection logs, verification)

## Final results (round 3)

| Design | Clock | Area | Power (matmul) | matmul latency | matmul energy | EDP | matadd latency | matadd energy |
|---|---|---|---|---|---|---|---|---|
| Baseline | 2.30 ns (434.8 MHz) | 46,619 µm² | 6.712 mW | 1,129.3 ns | 7.580 nJ | — | 409.4 ns | 2.872 nJ |
| A1 | 2.20 ns | -0.6% | +1.7% | -11.4% | -9.9% | -20.1% | -8.6% | -7.2% |
| A2 | 2.15 ns | +3.5% | +5.3% | -14.3% | -9.8% | -22.7% | -12.3% | -7.7% |
| A3 | 2.15 ns | -0.1% | +2.6% | -14.3% | -12.1% | -24.7% | -12.3% | -10.4% |
| A1+A2 | 2.20 ns | +5.2% | +6.0% | -19.3% | -14.5% | -31.1% | -10.8% | -5.7% |
| **A1+A2+A3** | 2.40 ns | +0.9% | -0.1% | **-20.7%** | **-20.8%** | **-37.2%** | -5.0% | -5.9% |

matmul cycles: 491 (baseline), 455, 450, 450, 414, 373. matadd cycles: 178, 170, 167,
167, 166, 162.

### What it means

- **Fewer states per instruction is the main win.** matmul is compute-bound (41
  instructions per block, 5 of them memory), so cycle savings show up almost fully.
  A1+A2+A3 cuts matmul from 491 to 373 cycles.
- **Merging states lengthens the critical path a little.**
  - A3 makes the ALU result combinational: the path runs from the register file
    through the ALU into the register file.
  - A2 moves the critical path into the memory-request arbitration.
  - Together (A1+A2+A3) the design could not sign off below 2.40 ns. It missed 2.30 ns
    by only 4.5 ps. So it gives back some of its cycle savings as a slower clock, and
    still comes out best on matmul.
- **A3 on its own costs essentially nothing in area.** Round 1 said otherwise only
  because of the synthesis-script flaw.
- **A2 costs some area** (+3.5%) for its earlier register read and memory request.
- **matadd behaves differently.** It is fetch-bound: the two cores share one
  instruction-memory channel, so arbitration absorbs most extra cycle savings. The
  designs with the fastest clocks (A2, A3) win there.
- **Energy follows area × latency.** Leakage is about 85% of power at 125 °C, so a
  design that finishes sooner at the same area uses less energy.

### Caveats to state in the report

- Ideal memory: one-cycle response, no memory power. With SRAM-like memory timing the
  savings shrink (`results/memory/README.md`).
- Power comes from zero-delay simulation (no glitch power). Netlists are pre-layout
  (ideal clock, wire-load models).
- The clock grid step is 0.05 ns (about 2%). Differences of one step are within
  synthesis noise. The "latency at equal clock" column in `results/retest/README.md`
  removes clock speed from the comparison.

## For the final report and slides

| Manual part | Where the material is |
|---|---|
| Part 1, RTL | Design table above; per-file "what changed" headers in `rtl/*_a1/_a2/_a3/_a12/_a123.sv`; `results/<design>/README.md` "For the final report" sections |
| Part 2, verification | Suite tables in `sim/README.md` (A1/A2/A3 families with goals and expected results); verification tables in `results/README.md` (round 1, RTL and netlist) and `results/retest/README.md` (round-3 netlists) |
| Part 3, synthesis and PrimeTime | `results/retest/README.md` (final frequency, area, power and methodology); explain the re-test path above as part of the methodology; paste reports from `results/retest/round3/runs/<design>/reports/qor.rpt`, `reports/timing.rpt`, `pt_reports_n20/{summary,power}.rpt` |
| Part 4, software model | `sw/golden.py`: `retired`/`memory_ops` counters and `a1/a2/a3/a12/a123_saving()` predict each design's exact cycle saving |
| README | Top-level `README.md`, plus the reproduce section in `results/retest/README.md` |

**Still to do before submission:**

- **Package `final-team-6/`** under 20 MB. `results/` is far larger, so trim it to
  reports, logs and compressed manifests, and place the synthesis and PrimeTime reports
  under `syn/` and `ptpx/` as the manual asks.
- **Paste the PPA reports** into the write-up.
- **Explain the two testbenches** (`sim/tb_regression.v` for verification,
  `sim/legacy/tb_gpu.v` for kernel cycles and power vectors).

## Where everything is

| What | Path |
|---|---|
| RTL (all designs) | `rtl/` |
| Testbenches and test generation | `sim/tb_regression.v`, `sim/cases.py`, `sim/run.py`, `sim/compare_cycles.py`, `sim/legacy/tb_gpu.v` |
| Golden model | `sw/golden.py` |
| Synthesis | `syn/dc_synth.tcl` (switches `NO_SSR`, `INCR_REAL_CONSTRAINTS`), `syn/sweep.sh` (`GRID`, `TAG`), `syn/constraints.sdc` |
| PrimeTime | `ptpx/pt_eco.tcl`, `ptpx/pt_power.tcl` |
| Flow scripts | `scripts/post_synth.sh`, `scripts/select_period.sh`, `scripts/power.sh`, `scripts/netlist_shards.sh` |
| Round-1 results | `results/a1/`, `a2/`, `a3/`, `a12/`, `a123/`, each with `runs/`, `sweeps/`, `verification/` |
| Rounds 2 and 3 (final PPA) | `results/retest/` |
| 3,490-case RTL/netlist manifests (round 1) | `results/a1/verification/suite_3490/` (including `baseline/`), `results/a2/...`, `results/a3/...`, `results/a12/verification/`, `results/a123/verification/` |
| 3,490-case netlist manifests (round 3) | `results/retest/round3/verification/` |

## Glossary

- **DC / PrimeTime (PT):** Synopsys Design Compiler (synthesis) and PrimeTime (timing
  and power signoff).
- **WNS:** worst negative slack. Positive means timing is met with that much margin.
- **ECO:** small post-synthesis netlist fixes (upsizing a driver, adding a buffer,
  swapping a flop to a faster cell). Each is kept only if timing stays met.
- **GLS:** gate-level simulation, i.e. simulating the synthesized netlist instead of the
  RTL.
- **Lean / bloated:** the two synthesis outcomes found in review. Bloated runs had
  gone through unnecessary re-compiles that upsized logic.
- **N=20 launches:** power is averaged over 20 back-to-back kernel runs with random
  data. In round 1, N=1 and N=5 runs agreed with N=20 within 0.25% for every design,
  so round 3 measures N=20 only.
- **EDP:** energy × delay. Lower is better, and it rewards both speed and efficiency.
- **Exact cycle rule:** for single-block, fixed-delay cases, the cycle saving must equal
  a formula from the golden model. For example, A1+A2+A3 must save 3 × instructions
  − memory instructions.
