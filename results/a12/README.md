# A1+A2 results

> **Status: round 1 (initial test).** Cycle counts and verification here are final.
> Frequency, area, power and energy were re-measured in the re-test (final: round 4) because round-1 DC runs
> landed in a lean or a bloated outcome by chance (a flaw in `syn/dc_synth.tcl`). Area, power, frequency and energy
> statements below, and conclusions drawn from them, are superseded. Use [`../retest/README.md`](../retest/README.md)
> for those numbers, and see [`../README.md`](../README.md) for the full test and re-test path.

A1+A2 = A2's merged DECODE/REQUEST state with A1's bypass on top: after DECODE, only
LDR/STR go to WAIT; every other instruction goes straight to EXECUTE. Files:
`rtl/core_a12.sv` (same as `core_a123.sv`; wires the decoder's `request_mem_*` flags into
the scheduler), `rtl/scheduler_a12.sv`, A2's `decoder_a2.sv`, `lsu_a2.sv`,
`registers_a2.sv`, and the baseline `alu.sv` and `pc.sv`. `make compile VARIANT=a12`.

Same flow, suite and comparison rules as every other design. See
[../README.md](../README.md#final-project-results-optimizations-a1-a3-and-their-combinations)
for the methodology and the six-way PPA, latency, energy and verification tables
(baseline, A1, A2, A3, A1+A2, A1+A2+A3).

## Maximum frequency selection

`VARIANT=a12 CG=1 JOBS=2 syn/sweep.sh lh ...` (`sweeps/sweep_ss_lh_cg_a12.csv`), then
`scripts/post_synth.sh` at the shortest DC pass.

| Period | DC | PrimeTime after ECO | Result |
|---|---|---|---|
| 2.25 ns | WNS -0.05, TNS -1.58 | not run | rejected |
| 2.30 ns | WNS -0.09, TNS -2.24 | not run | rejected |
| 2.35 ns | pass (WNS 0.00 rounded) | setup -0.006646 ns, 5 endpoints in `data_memory_controller` | rejected (`runs/a12_ss_lh_cg_2.35_rejected/`) |
| 2.40 ns | pass (WNS +0.07) | setup +0.072192, hold +0.091396, no violators | **selected** |

At 2.40 ns, `pt_eco.tcl` swapped 26 `DFFX1_HVT` register-file flops that violated minimum
pulse width to `DFFX1_LVT`, the same fix as for A2.

## Results

| | Value | vs baseline |
|---|---:|---:|
| Frequency | 416.7 MHz (2.40 ns) | -2.1% |
| Area (PT, post-ECO) | 46,805.7 µm² | -0.3% |
| Power matmul / matadd (N=20) | 6.710 / 7.000 mW | +0.2% / +0.1% |
| matmul | 414 cycles, 993.6 ns, 6.667 nJ | -15.7% cycles, -13.9% latency, -13.7% energy |
| matadd | 166 cycles, 398.4 ns, 2.789 nJ | -6.7% cycles, -4.8% latency, -4.6% energy |
| matmul latency at an equal 2.35 ns clock | 972.9 ns | -15.7% |

Convergence N=1/5/20: matmul 6.6630 / 6.6998 / 6.7104 mW, matadd 6.8961 / 6.9841 / 6.9998
mW (N=5 → 20: +0.16% / +0.23%).

The critical path is the baseline ALU path (`register_instance/rt_reg[1]` →
`alu_instance/alu_out_reg_reg[0]`, arrival 2.18 ns), and the DC area (46,760.7 µm²) is within
0.2% of the baseline's (46,857.0). The cycle saving is exact: 2·retired - memory_ops per block,
77 for matmul. The clock lands one 0.05 ns step slower than A1 or A2 alone (2.35 ns
missed by 6.6 ps), which is within DC variance (see ../README.md). Like the baseline,
this selected run is a "lean" DC outcome (4 `DFFSSR` flops); every other A1+A2 period
had 1,818-2,028 and 48.4-50.9k µm² (`../retest/round1_flop_modes.csv`), so "baseline
area and power" is a property of this run, not of A1+A2.

Verification: RTL and ECO-netlist `--suite all` 3,490 / 3,490; `compare_cycles --variant
a12` 0 violations at RTL and netlist; netlist cycles equal RTL cycles in all 3,490 cases;
GLS 1/5/20 launches PASS.

## Files

- `runs/a12_ss_lh_cg_2.40/`: `dc.log`, DC `reports/`, `pt_eco.log`, `post_synth.log`, `pt_probe/`,
  `export.log`, `out/gpu_netlist.v` (DC), `out/gpu_netlist_eco.v` (ECO applied,
  simulated), `out/eco_changes*.tcl`, `out/eco_violators.rpt`, `out/gpu.sdc`, `gls/`
  simulation logs, `pt_reports_n{1,5,20}/`, `pt_reports_matadd_n{1,5,20}/`,
  `power_n*.log`.
- `runs/*_rejected/`: PrimeTime evidence for the period that failed signoff.
- `sweeps/`: period-sweep CSV.
- `verification/`: `rtl_a12_manifest.json.gz`, `netlist_a12/` (one manifest per family
  shard), `rtl_a12_compare_cycles.txt`, `netlist_a12_compare_cycles.txt`. The baseline
  manifests these are compared against: `../a1/verification/suite_3490/baseline/`.
