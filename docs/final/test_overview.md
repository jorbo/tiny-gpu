# Final project: what we tested, what we found, and where the data is

An overview for the team. It explains what was run, in what order, why there was a
re-test, what the final numbers are, and where every piece of evidence lives. The
detailed reports it points to are:

- [`results/README.md`](../../results/README.md): the results index, round 1, and the
  review findings
- [`results/retest/README.md`](../../results/retest/README.md): rounds 2, 3 and 4, with
  the final numbers
- `results/<design>/README.md`: per-design detail from round 1. Their area, power and
  frequency numbers, and their "For the final report" sections, are superseded by round 4.

## TL;DR

- **Six designs were compared:** baseline, A1, A2, A3, A1+A2 and A1+A2+A3.
- **Correctness:** all six pass all 3,490 test cases, in RTL simulation and in
  gate-level simulation of the synthesized netlist. Each one saves exactly the number of
  cycles its state-machine change predicts.
- **Four measurement rounds.** The first round's area and power numbers turned out to
  be unreliable: a flaw in our synthesis script made Design Compiler bloat some runs at
  random. It took three more rounds to find and fully fix it. **Round 4 is final.**
- **All six designs close timing at 2.15-2.20 ns.** That spread is within noise, so the
  fair comparison is latency at an equal clock, which is just the cycle saving.
- **A1+A2+A3 has the lowest latency and energy.** matmul kernel latency -24.0% (also
  -24.0% at equal clock), energy -22.4%, energy-delay product -41.1% against the
  baseline, for +2.4% area and +2.1% power. On the memory-heavy matadd kernel it is
  -9.0% / -7.8%, tied with A1+A2 on latency.
- **Single optimizations at equal clock:** A1 -7.3%, A2 -8.4%, A3 -8.4% matmul latency.
  A3 came out smaller than A2 (+0.7% against +4.3% area), but area differences of a few
  percent are within synthesis spread.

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
| **Area** | How big is it? | Cell area. Headline numbers are PrimeTime after ECO; per-module breakdowns are Design Compiler's `area.rpt` | Yes |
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

The short version, one line per step:

1. **Round 1:** every design synthesized once. The area and power differences looked
   meaningful (A3 expensive, A1 cheap).
2. **Review (symptom):** for every design, synthesis produced either a lean (~46.5k µm²)
   or a bloated (~49-53k µm²) netlist depending on the period, essentially at random.
3. **Round 2 (wrong guess):** the bloated netlists had a special flop type, so we banned
   it. The flops vanished but the bloat stayed.
4. **Round 3 (cause 1):** a clean-up loop in our synthesis script checked a deliberately
   over-tightened timing target. We made it check the real target. Bloat dropped but
   did not disappear.
5. **Round 4 (cause 2):** the same loop also fired on tiny electrical-rule and hold
   misses that have targeted fixes, and re-optimized the whole design for them. We
   limited it to real timing violations. No bloated run appears in round 4.

Throughout, the RTL, the test suite, the clock-selection rule and the power method did
not change. Each script change was applied identically to all six designs.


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

### Round 3: flow fix, part 1

**What was run:**

- The same 66-run grid with the loop fixed (`INCR_REAL_CONSTRAINTS=1`: re-compiles only
  for real violations). The flop ban was kept, so only one setting changed from round 2.
- Each design's clock chosen by `scripts/select_period.sh`: shortest grid period that
  passes DC and then signs off clean in PrimeTime (the same rule as round 1).
- 20-launch power.
- The full 3,490-case suite on each new netlist.

**Result:**

- All six chosen netlists were lean, and all verification passed again.
- But 50 of the 66 runs still went through the clean-up loop, and nearly all of those
  came out bloated. The baseline's faster runs (2.20, 2.25 ns) failed synthesis timing
  after bloating, and A1+A2+A3's 2.25-2.35 ns runs bloated and then missed PrimeTime by
  4-29 ps. So those two were stuck at 2.30 and 2.40 ns. That made the single
  optimizations look about 4 points better than they are, and A1+A2+A3 about 3 points
  worse.

**Data:**

- `results/retest/round3/` (runs, sweeps, selection logs, verification)

### Round 4: flow fix, part 2 (final)

**What was run:**

- A diagnostic first: four bloated round-3 runs were repeated with one extra report
  listing what the clean-up loop was about to fix. None of the four had a setup (timing)
  violation. They had electrical-rule misses (slew or capacitance, from marginal, such
  as a slew of 0.12 ns against a 0.11 ns limit, to one net at 13.17 fF against 8.00 fF)
  and, in one run, two hold misses. The script answered each with a re-compile of the
  whole design, when it already had targeted fixes (upsize or buffer that one driver, a
  hold-only pass) a few lines later. Only these four runs were examined this way.
- The same grid with the loop limited to real timing violations (`INCR_SETUP_ONLY=1`),
  the other two switches kept.
- Clock selection, 20-launch power and the 3,490-case netlist regression as in round 3.

**Result:**

- No bloated run appears among the periods run: all 27 runs that pass DC skipped the
  loop and are 45.7-49.0k µm².
- Every design signs off in PrimeTime at the shortest period where DC passes.
- **The shorter periods that fail are a limit of our flow, not proven design limits.**
  There the first compile missed timing by 0-90 ps; the loop still runs for real timing
  misses, and it made timing worse (to -70 to -140 ps). A1+A2+A3 at 2.15 ns missed by
  under 5 ps before the loop. So "maximum frequency" here means "the shortest period
  this flow closes".
- A1, A2 and A3 came out with exactly the same netlists as in round 3 (gate for gate),
  so their round-3 measurements stand. (The round-4 copies are not committed, so this
  can only be re-checked by re-running synthesis.) Baseline, A1+A2 and A1+A2+A3 got faster netlists
  and were re-measured and re-verified: 3,490/3,490 each, netlist cycles equal to RTL
  cycles, 0 cycle-rule violations for all five variants against the new baseline.
- The grid was cut short when a session ended (36 of 66 runs). Each design has every
  period from 2.10 ns up to one step past its selected one, which is all the selection
  needs. Missing: nothing at 2.50-2.60 ns for any design, and A1+A2+A3 above 2.25 ns
  (full list in `results/retest/README.md`).

**Data:**

- [`results/retest/README.md`](../../results/retest/README.md)
- `results/retest/round4/` (runs, sweeps, per-run table, selection logs, verification)

## Final results (round 4)

Absolute values (PrimeTime after ECO; power is the 20-launch average):

| Design | Period (MHz) | Setup slack | Area (µm²) | Power matmul (mW) | matmul cycles | matmul latency | matmul energy | matmul latency at 2.20 ns | matadd latency | matadd energy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 2.20 ns (454.5) | +62 ps | 46,227 | 6.784 | 491 | 1,080.2 ns | 7.328 nJ | 1,080.2 ns | 391.6 ns | 2.773 nJ |
| A1 | 2.20 ns (454.5) | +49 ps | 46,340 | 6.823 | 455 | 1,001.0 ns | 6.830 nJ | 1,001.0 ns | 374.0 ns | 2.666 nJ |
| A2 | 2.15 ns (465.1) | +27 ps | 48,230 | 7.066 | 450 | 967.5 ns | 6.837 nJ | 990.0 ns | 359.1 ns | 2.651 nJ |
| A3 | 2.15 ns (465.1) | +42 ps | 46,555 | 6.885 | 450 | 967.5 ns | 6.662 nJ | 990.0 ns | 359.1 ns | 2.573 nJ |
| A1+A2 | 2.15 ns (465.1) | +41 ps | 48,436 | 7.114 | 414 | 890.1 ns | 6.332 nJ | 910.8 ns | 356.9 ns | 2.644 nJ |
| A1+A2+A3 | 2.20 ns (454.5) | +48 ps | 47,357 | 6.926 | 373 | 820.6 ns | 5.684 nJ | 820.6 ns | 356.4 ns | 2.557 nJ |

Against the baseline:

| Design | Area | Power (matmul) | matmul latency | at equal clock | matmul energy | EDP | matadd latency | matadd energy |
|---|---|---|---|---|---|---|---|---|
| A1 | +0.2% | +0.6% | -7.3% | -7.3% | -6.8% | -13.6% | -4.5% | -3.8% |
| A2 | +4.3% | +4.2% | -10.4% | -8.4% | -6.7% | -16.4% | -8.3% | -4.4% |
| A3 | +0.7% | +1.5% | -10.4% | -8.4% | -9.1% | -18.6% | -8.3% | -7.2% |
| A1+A2 | +4.8% | +4.9% | -17.6% | -15.7% | -13.6% | -28.8% | -8.9% | -4.6% |
| **A1+A2+A3** | +2.4% | +2.1% | **-24.0%** | **-24.0%** | **-22.4%** | **-41.1%** | -9.0% | **-7.8%** |

matadd cycles: 178 (baseline), 170, 167, 167, 166, 162.

### Read these numbers with care

- **Cycle counts are exact** and do not depend on synthesis.
- **Clock differences are not significant.** Subtracting each netlist's leftover slack
  from its period gives 2.11-2.15 ns for all six, less than one 0.05 ns grid step apart.
  Use the "at equal clock" column to compare designs.
- **Area and power differences of a few percent are within synthesis spread.** We ran
  one synthesis per design and period, and one design's area varies by up to 3.7%
  across its own passing periods.
- **The speed limits come from our flow** (see round 4 above).
- Ideal memory: one-cycle response, no memory power. With SRAM-like memory timing the
  savings shrink (`results/memory/README.md`).
- Power comes from zero-delay simulation (no glitch power). Netlists are pre-layout
  (ideal clock, wire-load models).

### What it means

- **Fewer states per instruction is the whole win.** All six designs close timing at
  about the same clock, so latency follows the cycle counts. matmul is compute-bound
  (41 instructions per block, 5 of them memory): A1+A2+A3 cuts it from 491 to 373
  cycles, -24.0%.
- **The optimizations did not measurably slow the clock.** The critical path moves:
  - Baseline and A1: register file → ALU → ALU output register.
  - A3 and A1+A2+A3: register file → ALU → register-file write (the ALU result is now
    combinational).
  - A2 and A1+A2: the memory-request arbitration in the data-memory controller.
- **Area cost is small.** Every design is within +5% of the baseline. A1+A2+A3 is
  +2.4% in this run, with a larger register file (A3's combinational write-back). The
  ranking among A1, A2 and A3 on area is not reliable at this resolution.
- **matadd behaves differently.** It is fetch-bound: the two cores share one
  instruction-memory channel, so arbitration absorbs most extra cycle savings. Every
  design from A2 up lands at -8.3% to -9.0%.
- **Energy follows area × latency.** Leakage is about 85% of power at 125 °C, so a
  design that finishes sooner at nearly the same area uses less energy.
- **Round 1 got several of these wrong** (A3 expensive and slow, A1 faster and smaller).
  The table "What the re-test changes" in `results/retest/README.md` lists each one.
  This is worth a slide: one synthesis run per design is not a measurement, and that
  applies to round 4's small area differences too.

## For the final report and slides

| Manual part | Where the material is |
|---|---|
| Part 1, RTL | Design table above; per-file "what changed" headers in `rtl/*_a1/_a2/_a3/_a12/_a123.sv`; the RTL parts of `results/<design>/README.md` "For the final report" sections (their PPA parts are round 1, superseded) |
| Part 2, verification | Suite tables in `sim/README.md` (A1/A2/A3 families with goals and expected results); verification tables in `results/README.md` (round 1, RTL and netlist) and `results/retest/README.md` (final netlists) |
| Part 3, synthesis and PrimeTime | `results/retest/README.md` (final frequency, area, power and methodology); explain the re-test path above as part of the methodology; paste reports from the final run folders (`reports/qor.rpt`, `reports/timing.rpt`, `pt_reports_n20/{summary,power}.rpt`): `results/retest/round4/runs/` for baseline, A1+A2 and A1+A2+A3, and `results/retest/round3/runs/` for A1, A2 and A3 |
| Part 4, software model | `sw/golden.py`: `retired`/`memory_ops` counters and `a1/a2/a3/a12/a123_saving()` predict each design's exact cycle saving; functional outputs are unchanged by every optimization |
| README | Top-level `README.md`, plus the reproduce section in `results/retest/README.md` |

**Still to do before submission:**

- **Package `final-team-6/`** under 20 MB. `results/` is far larger, so trim it to
  reports, logs and compressed manifests, and place the synthesis and PrimeTime reports
  under `syn/` and `ptpx/` as the manual asks.
- **Paste the PPA reports** into the write-up.
- **Explain the two testbenches** (`sim/tb_regression.v` for verification,
  `sim/legacy/tb_gpu.v` for kernel cycles and power vectors).
- **Write the report and slides** themselves.
- **Part 1:** a per-module explanation of the baseline, and the two baseline bug fixes
  (partial-block PC selection, CMP flag ordering) with their justification.
- **Parts 2 and 3:** state which RTL files are not used by each design (each variant
  replaces some baseline files; `make compile VARIANT=...` picks them).
- **Part 4:** the software metric and how each optimization affects the model's outputs
  (functional outputs unchanged; cycle predictions per design).
- **A reproduction README for the submission** covering RTL simulation, verification,
  synthesis (with the three flow switches, see `syn/README.md`), PrimeTime and the
  software checks.
- The manual PDF in `docs/final/` is not tracked in git.

## Where everything is

| What | Path |
|---|---|
| RTL (all designs) | `rtl/` |
| Testbenches and test generation | `sim/tb_regression.v`, `sim/cases.py`, `sim/run.py`, `sim/compare_cycles.py`, `sim/legacy/tb_gpu.v` |
| Golden model | `sw/golden.py` |
| Synthesis | `syn/dc_synth.tcl` (switches `NO_SSR`, `INCR_REAL_CONSTRAINTS`, `INCR_SETUP_ONLY`), `syn/sweep.sh` (`GRID`, `TAG`), `syn/constraints.sdc` |
| PrimeTime | `ptpx/pt_eco.tcl`, `ptpx/pt_power.tcl` |
| Flow scripts | `scripts/post_synth.sh`, `scripts/select_period.sh`, `scripts/power.sh`, `scripts/netlist_shards.sh` |
| Round-1 results | `results/a1/`, `a2/`, `a3/`, `a12/`, `a123/`, each with `runs/`, `sweeps/`, `verification/` |
| Rounds 2 to 4 (final PPA) | `results/retest/`; final runs: `round4/runs/{baseline_ss_lh_cg_2.20,a12_ss_lh_cg_2.15,a123_ss_lh_cg_2.20}` and `round3/runs/{a1_ss_lh_cg_2.20,a2_ss_lh_cg_2.15,a3_ss_lh_cg_2.15}` |
| 3,490-case RTL/netlist manifests (round 1) | `results/a1/verification/suite_3490/` (including `baseline/`), `results/a2/...`, `results/a3/...`, `results/a12/verification/`, `results/a123/verification/` |
| 3,490-case netlist manifests (final netlists) | `results/retest/round4/verification/` (baseline, A1+A2, A1+A2+A3 and all cycle checks), `results/retest/round3/verification/` (A1, A2, A3) |

## Glossary

- **PPA:** performance, power and area.
- **Kernel (matmul, matadd):** the two test programs, matrix multiply and matrix add.
- **SS corner (0.75 V, 125 °C):** the slow, worst-case library conditions. All timing,
  area and power numbers are at this corner.
- **Setup / hold:** the two timing checks. Setup: data must arrive before the clock
  edge (limits the clock speed). Hold: data must not change too soon after it.
- **Slack:** how much a timing check is met by. Positive is good.
- **DC pass:** setup slack >= 0, no setup failures, no hold violations and no
  electrical-rule violations after synthesis.
- **Signoff:** the final PrimeTime timing check after ECO; a period is used only if it
  is clean there.
- **Grid step:** the synthesis periods are 0.05 ns apart (2.10, 2.15, ... 2.60 ns).
- **Electrical-rule (DRC) misses:** slew (how fast a signal transitions) or capacitance
  (load on a net) above the library limit.
- **`DFFSSR`:** a flop type with built-in synchronous set/reset; banned in rounds 2-4.

- **DC / PrimeTime (PT):** Synopsys Design Compiler (synthesis) and PrimeTime (timing
  and power signoff).
- **WNS:** worst negative slack. Positive means timing is met with that much margin.
- **ECO:** small post-synthesis netlist fixes (upsizing a driver, adding a buffer,
  swapping a flop to a faster cell). Each is kept only if timing stays met.
- **GLS:** gate-level simulation, i.e. simulating the synthesized netlist instead of the
  RTL.
- **Lean / bloated:** the two synthesis outcomes found in review. Bloated runs had
  gone through unnecessary whole-design re-compiles that upsized logic (about +2-6k µm²).
- **N=20 launches:** power is averaged over 20 back-to-back kernel runs with random
  data. In round 1, N=1 and N=5 runs agreed with N=20 within 0.25% for every design,
  so rounds 3 and 4 measure N=20 only.
- **EDP:** energy × delay. Lower is better, and it rewards both speed and efficiency.
- **Exact cycle rule:** for single-block, fixed-delay cases, the cycle saving must equal
  a formula from the golden model. For example, A1+A2+A3 must save 3 × instructions
  − memory instructions.
