# Re-test: controlled re-synthesis of all six designs

This folder holds measurement rounds 2, 3 and 4, and the evidence behind them.
For the plain-language story see [`docs/final/test_overview.md`](../../docs/final/test_overview.md).
For round 1 see [`../README.md`](../README.md).

**Bottom line.** Use the **round 4** numbers ([jump](#round-4-finish-the-flow-fix-final)) for frequency, area, power and
energy. Round 3 fixed part of the synthesis-flow problem and round 4 most of the rest. What is
still limited by the flow is listed under [Limits of round 4](#limits-of-round-4).
Cycle counts and functional verification come from RTL and are the same in every round.

## Why a re-test was needed

Round 1 took each design at the period found by a binary-search sweep. An independent
review then showed that Design Compiler (DC) lands in one of two outcomes:

- a **lean** netlist of about 46-47k µm²
- a **bloated** netlist of about 49-53k µm², which in round 1 also carried
  1,000-2,000 `DFFSSRX1_LVT` flops with extra clock power

Which outcome a run lands in changes from one period to the next. In round 1 the
baseline, A1, A2 and A1+A2 happened to be lean at their selected periods, while A3 and
A1+A2+A3 never were. So the round-1 area and power differences mostly measured luck.
Evidence: [`round1_flop_modes.csv`](round1_flop_modes.csv).

## Round 2: forbid the flop type (NO_SSR)

**Setup.** `syn/dc_synth.tcl` with `NO_SSR=1` (`set_dont_use` on all six `DFFSSR*`
library cells). A fixed grid of 11 periods, 2.10-2.60 ns, for all six designs (66 DC
runs), via `syn/sweep.sh` with `GRID=...`. Everything else as in round 1.

**Result.** The `DFFSSR` flops disappeared in all 66 netlists, but the area was still
bimodal. The flops were a symptom, not the cause.

**Root cause** (from [`round2_nossr/round2_runs.csv`](round2_nossr/round2_runs.csv)):

- `dc_synth.tcl` over-constrains setup by 3% of the period during optimization
  (`SYN_MARGIN`), then runs an "incremental passes until clean" loop. That loop checked
  for violations while the 3% margin was still applied.
- Whenever the first compile landed anywhere short of the extra 3%, which varies from
  one period to the next, up to three `compile_ultra -incremental` passes ran and
  upsized logic across the design.
- In round 2, all 54 runs that took the incremental path were 48.4-52.7k µm². All 12
  that skipped it were 46.0-48.5k µm².

## Round 3: fix the flow, part 1 (NO_SSR + INCR_REAL_CONSTRAINTS)

> Superseded by round 4 for baseline, A1+A2 and A1+A2+A3. The round-3 A1, A2 and A3
> netlists are identical to round 4's and stay in use.

**Setup.**

- `INCR_REAL_CONSTRAINTS=1` (new, `syn/dc_synth.tcl`) removes the 3% margin before the
  loop, so incremental passes run only when the real constraints are violated. `NO_SSR=1`
  is kept, so round 3 differs from round 2 in exactly one setting.
- Same 66-run grid ([`round3/round3_runs.csv`](round3/round3_runs.csv) records, per run,
  the real violations left after the first compile and whether incremental passes ran).
- Period selection with [`scripts/select_period.sh`](../../scripts/select_period.sh):
  starting from the shortest DC pass, run `scripts/post_synth.sh` (gate-level identity
  check, PrimeTime ECO, PrimeTime timing probe) until setup and hold are >= 0 with no
  violators. This is the round-1 rule, now over every grid point. Logs:
  `round3/select_<design>.log`.
- Power: `LAUNCHES=20 scripts/power.sh`, the same method as round 1 (20 back-to-back
  kernel launches, kernel windows only, every launch checked).
- Netlist regression: the full 3,490-case suite on every new ECO netlist.

**What changed.** Runs with no real violations after the first compile now stay lean.
50 of 66 runs still went through the incremental loop, and 47 of those ended above
49k µm². ("Bloated" here means "went through the loop": the two groups' areas overlap
slightly, 48.8-52.9k against 46.0-48.9k.) Round 3 read that as real optimization work.
The round-4 diagnostic showed that in the cases examined the triggers were slew,
capacitance or hold misses, not setup.

**All six selected round-3 netlists are lean, first-compile results** with 0 `DFFSSR`
flops, so their areas are directly comparable.

### Frequency selection

| Design | Shortest DC pass | PrimeTime after ECO | Selected |
|---|---|---|---|
| Baseline | 2.30 | clean (setup +0.048) | **2.30 ns** |
| A1 | 2.20 | clean (+0.049) | **2.20 ns** |
| A2 | 2.15 | clean (+0.027) | **2.15 ns** |
| A3 | 2.15 | clean (+0.042) | **2.15 ns** |
| A1+A2 | 2.20 | clean (+0.032) | **2.20 ns** |
| A1+A2+A3 | 2.25 | 2.25: setup -0.0039 (20 endpoints); 2.30: -0.0045 (5); 2.35: -0.0287 (51); 2.40: clean (+0.072) | **2.40 ns** |

The DC sweep CSVs are `round3/sweep_ss_lh_cg_*.csv`. The A1+A2+A3 rejected-period
evidence is in `round3/runs/a123_ss_lh_cg_{2.25,2.30,2.35}_rejected/`. A1+A2+A3's
2.25-2.35 ns runs were bloated incremental runs that missed PrimeTime by 4-29 ps, and
its first lean run is at 2.40 ns.

### PPA (PrimeTime post-ECO, N=20 power)

| Design | Period (ns) | MHz | Setup / hold WNS (ns) | Area (µm²) | Power matmul / matadd (mW) | matmul dynamic / leakage (mW) |
|---|---:|---:|---|---:|---|---|
| Baseline | 2.30 | 434.8 | +0.048 / +0.091 | 46,619.2 | 6.712 / 7.015 | 0.956 / 5.756 |
| A1 | 2.20 | 454.5 | +0.049 / +0.091 | 46,340.1 (-0.6%) | 6.823 / 7.129 (+1.7%) | 1.010 / 5.813 |
| A2 | 2.15 | 465.1 | +0.027 / +0.091 | 48,229.9 (+3.5%) | 7.066 / 7.383 (+5.3%) | 1.041 / 6.026 |
| A3 | 2.15 | 465.1 | +0.042 / +0.091 | 46,554.9 (-0.1%) | 6.885 / 7.166 (+2.6%) | 1.033 / 5.852 |
| A1+A2 | 2.20 | 454.5 | +0.032 / +0.091 | 49,045.7 (+5.2%) | 7.112 / 7.419 (+6.0%) | 1.036 / 6.075 |
| A1+A2+A3 | 2.40 | 416.7 | +0.072 / +0.091 | 47,026.0 (+0.9%) | 6.706 / 6.951 (-0.1%) | 0.950 / 5.756 |

Percentages in the power column are for matmul.

### Latency and energy (gate level, ECO netlist, legacy kernel testbench)

Energy per launch = N=20 kernel-window average power × cycles × period. EDP = matmul
energy × matmul latency.

| Design | matmul cycles | matmul latency (ns) | matmul energy (nJ) | matmul EDP (nJ·ns) | matadd cycles | matadd latency (ns) | matadd energy (nJ) | matmul latency at 2.30 ns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 491 | 1,129.3 | 7.580 | 8,560 | 178 | 409.4 | 2.872 | 1,129.3 |
| A1 | 455 | 1,001.0 (-11.4%) | 6.830 (-9.9%) | 6,837 (-20.1%) | 170 | 374.0 (-8.6%) | 2.666 (-7.2%) | 1,046.5 (-7.3%) |
| A2 | 450 | 967.5 (-14.3%) | 6.837 (-9.8%) | 6,615 (-22.7%) | 167 | 359.1 (-12.3%) | 2.651 (-7.7%) | 1,035.0 (-8.4%) |
| A3 | 450 | 967.5 (-14.3%) | 6.662 (-12.1%) | 6,445 (-24.7%) | 167 | 359.1 (-12.3%) | **2.573 (-10.4%)** | 1,035.0 (-8.4%) |
| A1+A2 | 414 | 910.8 (-19.3%) | 6.477 (-14.5%) | 5,900 (-31.1%) | 166 | 365.2 (-10.8%) | 2.709 (-5.7%) | 952.2 (-15.7%) |
| **A1+A2+A3** | **373** | **895.2 (-20.7%)** | **6.003 (-20.8%)** | **5,374 (-37.2%)** | 162 | 388.8 (-5.0%) | 2.703 (-5.9%) | **857.9 (-24.0%)** |

### Where the area goes (DC `reports/area.rpt`, µm², all instances)

| Module | Baseline | A1 | A2 | A3 | A1+A2 | A1+A2+A3 |
|---|---:|---:|---:|---:|---:|---:|
| `alu_instance` | 13,474 | 13,070 | 14,262 | 13,474 | 14,486 | 13,123 |
| `register_instance` | 14,757 | 14,716 | 15,156 | 15,325 | 15,850 | 16,285 |
| `pc_instance` | 1,651 | 1,638 | 1,738 | 1,095 | 1,739 | 1,093 |
| `lsu_instance` | 3,566 | 3,488 | 3,609 | 3,572 | 3,607 | 3,626 |
| `decoder_instance` | 518 | 505 | 524 | 514 | 527 | 510 |
| `fetcher_instance` | 565 | 564 | 565 | 562 | 574 | 566 |
| `scheduler_instance` | 568 | 593 | 552 | 534 | 562 | 575 |
| DC total | 46,539.6 | 46,269.7 | 48,144.8 | 46,513.9 | 48,933.9 | 46,991.5 |

**Critical paths (DC):**

- Baseline and A1: register file → ALU output register (arrival 2.09 and 1.99 ns).
- A3 and A1+A2+A3: register file → combinational ALU → register-file write (1.96 and
  2.16 ns). This is the path A3 creates.
- A2 and A1+A2: the data-memory controller's request arbitration
  (`current_consumer_reg` → `mem_read_address_reg`, 1.97 and 2.02 ns).

### Verification of the round-3 netlists

| Check | Baseline | A1 | A2 | A3 | A1+A2 | A1+A2+A3 |
|---|---|---|---|---|---|---|
| ECO netlist `--suite all` (3,490), own period | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| Netlist `compare_cycles --variant <design>` | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| Netlist cycles equal to RTL cycles | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| Gate-level identity check (matmul cycles) | 491 | 455 | 450 | 450 | 414 | 373 |
| 20-launch power runs (every launch checked) | PASS | PASS | PASS | PASS | PASS | PASS |

RTL results are unchanged from round 1 (RTL does not depend on synthesis). Manifests are
in `round3/verification/netlist_<design>/` and the cycle checks in
`round3/verification/netlist_<design>_compare_cycles.txt`.

## Round 4: finish the flow fix (final)

**Why.** In round 3, 50 of 66 runs still went through the re-optimization loop, including
every A1+A2+A3 run below 2.40 ns and every baseline run except 2.30 ns. Four of them
were re-run with one added report listing the violations present just before the loop
(`reports/pre_incremental_violators.rpt`, now written by every run; the four reports are
in [`round3_diagnostic/`](round3_diagnostic/)). **None had a setup violation.** What
triggered the loop:

| Diagnostic run | Violations before the loop | Area after the loop |
|---|---|---|
| Baseline 2.40 ns | 2 transition (0.12 vs 0.11 ns), 1 capacitance (8.02 vs 8.00 fF) | 50,649 |
| A1 2.35 ns | 5 transition, each under 0.005 ns | 50,393 |
| A3 2.40 ns | 1 transition, 2 hold (-0.08, -0.07 ns) | 48,906 |
| A1+A2 2.25 ns | 1 capacitance (13.17 vs 8.00 fF) | 52,922 |

Each `compile_ultra -incremental` then re-optimized the whole design and added 2-6k µm².
The flow already has targeted fixes for these violation types (`fix_drc`, which upsizes
or buffers the one driver, and a hold-only compile), and they run right after the loop.
Only these four runs were examined this way. Across round 3, 32 of the 50 loop runs had
more than four violators before the loop (`round3/round3_runs.csv`), and their types
were not recorded, so "no setup violation" is shown for the four cases, not for all 50.

**Setup.**

- `INCR_SETUP_ONLY=1` (new, `syn/dc_synth.tcl`): the full re-optimization loop runs
  only for real setup violations. `NO_SSR=1` and `INCR_REAL_CONSTRAINTS=1` are kept, so
  round 4 differs from round 3 in exactly one setting, applied to all six designs.
- Same period grid, selection rule (`scripts/select_period.sh`), power method (N=20) and
  3,490-case netlist regression as round 3.
- **The grid is incomplete.** The session ended mid-run, so 36 of 66 runs completed
  ([`round4/round4_runs.csv`](round4/round4_runs.csv)): baseline and A1 at 2.10-2.25 and
  2.45; A2 at 2.10-2.45; A3 and A1+A2 at 2.10-2.35 and 2.45; A1+A2+A3 at 2.10-2.25
  only. Nothing was run at 2.50-2.60 ns. Every design has all periods from 2.10 ns
  through its selected period plus one step, which is what the selection rule needs
  (start at the shortest DC pass, stop at the first PrimeTime-clean one).

**What changed.**

- All 27 DC-passing runs had no setup violation after the first compile, skipped the
  re-optimization loop, and are 45.7-49.0k µm². Six of them (the 2.45 ns runs and A3
  2.35) ran the hold-only fix. No bloated run appears among the periods that were run.
- The 9 DC-failing runs (2.10-2.15 ns) did have setup violations after the first
  compile and went through the loop. They are 49.6-50.9k µm². See
  [Limits of round 4](#limits-of-round-4): the loop made their timing worse.
- A1 2.20 ns, A2 2.15 ns and A3 2.15 ns are gate-identical to their round-3 netlists
  (DC and ECO netlists compared with header comments stripped), so their round-3
  PrimeTime, power and regression results are reused, not re-run. The round-4 copies of
  those three netlists are not committed (they are in the untracked `build/sweeps_r4/`),
  so this identity can only be re-checked by re-running DC.
- Baseline, A1+A2 and A1+A2+A3 got new, faster netlists.
- All six final runs are clean: DC reports 0 hold, transition and capacitance
  violations, and the PrimeTime probe has 0 violators.

### Frequency selection

| Design | DC fails at | Shortest DC pass | PrimeTime after ECO | Selected | Round 3 |
|---|---|---|---|---|---|
| Baseline | 2.10, 2.15 | 2.20 | clean (setup +0.062) | **2.20 ns** | 2.30 |
| A1 | 2.10, 2.15 | 2.20 | clean (+0.049) | **2.20 ns** | 2.20 (same netlist) |
| A2 | 2.10 | 2.15 | clean (+0.027) | **2.15 ns** | 2.15 (same netlist) |
| A3 | 2.10 | 2.15 | clean (+0.042) | **2.15 ns** | 2.15 (same netlist) |
| A1+A2 | 2.10 | 2.15 | clean (+0.041) | **2.15 ns** | 2.20 |
| A1+A2+A3 | 2.10, 2.15 | 2.20 | clean (+0.048) | **2.20 ns** | 2.40 |

Every design signs off in PrimeTime at its shortest DC-passing period, with no
PrimeTime near-misses. Logs: `round4/select_<design>.log`.

"Period minus PrimeTime setup slack" for the selected netlists: baseline 2.138, A1
2.151, A2 2.123, A3 2.108, A1+A2 2.109, A1+A2+A3 2.152 ns. **All six designs close
within about 45 ps of each other, less than one 50 ps grid step. The clock differences
in this table are not significant**; compare designs with the equal-clock latency column
below.

### Limits of round 4

- **The DC failures are flow-limited, not design limits.** At the failing periods the
  first compile missed setup by 0.00-0.09 ns; the re-optimization loop then ran (it
  still runs for setup violations) and left timing *worse*:

  | Run | Worst setup slack after first compile (endpoints) | DC WNS after the loop |
  |---|---|---|
  | Baseline 2.15 | -0.06 (56) | -0.10 |
  | A1 2.15 | -0.03 (32) | -0.11 |
  | A2 2.10 | -0.09 (77) | -0.13 |
  | A3 2.10 | -0.05 (317) | -0.12 |
  | A1+A2 2.10 | -0.02 (37) | -0.14 |
  | A1+A2+A3 2.15 | under 0.005 (92) | -0.07 |

  A1+A2+A3 at 2.15 ns was a near-miss. A better recovery step might close some of these,
  so the selected periods are "the shortest that this flow closes", not proven maxima.
  Reports: [`round4/pre_incremental/`](round4/pre_incremental/).
- **One synthesis run per design and period.** Across its passing round-4 periods one
  design's DC area varies by up to 3.7% (A2 47.3-49.0k, A1+A2 47.4-48.9k µm²). Area and
  power differences of a few percent between designs, and the per-module breakdown, are
  within that spread.
- **Stopping rule.** The synthesis script was changed three times (rounds 2, 3, 4) and
  we stopped when the bimodal behaviour was gone. Each change was a global switch
  applied identically to all six designs; the selection rule, power method and test
  suite did not change after round 1; only `syn/dc_synth.tcl` differs between the
  round-3 and round-4 flows. Round 4 moved the baseline two steps faster, which
  *reduced* every variant's gain against it.
- The three switches default to 0, so `syn/dc_synth.tcl` run without them is still the
  round-1 flow (see `syn/README.md`).

### PPA (PrimeTime post-ECO, N=20 power)

| Design | Period (ns) | MHz | Setup / hold WNS (ns) | Area (µm²) | Power matmul / matadd (mW) | matmul dynamic / leakage (mW) |
|---|---:|---:|---|---:|---|---|
| Baseline | 2.20 | 454.5 | +0.062 / +0.091 | 46,226.8 | 6.784 / 7.081 | 1.001 / 5.783 |
| A1 | 2.20 | 454.5 | +0.049 / +0.091 | 46,340.1 (+0.2%) | 6.823 / 7.129 (+0.6%) | 1.010 / 5.813 |
| A2 | 2.15 | 465.1 | +0.027 / +0.091 | 48,229.9 (+4.3%) | 7.066 / 7.383 (+4.2%) | 1.041 / 6.026 |
| A3 | 2.15 | 465.1 | +0.042 / +0.091 | 46,554.9 (+0.7%) | 6.885 / 7.166 (+1.5%) | 1.033 / 5.852 |
| A1+A2 | 2.15 | 465.1 | +0.041 / +0.091 | 48,435.8 (+4.8%) | 7.114 / 7.408 (+4.9%) | 1.063 / 6.051 |
| A1+A2+A3 | 2.20 | 454.5 | +0.048 / +0.091 | 47,356.7 (+2.4%) | 6.926 / 7.173 (+2.1%) | 1.050 / 5.876 |

Percentages in the power column are for matmul.

### Latency and energy (gate level, ECO netlist, legacy kernel testbench)

Energy per launch = N=20 kernel-window average power × cycles × period. EDP = matmul
energy × matmul latency.

| Design | matmul cycles | matmul latency (ns) | matmul energy (nJ) | matmul EDP (nJ·ns) | matadd cycles | matadd latency (ns) | matadd energy (nJ) | matmul latency at 2.20 ns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 491 | 1,080.2 | 7.328 | 7,916 | 178 | 391.6 | 2.773 | 1,080.2 |
| A1 | 455 | 1,001.0 (-7.3%) | 6.830 (-6.8%) | 6,837 (-13.6%) | 170 | 374.0 (-4.5%) | 2.666 (-3.8%) | 1,001.0 (-7.3%) |
| A2 | 450 | 967.5 (-10.4%) | 6.837 (-6.7%) | 6,615 (-16.4%) | 167 | 359.1 (-8.3%) | 2.651 (-4.4%) | 990.0 (-8.4%) |
| A3 | 450 | 967.5 (-10.4%) | 6.662 (-9.1%) | 6,445 (-18.6%) | 167 | 359.1 (-8.3%) | 2.573 (-7.2%) | 990.0 (-8.4%) |
| A1+A2 | 414 | 890.1 (-17.6%) | 6.332 (-13.6%) | 5,636 (-28.8%) | 166 | 356.9 (-8.9%) | 2.644 (-4.6%) | 910.8 (-15.7%) |
| **A1+A2+A3** | **373** | **820.6 (-24.0%)** | **5.684 (-22.4%)** | **4,664 (-41.1%)** | 162 | **356.4 (-9.0%)** | **2.557 (-7.8%)** | **820.6 (-24.0%)** |

### Where the area goes (DC `reports/area.rpt`, µm², all instances)

A1, A2 and A3 columns are in the round-3 table above (same netlists). Differences of a
few hundred µm² per module are within run-to-run spread (see Limits).

| Module | Baseline 2.20 | A1+A2 2.15 | A1+A2+A3 2.20 |
|---|---:|---:|---:|
| `alu_instance` | 13,123 | 14,321 | 13,277 |
| `register_instance` | 14,703 | 15,158 | 16,340 |
| `pc_instance` | 1,637 | 1,749 | 1,094 |
| `lsu_instance` | 3,492 | 3,605 | 3,627 |
| `decoder_instance` | 506 | 525 | 510 |
| `fetcher_instance` | 563 | 564 | 564 |
| `scheduler_instance` | 606 | 563 | 575 |
| DC total | 46,163.5 | 48,270.6 | 47,325.4 |

**Critical paths (DC):**

- Baseline and A1: register file → ALU output register (arrival 1.98 and 1.99 ns).
- A3 and A1+A2+A3: register file → combinational ALU → register-file write (1.96 and
  2.00 ns). This is the path A3 creates. A1+A2+A3's register file is 1.6k µm² larger
  than the baseline's, and its PC 0.5k smaller (no registered `next_pc`).
- A2 and A1+A2: the data-memory controller's request arbitration
  (`current_consumer_reg` → `mem_read_address_reg` / `mem_write_data_reg`, 1.97 and
  1.96 ns).

### Verification of the round-4 netlists

| Check | Baseline | A1 | A2 | A3 | A1+A2 | A1+A2+A3 |
|---|---|---|---|---|---|---|
| ECO netlist `--suite all` (3,490), own period | 3,490 | 3,490 ³ | 3,490 ³ | 3,490 ³ | 3,490 | 3,490 |
| Netlist `compare_cycles --variant <design>` vs round-4 baseline netlist | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| Netlist cycles equal to RTL cycles | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| Gate-level identity check (matmul cycles) | 491 | 455 | 450 | 450 | 414 | 373 |
| 20-launch power runs (every launch checked) | PASS | PASS ³ | PASS ³ | PASS ³ | PASS | PASS |

³ Round-3 run of the identical netlist (`round3/verification/`, `round3/runs/`). The
cycle checks for A1, A2 and A3 were recomputed against the round-4 baseline manifests.
New manifests and cycle checks: `round4/verification/`.

## What the re-test changes about the round-1 conclusions

| Round-1 claim | Round 4 (final) |
|---|---|
| A3 costs +6.7% area and +4.6% power, and slows the clock | **No.** +0.7% area, +1.5% power, and it closes at 2.15 ns, within noise of the baseline's 2.20. |
| A1+A2+A3 costs +6% area / +7% power | **Smaller:** +2.4% area, +2.1% power, at the baseline's clock. |
| A1+A2 at baseline area and power | **Not shown.** +4.8% area, +4.9% power in this run. |
| A2 at baseline area | **Not shown.** +4.3% area, +4.2% power in this run. |
| A1 raises the clock by 4% and shrinks area by 4% | **No.** Same clock and area as baseline (+0.2%). Its gain is the cycle saving. |
| A1 alone has the lowest matadd energy | **No.** A1 is -3.8%; A1+A2+A3 (-7.8%) and A3 (-7.2%) are lowest. |
| A1+A2+A3 is best on matmul | **Yes, and by more:** -24.0% latency, -22.4% energy, -41.1% EDP. |

Round 3 against round 4: round 3 had the baseline at 2.30 ns and A1+A2+A3 at 2.40 ns,
both limited by leftover bloated runs. That made A1, A2 and A3 look about 4 points
better against baseline than they are, and A1+A2+A3 about 3 points worse. The ranking of
A1+A2+A3 as best on matmul did not change. Its matadd result did (from worst to best).

## Recommendation (final)

- **Best overall: A1+A2+A3.** It has the lowest latency and energy on both kernels:
  matmul latency -24.0%, energy -22.4%, EDP -41.1%; matadd latency -9.0%, energy -7.8%.
  It closes at the baseline's period, so its cycle saving (491 → 373) becomes latency
  one for one, and the -24.0% is the same at equal clock. It is not the smallest or
  lowest-power design: +2.4% area and +2.1% power in this run. On matadd its lead over
  A1+A2 is 0.1% (356.4 vs 356.9 ns), which is a tie.
- **Single optimizations.** A2 and A3 each save one cycle per instruction (450 matmul
  cycles) and are equal on latency: -8.4% at equal clock, -10.4% at their own 2.15 ns.
  A3 came out smaller in this run (+0.7% area against A2's +4.3%), but that rests on one
  synthesis run each and is close to the run-to-run spread, so we do not rank them on
  it. A3 changes three files and creates a longer ALU-to-register path; A2 changes five.
- **A1** is the smallest change (one file): -7.3% matmul latency at the baseline's area
  and clock.
- **matadd** is fetch-bound (two cores share one program-memory channel), so every
  design from A2 up lands within 0.7 points on latency (-8.3% to -9.0%).

**Read the numbers with this in mind.** Cycle counts are exact. Clock differences
between designs are not significant, so use the equal-clock column. Area and power
differences of a few percent are within synthesis spread (see
[Limits of round 4](#limits-of-round-4)). Leakage is about 85% of power at SS 125 °C, so
energy closely tracks area × latency. Other caveats are as in round 1: ideal memory,
zero-delay activity (no glitch power), no memory macro power, pre-layout netlists with
ideal clock and wire-load models.

## Reproducing round 4

```bash
for v in baseline a1 a2 a3 a12 a123; do make compile VARIANT=$v; done
for v in baseline a1 a2 a3 a12 a123; do
  RUN_ROOT=build/sweeps_r4 VARIANT=$v CG=1 JOBS=4 TAG=r4 \
    GRID="2.10 2.15 2.20 2.25 2.30 2.35 2.40 2.45 2.50 2.55 2.60" \
    DC_EXTRA="set NO_SSR 1; set INCR_REAL_CONSTRAINTS 1; set INCR_SETUP_ONLY 1" bash syn/sweep.sh lh
done
# per design, e.g. A1+A2+A3 (expected matmul cycles: 491 455 450 450 414 373)
scripts/select_period.sh build/sweeps_r4/sweep_ss_lh_cg_a123_r4.csv build/sweeps_r4/ss_lh_cg_a123_r4 373
LAUNCHES=20 scripts/power.sh build/sweeps_r4/ss_lh_cg_a123_r4_2.20 2.20
OUT_ROOT=/tmp/$USER SUITE=all scripts/netlist_shards.sh a123 build/sweeps_r4/ss_lh_cg_a123_r4_2.20 2.20
```

Notes:

- For the baseline the names carry no variant tag: `sweep_ss_lh_cg_r4.csv` and
  `ss_lh_cg_r4_<period>` (expected cycles 491).
- Round 3 is the same without `set INCR_SETUP_ONLY 1` (`TAG=r3`, `build/sweeps_r3`).
  With all three switches left at their default (0), the flow is the round-1 flow.
- To re-check committed manifests, which are stored as `<family>_manifest.json.gz`,
  unpack each to `<dir>/<family>/manifest.json` and run
  `python3 -m sim.compare_cycles --variant a123 <baseline_dir> <a123_dir>`.

## Files

- `round1_flop_modes.csv`: every round-1 DC run still on disk, with flop-mode counts.
- `pt_eco_recheck/`: the current `pt_eco.tcl` re-run on the round-1 baseline, A1 and A3
  netlists, with results identical to the recorded ones.
- `round2_nossr/`: round-2 sweep CSVs and the per-run table that shows the first root
  cause.
- `round3/`: sweep CSVs, `round3_runs.csv`, `select_<design>.log`,
  `runs/<design>_ss_lh_cg_<period>/` and `verification/`. The A1 2.20, A2 2.15 and A3
  2.15 runs here are the final ones. `round3_incr_real/` is a second copy of the
  round-3 sweep tables with the pre-incremental area per run.
- `round3_diagnostic/`: the four pre-loop violation reports that motivated round 4.
- `round4/`: sweep CSVs, `round4_runs.csv` (per run: setup, hold, transition and
  capacitance violations before the loop, full re-compiles, setup-recovery and hold-fix
  passes, targeted DRC fixes), `pre_incremental/` (the pre-loop violation report of
  every completed run), `select_<design>.log`,
  `runs/{baseline_ss_lh_cg_2.20,a12_ss_lh_cg_2.15,a123_ss_lh_cg_2.20}/` (DC reports and
  logs including `reports/pre_incremental_violators.rpt`, PrimeTime ECO and probe, N=20
  power reports and logs, gate-level logs, `out/gpu_netlist{,_eco}.v.gz`; large logs are
  gzipped), and `verification/` (netlist manifests for the three new netlists, cycle
  checks for all five variants).
