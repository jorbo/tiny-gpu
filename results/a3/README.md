# A3 results: EXECUTE fused into UPDATE

> **Status: round 1 (initial test).** Cycle counts and verification here are final.
> Frequency, area, power and energy were re-measured in the re-test (final: round 4) because round-1 DC runs
> landed in a lean or a bloated outcome by chance (a flaw in `syn/dc_synth.tcl`). Area, power, frequency and energy
> statements below, and conclusions drawn from them, are superseded. Use [`../retest/README.md`](../retest/README.md)
> for those numbers, and see [`../README.md`](../README.md) for the full test and re-test path.

A3 = baseline with `rtl/alu_a3.sv`, `rtl/pc_a3.sv` and `rtl/scheduler_a3.sv`
(`build/gpu_a3.v`, `make compile VARIANT=a3`). The ALU result and next PC are
combinational, so the scheduler goes from WAIT straight to UPDATE and the EXECUTE
state is never entered. `registers.sv` and `lsu.sv` are the baseline files.

Same flow as the baseline and A1 in [../a1/README.md](../a1/README.md): SS 0.75 V /
125 °C, LVT+HVT, clock gating, `syn/constraints.sdc`, each design at its own maximum
frequency. Baseline and A1 numbers below are copied from that file.

## Maximum frequency selection

`VARIANT=a3 CG=1 syn/sweep.sh lh 2.30 2.90 0.05`, then 2.40 ns on its own. Same rule
as A1: pass DC, then close in PrimeTime after `ptpx/pt_eco.tcl` (setup and hold >= 0,
no violators). The binary search treats its lower bound (2.30 ns) as failing without
synthesizing it, and no period below 2.35 ns was run, so 2.35 ns is not shown to be
A3's shortest DC pass. The re-test ran a fixed grid down to 2.10 ns: A3 fails DC at 2.10 ns and signs off at 2.15 ns (rounds 3 and 4).

| Period | DC | PrimeTime after ECO | Result |
|---|---|---|---|
| 2.35 ns | pass (WNS 0.00 rounded) | setup -0.004077 ns on 22 register-file endpoints; 2 max_capacitance pins and 1 max_transition pin left | rejected |
| 2.40 ns | pass (WNS +0.07) | setup +0.066307, hold +0.104924, no violators | **selected** |
| 2.45 ns | pass (WNS 0.00 rounded) | setup +0.000117, hold +0.025082, 0 max_capacitance pins | passes, not used |

The 2.35 ns failure is the same -0.004 ns that rejected the baseline at 2.30 ns.
Evidence for it is in `runs/a3_ss_lh_cg_2.35_rejected/`.

## PPA comparison (PrimeTime, post-ECO)

| | Frequency (MHz) | Period (ns) | Setup WNS (ns) | Hold WNS (ns) | Area (µm²) | Power matmul (mW) | Power matadd (mW) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 425.5 | 2.35 | +0.047952 | +0.091396 | 46,934.043 | 6.6946 | 6.9916 |
| A1 | 444.4 | 2.25 | +0.067512 | +0.091396 | 45,035.333 | 6.5854 | 6.9033 |
| A3 | 416.7 | 2.40 | +0.066307 | +0.104924 | 50,098.390 | 7.0028 | 7.2800 |
| A3 vs baseline | -2.07% | +0.05 | | | +6.74% | +4.60% | +4.13% |

Power is the average over 20 back-to-back kernel launches, kernel windows only, as
for A1. Convergence (total power, mW; `power_n{1,5}.log`, `pt_reports*_n{1,5}/`):

| Launches N | A3 matmul | A3 matadd |
|---:|---:|---:|
| 1 | 6.9666 | 7.1920 |
| 5 | 6.9934 | 7.2673 |
| 20 | 7.0028 | 7.2800 |
| Change 5 → 20 | +0.13% | +0.17% |

Breakdown at N=20 (mW):

| | matmul dynamic | matmul leakage | matadd dynamic | matadd leakage |
|---|---:|---:|---:|---:|
| Baseline | 0.9409 | 5.7537 | 1.1298 | 5.8618 |
| A3 | 1.3156 | 5.6872 | 1.5322 | 5.7479 |
| A3 vs baseline | +39.82% | -1.16% | +35.62% | -1.94% |

The whole power increase is dynamic; leakage is slightly lower despite the larger
area. By PrimeTime power group (`pt_reports_n20/power.rpt`, matmul), 91% of the
dynamic increase is clock-network internal power: 0.813 → 1.153 mW (+0.340 of
+0.375 mW). Combinational and register dynamic power together add 0.03 mW.

The cause is in the flop mapping, not in extra switching. Clock-gating coverage is
about the same (86.2% → 85.4% of registers gated), but DC mapped 1,032 of A3's
2,189 flops to `DFFSSRX1_LVT` (synchronous set/reset flop), against 6 of 2,317 in
the baseline, where almost all are `DFFX1_LVT`. Our reading, not verified by a
controlled run: DC folds reset/write-mux logic into the flop to meet the longer
ALU-to-register-file path, and that cell costs more clock-pin power. All nets are
annotated from the VCD (100%), as for the baseline and A1.

## Latency and energy (legacy kernel testbench, gate level, ECO netlist)

Energy per launch = N=20 kernel-window average power × cycles × period.

| | matmul cycles | matmul latency | matmul energy | matadd cycles | matadd latency | matadd energy |
|---|---:|---:|---:|---:|---:|---:|
| Baseline | 491 | 1,153.85 ns | 7.725 nJ | 178 | 418.30 ns | 2.925 nJ |
| A1 | 455 | 1,023.75 ns | 6.742 nJ | 170 | 382.50 ns | 2.641 nJ |
| A3 | 450 | 1,080.00 ns | 7.563 nJ | 167 | 400.80 ns | 2.918 nJ |
| A3 vs baseline | -8.35% | -6.40% | -2.10% | -6.18% | -4.18% | -0.23% |

A3 saves one cycle per instruction, the same count as A2 (matmul 41, matadd 11 in
this testbench). The slower clock and higher power use up most of that: latency
improves 4-6%, energy is close to unchanged. A1 alone is better than A3 alone on
frequency, area, power, latency and energy. **(Round-1 reading, superseded: in round 4
A3 closes at 2.15 ns with +0.7% area and is better than A1 on latency and energy.)**

## Attribution: what A3 costs

DC critical path at 2.40 ns (`reports/timing.rpt`), arrival 2.17 ns, slack +0.07 ns:
`cores[0]/threads[1]/register_instance/rt_reg[5]` →
`threads[1]/register_instance/registers_reg[7][0]`. In the baseline the path ends
at `alu_instance/alu_out_reg_reg`; in A3 it continues through the write mux into
the register file. That is the expected path change from removing the ALU output
register. (In round 4 this path closes at 2.15 ns, arrival 1.96 ns, so it did not
turn out to cost clock speed.)

Area by module (DC `reports/area.rpt`, µm², summed over all instances):

| Module | Baseline 2.35 ns | A3 2.40 ns | Change |
|---|---:|---:|---:|
| `alu_instance` | 13,833.8 | 14,982.0 | +1,148.2 |
| `register_instance` | 14,751.3 | 16,237.3 | +1,486.0 |
| `pc_instance` | 1,651.2 | 1,108.8 | -542.4 |
| `lsu_instance` | 3,566.1 | 3,785.7 | +219.6 |
| `scheduler_instance` | 567.0 | 524.6 | -42.4 |
| Total cell area (DC) | 46,857.0 | 49,971.6 | +3,114.5 |

The PC shrinks because `next_pc` is no longer registered. The ALU and register file
grow even though the ALU lost its output flops, so the growth is larger cells on the
longer path. DC area also varies with the period by itself (baseline 46.9-50.2k µm²
between 2.30 and 2.50 ns, A3 48.0-50.1k µm² between 2.35 and 2.90 ns), so part of
the +6.74% is optimization variance.

## Verification

The suite is now midterm (1,039) + A1 (817) + A3 (817) = 2,673 instances. The ten A3
families A3_01-A3_10 (goals and expected results in `sim/README.md`) target the
combinational ALU write-back, CMP → NZP → BR without EXECUTE, back-to-back branches
and high PC values. `sim/compare_cycles.py --variant a3` requires an exact saving of
`retired` cycles (one EXECUTE per retired instruction) in single-block fixed-delay
cases. Baseline runs use the same suite: RTL `build/gpu.v`, netlist
`../a1/runs/baseline_ss_lh_cg_2.35/out/gpu_netlist_eco.v` at 2.35 ns.

| Check | Baseline | A3 |
|---|---|---|
| RTL, `--suite all` (2,673 instances; later 3,490, see below), 2.90 ns | 2,673 / 2,673 | 2,673 / 2,673 |
| `compare_cycles --variant a3`, RTL | | 0 violations (2,673 cases) |
| Netlist (ECO netlist, own period), `--suite all` | 2,673 / 2,673 | 2,673 / 2,673 |
| `compare_cycles --variant a3`, netlist | | 0 violations (2,673 cases) |
| Netlist cycles equal to RTL cycles | 2,673 / 2,673 | 2,673 / 2,673 |
| RTL legacy matmul / matadd | PASS 491 / 178 | PASS 450 / 167 |
| GLS legacy matmul / matadd, DC netlist, 2.40 ns | | PASS 450 / 167 |
| GLS legacy matmul / matadd, ECO netlist, 2.40 ns | | PASS 450 / 167 |
| GLS 1 / 5 / 20 launches, ECO netlist (power VCDs) | | PASS (20: 9,000 / 3,340 kernel cycles; N=20 logs in `gls/`, N=1/5 PASS lines in `power_n1.log`/`power_n5.log`) |
| Selected netlist is A3 | | no `alu_out_reg_reg` cells in `out/gpu_netlist.v` |

Per-family cycle savings are in `verification/rtl_a3_compare_cycles.txt` and
`verification/netlist_a3_compare_cycles.txt` (for example A3_01 947.4 → 874.1 cycles,
-7.74%; A3_10 kernels -6.15%). The earlier 1,856-instance netlist manifests (before
the A3 suite existed) are kept in `verification/pre_a3_suite/`.

Synthesis, the 2.35/2.40/2.45 ns PrimeTime runs, the gate-level kernel runs and the N=20
power were run from a teammate's account (paths `/home/cegrad/jayvazian/...` in the logs)
with the same scripts. The power logs show the same kernel-window averaging
(`runs/a3_ss_lh_cg_2.40/pt_matmul_n20.log:63`). The A3 suite, the 2,673- and
3,490-case regressions and the N=1/N=5 power were run on the synthesis host (Icarus
12.0 in `~/.local/bin`). Full 3,490-case re-run: A3 3,490 / 3,490 at RTL and netlist,
`compare_cycles --variant a3` 0 violations (`verification/suite_3490/`).

All numbers above assume an ideal memory (response on the next clock edge, one port
per data channel, no memory area or power). With SRAM-like memory timing the A3
gain shrinks; see [../memory/README.md](../memory/README.md).

## Open items

1. The clock-network power increase follows from 1,032 flops mapped to
   `DFFSSRX1_LVT`. Round 1 found the same mapping in most baseline, A1, A2 and A1+A2
   runs too (`../retest/round1_flop_modes.csv`), so it is not specific to A3. Resolved in the re-test (`../retest/`): with the
   flow fixed, A3 closes at 2.15 ns at 46,555 µm² (+0.7% vs the round-4 baseline).
2. Done: exact A3 cycle rule (`compare_cycles --variant a3`), 0 violations at RTL
   and netlist level.
3. Done: N=1 / N=5 convergence runs (table above).
4. Done: combined A1+A2 and A1+A2+A3 variants, benchmarked in `../a12/`, `../a123/` and `../README.md`.

## Files

- `runs/a3_ss_lh_cg_2.40/`: `dc.log`, DC `reports/`, `pt_eco.log`, `export.log`,
  `out/gpu_netlist.v` (DC), `out/gpu_netlist_eco.v` (ECO applied, simulated),
  `out/eco_changes*.tcl`, `out/gpu.sdc`, `gls/` simulation logs,
  `pt_reports_n20/` and `pt_reports_matadd_n20/` (reported power),
  `pt_reports*_n1/`, `pt_reports*_n5/` and `power_n{1,5}.log` (convergence).
- `runs/a3_ss_lh_cg_2.35_rejected/`: `pt_eco.log` and `out/eco_violators.rpt` for
  the period that failed PrimeTime.
- `sweeps/`: period-sweep CSV.
- `verification/`: compressed RTL manifests (`rtl_{a3,baseline}_manifest.json.gz`),
  netlist manifests one per family shard (`netlist_{a3,baseline}/`,
  `scripts/netlist_shards.sh`), `compare_cycles` output for RTL and netlist, and
  `pre_a3_suite/` (the earlier 1,856-instance netlist run).
