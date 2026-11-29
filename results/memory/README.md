# Memory sensitivity: what the A1-A3 numbers assume about memory

Every PPA, latency and energy number in `results/a1/` and `results/a3/` uses an
**ideal memory**: program and data memory are testbench arrays outside the
synthesized `gpu`, a request is answered on the next clock edge, and each of the four
data channels has its own port. No memory area, power or macro timing is included.

This directory measures how the kernel cycle counts change when the memory behaves
like the SAED32 SRAM macros instead. It changes cycle counts only. It is RTL
simulation; nothing here was synthesized and no macro was instantiated.

## Model

`sim/legacy/tb_gpu.v` takes three optional plusargs. Without them it is the ideal
memory, and the waveforms at the `gpu` ports are identical to the previous testbench
(checked by comparing VCDs of 3-launch matmul and matadd runs).

| Plusarg | Meaning | Default |
|---|---|---|
| `+mem_wait=W` | extra clock cycles before a response (access time) | 0 |
| `+mem_cycle=C` | minimum clock cycles between access starts on one macro port (cycle / busy time) | 1 |
| `+data_banks=B` | 0: one data port per channel. 1, 2, 4: data memory is B single-port macros, bank = address % B | 0 |

The program memory is one single-port macro and uses `W` and `C`. A shared data port
is granted in rotating order. Mapping from a datasheet at clock period P:
`W = ceil(t_access / P) - 1`, `C = ceil(t_cycle / P)`. For `SRAM1RW256x8` (6 ns cycle,
3 ns access, from `docs/progress_slides.md`) this gives W=1, C=3 at every period we
use (2.25, 2.35, 2.40 ns). The datasheet's general "500 MHz" figures (3 ns cycle,
2 ns access) give W=0, C=2.

Reproduce: `bash scripts/mem_sweep.sh > results/memory/mem_sweep.csv`. All 96 runs
pass their output checks.

## Response latency only (one port per channel)

Kernel cycles; percentages are against the baseline in the same row.

**matmul** (4 threads, one block)

| Memory model | Baseline | A1 | A2 | A3 |
|---|---:|---:|---:|---:|
| ideal, response next edge | 491 | 455 (-7.3%) | 450 (-8.4%) | 450 (-8.4%) |
| +1 wait cycle | 537 | 501 (-6.7%) | 496 (-7.6%) | 496 (-7.6%) |
| +3 wait cycles | 629 | 593 (-5.7%) | 588 (-6.5%) | 588 (-6.5%) |
| +7 wait cycles | 813 | 777 (-4.4%) | 772 (-5.0%) | 772 (-5.0%) |

**matadd** (8 threads, two blocks on two cores)

| Memory model | Baseline | A1 | A2 | A3 |
|---|---:|---:|---:|---:|
| ideal, response next edge | 178 | 170 (-4.5%) | 167 (-6.2%) | 167 (-6.2%) |
| +1 wait cycle | 197 | 196 (-0.5%) | 193 (-2.0%) | 193 (-2.0%) |
| +3 wait cycles | 249 | 248 (-0.4%) | 245 (-1.6%) | 245 (-1.6%) |
| +7 wait cycles | 353 | 352 (-0.3%) | 349 (-1.1%) | 349 (-1.1%) |

## SRAM-like memory (wait, busy time, single-port banks)

**matmul**

| Memory model | Baseline | A1 | A2 | A3 |
|---|---:|---:|---:|---:|
| ideal | 491 | 455 (-7.3%) | 450 (-8.4%) | 450 (-8.4%) |
| per-macro datasheet (W=1, C=3), port per channel | 537 | 501 (-6.7%) | 496 (-7.6%) | 496 (-7.6%) |
| per-macro datasheet, 4 banks | 549 | 513 (-6.6%) | 508 (-7.5%) | 508 (-7.5%) |
| per-macro datasheet, 2 banks | 564 | 528 (-6.4%) | 523 (-7.3%) | 523 (-7.3%) |
| per-macro datasheet, 1 macro | 582 | 546 (-6.2%) | 541 (-7.0%) | 541 (-7.0%) |
| general spec (W=0, C=2), 4 banks | 499 | 463 (-7.2%) | 458 (-8.2%) | 458 (-8.2%) |
| general spec, 2 banks | 509 | 473 (-7.1%) | 468 (-8.1%) | 468 (-8.1%) |
| general spec, 1 macro | 521 | 485 (-6.9%) | 480 (-7.9%) | 480 (-7.9%) |

**matadd**

| Memory model | Baseline | A1 | A2 | A3 |
|---|---:|---:|---:|---:|
| ideal | 178 | 170 (-4.5%) | 167 (-6.2%) | 167 (-6.2%) |
| per-macro datasheet (W=1, C=3), port per channel | 197 | 196 (-0.5%) | 193 (-2.0%) | 193 (-2.0%) |
| per-macro datasheet, 4 banks | 197 | 196 (-0.5%) | 193 (-2.0%) | 193 (-2.0%) |
| per-macro datasheet, 2 banks | 206 | 205 (-0.5%) | 202 (-1.9%) | 202 (-1.9%) |
| per-macro datasheet, 1 macro | 230 | 226 (-1.7%) | 223 (-3.0%) | 223 (-3.0%) |
| general spec (W=0, C=2), 4 banks | 178 | 170 (-4.5%) | 167 (-6.2%) | 167 (-6.2%) |
| general spec, 2 banks | 184 | 176 (-4.3%) | 173 (-6.0%) | 173 (-6.0%) |
| general spec, 1 macro | 199 | 191 (-4.0%) | 188 (-5.5%) | 188 (-5.5%) |

## Latency at each design's own period

Cycles × selected period (baseline 2.35 ns, A1 2.25 ns, A3 2.40 ns). A2 has not been
synthesized on this flow, so it has no period.

| Kernel, memory model | Baseline (ns) | A1 (ns) | A3 (ns) |
|---|---:|---:|---:|
| matmul, ideal | 1153.85 | 1023.75 (-11.3%) | 1080.00 (-6.4%) |
| matmul, per-macro datasheet, 4 banks | 1290.15 | 1154.25 (-10.5%) | 1219.20 (-5.5%) |
| matmul, per-macro datasheet, 1 macro | 1367.70 | 1228.50 (-10.2%) | 1298.40 (-5.1%) |
| matadd, ideal | 418.30 | 382.50 (-8.6%) | 400.80 (-4.2%) |
| matadd, per-macro datasheet, 4 banks | 462.95 | 441.00 (-4.7%) | 463.20 (+0.1%) |
| matadd, per-macro datasheet, 1 macro | 540.50 | 508.50 (-5.9%) | 535.20 (-1.0%) |

## Findings

- **matmul savings are independent of the memory.** A1 saves 36 cycles and A2 and A3
  save 41 in every configuration. The baseline grows, so the percentage shrinks
  (A3: -8.4% ideal, -7.0% with one datasheet macro).
- **matadd savings mostly disappear once the memory has any wait.** With one extra
  wait cycle A1 saves 1 cycle instead of 8, and A2/A3 save 4 instead of 11. The two
  cores share one program-memory channel, and the slower fetch absorbs the saved
  state. This is the effect `results/a1/README.md` already notes for the regression
  testbench.
- **With the datasheet macro, A3 no longer improves matadd latency** at its 2.40 ns
  period (see the latency table); its matmul gain drops to about 5%. A1 keeps a
  5-10% latency gain because it also has the faster clock.
- **Busy time alone costs nothing here.** "W=1, C=3, port per channel" equals "+1 wait
  cycle": consecutive accesses on one port are already at least 3 cycles apart.
- **A single data macro is the expensive choice.** For matmul it adds 45 cycles over
  per-channel ports at datasheet timing; four interleaved banks add 12. For matadd
  four interleaved banks add none.

## Not covered

- Memory area and power. `docs/progress_slides.md` estimates 25,899 µm² for three
  `SRAM1RW256x8` macros and notes the library has no usable leakage or timing arcs.
- Wrapper, address-decode and wire delay around a macro, and the setup the macro
  needs from the `gpu` outputs (the SDC only reserves 20% of the period at the I/O).
- Gate-level runs and power with this model; only RTL cycle counts were taken.
- Other workloads. Bank conflicts depend on the address pattern of the kernel.
