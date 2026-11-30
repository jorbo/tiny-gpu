# A1+A2+A3 results

> **Status: round 1 (initial test).** Cycle counts and verification here are final.
> Frequency, area, power and energy were re-measured in the re-test (final: round 4) because round-1 DC runs
> landed in a lean or a bloated outcome by chance (a flaw in `syn/dc_synth.tcl`). Area, power, frequency and energy
> statements below, and conclusions drawn from them, are superseded. Use [`../retest/README.md`](../retest/README.md)
> for those numbers, and see [`../README.md`](../README.md) for the full test and re-test path.

A1+A2+A3 (Jordan's `rtl/core_a123.sv` and `rtl/scheduler_a123.sv`, with A2's
decoder, LSU and register file and A3's `alu_a3.sv` and `pc_a3.sv`): after DECODE, LDR/STR
go to WAIT and then UPDATE; every other instruction goes straight to UPDATE.
`make compile VARIANT=a123`.

Same flow, suite and comparison rules as every other design. See
[../README.md](../README.md#final-project-results-optimizations-a1-a3-and-their-combinations)
for the methodology and the six-way PPA, latency, energy and verification tables
(baseline, A1, A2, A3, A1+A2, A1+A2+A3).

## Maximum frequency selection

`VARIANT=a123 CG=1 JOBS=2 syn/sweep.sh lh ...` (`sweeps/sweep_ss_lh_cg_a123.csv`), then
`scripts/post_synth.sh` at the shortest DC pass.

| Period | DC | PrimeTime after ECO | Result |
|---|---|---|---|
| 2.15 ns | WNS -0.08, TNS -15.95 | not run | rejected |
| 2.20 ns | WNS -0.03, TNS -3.57 | not run | rejected |
| 2.25 ns | pass (WNS 0.00 rounded) | setup -0.004191 ns, 15 endpoints (register file, memory controller) | rejected (`runs/a123_ss_lh_cg_2.25_rejected/`) |
| 2.30 ns | pass (WNS +0.04) | setup +0.044092, hold +0.104924, no violators | **selected** |
| 2.50 ns | timing met, 1 DRC net | not run | DC fail (non-monotonic) |

No pulse-width swaps were needed: like A3, this netlist has no HVT flops.

## Results

| | Value | vs baseline |
|---|---:|---:|
| Frequency | 434.8 MHz (2.30 ns) | +2.2% |
| Area (PT, post-ECO) | 49,781.2 µm² | +6.1% |
| Power matmul / matadd (N=20) | 7.173 / 7.405 mW | +7.1% / +5.9% |
| matmul | 373 cycles, 857.9 ns, 6.154 nJ | -24.0% cycles, -25.6% latency, -20.3% energy |
| matadd | 162 cycles, 372.6 ns, 2.759 nJ | -9.0% cycles, -10.9% latency, -5.7% energy |
| matmul latency at an equal 2.35 ns clock | 876.6 ns | -24.0% |

Convergence N=1/5/20: matmul 7.1330 / 7.1627 / 7.1729 mW, matadd 7.3179 / 7.3927 / 7.4051
mW (N=5 → 20: +0.14% / +0.17%). Dynamic power is 1.405 mW against the baseline's 0.941
(+49%); leakage is 5.768 against 5.754.

Cost attribution. The critical path is A3's: operand register → combinational ALU →
register-file write (`register_instance/rt_reg[7]` → `registers_reg[10][0]`, arrival
2.10 ns). By module (DC, µm²), the register file is 16,780.4 against 14,751.3, the ALU
14,318.2 against 13,833.8, the LSU 3,852.3 against 3,566.1, and the PC 1,115.4 against
1,651.2 (no registered `next_pc`). DC maps 1,221 flops to `DFFSSRX1_LVT` (baseline 6,
A3 alone 1,032). That cell's clock-pin power is the source of the dynamic-power increase,
as analyzed in `../a3/README.md`. The mapping is not specific to A3: most round-1 runs of
baseline, A1, A2 and A1+A2 have it too, but their selected runs happened not to
(`../retest/round1_flop_modes.csv`). So this +6% area / +7% power is not a measured
cost of A3; the re-test (`../retest/`, round 4: 2.20 ns, 47,357 µm², +2.4% area, +2.1% power) measures it on a fair basis. A3 alone closed at 2.40 ns on
the same path, so the one-step difference is DC variance, not an effect of A1/A2.

The cycle saving is exact: 3·retired - memory_ops per block, 118 for matmul. Non-memory
instructions take FETCH → DECODE → UPDATE (3 states instead of 6); LDR/STR take FETCH →
DECODE → WAIT → UPDATE.

Verification: RTL and ECO-netlist `--suite all` 3,490 / 3,490; `compare_cycles --variant
a123` 0 violations at RTL and netlist; netlist cycles equal RTL cycles in all 3,490 cases;
GLS 1/5/20 launches PASS.

Closed item: the run with `DFFSSR*` forbidden was done as round 2 of the re-test. The
flops disappeared but the area penalty did not; the cause was the re-optimization loop
(`../retest/README.md`). Final: 2.20 ns, +2.4% area, +2.1% power.

## Files

- `runs/a123_ss_lh_cg_2.30/`: `dc.log`, DC `reports/`, `pt_eco.log`, `post_synth.log`, `pt_probe/`,
  `export.log`, `out/gpu_netlist.v` (DC), `out/gpu_netlist_eco.v` (ECO applied,
  simulated), `out/eco_changes*.tcl`, `out/eco_violators.rpt`, `out/gpu.sdc`, `gls/`
  simulation logs, `pt_reports_n{1,5,20}/`, `pt_reports_matadd_n{1,5,20}/`,
  `power_n*.log`.
- `runs/*_rejected/`: PrimeTime evidence for the period that failed signoff.
- `sweeps/`: period-sweep CSV.
- `verification/`: `rtl_a123_manifest.json.gz`, `netlist_a123/` (one manifest per family
  shard), `rtl_a123_compare_cycles.txt`, `netlist_a123_compare_cycles.txt`. The baseline
  manifests these are compared against: `../a1/verification/suite_3490/baseline/`.
