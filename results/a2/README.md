# A2 results: DECODE and REQUEST merged

> **Status: round 1 (initial test).** Cycle counts and verification here are final.
> Frequency, area, power and energy were re-measured in the re-test (final: round 4) because round-1 DC runs
> landed in a lean or a bloated outcome by chance (a flaw in `syn/dc_synth.tcl`). Area, power, frequency and energy
> statements below, and conclusions drawn from them, are superseded. Use [`../retest/README.md`](../retest/README.md)
> for those numbers, and see [`../README.md`](../README.md) for the full test and re-test path.

A2 = baseline with `rtl/core_a2.sv`, `rtl/decoder_a2.sv`, `rtl/lsu_a2.sv`,
`rtl/registers_a2.sv` and `rtl/scheduler_a2.sv` (`build/gpu_a2.v`, `make compile
VARIANT=a2`). The decoder exposes the rs/rt fields and the LDR/STR flags straight from
the fetched instruction word, so the register file reads rs/rt and the LSUs arm their
requests at the DECODE edge. The REQUEST state is never entered: every instruction
saves one cycle. ALU, PC, fetcher and controller are the baseline files.

Same flow as the baseline and A1 in [../a1/README.md](../a1/README.md): SS 0.75 V /
125 °C, LVT+HVT, clock gating, `syn/constraints.sdc`, each design at its own maximum
frequency. Baseline and A1 numbers below are copied from that file; A3 from
`../a3/README.md`.

## Maximum frequency selection

`VARIANT=a2 CG=1 JOBS=3 syn/sweep.sh lh 2.00 2.60 0.05` (`sweeps/sweep_ss_lh_cg_a2.csv`),
then `scripts/post_synth.sh` (gate-level identity check, PrimeTime ECO, timing probe,
ECO export) at the shortest DC pass. Same rule as A1 and A3: pass DC, then close in
PrimeTime after `ptpx/pt_eco.tcl` (setup and hold >= 0, no violators of any kind).

| Period | DC | PrimeTime after ECO | Result |
|---|---|---|---|
| 2.20 ns | WNS -0.11, TNS -4.94 | not run | rejected |
| 2.25 ns | WNS -0.07, TNS -1.96 | not run | rejected |
| 2.30 ns | pass (WNS +0.07) | setup +0.069068, hold +0.091396, no violators | **selected** |
| 2.45 / 2.60 ns | pass | not run | slower |

**ECO change needed for A2.** The first PrimeTime pass at 2.30 ns closed setup and
hold but left 12 minimum-pulse-width violators: register-file flops DC had mapped to
`DFFX1_HVT`, which needs a 1.42 ns high phase (a 2.30 ns clock gives 1.15 ns). This is
the same failure as the midterm's 877 violators. DC does not check sequential pulse
width. The selected baseline/A1/A3 netlists happen to contain no HVT flops, but
every DC-passing A2 netlist does: 12, 9 and 31 at 2.30, 2.45 and 2.60 ns
(`../retest/round1_flop_modes.csv`). `ptpx/pt_eco.tcl` now swaps each
pulse-width violator to the next faster Vt (keeping the swap only if setup and hold
stay met) and buffers the loads of an input port over max_capacitance (`reset`, 8.65
fF vs 8.00 fF, the last violator). All 12 flops became `DFFX1_LVT`; hold WNS rose from
+0.043 to +0.091 ns. Re-running the new script on the selected baseline, A1 and A3
netlists gives `eco_changes.tcl` identical to the recorded ones, so their numbers are
unaffected (logs: `../retest/pt_eco_recheck/`). The script itself did change (commit
fe9c960), so it is not byte-identical across designs.

## PPA comparison (PrimeTime, post-ECO)

| | Frequency (MHz) | Period (ns) | Setup WNS (ns) | Hold WNS (ns) | Area (µm²) | Power matmul (mW) | Power matadd (mW) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 425.5 | 2.35 | +0.047952 | +0.091396 | 46,934.043 | 6.6946 | 6.9916 |
| A1 | 444.4 | 2.25 | +0.067512 | +0.091396 | 45,035.333 | 6.5854 | 6.9033 |
| A2 | 434.8 | 2.30 | +0.069068 | +0.091396 | 46,920.828 | 6.7333 | 7.0550 |
| A3 | 416.7 | 2.40 | +0.066307 | +0.104924 | 50,098.390 | 7.0028 | 7.2800 |
| A2 vs baseline | +2.19% | -0.05 | | | -0.03% | +0.58% | +0.91% |

Power is the average over 20 back-to-back kernel launches, kernel windows only
(`pt_reports_n20/`, `pt_reports_matadd_n20/`), as for A1 and A3. Breakdown (mW):

| | matmul dynamic | matmul leakage | matadd dynamic | matadd leakage |
|---|---:|---:|---:|---:|
| Baseline | 0.9409 | 5.7537 | 1.1298 | 5.8618 |
| A2 | 0.9778 | 5.7555 | 1.1805 | 5.8745 |
| A2 vs baseline | +3.93% | +0.03% | +4.49% | +0.22% |

Leakage is unchanged (same area); dynamic power rises because the same switching
happens in fewer cycles at a faster clock.

Convergence (total power, mW; `power_n{1,5,20}.log`):

| Launches N | A2 matmul | A2 matadd |
|---:|---:|---:|
| 1 | 6.6869 | 6.9485 |
| 5 | 6.7227 | 7.0391 |
| 20 | 6.7333 | 7.0550 |
| Change 5 → 20 | +0.16% | +0.23% |

## Latency and energy (legacy kernel testbench, gate level, ECO netlist)

Energy per launch = N=20 kernel-window average power × cycles × period.

| | matmul cycles | matmul latency | matmul energy | matadd cycles | matadd latency | matadd energy |
|---|---:|---:|---:|---:|---:|---:|
| Baseline | 491 | 1,153.85 ns | 7.725 nJ | 178 | 418.30 ns | 2.925 nJ |
| A1 | 455 | 1,023.75 ns | 6.742 nJ | 170 | 382.50 ns | 2.641 nJ |
| A2 | 450 | 1,035.00 ns | 6.969 nJ | 167 | 384.10 ns | 2.710 nJ |
| A3 | 450 | 1,080.00 ns | 7.563 nJ | 167 | 400.80 ns | 2.918 nJ |
| A2 vs baseline | -8.35% | -10.30% | -9.78% | -6.18% | -8.18% | -7.34% |

At an equal 2.35 ns clock, A2 latency would be 1,057.50 ns (matmul) and 392.45 ns
(matadd). A2 saves one cycle per retired instruction: matmul 41 (one block). For matadd it
saves 11 cycles in total for two blocks of 13 instructions each, because the two cores
share one program-memory channel and fetch arbitration absorbs part of the saving. This
is the same count as A3. (Round 1 also showed A2 without A3's frequency, area and power
cost; that comparison is confounded by DC's flop mapping, see `../retest/`.)

## Attribution: what A2 costs

DC critical path at 2.30 ns (`reports/timing.rpt`), arrival 2.08 ns, slack +0.07 ns:
`cores[0]/threads[1]/register_instance/rs_reg[7]` →
`threads[1]/alu_instance/alu_out_reg_reg[0]`, the same per-lane ALU path as the
baseline and A1. A2 does not lengthen it: the register file now reads its address
from the fetched instruction instead of a decoder register, but that read ends at the
rs/rt registers.

Area by module (DC `reports/area.rpt`, µm², summed over all instances):

| Module | Baseline 2.35 ns | A2 2.30 ns | Change |
|---|---:|---:|---:|
| `alu_instance` | 13,833.8 | 12,902.9 | -930.9 |
| `register_instance` | 14,751.3 | 15,828.3 | +1,077.1 |
| `pc_instance` | 1,651.2 | 1,736.3 | +85.1 |
| `lsu_instance` | 3,566.1 | 3,457.1 | -109.0 |
| `decoder_instance` | 504.5 | 521.8 | +17.3 |
| `fetcher_instance` | 565.2 | 569.5 | +4.3 |
| `scheduler_instance` | 567.0 | 555.6 | -11.4 |
| Total cell area (DC) | 46,857.0 | 46,859.1 | +2.0 |

Total area is unchanged. The register file grows and the ALU shrinks by similar
amounts; as for A1, DC area on the unchanged ALU varies with the period (baseline
46.9-50.2k µm² between 2.30 and 2.50 ns), so the per-module shifts and the one-step
(0.05 ns, ~2%) frequency gain are within optimization variance. This run is one of the
"lean" DC outcomes (7 `DFFSSR` flops); the other A2 periods have 1,770-2,086 and
48.3-51.3k µm² (`../retest/round1_flop_modes.csv`). A2's own effect is the cycle
reduction.

## Verification

Original run: midterm (1,039) + A1 (817) + A2 (817) = 2,673 instances (later re-run on
the full 3,490-case suite, all passing, 0 violations: `verification/suite_3490/`). The ten A2
families A2_01-A2_10 (goals and expected results in `sim/README.md`) target operands
written by the previous instruction, LDR/STR armed at the DECODE edge, consecutive
memory instructions and freshly fetched branch targets. `sim/compare_cycles.py
--variant a2` requires an exact saving of `retired` cycles (one REQUEST per retired
instruction) in single-block fixed-delay cases. Baseline runs use the same suite: RTL
`build/gpu.v`, netlist `../a1/runs/baseline_ss_lh_cg_2.35/out/gpu_netlist_eco.v` at
2.35 ns.

| Check | Baseline | A1 | A2 |
|---|---|---|---|
| RTL, `--suite all` (2,673 instances), 2.90 ns | 2,673 / 2,673 | 2,673 / 2,673 | 2,673 / 2,673 |
| `compare_cycles`, RTL | | `--variant a1`: 0 violations | `--variant a2`: 0 violations |
| Netlist (ECO netlist, own period), `--suite all` | 2,673 / 2,673 | | 2,673 / 2,673 |
| `compare_cycles --variant a2`, netlist | | | 0 violations (2,673 cases) |
| Netlist cycles equal to RTL cycles | 2,673 / 2,673 | | 2,673 / 2,673 |
| Directed `sim/legacy/tb_a2.v`, threads 1-7 × delay 1/2/4/8 | | | 28 / 28 PASS |
| RTL legacy matmul / matadd | PASS 491 / 178 | PASS 455 / 170 | PASS 450 / 167 |
| GLS legacy matmul, DC netlist, 2.30 ns (identity check) | | | PASS 450 |
| GLS 1 / 5 / 20 launches, ECO netlist (power VCDs) | | | PASS (20: 9,000 / 3,340 kernel cycles) |

Per-family cycle savings: `verification/rtl_a2_compare_cycles.txt` and
`verification/netlist_a2_compare_cycles.txt` (for example R04 536 → 495 cycles,
-7.65%).

All numbers assume the ideal memory of the kernel testbench (response on the next
clock edge, one port per data channel, no memory area or power), like the other
variants. All simulation (Icarus 12.0 in `~/.local/bin`), Design Compiler and
PrimeTime ran on the synthesis host.

## For the final report

> Written after round 1. For Part 3 use the round-4 numbers and report files listed in
> [`docs/final/test_overview.md`](../../docs/final/test_overview.md), not the round-1 ones named here.

- **Part 1 (RTL):** five files modified and renamed with commented headers:
  `core_a2.sv` (wires the new decoder outputs), `decoder_a2.sv` (combinational
  `request_rs/rt_address` and `request_mem_read/write_enable` from the instruction
  word; the registered rs/rt addresses are removed), `registers_a2.sv` (rs/rt read at
  DECODE from the request addresses), `lsu_a2.sv` (requests armed at DECODE from the
  request flags) and `scheduler_a2.sv` (DECODE → WAIT; REQUEST no longer used).
- **Part 2 (verification):** same testbench `sim/tb_regression.v` for RTL and netlist;
  ten A2 families, all passing at RTL and gate level; exact per-instruction cycle
  check with `compare_cycles --variant a2`; directed `tb_a2.v` sweep.
- **Part 3 (synthesis/PT):** frequency-selection, PPA, critical-path and area tables
  above; paste `runs/a2_ss_lh_cg_2.30/reports/qor.rpt`, `reports/timing.rpt` (first
  path), `pt_reports_n20/summary.rpt`, `pt_reports_n20/power.rpt`. Mention the
  pulse-width ECO as methodology.
- **Part 4 (software model):** `sw/golden.py` `Execution.a2_saving()` predicts the
  per-block saving (`retired`); functional outputs unchanged.

## Files

- `runs/a2_ss_lh_cg_2.30/`: `dc.log`, DC `reports/`, `pt_eco.log`, `post_synth.log`,
  `pt_probe/` (post-ECO signoff on the identity-check VCD), `export.log`,
  `out/gpu_netlist.v` (DC), `out/gpu_netlist_eco.v` (ECO applied, simulated),
  `out/eco_changes*.tcl`, `out/eco_violators.rpt`, `out/gpu.sdc`, `gls/` simulation
  logs, `pt_reports_n{1,5,20}/` and `pt_reports_matadd_n{1,5,20}/`, `power_n*.log`.
- `sweeps/`: period-sweep CSV.
- `verification/`: compressed RTL manifests (`rtl_{a2,a1,baseline}_manifest.json.gz`),
  netlist manifests one per family shard (`netlist_{a2,baseline}/`), `compare_cycles`
  output for RTL and netlist.
