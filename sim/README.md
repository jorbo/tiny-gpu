# Verification suite

**Current state (final project):** `--suite all` is 3,490 instances: the midterm suite
(R01-R10, C01-C10; 1,039) plus the A1, A2 and A3 suites (817 each, sections below). All
six designs (baseline, A1, A2, A3, A1+A2, A1+A2+A3) pass all 3,490 at RTL and on their
final netlists; see `results/retest/README.md`. `sim/compare_cycles.py --variant
a1|a2|a3|a12|a123` checks each design's exact cycle saving. The first sections below
describe the midterm suite and record its midterm state.

This suite implements the report's ten constrained-random families (R01 through
R10) and ten corner-case families (C01 through C10). Python 3.9+ and its standard
library are enough to generate vectors and test the reference/generators.

**Update (A1 work, historical):** with Icarus Verilog 12.0 and the local SAED32 models, the
then `--suite all` corpus (1,856 instances: midterm + A1) passed at RTL and on the re-synthesized,
ECO-applied baseline and A1 netlists; see `results/a1/README.md`. The paragraph
below records the midterm state.

**DUT status (midterm): RTL pass, netlist not run.** The full default corpus was compiled
with Icarus Verilog 13.0 and run against converted RTL at 2.90 ns: 1,039 of 1,039
instances pass after two baseline fixes (partial-block PC selection and CMP flag
ordering). The manifest and summary are in `results/verification/`. Netlist mode
has not been run because the SAED32 Verilog models are not installed here; the
archived SS netlist also predates the fixes and must be resynthesized.

## Files

| File | Purpose |
|---|---|
| `sw/golden.py` | Independent eight-bit architectural interpreter and instruction encoding. |
| `sim/cases.py` | Programs, seeded random workloads, corner fixtures, reference expectations. |
| `sim/tb_regression.v` | Shared top-level Verilog testbench for converted RTL or a mapped netlist. |
| `sim/run.py` | Offline export and explicitly requested future simulation, logs, summary manifest. |
| `sim/test_suite.py` | Software-only checks of the interpreter, generators, export, and runner. |
| `sim/compare_cycles.py` | A1/A2/A3 check: compares baseline and optimized manifests of the same cases (cycle savings; `--variant a1|a2|a3|a12|a123`). |

The original TB and cocotb workloads are preserved under `sim/legacy/`. Run commands from the
repository root. On this Mac use `/usr/bin/python3` or another explicitly selected
Python 3.9+ interpreter; no package installation or virtual environment is needed.

## Run without hardware tools

```bash
make verification_unit PYTHON=/usr/bin/python3
make verification_vectors PYTHON=/usr/bin/python3
```

The default export contains **1,039 instances**: 100 random instances for each of
the ten random families plus 39 directed instances across ten corner families.
Output defaults to a new timestamped directory under `build/verification/`.
`manifest.json` records every instance as `not_run`. No simulator is discovered or
invoked in generation mode, which is also the CLI's default mode.

An explicit directory and a small developer sample can be requested:

```bash
/usr/bin/python3 -m sim.run --mode generate --trials 2 --out build/vectors-small
/usr/bin/python3 -m sim.run --case C09 --out build/vectors-branches
```

Output directories must not already exist. This prevents accidental overwriting
of earlier evidence. Use a new `--out` for each command, or omit it for a unique
timestamped directory. Default exports are generated artifacts; the scripts and
software model are the source deliverables to retain in version control.

Each instance contains:

- `program.hex`: 256 sixteen-bit instruction words, padded with NOPs.
- `data.hex`: all 256 initial data bytes, including guard values.
- `expected.hex`: all 256 final bytes, including unchanged guards.
- `writes.hex`: a 32-bit expected accepted-store count for every byte address.
- `case.json`: testcase family, goal, corpus seed, per-instance delay seed, thread
  count, response delays, and reset mode.

The top-level manifest records image/configuration hashes, verification-source
hashes (including the testbench and reference), and per-instance status.
The full-memory comparison detects unexpected writes. Per-address write counts
detect omitted stores even if a destination already contains its expected value,
and duplicate stores even if they write the same value.

## Testcase catalog

Each random family has its own RNG seeded with `1000 + family_number + seed_offset`.
Trials consume that deterministic sequence in order. `--seed-offset` selects a
different reproducible corpus; `--trials` defaults to 100 for **each** random family.

| Family | Verification goal and expected result |
|---|---|
| R01 | Eight-thread random-byte matadd; two cores, modulo-256 sums. |
| R02 | Four-thread random-byte matadd; one core, no idle-core writes. |
| R03 | Random length-12/16 matadd; redispatch and correct block IDs/output indices. |
| R04 | Random 2×2 matmul with bytes 0 through 7; exact integer matrix product. |
| R05 | Random full-byte 2×2 matmul; dot products modulo 256. |
| R06 | Random dependent CONST/ADD/SUB/MUL program; all eight working-register signatures correct. |
| R07 | Eight random nonzero-divisor divisions with dependent additions; quotient-dependent signatures correct. |
| R08 | Six lane-local store/load sequences; stored data, reload signatures, and counts correct. |
| R09 | Random CMP and branch masks with convergent lanes; taken or fallthrough signature correct. |
| R10 | Two-core matadd with independent random channel response delays of 1 through 8 cycles; same correct data despite backpressure. |
| C01 | Thread counts 1, 3, 5, 7; inactive lanes must not write, partial blocks must terminate. |
| C02 | Zero threads; `done` must arrive, memory must be unchanged, no data request permitted. |
| C03 | Thread counts 12, 13, 20; core reuse and partial final block with correct outputs/guards. |
| C04 | Four ADD/SUB boundary programs: 255+1, 0-1, 127+1, 128-1; byte wraparound correct. |
| C05 | MUL 255×255, 255×0, 255×1; results 1, 0, 255. |
| C06 | DIV 0/1, 255/1, 255/255, 1/255; results 0, 255, 1, 0. |
| C07 | Attempts to overwrite R13/R14/R15; metadata signatures remain block ID, 4, and lane ID across 12 threads. |
| C08 | Read/modify/write addresses 0 through 3 and 252 through 255; boundary bytes updated once, other bytes unchanged. |
| C09 | Five less/equal/greater and sign-boundary operand pairs × three individual NZP masks; correct branch signature in all 15 programs. |
| C10 | Reset during the first unacknowledged read or write, then restart; pending response discarded and final outputs/counts correct. |

Corner cases are directed programs, not aliases of the random families. Instances
within a family are not counted as additional assignment testcase types. R06,
R07, and R08 observe intermediate operations through multiple stored signatures.

## Architectural reference contract

The interpreter executes four-lane blocks with protected metadata registers,
eight-bit arithmetic/addresses/PCs, and unsigned division. N/Z/P are bits 2/1/0,
with N for unsigned `a < b`, Z for equality, and P for `a > b`. This is an explicit
expected contract, not an attempt to duplicate the RTL's comparison expression
sizing or flag ordering. C09 exposed a real disagreement with the original ALU;
the RTL now compares the operands directly and matches this contract.

Division by zero, divergent branch decisions, invalid opcodes, nontermination,
and cross-thread memory races are rejected during generation. Programs use
disjoint output/scratch regions per thread and convergent control flow, so the
reference does not depend on hardware arbitration order. It is not a timing model.

The partial-block cases exposed the scheduler's old last-lane PC choice; the RTL
now selects the last active lane's PC. Do not suppress or relabel a DUT failure as
PASS. Any further baseline fixes and fresh synthesis should be separate, documented
work.

## Testbench memory and reset behavior

The memory responder captures one request per valid episode. After a selected
delay of 1 through 8 rising edges it returns data/commits a store and asserts ACK.
ACK remains asserted until valid drops. Request address/data must stay stable
while valid is asserted. Read and write channels are independent, and conflicting
simultaneous accesses are outside the generated corpus. A held-valid store is
committed once, not on every clock edge.

These response timings intentionally have a defined capture/wait/ACK model;
do not compare its cycle counts directly with the older matrix testbench's memory
model. Delays describe the responder, not an SRAM macro or the complete controller
round trip. R10 uses a deterministic testbench LCG initialized from a distinct
recorded per-instance `delay_seed`, sampled separately per transaction/channel.
The seed is derived from the corpus seed and instance name with SHA-256, without
consuming the stimulus RNG. Delays use the LCG's upper bits to avoid a repeated
eight-transaction schedule from its low bits.

C10 asserts reset on a falling edge after a pending transaction has been captured
but before ACK. Dispatcher/core reset propagates during six reset cycles; the
responder drops pending transactions and readiness. External memory contents
survive reset rather than being reloaded to hide earlier writes. The same program
is restarted and compared with a fresh architectural execution. The reset test
models cancellation of an **unacknowledged** memory transaction, not persistence
of a transaction already committed by external memory.

The testbench uses only top-level ports, avoiding hierarchy/name differences
between RTL and synthesized netlists. It checks unknown request signals/payloads,
stable requests, completion, all bytes, and store counts. Failure uses `$fatal(1)`.
Inputs are driven on falling edges. No SDF is applied: future netlist runs check
logical behavior, not setup/hold timing or glitch power.

## Running with a toolchain

The RTL commands below were executed with Icarus Verilog 13.0; the netlist command
is not yet run in this environment. They require Icarus Verilog with SystemVerilog
support (`-g2012`) and `vvp`. The runner never installs tools, regenerates RTL, or
silently skips missing files.

Converted RTL, using the checked-in file or a newly generated equivalent:

```bash
python3 -m sim.run --mode rtl --rtl build/gpu.v --period 2.9 \
  --out build/verification-rtl
```

Mapped netlist (supply all actual mapped Vt cell-model files):

```bash
python3 -m sim.run --mode netlist \
  --netlist results/ss/runs/best_ss_lh_cg/out/gpu_netlist.v \
  --cell-model "$SAED/stdcell_lvt/verilog/saed32nm_lvt.v" \
  --cell-model "$SAED/stdcell_hvt/verilog/saed32nm_hvt.v" \
  --period 2.9 --out build/verification-netlist
```

Set `SAED` to the licensed PDK library directory; it is not downloaded. If a
different netlist includes RVT cells, supply its RVT model too. Use the exact final
post-ECO netlist when validating ECO changes; loading only the earlier DC netlist
does not test a separate PrimeTime change list. Timing closure and SS-corner PPA
remain separate licensed-tool tasks.

The Makefile also provides `verification_rtl` and `verification_netlist`, forwarding
`VERIFY_ARGS` to the corresponding mode. Simulation compiles once and starts a
fresh simulator process per instance. It saves the compile command, source hashes,
compile log, simulator executable hashes, per-instance command/log/status/cycles,
and a final manifest. Timeouts retain available partial stdout/stderr. A clean
exit plus exactly one matching `PASS <instance> cycles=<n>` is required. A missing
marker, explicit failure, tool error, or timeout fails the run. A preflight or
compilation error records `dut_status: error`, never PASS. The default wall timeout
is 60 seconds per compilation/instance; the HDL budget is 100,000 cycles.

Select one family or replay one trial using the same seed offset and a trial
count large enough to include that trial:

```bash
python3 -m sim.run --mode rtl --case C01 --out build/partial-block-check
python3 -m sim.run --mode rtl --case R01_0073 --trials 100 \
  --seed-offset 0 --out build/replay-r01-73
```

Use `--vcd` only when needed; it writes one potentially large waveform per selected
instance. These regression traces are not automatically representative long-window
power traces. A hardware pass is meaningful only for the source hashes and selected
instances recorded in that manifest; run all families before reporting full coverage.

## A1 suite: bypass WAIT for non-memory instructions

`--suite a1` selects ten A1 families (`--suite all` runs midterm + A1 + A2 + A3; the default
`midterm` keeps the 1,039-instance corpus unchanged). A1 changes no architectural
result, so every A1 instance is checked by the same golden model and testbench. The
A1-specific property, one cycle saved per retired non-memory instruction, is
checked against a baseline run of the same cases by `sim/compare_cycles.py`.
Random A1 families use RNG seed `2000 + family_number + seed_offset`; memory map:
inputs 0-63, lane scratch 64-127, signatures 128-255.

| Family | Stimulus | Verification goal and expected result |
|---|---|---|
| A1_01 | Random straight-line CONST/ADD/SUB/MUL/DIV/NOP (32 ops), 8 register signatures | Maximum bypass density; all signatures match the golden model. |
| A1_02 | LDR, then an immediately dependent ALU op; back-to-back LDRs of one address | Load-use right after WAIT→EXECUTE; second load not stale (difference 0). |
| A1_03 | ALU → STR → LDR same lane-local address → ALU, four slots | STR/LDR never bypass; read-after-write through memory is correct. |
| A1_04 | Two shared-address loads → CMP → random-mask BR, taken/fallthrough paths | Bypassed CMP/BR consume waited load results; correct path signature. |
| A1_05 | Counted loop (1–24 trips) of ALU ops with CMP/BRn back-edge | Long runs of bypassed CMP/BR; trip count and accumulators correct. |
| A1_06 | RET-only (1/4/8 threads), NOPs then STR, STR or LDR immediately before RET, CONST to all writable registers | `done` only after the last memory ACK; zero- and one-memory-op edges. |
| A1_07 | Random mixed program, response delays 1–8 per transaction | Memory still waits for every response under backpressure; outputs exact. |
| A1_08 | One mixed program at 1, 3, 5, 7, 12, 13 threads | Partial blocks/redispatch with bypass; disabled lanes issue no requests. |
| A1_09 | Mixed program with reset during the first stalled read/write, then relaunch | Recovery from the new REQUEST→EXECUTE path; no stale response. |
| A1_10 | matmul (4 threads) and matadd (8 threads) with random data | Real kernels: outputs exact, measured cycle reduction. |

```bash
make compile VARIANT=baseline && make compile VARIANT=a1
python3 -m sim.run --mode rtl --suite all --rtl build/gpu.v    --period 2.9 --out build/verification/rtl_baseline
python3 -m sim.run --mode rtl --suite all --rtl build/gpu_a1.v --period 2.9 --out build/verification/rtl_a1
python3 -m sim.compare_cycles build/verification/rtl_baseline/manifest.json \
  build/verification/rtl_a1/manifest.json
```

`compare_cycles` rules: single-block, fixed-delay, no-reset cases must save exactly
`retired - memory_ops` cycles (counts from `sw/golden.py`; one core means no
arbitration). Zero-thread launches must take identical cycles. Other fixed-delay cases must be
strictly faster: with two cores sharing one program-memory channel, fetch
arbitration absorbs most of the saving (8-thread matadd: 196 to 195 cycles in this
testbench, 178 to 170 in the legacy kernel testbench, versus 10 bypassed WAITs per block). Random-delay and reset cases must pass in both runs. The same
commands work in `--mode netlist` with each variant's own netlist.

## A2 suite: DECODE and REQUEST merged

`--suite a2` selects ten A2 families (`rtl/{core,decoder,lsu,registers,scheduler}_a2.sv`,
`make compile VARIANT=a2`). In A2 the register file reads rs/rt and the LSUs arm
LDR/STR straight from the fetched instruction word at the DECODE edge, one cycle
earlier than the baseline's REQUEST state. The families therefore target operands
written by the instruction immediately before, memory requests armed at DECODE,
consecutive memory instructions and freshly fetched branch targets. A2 changes no
architectural result; every instance is checked by the golden model, and
`python3 -m sim.compare_cycles --variant a2` checks the A2 timing property against a
baseline run: single-block, fixed-delay, no-reset cases save exactly `retired` cycles
(one per retired instruction, RET included; `Execution.a2_saving()` in `sw/golden.py`).
Random A2 families use RNG seed `3000 + family_number + seed_offset`; same memory map as A1.

| Family | Stimulus | Verification goal and expected result |
|---|---|---|
| A2_01 | 32-op random ALU chain; every op reads the previous op's destination on rs or rt (DIV with a fresh divisor) | Back-to-back RAW through UPDATE→FETCH→DECODE; all 8 signatures match the golden model. |
| A2_02 | Address computed by the instruction just before LDR; load-use; data-dependent address from a 4-op chain | Register file reads the new address at the DECODE edge; loaded values exact. |
| A2_03 | STR whose address and data were written one and two instructions before; store→load→store→load to one address | LSU arms with fresh rs/rt; second store not masked by the first; difference signature exact. |
| A2_04 | 16 consecutive random LDR/STR with no ALU between, 3 address registers | LSUs re-arm at every DECODE edge; no lost or duplicated requests. |
| A2_05 | Counted loop (1–19 trips) with CMP right after its operand is written, then a random-mask BR | Branch target fetched and decoded immediately; trip count and path signature exact. |
| A2_06 | RET only (1/4/8 threads); LDR as the first instruction; STR first and last; CONST immediates aliasing r13–r15 fields; CONST to all writable registers | DECODE from reset/launch; `done` after last ACK; spurious field reads have no effect. |
| A2_07 | Random RAW-heavy mixed program, response delays 1–8 per transaction | Requests armed at DECODE still wait for every response under backpressure. |
| A2_08 | One mixed program at 1, 3, 5, 7, 12, 13 threads | Partial blocks/redispatch; disabled lanes issue no requests. |
| A2_09 | Mixed program with reset during the first stalled read/write (8-cycle delay), then relaunch | Recovery from requests armed in the merged state; no stale response. |
| A2_10 | matmul (4 threads) and matadd (8 threads) with random data | Real kernels: outputs exact, measured cycle reduction. |

```bash
make compile VARIANT=a2
python3 -m sim.run --mode rtl --suite all --rtl build/gpu_a2.v --period 2.9 --out build/verification/rtl_a2
python3 -m sim.compare_cycles --variant a2 build/verification/rtl_baseline/manifest.json \
  build/verification/rtl_a2/manifest.json
SUITE=all scripts/netlist_shards.sh a2 <run_dir> <period>   # one process per family
```

## A3 suite: EXECUTE fused into UPDATE

`--suite a3` selects ten A3 families (`rtl/{alu,pc,scheduler}_a3.sv`, `make compile
VARIANT=a3`). In A3 the ALU result and next PC are combinational and are captured by
the register file, NZP and PC at the UPDATE edge; the scheduler goes WAIT → UPDATE.
The families therefore target every ALU result on the new combinational write-back
path (operand extremes, MUL wrap, DIV), CMP → NZP → BR with no EXECUTE between,
back-to-back branches, high PC values and the LDR/ALU write-back mux. A3 changes no
architectural result; every instance is checked by the golden model, and
`python3 -m sim.compare_cycles --variant a3` checks the A3 timing property against a
baseline run: single-block, fixed-delay, no-reset cases save exactly `retired` cycles
(one EXECUTE cycle per retired instruction, RET included; `Execution.a3_saving()` in
`sw/golden.py`). Random A3 families use RNG seed `4000 + family_number + seed_offset`;
same memory map as A1.

| Family | Stimulus | Verification goal and expected result |
|---|---|---|
| A3_01 | 32 random CONST/ADD/SUB/MUL/DIV ops, operands half from {0,1,2,15,16,127,128,129,254,255} | Combinational ALU result captured correctly in UPDATE; 8 signatures exact. |
| A3_02 | Eight edge-operand pairs, one ALU op each, result fed to the next ALU op and stored | ADD/SUB wrap, MUL truncation, DIV by 1/255/larger divisor exact. |
| A3_03 | Six CMP-then-BR on edge/equal operands with random masks; path history register | NZP from a CMP is visible to the next BR without EXECUTE; every taken/fallthrough decision exact. |
| A3_04 | CMP → BR → BR → BR on one NZP, forward skips of 0–2 instructions | Back-to-back branches; next_pc = target or current_pc+1 computed combinationally. |
| A3_05 | Counted loop (1–19 trips) with ALU and LDR between CMP and BR | NZP written only by CMP and held across other instructions; trip count exact. |
| A3_06 | RET only (1/4/8 threads); CMP/BR as first instructions; backward branch to PC 1 (60 trips); branch over 220 instructions to PC ~230–250; 200-instruction straight line | PC edges and long programs; `done` timing; outputs exact. |
| A3_07 | Random mixed program, response delays 1–8 per transaction | Memory waits for every response, then WAIT → UPDATE directly. |
| A3_08 | One mixed program at 1, 3, 5, 7, 12, 13 threads | Partial blocks/redispatch; disabled lanes issue no requests. |
| A3_09 | Mixed program with reset during the first stalled read/write (8-cycle delay), then relaunch | Recovery with no EXECUTE state; no stale response. |
| A3_10 | matmul (4 threads) and matadd (8 threads) with random data | Real kernels: outputs exact, measured cycle reduction. |

```bash
make compile VARIANT=a3
python3 -m sim.run --mode rtl --suite all --rtl build/gpu_a3.v --period 2.9 --out build/verification/rtl_a3
python3 -m sim.compare_cycles --variant a3 build/verification/rtl_baseline/manifest.json \
  build/verification/rtl_a3/manifest.json
SUITE=all scripts/netlist_shards.sh a3 results/a3/runs/a3_ss_lh_cg_2.40 2.40
```
