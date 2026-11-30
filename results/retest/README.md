# Re-test: controlled re-synthesis of all six designs

This folder holds the second and third measurement rounds, and the evidence behind them.
For the plain-language story see [`docs/final/test_overview.md`](../../docs/final/test_overview.md).
For round 1 see [`../README.md`](../README.md).

**Bottom line.** Use the **round 3** numbers below for frequency, area, power and energy.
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

## Round 3: fix the flow (NO_SSR + INCR_REAL_CONSTRAINTS)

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
Some runs still need incremental passes, and still come out bloated, because they
genuinely violate the real constraints after the first compile. The count rises with the
period (baseline: 1 at 2.35 ns, 37 at 2.60 ns), which suggests slew or capacitance
misses from the weaker cells DC picks when timing is relaxed. That is real optimization
work, not an artifact.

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

## What round 3 changes about the conclusions

| Round-1 claim | Round 3 |
|---|---|
| A3 costs +6.7% area and +4.6% power | **No.** A3 at 2.15 ns: -0.1% area, +2.6% power, the fastest clock tied with A2. The round-1 penalty was the bloated DC outcome. |
| A1+A2+A3 costs +6% area / +7% power | **No.** +0.9% area, -0.1% power at 2.40 ns. Its cost is a slower clock: it could not sign off below 2.40 ns. |
| A1+A2 at baseline area and power | **No.** +5.2% area, +6.0% power (larger register file and ALU). |
| A2 at baseline area | **No.** +3.5% area, +5.3% power. |
| A1 alone has the lowest matadd energy | **No.** A3 does (-10.4%). |
| A1+A2+A3 is best on matmul | **Yes:** -20.7% latency, -20.8% energy, -37.2% EDP, the best of all six. At equal clock: -24.0%. |

## Recommendation (final)

- **Best overall: A1+A2+A3.** It has the lowest matmul latency (-20.7%), energy (-20.8%)
  and EDP (-37.2%) at baseline area (+0.9%) and baseline power (-0.1%). It removes the
  most cycles (373 against 491) and gives some of that back in clock speed (2.40 ns
  against 2.30), because A3's combinational write-back plus A2's earlier operand read
  make the longest path.
- **Best single optimization: A3.** -14.3% matmul latency and -12.1% energy at baseline
  area, and the best matadd latency and energy of all six designs.
- **For fetch-bound kernels (matadd):** A2 and A3 alone are fastest (-12.3%), because the
  two cores share one program-memory channel, which absorbs most of the combined designs'
  extra savings, and A1+A2+A3 runs at a slower clock.
- A2's earlier operand read costs area (+3.5%) and moves the critical path to the
  memory-request arbitration. A1+A2 inherits that cost and gains 5 points of latency
  over A2 alone.

**Robustness notes.** One grid step (0.05 ns) is about 2%. A1+A2+A3 missed 2.30 ns by
only 4.5 ps, and at 2.30 ns it would reach -24.0% latency. The other designs' selected
netlists still carry 27-49 ps of slack, so they are slightly under-rated. Leakage is
about 85% of power at SS 125 °C, so energy closely tracks area × latency. Other caveats
are as in round 1: ideal memory, zero-delay activity (no glitch power), no memory macro
power, pre-layout netlists with ideal clock and wire-load models.

## Reproducing round 3

```bash
for v in baseline a1 a2 a3 a12 a123; do make compile VARIANT=$v; done
for v in baseline a1 a2 a3 a12 a123; do
  RUN_ROOT=build/sweeps_r3 VARIANT=$v CG=1 JOBS=4 TAG=r3 \
    GRID="2.10 2.15 2.20 2.25 2.30 2.35 2.40 2.45 2.50 2.55 2.60" \
    DC_EXTRA="set NO_SSR 1; set INCR_REAL_CONSTRAINTS 1" bash syn/sweep.sh lh
done
# per design, e.g. A1 (expected matmul cycles: 491 455 450 450 414 373)
scripts/select_period.sh build/sweeps_r3/sweep_ss_lh_cg_a1_r3.csv build/sweeps_r3/ss_lh_cg_a1_r3 455
LAUNCHES=20 scripts/power.sh build/sweeps_r3/ss_lh_cg_a1_r3_2.20 2.20
OUT_ROOT=/tmp/$USER SUITE=all scripts/netlist_shards.sh a1 build/sweeps_r3/ss_lh_cg_a1_r3_2.20 2.20
```

## Files

- `round1_flop_modes.csv`: every round-1 DC run still on disk, with flop-mode counts.
- `pt_eco_recheck/`: the current `pt_eco.tcl` re-run on the round-1 baseline, A1 and A3
  netlists, with results identical to the recorded ones.
- `round2_nossr/`: round-2 sweep CSVs and the per-run table that shows the root cause.
- `round3/`: sweep CSVs, `round3_runs.csv`, `select_<design>.log`,
  `runs/<design>_ss_lh_cg_<period>/` (DC reports and logs, PrimeTime ECO and probe, N=20
  power reports and logs, gate-level logs, `out/gpu_netlist{,_eco}.v.gz` and other
  outputs; large logs are gzipped), `runs/a123_*_rejected/`, and `verification/` (netlist
  manifests and cycle checks).
