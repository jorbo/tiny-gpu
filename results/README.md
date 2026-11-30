# Result provenance

- `tt/`: historical results and inputs at the TT corner, preserved from the
  pre-organization repository. See its index before comparing runs.
- `ss/`: instructions and a destination for the midterm-era SS result imports. The
  final-project SS results are in `a1/` … `a123/` and `retest/` (see below).
- `legacy/`: older GDS, a loose synthesis log/archive, and the original README.
  Their provenance is not promoted to the final baseline.
- `migration.json`: 320 old/new paths and SHA-256 values for preserved payloads
  and unchanged RTL. `make check` verifies these files byte for byte.

Do not rewrite old paths inside historical logs, reports, netlists, or activity
files: they are recorded evidence. Fix maintained commands and documentation
instead. New scratch outputs belong in `build/`. Import evidence with exact flow
and source snapshots; never relabel TT data as SS or silently overwrite a run.

## Final-project results: optimizations A1-A3 and their combinations

| Folder | Design |
|---|---|
| `a1/` | Baseline (`a1/runs/baseline_ss_lh_cg_2.35`) and A1, WAIT bypass |
| `a2/` | A2, DECODE/REQUEST merged |
| `a3/` | A3, EXECUTE fused into UPDATE |
| `a12/` | A1+A2 combined |
| `a123/` | A1+A2+A3 combined |
| `memory/` | SRAM-like memory sensitivity sweep |
| `retest/` | Rounds 2 to 4: controlled re-synthesis of all six designs (final PPA numbers: round 4) |

Each folder has its own README with that design's frequency selection, signoff,
attribution and verification. A plain-language overview of what was run and why is in
[`docs/final/test_overview.md`](../docs/final/test_overview.md).

**Test path.**

1. **Round 1 (initial test, below):** each design synthesized with a binary-search
   period sweep and taken at its own maximum frequency.
2. **Independent review:** it confirmed every number and every verification claim, but
   found that DC lands in a lean or a bloated outcome by chance, which drove most of the
   round-1 area and power differences.
3. **Round 2:** all six re-synthesized on one fixed period grid with the suspected cause
   (`DFFSSR` flops) forbidden. The bloat remained, which exposed the real cause: a
   clean-up loop in `syn/dc_synth.tcl` that checked the over-tightened constraint.
4. **Round 3:** the same grid with that loop checking the real constraint
   (`INCR_REAL_CONSTRAINTS=1`). The selected netlists were lean, but 50 of 66 runs were
   still bloated, which held the baseline and A1+A2+A3 at slower periods.
5. **Round 4 (final):** a diagnostic on four bloated runs showed the loop was triggered
   by slew, capacitance or hold misses, not setup, and answered them with a full
   re-optimization. With that loop limited to setup violations (`INCR_SETUP_ONLY=1`),
   every DC-passing run stays lean. All six designs sign off between 2.15 and 2.20 ns
   and pass all 3,490 cases. The grid is incomplete (36 of 66 runs), and the remaining
   limits are listed in `retest/README.md`, "Limits of round 4".

Cycle counts and RTL verification do not depend on synthesis and are the same in every
round. **Frequency, area, power and energy: use round 4,
[`retest/README.md`](retest/README.md).**

| Design | RTL (`make compile VARIANT=...`) | Scheduler path per instruction |
|---|---|---|
| Baseline | `rtl/*.sv` | FETCH → DECODE → REQUEST → WAIT → EXECUTE → UPDATE |
| A1 | `scheduler_a1.sv` | non-memory instructions skip WAIT |
| A2 | `{core,decoder,lsu,registers,scheduler}_a2.sv` | REQUEST merged into DECODE |
| A3 | `{alu,pc,scheduler}_a3.sv` | EXECUTE fused into UPDATE |
| A1+A2 (`a12`) | `core_a12.sv`, `scheduler_a12.sv` + A2 decoder/lsu/registers + baseline ALU/PC | non-memory: FETCH → DECODE → EXECUTE → UPDATE; LDR/STR: … → WAIT → EXECUTE → UPDATE |
| A1+A2+A3 (`a123`) | `core_a123.sv`, `scheduler_a123.sv` + A2 decoder/lsu/registers + A3 ALU/PC | non-memory: FETCH → DECODE → UPDATE; LDR/STR: FETCH → DECODE → WAIT → UPDATE |

## Round 1: initial test

### Methodology

- **Synthesis:** `syn/dc_synth.tcl`, SS 0.75 V / 125 °C, LVT+HVT cells (RVT libraries
  linked but `dont_use`; the SDC driving cell is still `INVX1_RVT`), clock gating,
  `syn/constraints.sdc`, DC W-2024.09-SP5-4. `syn/sweep.sh` binary-searches for a short
  period that passes DC (WNS >= 0, TNS = 0, no hold or DRC violations) at 0.05 ns
  resolution. Pass/fail is not monotonic in the period (A1+A2+A3 fails at 2.50 ns and
  passes at 2.30 ns), so a binary search does not guarantee the shortest passing period.
  Rounds 2 to 4 use a fixed grid.
- **Signoff:** `scripts/post_synth.sh`: a gate-level identity check (the netlist must run
  the matmul kernel in the variant's expected cycle count), `ptpx/pt_eco.tcl`
  (max-capacitance fixes, pulse-width Vt swaps, port buffering, each kept only if setup
  and hold stay met), then a PrimeTime timing probe (PT V-2023.12-SP5-4). A period is
  selected only if setup and hold are >= 0 with no violators of any kind. Otherwise the
  next DC pass is tried.
- **Power:** `scripts/power.sh`. The ECO netlist is simulated at its own period for 20
  back-to-back kernel launches (`sim/legacy/tb_gpu.v +launches=20`, ideal memory,
  seeded random data, every launch checked), and PrimeTime averages over the kernel
  windows only. N=1 and N=5 runs show convergence (change N=5 → 20 below 0.25% for every
  design).
- **Verification:** `sim/tb_regression.v` with the 3,490-instance suite (`--suite all`:
  midterm 1,039 + A1 817 + A2 817 + A3 817). Every design runs at RTL and on its own
  ECO netlist. Netlist simulation is zero-delay (no SDF), so it checks the mapped
  logic's function, not timing; timing is covered by PrimeTime. `sim/compare_cycles.py
  --variant <design>` checks the exact cycle saving against a baseline run of the same
  cases. Two other testbenches exist: `sim/legacy/tb_gpu.v` runs the matmul/matadd
  kernels (cycle counts, power VCDs, gate-level identity checks), and
  `sim/legacy/tb_a2.v` is a directed A2 sweep.
- **Comparability.**
  - `dc_synth.tcl`, `pt_power.tcl`, `power.sh`, `post_synth.sh`, the testbenches and
    the tool versions are the same for all six designs.
  - `ptpx/pt_eco.tcl` gained two steps after baseline, A1 and A3 were measured (commit
    fe9c960, needed for A2): pulse-width Vt swaps and input-port buffering.
  - Re-running the new script on the selected baseline, A1 and A3 netlists gives ECO
    changes identical to the recorded ones. Logs are in `retest/pt_eco_recheck/`.
  - A3 was run from a teammate's account. Its power logs show the same kernel-window
    method (`a3/runs/a3_ss_lh_cg_2.40/pt_matmul_n20.log:63`).
  - **Known problem, found in review: DC's flop mapping is bimodal.** See "What the
    review found" below.

### Maximum frequency selection

| Design | Shortest DC pass | PrimeTime after ECO | Selected |
|---|---|---|---|
| Baseline | 2.30 ns | setup -0.004 ns (11 endpoints) → rejected | 2.35 ns |
| A1 | 2.25 ns | clean (2.20 ns fails DC) | 2.25 ns |
| A2 | 2.30 ns | clean after 12 pulse-width swaps (2.25 ns fails DC) | 2.30 ns |
| A3 | 2.35 ns (no period below 2.35 was synthesized, so this is not shown to be the shortest) | setup -0.004 ns (22 endpoints) → rejected | 2.40 ns |
| A1+A2 | 2.35 ns | setup -0.0066 ns (5 endpoints) → rejected; 2.40 ns clean after 26 pulse-width swaps | 2.40 ns |
| A1+A2+A3 | 2.25 ns | setup -0.0042 ns (15 endpoints) → rejected; 2.30 ns clean | 2.30 ns |

Sweeps: `<design>/sweeps/*.csv`. Evidence for every rejected period (`pt_eco.log`,
`pt_probe/` or `out/eco_violators.rpt`): `a1/runs/baseline_ss_lh_cg_2.30_rejected/`,
`a3/runs/a3_ss_lh_cg_2.35_rejected/`, `a12/runs/a12_ss_lh_cg_2.35_rejected/`,
`a123/runs/a123_ss_lh_cg_2.25_rejected/`.

The selected netlists carry +44 to +72 ps of setup slack, comparable to the 50 ps grid
step, so "maximum frequency" here means the shortest grid period that passed, not the
netlist's limit. Period minus PrimeTime WNS: baseline 2.30, A1 2.18, A2 2.23, A3 2.33,
A1+A2 2.33, A1+A2+A3 2.26 ns.

### PPA comparison (PrimeTime, post-ECO, N=20 power)

| Design | Period (ns) | MHz | Setup / hold WNS (ns) | Area (µm²) | Power matmul / matadd (mW) |
|---|---:|---:|---|---:|---|
| Baseline | 2.35 | 425.5 | +0.048 / +0.091 | 46,934.0 | 6.695 / 6.992 |
| A1 | 2.25 | 444.4 | +0.068 / +0.091 | 45,035.3 (-4.0%) | 6.585 / 6.903 |
| A2 | 2.30 | 434.8 | +0.069 / +0.091 | 46,920.8 (-0.0%) | 6.733 / 7.055 |
| A3 | 2.40 | 416.7 | +0.066 / +0.105 | 50,098.4 (+6.7%) | 7.003 / 7.280 |
| A1+A2 | 2.40 | 416.7 | +0.072 / +0.091 | 46,805.7 (-0.3%) | 6.710 / 7.000 |
| A1+A2+A3 | 2.30 | 434.8 | +0.044 / +0.105 | 49,781.2 (+6.1%) | 7.173 / 7.405 |

Power breakdown, matmul (mW):

| Design | Dynamic | Leakage |
|---|---:|---:|
| Baseline | 0.941 | 5.754 |
| A1 | 0.995 | 5.590 |
| A2 | 0.978 | 5.756 |
| A3 | 1.316 | 5.687 |
| A1+A2 | 0.958 | 5.753 |
| A1+A2+A3 | 1.405 | 5.768 |

Convergence for the combined designs (total power, mW; `a12/` and `a123/` `runs/*/power_n{1,5,20}.log`):

| N | A1+A2 matmul | A1+A2 matadd | A1+A2+A3 matmul | A1+A2+A3 matadd |
|---:|---:|---:|---:|---:|
| 1 | 6.6630 | 6.8961 | 7.1330 | 7.3179 |
| 5 | 6.6998 | 6.9841 | 7.1627 | 7.3927 |
| 20 | 6.7104 | 6.9998 | 7.1729 | 7.4051 |
| Change 5 → 20 | +0.16% | +0.23% | +0.14% | +0.17% |

### Latency and energy (legacy kernel testbench, gate level, ECO netlist)

Energy per launch = N=20 kernel-window average power × cycles × period.
EDP = energy × latency (matmul).

| Design | matmul cycles | matmul latency (ns) | matmul energy (nJ) | matmul EDP (nJ·ns) | matadd cycles | matadd latency (ns) | matadd energy (nJ) | matmul latency at 2.35 ns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 491 | 1,153.9 | 7.725 | 8,913 | 178 | 418.3 | 2.925 | 1,153.9 |
| A1 | 455 | 1,023.8 (-11.3%) | 6.742 (-12.7%) | 6,902 (-22.6%) | 170 | 382.5 (-8.6%) | 2.641 (-9.7%) | 1,069.2 (-7.3%) |
| A2 | 450 | 1,035.0 (-10.3%) | 6.969 (-9.8%) | 7,213 (-19.1%) | 167 | 384.1 (-8.2%) | 2.710 (-7.3%) | 1,057.5 (-8.4%) |
| A3 | 450 | 1,080.0 (-6.4%) | 7.563 (-2.1%) | 8,168 (-8.4%) | 167 | 400.8 (-4.2%) | 2.918 (-0.2%) | 1,057.5 (-8.4%) |
| A1+A2 | 414 | 993.6 (-13.9%) | 6.667 (-13.7%) | 6,625 (-25.7%) | 166 | 398.4 (-4.8%) | 2.789 (-4.6%) | 972.9 (-15.7%) |
| **A1+A2+A3** | **373** | **857.9 (-25.6%)** | **6.154 (-20.3%)** | **5,279 (-40.8%)** | **162** | **372.6 (-10.9%)** | 2.759 (-5.7%) | **876.6 (-24.0%)** |

matmul is compute-bound: 41 instructions per block, 5 of them memory. The cycle savings
add up exactly: A1 36, A2 41, A3 41, A1+A2 77 = 2×41-5, A1+A2+A3 118 = 3×41-5. matadd
is fetch-bound: two cores share one program-memory channel, so arbitration absorbs
most of each saving (178 → 162 at best, against 72 predicted without arbitration:
36 per block × 2 blocks, from 3×13-3).

### Verification

| Check | Baseline | A1 | A2 | A3 | A1+A2 | A1+A2+A3 |
|---|---|---|---|---|---|---|
| RTL `--suite all` (3,490), 2.90 ns | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| RTL `compare_cycles --variant <design>` | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| ECO netlist `--suite all` (3,490), own period | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| Netlist `compare_cycles --variant <design>` | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| Netlist cycles equal to RTL cycles | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| GLS matmul / matadd, 1/5/20 launches, ECO netlist | PASS | PASS | PASS | PASS¹ | PASS | PASS |

¹ A3: the N=20 logs are in `a3/runs/a3_ss_lh_cg_2.40/gls/`; the N=1 and N=5 PASS lines
are in that run's `power_n1.log` and `power_n5.log`.

All passing counts are out of 3,490. Rule coverage: 2,554 cases are "exact"
(single-block, fixed delay, no reset), 521 must be strictly faster, 414 (random delays or
reset injection) only have to pass, and 1 must take equal cycles. Among the 414
unconstrained cases, a few random-delay R10 cases take slightly longer than baseline,
because changing the instruction timing changes the random-delay arbitration phase: A1
7 cases (worst R10_0004, 306 → 314), A2 and A3 2 each, A1+A2 1, A1+A2+A3 1. The exact saving rules (single-block, fixed-delay,
no-reset cases) are `retired - memory_ops` (A1), `retired` (A2, A3),
`2·retired - memory_ops` (A1+A2) and `3·retired - memory_ops` (A1+A2+A3), from
`sw/golden.py`. Netlist runs were sharded one process per family. Per-family savings and
compressed manifests: `a12/verification/` and `a123/verification/`; for A1, A2 and A3
the 3,490-case re-runs are in `<design>/verification/suite_3490/`, and the baseline
manifests they are all compared against in `a1/verification/suite_3490/baseline/`.

### What the review found (why there is a round 2)

An independent review recomputed every number in the tables above and confirmed them,
and confirmed all verification claims. It also found that **area and power are
confounded by a bimodal DC outcome**. Every round-1 DC run still on disk is listed in
`retest/round1_flop_modes.csv`:

| Design | Selected run: DFFSSR flops / DC area | All other periods tried |
|---|---|---|
| Baseline | 2.35 ns: 8 / 46.9k | 1,839-2,061 / 49.2-50.2k |
| A1 | 2.25 ns: 11 / 45.0k (also 2.30, 2.40) | 1,631-1,909 / 47.3-49.0k |
| A2 | 2.30 ns: 7 / 46.9k | 1,770-2,086 / 48.3-51.3k |
| A1+A2 | 2.40 ns: 4 / 46.8k | 1,818-2,028 / 48.4-50.9k |
| A1+A2+A3 | 2.30 ns: 1,228 / 49.7k | 995-1,388 / 49.1-50.9k (never the lean mode) |

DC either builds the reset flops as plain DFFs (about 46.8k µm²) or maps 1,000-2,000 of
them to `DFFSSRX1_LVT` (about 49-51k µm², and about +0.3-0.4 mW of clock-pin power). The
lean mode appears exactly in the runs where DC ends with +0.07 ns slack. Baseline, A1,
A2 and A1+A2 happened to land in the lean mode at their selected period; A3 and
A1+A2+A3 never did in any run. **So the round-1 area and power differences, and the
energy differences that follow from them, mostly reflect which mode each run landed in,
not the RTL change.** Rounds 2 to 4 trace this to a flow bug and remove it
(`retest/README.md`).

### Round-1 reading (superseded where round 4 differs)

What does not depend on synthesis and stands:

- **Cycles per kernel:** matmul 491 → 455 (A1), 450 (A2, A3), 414 (A1+A2), 373
  (A1+A2+A3), each exactly as predicted from the state machines.
- **Latency at an equal 2.35 ns clock:** A1 -7.3%, A2 and A3 -8.4%, A1+A2 -15.7%,
  A1+A2+A3 -24.0%. These ratios hold at any equal clock. A3 alone gives about a third
  of A1+A2+A3's gain.
- **Verification:** all six designs pass all 3,490 cases at RTL and on their netlists,
  with every exact cycle rule holding.

Not supported by round 1: "A1+A2+A3 costs +6% area / +7% power because of A3", "A1+A2
comes at baseline area and power", "A1 alone has the lowest matadd energy", and "A3
alone is not worth it" as an area/power argument. These are re-evaluated in the re-test
(final: round 4).

Caveats (all rounds): ideal memory (see `memory/README.md` for SRAM-like timing, where
A3's gain shrinks), zero-delay activity (no glitch power), no memory macro power,
pre-layout netlists with ideal clock and wire-load models, and SS 125 °C, where leakage
is 80-86% of total power.

## Rounds 2 to 4: controlled re-test (final numbers)

Full details, tables and evidence: [`retest/README.md`](retest/README.md). Round 4
summary against the baseline (2.20 ns, 46,227 µm², 6.784 mW matmul, matmul 1,080.2 ns /
7.328 nJ, matadd 391.6 ns / 2.773 nJ):

| Design | Clock | Area | Power (matmul) | matmul latency | matmul energy | EDP | matadd latency | matadd energy |
|---|---|---|---|---|---|---|---|---|
| A1 | 2.20 ns | +0.2% | +0.6% | -7.3% | -6.8% | -13.6% | -4.5% | -3.8% |
| A2 | 2.15 ns | +4.3% | +4.2% | -10.4% | -6.7% | -16.4% | -8.3% | -4.4% |
| A3 | 2.15 ns | +0.7% | +1.5% | -10.4% | -9.1% | -18.6% | -8.3% | -7.2% |
| A1+A2 | 2.15 ns | +4.8% | +4.9% | -17.6% | -13.6% | -28.8% | -8.9% | -4.6% |
| **A1+A2+A3** | 2.20 ns | +2.4% | +2.1% | **-24.0%** | **-22.4%** | **-41.1%** | **-9.0%** | **-7.8%** |

**Final recommendation:**

- **A1+A2+A3** has the lowest latency and energy on both kernels, at the baseline's
  clock, for +2.4% area and +2.1% power in this run.
- **A2 and A3** are equal on latency (-8.4% at equal clock). A3 came out smaller here
  (+0.7% against +4.3% area), which is close to synthesis spread.
- **Clock differences between designs (2.15 vs 2.20 ns) are not significant.** With
  PrimeTime slack subtracted, all six close within about 45 ps. At an equal 2.20 ns
  clock the matmul latency gains are A1 -7.3%, A2 and A3 -8.4%, A1+A2 -15.7%, A1+A2+A3
  -24.0%.
- The round-1 statements about A3's area/power cost and slower clock, and about A1's
  clock and area gain, do not survive. See the comparison table and "Limits of round 4"
  in `retest/README.md`.
