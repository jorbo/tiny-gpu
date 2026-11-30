# Result provenance

- `tt/`: historical results and inputs at the TT corner, preserved from the
  pre-organization repository. See its index before comparing runs.
- `ss/`: instructions and a destination for the server's SS result imports.
  No SS measurements have been imported yet.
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

Each folder has its own README with that design's frequency selection, signoff,
attribution and verification. The cross-design comparison follows.

| Design | RTL (`make compile VARIANT=...`) | Scheduler path per instruction |
|---|---|---|
| Baseline | `rtl/*.sv` | FETCH → DECODE → REQUEST → WAIT → EXECUTE → UPDATE |
| A1 | `scheduler_a1.sv` | non-memory instructions skip WAIT |
| A2 | `{core,decoder,lsu,registers,scheduler}_a2.sv` | REQUEST merged into DECODE |
| A3 | `{alu,pc,scheduler}_a3.sv` | EXECUTE fused into UPDATE |
| A1+A2 (`a12`) | `core_a12.sv`, `scheduler_a12.sv` + A2 decoder/lsu/registers + baseline ALU/PC | non-memory: FETCH → DECODE → EXECUTE → UPDATE; LDR/STR: … → WAIT → EXECUTE → UPDATE |
| A1+A2+A3 (`a123`) | `core_a123.sv`, `scheduler_a123.sv` + A2 decoder/lsu/registers + A3 ALU/PC | non-memory: FETCH → DECODE → UPDATE; LDR/STR: FETCH → DECODE → WAIT → UPDATE |

### Methodology (identical for all six)

- **Synthesis:** `syn/dc_synth.tcl`, SS 0.75 V / 125 °C, LVT+HVT (no RVT), clock gating,
  `syn/constraints.sdc`, DC W-2024.09-SP5-4. `syn/sweep.sh` (0.05 ns steps) finds the
  shortest period that passes DC (WNS >= 0, TNS = 0, no hold or DRC violations).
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
  midterm 1,039 + A1 817 + A2 817 + A3 817). Every design is run at RTL (2.90 ns) and on
  its own ECO netlist at its own period. `sim/compare_cycles.py --variant <design>`
  checks the exact cycle saving against the baseline run of the same cases.
- **Comparability.** The flow scripts, testbench and tool versions are byte-identical
  for all six designs. The ECO additions made for A2 (pulse width, ports) give
  identical results when re-run on the earlier baseline, A1 and A3 netlists. One
  caveat: DC's result on unchanged logic varies with the period. Baseline area ranges
  46.9-50.2k µm² between 2.30 and 2.50 ns, and several designs missed the next 0.05 ns
  step by 4-7 ps in PrimeTime. **Frequency differences of one step (~2%) and area
  differences of a few percent are within this variance. Cycle counts are exact and
  deterministic.** The equal-clock latency column removes the frequency term.

### Maximum frequency selection

| Design | Shortest DC pass | PrimeTime after ECO | Selected |
|---|---|---|---|
| Baseline | 2.30 ns | setup -0.004 ns (11 endpoints) → rejected | 2.35 ns |
| A1 | 2.25 ns | clean (2.20 ns fails DC) | 2.25 ns |
| A2 | 2.30 ns | clean after 12 pulse-width swaps (2.25 ns fails DC) | 2.30 ns |
| A3 | 2.35 ns | setup -0.004 ns → rejected | 2.40 ns |
| A1+A2 | 2.35 ns | setup -0.0066 ns (5 endpoints) → rejected; 2.40 ns clean after 26 pulse-width swaps | 2.40 ns |
| A1+A2+A3 | 2.25 ns | setup -0.0042 ns (15 endpoints) → rejected; 2.30 ns clean | 2.30 ns |

Sweeps: `a12/sweeps/sweep_ss_lh_cg_a12.csv`, `a123/sweeps/sweep_ss_lh_cg_a123.csv`. Evidence for
the rejected periods is in `a12/runs/*_rejected/` and `a123/runs/*_rejected/` (`pt_eco.log`, `pt_probe/`,
`out/eco_violators.rpt`).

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

Convergence for the combined designs (total power, mW; `power_n{1,5,20}.log`):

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
most of each saving (178 → 162 at best, against 39 predicted for a single core).

### Verification

| Check | Baseline | A1 | A2 | A3 | A1+A2 | A1+A2+A3 |
|---|---|---|---|---|---|---|
| RTL `--suite all` (3,490), 2.90 ns | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| RTL `compare_cycles --variant <design>` | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| ECO netlist `--suite all` (3,490), own period | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| Netlist `compare_cycles --variant <design>` | | 0 viol. | 0 viol. | 0 viol. | 0 viol. | 0 viol. |
| Netlist cycles equal to RTL cycles | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 | 3,490 |
| GLS matmul / matadd, 1/5/20 launches, ECO netlist | PASS | PASS | PASS | PASS | PASS | PASS |

All passing counts are out of 3,490. The exact saving rules (single-block, fixed-delay,
no-reset cases) are `retired - memory_ops` (A1), `retired` (A2, A3),
`2·retired - memory_ops` (A1+A2) and `3·retired - memory_ops` (A1+A2+A3), from
`sw/golden.py`. Netlist runs were sharded one process per family. Per-family savings and
compressed manifests: `a12/verification/` and `a123/verification/`; for A1, A2 and A3
the 3,490-case re-runs are in `<design>/verification/suite_3490/`, and the baseline
manifests they are all compared against in `a1/verification/suite_3490/baseline/`.

### Recommendation

- **Best overall: A1+A2+A3.** It has the lowest latency on both kernels (matmul -25.6%,
  matadd -10.9%), the lowest matmul energy (-20.3%) and by far the lowest
  energy-delay product (-40.8%). Its cost is +6.1% area and +7% average power, nearly
  all clock power from the `DFFSSRX1_LVT` mapping. The latency gain holds at an equal
  clock (-24.0%), so it does not depend on DC variance.
- **If area or power is constrained: A1+A2.** -13.9% latency and -13.7% energy on matmul
  at baseline area and power, with no new critical path.
- **For fetch-bound kernels like matadd,** A1 alone has the lowest energy (-9.7%). The
  combined designs save cycles that the shared program-memory channel then gives back.
- A3 alone is not worth it: it pays the full area and power cost of A1+A2+A3 for a
  third of the latency gain. It only pays off stacked on A1+A2, where removing
  EXECUTE turns the common non-memory path into three states.

Caveats (as for A1-A3): ideal memory (see `memory/README.md` for SRAM-like timing,
where A3's gain shrinks), zero-delay activity, no memory macro power, pre-layout
netlists with ideal clock and wire-load models.
