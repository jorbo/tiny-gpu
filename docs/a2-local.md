# A2 optimization notes

A2 combines the `DECODE` and `REQUEST` stages. The decoder gets the source
register addresses directly from the current instruction. During `DECODE`, the
register files save the operands and the decoder saves the other control
signals. For a load or store, the LSU moves to `REQUESTING`. On the next clock
edge, the LSU sends the memory request using the saved operands. The `WAIT`,
`EXECUTE`, and `UPDATE` stages work as before.

This branch also includes two baseline fixes from the midterm report. CMP now
sets the N, Z, and P flags with direct unsigned comparisons. For a partial
block, the scheduler now uses the PC from the last active lane. The old
synthesis and power results were created before these fixes, so they do not
describe the current RTL.

The following results use the existing testbench and a 2.90 ns clock period:

| Workload | Original cycles | A2 cycles | Reduction |
| --- | ---: | ---: | ---: |
| 2x2 matrix multiplication | 491 | 450 | 41 (8.35%) |
| Eight-element matrix addition | 178 | 167 | 11 (6.18%) |

The report estimated that matrix addition would save 13 cycles. The measured
result is 11 cycles. A state trace shows that A2 removes 13 `REQUEST` cycles,
but the core that finishes last spends two more cycles in `WAIT`. Both programs
produce the correct output.

The A2 test checks dependent arithmetic instructions, different immediate
values, a store followed by a load, all three CMP results, partial blocks, and
stable memory requests. It also checks that the core goes directly from
`DECODE` to `WAIT`. The test passes with 1, 3, 5, and 7 threads and memory
delays of 1, 2, 4, and 8 cycles.

These commands run the main tests on a computer with `sv2v`, Icarus Verilog,
and `make` installed:

```sh
make tb_matmul CLK_PERIOD=2.9
make tb_matadd CLK_PERIOD=2.9
make tb_a2 THREADS=7 MEM_DELAY=8
```

The next steps are to run the full regression and synthesize this RTL at the SS
corner. The synthesis results must be checked for setup time, hold time, pulse
width, and area. New power measurements are also needed before comparing A2
with the corrected baseline.
