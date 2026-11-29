"""Executable specifications for R01..R10 and C01..C10 from the midterm report,
plus the A1 (WAIT bypass) suite A1_01..A1_10 in generate_a1_cases(), the A2 (merged
DECODE/REQUEST) suite A2_01..A2_10 in generate_a2_cases() and the A3 (EXECUTE fused
into UPDATE) suite A3_01..A3_10 in generate_a3_cases()."""

from dataclasses import dataclass, field
import hashlib
import random
from typing import Dict, List, Optional

from sw.golden import encode, execute


class Program:
    """Tiny label-aware assembler for generated convergent programs."""

    def __init__(self):
        self.words = []
        self.labels = {}
        self.fixups = []

    def emit(self, op, *args, **kwargs):
        self.words.append(encode(op, *args, **kwargs))

    def label(self, name):
        if name in self.labels:
            raise ValueError("duplicate label: " + name)
        self.labels[name] = len(self.words)

    def branch(self, mask, label):
        self.fixups.append((len(self.words), mask, label))
        self.words.append(0)

    def finish(self):
        result = list(self.words)
        for pc, mask, name in self.fixups:
            if name not in self.labels:
                raise ValueError("undefined label: " + name)
            result[pc] = encode("BR", mask=mask, immediate=self.labels[name])
        if not 1 <= len(result) <= 256:
            raise ValueError("program does not fit instruction memory")
        return result


@dataclass
class Case:
    name: str
    family: str
    goal: str
    program: List[int]
    memory: List[int]
    threads: int
    expected: List[int]
    writes: Dict[int, int]
    seed: Optional[int] = None
    delay_min: int = 1
    delay_max: int = 1
    reset_kind: int = 0  # 1: abort first pending read; 2: abort first pending write
    delay_seed: int = 1
    # A1 performance expectations from sw/golden.py (per block; no functional effect)
    retired: List[int] = field(default_factory=list)
    memory_ops: List[int] = field(default_factory=list)


def make_case(name, family, goal, program, memory, threads=4, *, seed=None,
              delay_min=1, delay_max=1, reset_kind=0):
    if not 1 <= delay_min <= delay_max <= 8:
        raise ValueError("response delays must be between one and eight cycles")
    reference = execute(program, memory, threads)
    # Separate from the family data RNG: trials need different handshake schedules.
    key = (name + ":" + str(seed or 0)).encode("ascii")
    delay_seed = int.from_bytes(hashlib.sha256(key).digest()[:4], "big") or 1
    return Case(name, family, goal, program, list(memory), threads,
                reference.memory, reference.writes, seed, delay_min, delay_max,
                reset_kind, delay_seed, reference.retired, reference.memory_ops)


def initial_memory(rng=None):
    return ([rng.randrange(256) for _ in range(256)] if rng is not None else
            [(37 * i + 91) & 255 for i in range(256)])


def index(p):
    p.emit("MUL", 0, 13, 14)
    p.emit("ADD", 0, 0, 15)


def store_signature(p, register, base=200):
    p.emit("CONST", 11, immediate=base)
    p.emit("ADD", 11, 11, 0)
    p.emit("STR", rs=11, rt=register)


def matadd_program(n):
    p = Program()
    index(p)
    for reg, value in [(1, 0), (2, n), (3, 2*n)]:
        p.emit("CONST", reg, immediate=value)
    p.emit("ADD", 4, 1, 0)
    p.emit("LDR", 4, 4)
    p.emit("ADD", 5, 2, 0)
    p.emit("LDR", 5, 5)
    p.emit("ADD", 6, 4, 5)
    p.emit("ADD", 7, 3, 0)
    p.emit("STR", rs=7, rt=6)
    p.emit("RET")
    return p.finish()


def matmul_program():
    p = Program()
    index(p)
    for reg, value in [(1, 1), (2, 2), (3, 0), (4, 4), (5, 8)]:
        p.emit("CONST", reg, immediate=value)
    p.emit("DIV", 6, 0, 2)
    p.emit("MUL", 7, 6, 2)
    p.emit("SUB", 7, 0, 7)
    p.emit("CONST", 8, immediate=0)
    p.emit("CONST", 9, immediate=0)
    p.label("loop")
    for out, a, b in [(10, 6, 9), (11, 9, 7)]:
        p.emit("MUL", out, a, 2)
        p.emit("ADD", out, out, b)
        p.emit("ADD", out, out, 3 if out == 10 else 4)
        p.emit("LDR", out, out)
    p.emit("MUL", 12, 10, 11)
    p.emit("ADD", 8, 8, 12)
    p.emit("ADD", 9, 9, 1)
    p.emit("CMP", rs=9, rt=2)
    p.branch(4, "loop")
    p.emit("ADD", 9, 5, 0)
    p.emit("STR", rs=9, rt=8)
    p.emit("RET")
    return p.finish()


def arithmetic_program(op, a, b):
    p = Program()
    index(p)
    p.emit("CONST", 1, immediate=a)
    p.emit("CONST", 2, immediate=b)
    p.emit(op, 3, 1, 2)
    store_signature(p, 3)
    p.emit("RET")
    return p.finish()


def branch_program(a, b, mask):
    p = Program()
    index(p)
    p.emit("CONST", 1, immediate=a)
    p.emit("CONST", 2, immediate=b)
    p.emit("CMP", rs=1, rt=2)
    p.branch(mask, "taken")
    p.emit("CONST", 3, immediate=17)
    store_signature(p, 3)
    p.emit("RET")
    p.label("taken")
    p.emit("CONST", 3, immediate=231)
    store_signature(p, 3)
    p.emit("RET")
    return p.finish()


def random_program(family, rng, memory):
    if family in {"R01", "R02", "R03", "R10"}:
        n = {"R01": 8, "R02": 4, "R03": rng.choice([12, 16]), "R10": 8}[family]
        for i in range(2*n):
            memory[i] = rng.randrange(256)
        return matadd_program(n), n
    if family in {"R04", "R05"}:
        limit = 8 if family == "R04" else 256
        memory[:8] = [rng.randrange(limit) for _ in range(8)]
        return matmul_program(), 4
    if family == "R09":
        a, b = rng.randrange(256), rng.randrange(256)
        return branch_program(a, b, rng.randrange(1, 8)), 4
    p = Program()
    index(p)
    if family == "R06":
        for reg in range(1, 9):
            p.emit("CONST", reg, immediate=rng.randrange(256))
        for _ in range(24):
            p.emit(rng.choice(["ADD", "SUB", "MUL"]), rng.randrange(1, 9),
                   rng.randrange(1, 9), rng.randrange(1, 9))
        # Observe every generated register, not just one final arithmetic result.
        for reg in range(1, 9):
            store_signature(p, reg, 128 + 4*(reg-1))
    elif family == "R07":
        for iteration in range(8):
            p.emit("CONST", 1, immediate=rng.randrange(256))
            p.emit("CONST", 2, immediate=rng.randrange(1, 256))
            p.emit("DIV", 3, 1, 2)
            p.emit("ADD", 3, 3, 1)  # Dependent use of the quotient.
            store_signature(p, 3, 128 + 4*iteration)
    elif family == "R08":
        for iteration in range(6):
            base = 32 + 4*iteration
            p.emit("CONST", 1, immediate=base)
            p.emit("ADD", 1, 1, 0)
            p.emit("CONST", 2, immediate=rng.randrange(256))
            p.emit("ADD", 2, 2, 15)
            p.emit("STR", rs=1, rt=2)
            p.emit("LDR", 3, 1)
            store_signature(p, 3, 128 + 4*iteration)
    else:
        raise ValueError("unknown random family: " + family)
    p.emit("RET")
    return p.finish(), 4


def generate_cases(trials=100, seed_offset=0):
    """Return all families; each random family contains `trials` instances."""
    if not isinstance(trials, int) or trials < 1:
        raise ValueError("trials must be a positive integer")
    if not isinstance(seed_offset, int) or seed_offset < 0:
        raise ValueError("seed offset must be a nonnegative integer")
    cases = []
    goals = ["two-core byte addition", "one-core byte addition", "core redispatch",
             "bounded matrix multiplication", "overflowing matrix multiplication",
             "arithmetic dependencies", "nonzero unsigned division",
             "lane-local store/load forwarding", "convergent conditional branches",
             "memory backpressure and channel skew"]
    for number in range(1, 11):
        family, seed = "R%02d" % number, 1000 + number + seed_offset
        rng = random.Random(seed)
        for trial in range(trials):
            memory = initial_memory(rng)
            program, threads = random_program(family, rng, memory)
            cases.append(make_case("%s_%04d" % (family, trial), family,
                                   goals[number-1], program, memory, threads, seed=seed,
                                   delay_max=8 if family == "R10" else 1))

    def add(name, family, goal, program, threads=4, **kwargs):
        cases.append(make_case(name, family, goal, program, initial_memory(),
                               threads, **kwargs))

    for n in [1, 3, 5, 7]:
        add("C01_threads_%d" % n, "C01", "partial-block active-lane masking",
            matadd_program(n), n)
    add("C02_zero_threads", "C02", "empty launch has no data transactions",
        matadd_program(4), 0)
    for n in [12, 13, 20]:
        add("C03_threads_%d" % n, "C03", "redispatch and partial final block",
            matadd_program(n), n)
    for name, op, a, b in [("add_wrap", "ADD", 255, 1), ("sub_wrap", "SUB", 0, 1),
                            ("add_sign_boundary", "ADD", 127, 1),
                            ("sub_sign_boundary", "SUB", 128, 1)]:
        add("C04_" + name, "C04", "eight-bit arithmetic boundaries",
            arithmetic_program(op, a, b))
    for name, a, b in [("max_product", 255, 255), ("zero_product", 255, 0),
                        ("identity_product", 255, 1)]:
        add("C05_" + name, "C05", "product truncation", arithmetic_program("MUL", a, b))
    for a, b in [(0, 1), (255, 1), (255, 255), (1, 255)]:
        add("C06_div_%d_%d" % (a, b), "C06", "quotient boundaries",
            arithmetic_program("DIV", a, b))
    p = Program()
    for reg in [13, 14, 15]:
        p.emit("CONST", reg, immediate=77)
    index(p)
    for reg, base in [(13, 128), (14, 144), (15, 160)]:
        store_signature(p, reg, base)
    p.emit("RET")
    add("C07_metadata", "C07", "read-only metadata across multiple blocks", p.finish(), 12)
    for base in [0, 252]:
        p = Program()
        index(p)
        p.emit("CONST", 1, immediate=base)
        p.emit("ADD", 1, 1, 0)
        p.emit("LDR", 2, 1)
        p.emit("CONST", 3, immediate=1)
        p.emit("ADD", 2, 2, 3)
        p.emit("STR", rs=1, rt=2)
        p.emit("RET")
        add("C08_base_%d" % base, "C08", "memory boundary read/modify/write", p.finish())
    for a, b in [(0, 255), (17, 17), (255, 0), (127, 128), (128, 127)]:
        for mask in [4, 2, 1]:
            add("C09_cmp_%d_%d_mask_%d" % (a, b, mask), "C09",
                "NZP ordering and immediate CMP/BR dependency", branch_program(a, b, mask))
    for kind in [1, 2]:
        add("C10_reset_" + ("read" if kind == 1 else "write"), "C10",
            "abort stalled transaction and restart without stale responses",
            matadd_program(4), reset_kind=kind, delay_min=8, delay_max=8)
    return cases


# ---------------------------------------------------------------------------------
# A1: bypass WAIT for non-memory instructions (rtl/scheduler_a1.sv)
# Functional expectations are unchanged by A1, so every case is checked by the same
# golden model; the A1-specific property (one cycle saved per retired non-memory
# instruction) is checked by sim/compare_cycles.py against a baseline run.
# Memory map used by the A1 generators (idx = global thread index, < 16):
#   0..63    read-only inputs, lane address 16*s + idx
#   64..127  lane-local scratch for store/load, 64 + 16*s + idx
#   128..255 register signatures, 128 + 16*s + idx
# ---------------------------------------------------------------------------------

A1_DATA_REGS = range(1, 9)   # r9/r10: CMP operands and DIV divisor; r11/r12: addresses


def a1_signatures(p, regs=A1_DATA_REGS):
    for slot, reg in enumerate(regs):
        store_signature(p, reg, 128 + 16*slot)


def a1_address(p, reg, base):
    p.emit("CONST", reg, immediate=base)
    p.emit("ADD", reg, reg, 0)


def a1_alu(p, rng, count):
    """Random ALU ops on r1..r8; DIV gets a fresh nonzero divisor in r9."""
    for _ in range(count):
        op = rng.choice(["ADD", "SUB", "MUL", "DIV", "CONST", "NOP"])
        rd, rs, rt = (rng.choice(A1_DATA_REGS) for _ in range(3))
        if op == "CONST":
            p.emit("CONST", rd, immediate=rng.randrange(256))
        elif op == "NOP":
            p.emit("NOP")
        elif op == "DIV":
            p.emit("CONST", 9, immediate=rng.randrange(1, 256))
            p.emit("DIV", rd, rs, 9)
        else:
            # Mix in the thread ID now and then so lanes hold different values.
            p.emit(op, rd, rs, 15 if rng.random() < 0.2 else rt)


def a1_mixed_program(rng, segments=10):
    """Random interleaving of ALU runs, load-use, store/load and CMP/BR segments."""
    p = Program()
    index(p)
    for reg in A1_DATA_REGS:
        p.emit("CONST", reg, immediate=rng.randrange(256))
    labels = 0
    kinds = ["alu", "load", "store", "branch"]
    plan = kinds + [rng.choice(kinds) for _ in range(segments - len(kinds))]
    rng.shuffle(plan)
    for kind in plan:
        if kind == "alu":
            a1_alu(p, rng, rng.randrange(2, 6))
        elif kind == "load":
            rd = rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 16*rng.randrange(4))
            p.emit("LDR", rd, 12)
            p.emit("ADD", rd, rd, rng.choice(A1_DATA_REGS))   # immediate load-use
        elif kind == "store":
            rv, rd = rng.choice(A1_DATA_REGS), rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 64 + 16*rng.randrange(4))
            p.emit("STR", rs=12, rt=rv)
            p.emit("LDR", rd, 12)                               # store->load, no ALU between
            p.emit("SUB", rd, rd, 15)
        else:
            # Lane-independent operands keep the branch convergent.
            p.emit("CONST", 9, immediate=rng.randrange(256))
            p.emit("CONST", 10, immediate=rng.randrange(256))
            p.emit("CMP", rs=9, rt=10)
            target = "skip%d" % labels
            labels += 1
            p.branch(rng.randrange(1, 8), target)
            a1_alu(p, rng, rng.randrange(1, 3))
            p.label(target)
    a1_signatures(p)
    p.emit("RET")
    return p.finish()


def a1_random_program(family, rng, memory):
    """Return (program, threads) for random A1 families; may set input memory."""
    for i in range(64):
        memory[i] = rng.randrange(256)
    if family == "A1_01":
        p = Program()
        index(p)
        for reg in A1_DATA_REGS:
            p.emit("CONST", reg, immediate=rng.randrange(256))
        a1_alu(p, rng, 32)
        a1_signatures(p)
        p.emit("RET")
        return p.finish(), 4
    if family == "A1_02":
        p = Program()
        index(p)
        p.emit("CONST", 4, immediate=rng.randrange(256))
        for slot in range(4):
            a1_address(p, 1, 16*slot)
            p.emit("LDR", 2, 1)
            p.emit("ADD", 3, 2, 15)      # first use right after WAIT -> EXECUTE
            p.emit("MUL", 3, 3, 2)
            p.emit("ADD", 4, 4, 3)
            p.emit("LDR", 5, 1)          # memory -> memory, both must wait
            p.emit("LDR", 6, 1)
            p.emit("SUB", 6, 6, 5)       # always 0: second load did not reuse stale data
            p.emit("ADD", 4, 4, 6)
        a1_signatures(p, [2, 3, 4, 5, 6])
        p.emit("RET")
        return p.finish(), 4
    if family == "A1_03":
        p = Program()
        index(p)
        for slot in range(4):
            a1_address(p, 1, 64 + 16*slot)
            p.emit("CONST", 2, immediate=rng.randrange(256))
            p.emit("ADD", 2, 2, 15)      # ALU immediately before STR
            p.emit("STR", rs=1, rt=2)
            p.emit("LDR", 3, 1)          # RAW through memory
            p.emit("SUB", 3, 3, 15)      # ALU immediately after LDR
            p.emit("ADD", 4, 4, 3)
        a1_signatures(p, [2, 3, 4])
        p.emit("RET")
        return p.finish(), 4
    if family == "A1_04":
        a, b = rng.randrange(256), rng.randrange(256)
        if rng.random() < 0.25:
            b = a
        memory[40], memory[41] = a, b
        p = Program()
        index(p)
        p.emit("CONST", 1, immediate=40)
        p.emit("CONST", 2, immediate=41)
        p.emit("LDR", 3, 1)              # shared read-only address: convergent branch
        p.emit("LDR", 4, 2)
        p.emit("CMP", rs=3, rt=4)        # CMP right after a waited load
        p.branch(rng.randrange(1, 8), "taken")
        p.emit("CONST", 5, immediate=17)
        p.emit("ADD", 5, 5, 3)
        a1_signatures(p, [5])
        p.emit("RET")
        p.label("taken")
        p.emit("CONST", 5, immediate=231)
        p.emit("SUB", 5, 5, 4)
        a1_signatures(p, [5])
        p.emit("RET")
        return p.finish(), 4
    if family == "A1_05":
        p = Program()
        index(p)
        p.emit("CONST", 1, immediate=0)
        p.emit("CONST", 2, immediate=rng.randrange(1, 25))
        p.emit("CONST", 3, immediate=1)
        p.emit("CONST", 4, immediate=rng.randrange(256))
        p.emit("CONST", 5, immediate=0)
        p.label("loop")
        p.emit("ADD", 5, 5, 4)
        p.emit("MUL", 6, 5, 15)
        p.emit("SUB", 6, 6, 3)
        p.emit("ADD", 1, 1, 3)
        p.emit("CMP", rs=1, rt=2)
        p.branch(4, "loop")
        p.emit("NOP")
        a1_signatures(p, [1, 5, 6])
        p.emit("RET")
        return p.finish(), 4
    if family == "A1_07":
        return a1_mixed_program(rng), 4
    raise ValueError("unknown A1 random family: " + family)


A1_GOALS = {
    "A1_01": "max bypass density: random straight-line ALU/CONST/NOP/DIV",
    "A1_02": "load-use right after WAIT->EXECUTE; back-to-back loads still wait",
    "A1_03": "STR/LDR never bypass; RAW through memory between ALU ops",
    "A1_04": "bypassed CMP/BR consuming waited load results",
    "A1_05": "long runs of bypassed CMP/BR in counted loops",
    "A1_06": "RET bypass and completion timing; zero/one memory-op edges",
    "A1_07": "memory backpressure (1-8 cycle responses) with bypassed ALU ops",
    "A1_08": "partial blocks and redispatch with bypass; disabled lanes silent",
    "A1_09": "reset during stalled read/write in bypass-heavy program, relaunch",
    "A1_10": "matmul/matadd workloads with random data",
}


def generate_a1_cases(trials=100, seed_offset=0):
    """A1 suite: random families use `trials` instances; corner families are fixed."""
    if not isinstance(trials, int) or trials < 1:
        raise ValueError("trials must be a positive integer")
    if not isinstance(seed_offset, int) or seed_offset < 0:
        raise ValueError("seed offset must be a nonnegative integer")
    cases = []

    def seed_of(family):
        return 2000 + int(family[-2:]) + seed_offset

    for family in ["A1_01", "A1_02", "A1_03", "A1_04", "A1_05", "A1_07"]:
        seed = seed_of(family)
        rng = random.Random(seed)
        for trial in range(trials):
            memory = initial_memory(rng)
            program, threads = a1_random_program(family, rng, memory)
            cases.append(make_case("%s_%04d" % (family, trial), family, A1_GOALS[family],
                                   program, memory, threads, seed=seed,
                                   delay_max=8 if family == "A1_07" else 1))

    def add(name, family, program, threads=4, memory=None, **kwargs):
        cases.append(make_case(name, family, A1_GOALS[family], program,
                               memory if memory is not None else initial_memory(),
                               threads, **kwargs))

    # A1_06: completion and memory-op edges
    p = Program()
    p.emit("RET")
    ret_only = p.finish()
    for n in [1, 4, 8]:
        add("A1_06_ret_only_threads_%d" % n, "A1_06", ret_only, n)
    p = Program()
    for _ in range(8):
        p.emit("NOP")
    index(p)
    store_signature(p, 15)
    p.emit("RET")
    add("A1_06_nops_then_store", "A1_06", p.finish())
    p = Program()
    index(p)
    p.emit("CONST", 1, immediate=99)
    p.emit("ADD", 1, 1, 15)
    store_signature(p, 1)            # STR is the last instruction before RET
    p.emit("RET")
    add("A1_06_store_before_ret", "A1_06", p.finish())
    p = Program()
    index(p)
    a1_address(p, 3, 64)
    p.emit("CONST", 4, immediate=7)
    p.emit("STR", rs=3, rt=4)
    p.emit("LDR", 5, 3)              # LDR is the last instruction before RET
    p.emit("RET")
    add("A1_06_load_before_ret", "A1_06", p.finish())
    p = Program()
    index(p)
    for reg in range(1, 13):
        p.emit("CONST", reg, immediate=(29 * reg + 3) & 255)
    a1_signatures(p, [1, 6, 12])
    p.emit("RET")
    add("A1_06_const_all_registers", "A1_06", p.finish())

    # A1_08: one mixed program at partial-block and multi-block thread counts
    rng = random.Random(seed_of("A1_08"))
    memory = initial_memory(rng)
    for i in range(64):
        memory[i] = rng.randrange(256)
    program = a1_mixed_program(rng)
    for n in [1, 3, 5, 7, 12, 13]:
        add("A1_08_threads_%d" % n, "A1_08", program, n, memory=list(memory),
            seed=seed_of("A1_08"))

    # A1_09: reset while a memory request is stalled, then a full relaunch
    rng = random.Random(seed_of("A1_09"))
    for variant in range(2):
        memory = initial_memory(rng)
        for i in range(64):
            memory[i] = rng.randrange(256)
        program = a1_mixed_program(rng)
        for kind in [1, 2]:
            add("A1_09_reset_%s_%d" % ("read" if kind == 1 else "write", variant), "A1_09",
                program, memory=list(memory), seed=seed_of("A1_09"),
                reset_kind=kind, delay_min=8, delay_max=8)

    # A1_10: real kernels with random data
    seed = seed_of("A1_10")
    rng = random.Random(seed)
    for trial in range(trials):
        memory = initial_memory(rng)
        memory[:8] = [rng.randrange(256) for _ in range(8)]
        cases.append(make_case("A1_10_matmul_%04d" % trial, "A1_10", A1_GOALS["A1_10"],
                               matmul_program(), memory, 4, seed=seed))
        memory = initial_memory(rng)
        memory[:16] = [rng.randrange(256) for _ in range(16)]
        cases.append(make_case("A1_10_matadd_%04d" % trial, "A1_10", A1_GOALS["A1_10"],
                               matadd_program(8), memory, 8, seed=seed))
    return cases


# ---------------------------------------------------------------------------------
# A2: DECODE and REQUEST merged into one state (rtl/{core,decoder,lsu,registers,
# scheduler}_a2.sv). The register file and LSUs now read rs/rt/LDR/STR straight from
# the fetched instruction word at the DECODE edge instead of from decoder registers
# one cycle later. The risky cases are therefore operands produced by the instruction
# immediately before (RAW across UPDATE -> FETCH -> DECODE), memory requests armed at
# the DECODE edge (address/data registers written just before), consecutive memory
# instructions, and branches whose target is fetched and decoded straight away.
# Functional results are unchanged, so the golden model checks every case; the A2
# timing property (exactly one cycle saved per retired instruction) is checked by
# `sim/compare_cycles.py --variant a2` against a baseline run. Same memory map as A1.
# ---------------------------------------------------------------------------------

def a2_chain(p, rng, count, last):
    """Random ALU ops where every instruction reads the register written just before."""
    for _ in range(count):
        op = rng.choice(["ADD", "SUB", "MUL", "DIV", "ADD", "MUL"])
        rd = rng.choice(A1_DATA_REGS)
        other = rng.choice(list(A1_DATA_REGS) + [13, 14, 15])
        if op == "DIV":
            p.emit("CONST", 9, immediate=rng.randrange(1, 256))
            p.emit("DIV", rd, last, 9)          # rs from two back, rt from one back
        elif rng.random() < 0.5:
            p.emit(op, rd, last, other)         # previous result on rs
        else:
            p.emit(op, rd, other, last)         # previous result on rt
        last = rd
    return last


def a2_mixed_program(rng, segments=10):
    """Random mix of RAW chains, address RAW loads, store/load and CMP/BR segments."""
    p = Program()
    index(p)
    for reg in A1_DATA_REGS:
        p.emit("CONST", reg, immediate=rng.randrange(256))
    last, labels = 1, 0
    kinds = ["chain", "load", "store", "branch"]
    plan = kinds + [rng.choice(kinds) for _ in range(segments - len(kinds))]
    rng.shuffle(plan)
    for kind in plan:
        if kind == "chain":
            last = a2_chain(p, rng, rng.randrange(2, 6), last)
        elif kind == "load":
            rd = rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 16*rng.randrange(4))   # ADD writes r12; LDR reads it next
            p.emit("LDR", rd, 12)
            p.emit("ADD", rd, rd, last)
            last = rd
        elif kind == "store":
            rd = rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 64 + 16*rng.randrange(4))
            p.emit("ADD", 10, last, 15)                # STR data written just before
            p.emit("STR", rs=12, rt=10)
            p.emit("LDR", rd, 12)
            last = rd
        else:
            p.emit("CONST", 9, immediate=rng.randrange(256))
            p.emit("CONST", 10, immediate=rng.randrange(256))   # CMP reads r10 next
            p.emit("CMP", rs=9, rt=10)
            target = "skip%d" % labels
            labels += 1
            p.branch(rng.randrange(1, 8), target)
            last = a2_chain(p, rng, rng.randrange(1, 3), last)
            p.label(target)
    a1_signatures(p)
    p.emit("RET")
    return p.finish()


def a2_random_program(family, rng, memory):
    """Return (program, threads) for random A2 families; may set input memory."""
    for i in range(64):
        memory[i] = rng.randrange(256)
    if family == "A2_01":
        p = Program()
        index(p)
        for reg in A1_DATA_REGS:
            p.emit("CONST", reg, immediate=rng.randrange(256))
        p.emit("ADD", 1, 1, 0)
        a2_chain(p, rng, 32, 1)
        a1_signatures(p)
        p.emit("RET")
        return p.finish(), 4
    if family == "A2_02":
        p = Program()
        index(p)
        p.emit("CONST", 4, immediate=rng.randrange(256))
        for slot in rng.sample(range(4), 4):
            p.emit("CONST", 1, immediate=16*slot)
            p.emit("ADD", 1, 1, 0)       # address written by the instruction before LDR
            p.emit("LDR", 2, 1)
            p.emit("ADD", 3, 2, 4)       # loaded value used by the next instruction
            p.emit("ADD", 1, 3, 0)
            p.emit("CONST", 5, immediate=63)
            p.emit("DIV", 6, 1, 5)       # data-dependent address, still < 64 after masking
            p.emit("MUL", 6, 6, 5)
            p.emit("SUB", 1, 1, 6)       # r1 = (r3 + idx) mod 63
            p.emit("LDR", 4, 1)          # address from a three-op chain, read at DECODE
        a1_signatures(p, [1, 2, 3, 4])
        p.emit("RET")
        return p.finish(), 4
    if family == "A2_03":
        p = Program()
        index(p)
        for slot in range(4):
            p.emit("CONST", 2, immediate=rng.randrange(256))
            p.emit("CONST", 1, immediate=64 + 16*slot)
            p.emit("ADD", 2, 2, 15)      # STR data written two before
            p.emit("ADD", 1, 1, 0)       # STR address written one before
            p.emit("STR", rs=1, rt=2)
            p.emit("LDR", 3, 1)          # load back the value just stored
            p.emit("ADD", 2, 3, 3)
            p.emit("STR", rs=1, rt=2)    # overwrite the same address with fresh data
            p.emit("LDR", 4, 1)
            p.emit("SUB", 5, 4, 3)
        a1_signatures(p, [3, 4, 5])
        p.emit("RET")
        return p.finish(), 4
    if family == "A2_04":
        p = Program()
        index(p)
        a1_address(p, 1, 16*rng.randrange(4))
        a1_address(p, 2, 64 + 16*rng.randrange(4))
        a1_address(p, 3, 64 + 16*rng.randrange(4))
        # Consecutive memory instructions: the LSUs re-arm at every DECODE edge.
        ops = ["LDR", "STR"] * 4 + [rng.choice(["LDR", "STR"]) for _ in range(8)]
        rng.shuffle(ops)
        for op in ops:
            if op == "LDR":
                p.emit("LDR", rng.choice([4, 5, 6, 7]), rng.choice([1, 2, 3]))
            else:
                p.emit("STR", rs=rng.choice([2, 3]), rt=rng.choice([1, 4, 5, 6, 7]))
        a1_signatures(p, [4, 5, 6, 7])
        p.emit("RET")
        return p.finish(), 4
    if family == "A2_05":
        p = Program()
        index(p)
        p.emit("CONST", 1, immediate=0)
        p.emit("CONST", 3, immediate=1)
        p.emit("CONST", 4, immediate=rng.randrange(256))
        p.emit("CONST", 5, immediate=0)
        p.emit("CONST", 2, immediate=rng.randrange(1, 20))
        p.label("loop")
        p.emit("ADD", 5, 5, 4)
        p.emit("MUL", 6, 5, 15)
        p.emit("ADD", 1, 1, 3)
        p.emit("CMP", rs=1, rt=2)        # CMP reads r1 written by the previous ADD
        p.branch(4, "loop")              # taken target is fetched and decoded next
        p.emit("CMP", rs=5, rt=4)
        p.branch(rng.randrange(1, 8), "tail")
        p.emit("ADD", 7, 6, 5)
        p.label("tail")
        p.emit("ADD", 7, 7, 1)
        a1_signatures(p, [1, 5, 6, 7])
        p.emit("RET")
        return p.finish(), 4
    if family == "A2_07":
        return a2_mixed_program(rng), 4
    raise ValueError("unknown A2 random family: " + family)


A2_GOALS = {
    "A2_01": "back-to-back RAW: every ALU op reads the previous result (rs or rt)",
    "A2_02": "LDR address written by the instruction just before; load-use chains",
    "A2_03": "STR address/data written just before; store-load-store-load same address",
    "A2_04": "consecutive LDR/STR with no ALU between; LSU re-armed every DECODE",
    "A2_05": "CMP right after its operand is written; taken/not-taken BR targets",
    "A2_06": "edges: RET only, LDR as first instr, STR before RET, fields aliasing r13-r15",
    "A2_07": "memory backpressure (1-8 cycle responses) with RAW-heavy mixed program",
    "A2_08": "partial blocks and redispatch; disabled lanes issue no requests",
    "A2_09": "reset during a stalled read/write armed at DECODE, then relaunch",
    "A2_10": "matmul/matadd workloads with random data",
}


def generate_a2_cases(trials=100, seed_offset=0):
    """A2 suite: random families use `trials` instances; corner families are fixed."""
    if not isinstance(trials, int) or trials < 1:
        raise ValueError("trials must be a positive integer")
    if not isinstance(seed_offset, int) or seed_offset < 0:
        raise ValueError("seed offset must be a nonnegative integer")
    cases = []

    def seed_of(family):
        return 3000 + int(family[-2:]) + seed_offset

    for family in ["A2_01", "A2_02", "A2_03", "A2_04", "A2_05", "A2_07"]:
        seed = seed_of(family)
        rng = random.Random(seed)
        for trial in range(trials):
            memory = initial_memory(rng)
            program, threads = a2_random_program(family, rng, memory)
            cases.append(make_case("%s_%04d" % (family, trial), family, A2_GOALS[family],
                                   program, memory, threads, seed=seed,
                                   delay_max=8 if family == "A2_07" else 1))

    def add(name, family, program, threads=4, memory=None, **kwargs):
        cases.append(make_case(name, family, A2_GOALS[family], program,
                               memory if memory is not None else initial_memory(),
                               threads, **kwargs))

    # A2_06: decode edges
    p = Program()
    p.emit("RET")
    for n in [1, 4, 8]:
        add("A2_06_ret_only_threads_%d" % n, "A2_06", p.finish(), n)
    p = Program()
    p.emit("LDR", 1, 15)             # first instruction is a load (address = thread idx)
    p.emit("ADD", 1, 1, 14)
    index(p)
    store_signature(p, 1)
    p.emit("RET")
    add("A2_06_load_first", "A2_06", p.finish())
    p = Program()
    p.emit("STR", rs=15, rt=13)      # first instruction is a store
    index(p)
    p.emit("CONST", 1, immediate=99)
    p.emit("ADD", 1, 1, 15)
    store_signature(p, 1)            # STR is the last instruction before RET
    p.emit("RET")
    add("A2_06_store_first_and_last", "A2_06", p.finish())
    p = Program()
    index(p)
    # CONST immediates whose bit fields alias rs=13..15/rt=13..15: the register file
    # reads them at DECODE, but CONST must still write only the immediate.
    for reg, imm in zip(range(1, 9), [0xDE, 0xEF, 0xFD, 0xFF, 0xD0, 0x0F, 0xE1, 0x1D]):
        p.emit("CONST", reg, immediate=imm)
    p.emit("NOP")
    p.emit("ADD", 1, 1, 2)
    a1_signatures(p, [1, 3, 5, 8])
    p.emit("RET")
    add("A2_06_const_field_aliasing", "A2_06", p.finish())
    p = Program()
    index(p)
    for reg in range(1, 13):
        p.emit("CONST", reg, immediate=(53 * reg + 7) & 255)
    a1_signatures(p, [1, 6, 12])
    p.emit("RET")
    add("A2_06_const_all_registers", "A2_06", p.finish())

    # A2_08: one mixed program at partial-block and multi-block thread counts
    rng = random.Random(seed_of("A2_08"))
    memory = initial_memory(rng)
    for i in range(64):
        memory[i] = rng.randrange(256)
    program = a2_mixed_program(rng)
    for n in [1, 3, 5, 7, 12, 13]:
        add("A2_08_threads_%d" % n, "A2_08", program, n, memory=list(memory),
            seed=seed_of("A2_08"))

    # A2_09: reset while a memory request is stalled, then a full relaunch
    rng = random.Random(seed_of("A2_09"))
    for variant in range(2):
        memory = initial_memory(rng)
        for i in range(64):
            memory[i] = rng.randrange(256)
        program = a2_mixed_program(rng)
        for kind in [1, 2]:
            add("A2_09_reset_%s_%d" % ("read" if kind == 1 else "write", variant), "A2_09",
                program, memory=list(memory), seed=seed_of("A2_09"),
                reset_kind=kind, delay_min=8, delay_max=8)

    # A2_10: real kernels with random data
    seed = seed_of("A2_10")
    rng = random.Random(seed)
    for trial in range(trials):
        memory = initial_memory(rng)
        memory[:8] = [rng.randrange(256) for _ in range(8)]
        cases.append(make_case("A2_10_matmul_%04d" % trial, "A2_10", A2_GOALS["A2_10"],
                               matmul_program(), memory, 4, seed=seed))
        memory = initial_memory(rng)
        memory[:16] = [rng.randrange(256) for _ in range(16)]
        cases.append(make_case("A2_10_matadd_%04d" % trial, "A2_10", A2_GOALS["A2_10"],
                               matadd_program(8), memory, 8, seed=seed))
    return cases


# ---------------------------------------------------------------------------------
# A3: EXECUTE fused into UPDATE (rtl/{alu,pc,scheduler}_a3.sv). The ALU result and
# next PC are combinational from the rs/rt/NZP registers and decoder outputs, and the
# register file / NZP / PC capture them at the UPDATE edge; the scheduler goes WAIT ->
# UPDATE. The risky cases are therefore every ALU result being captured from a
# combinational path (all ops, operand extremes, MUL wrap, DIV), CMP -> NZP -> BR
# with no EXECUTE in between, branches back to back or to nearby/far targets (next_pc
# straight from current_pc), long programs (8-bit PC), and the LDR/ALU write-back
# mux now selecting between a register and a combinational value. Functional results
# are unchanged, so the golden model checks every case; the A3 timing property
# (exactly one cycle saved per retired instruction) is checked by
# `sim/compare_cycles.py --variant a3` against a baseline run. Same memory map as A1.
# ---------------------------------------------------------------------------------

A3_EDGES = [0, 1, 2, 15, 16, 127, 128, 129, 254, 255]


def a3_operand(rng):
    return rng.choice(A3_EDGES) if rng.random() < 0.5 else rng.randrange(256)


def a3_alu(p, rng, count):
    """Random ALU ops on r1..r8 with extreme constants mixed in; DIV gets a nonzero
    divisor (r9), including 1, 255 and divisors larger than the dividend."""
    for _ in range(count):
        op = rng.choice(["ADD", "SUB", "MUL", "DIV", "CONST"])
        rd, rs, rt = (rng.choice(A1_DATA_REGS) for _ in range(3))
        if op == "CONST":
            p.emit("CONST", rd, immediate=a3_operand(rng))
        elif op == "DIV":
            p.emit("CONST", 9, immediate=rng.choice([1, 2, 255, 128, rng.randrange(1, 256)]))
            p.emit("DIV", rd, rs, 9)
        else:
            p.emit(op, rd, rs, 15 if rng.random() < 0.2 else rt)


def a3_cmp_br(p, rng, label, a=None, b=None, mask=None):
    """CMP of two lane-independent operands immediately followed by BR."""
    p.emit("CONST", 9, immediate=a3_operand(rng) if a is None else a)
    p.emit("CONST", 10, immediate=a3_operand(rng) if b is None else b)
    p.emit("CMP", rs=9, rt=10)
    p.branch(rng.randrange(1, 8) if mask is None else mask, label)


def a3_mixed_program(rng, segments=10):
    """Random mix of ALU runs, loads, store/load and CMP/BR segments."""
    p = Program()
    index(p)
    for reg in A1_DATA_REGS:
        p.emit("CONST", reg, immediate=a3_operand(rng))
    labels = 0
    kinds = ["alu", "load", "store", "branch"]
    plan = kinds + [rng.choice(kinds) for _ in range(segments - len(kinds))]
    rng.shuffle(plan)
    for kind in plan:
        if kind == "alu":
            a3_alu(p, rng, rng.randrange(2, 6))
        elif kind == "load":
            rd = rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 16*rng.randrange(4))
            p.emit("LDR", rd, 12)                      # LSU write-back
            p.emit("MUL", rd, rd, rng.choice(A1_DATA_REGS))   # then ALU write-back
        elif kind == "store":
            rv, rd = rng.choice(A1_DATA_REGS), rng.choice(A1_DATA_REGS)
            a1_address(p, 12, 64 + 16*rng.randrange(4))
            p.emit("SUB", rv, rv, 15)
            p.emit("STR", rs=12, rt=rv)
            p.emit("LDR", rd, 12)
        else:
            target = "skip%d" % labels
            labels += 1
            a3_cmp_br(p, rng, target)
            a3_alu(p, rng, rng.randrange(1, 3))
            p.label(target)
    a1_signatures(p)
    p.emit("RET")
    return p.finish()


def a3_random_program(family, rng, memory):
    """Return (program, threads) for random A3 families; may set input memory."""
    for i in range(64):
        memory[i] = rng.randrange(256)
    if family == "A3_01":
        p = Program()
        index(p)
        for reg in A1_DATA_REGS:
            p.emit("CONST", reg, immediate=a3_operand(rng))
        a3_alu(p, rng, 32)
        a1_signatures(p)
        p.emit("RET")
        return p.finish(), 4
    if family == "A3_02":
        # Every ALU op on extreme operand pairs, each result stored immediately.
        p = Program()
        index(p)
        slot = 0
        for _ in range(8):
            a, b = rng.choice(A3_EDGES), rng.choice(A3_EDGES)
            op = rng.choice(["ADD", "SUB", "MUL", "DIV"])
            if op == "DIV" and b == 0:
                b = rng.choice([1, 255])
            p.emit("CONST", 1, immediate=a)
            p.emit("CONST", 2, immediate=b)
            p.emit(op, 3, 1, 2)
            p.emit("ADD", 4, 3, 15)       # ALU result feeds the next ALU op
            store_signature(p, 4, 128 + 16*slot)
            slot += 1
        p.emit("RET")
        return p.finish(), 4
    if family == "A3_03":
        # CMP -> BR on edge operands, every mask; path signature records the outcome.
        p = Program()
        index(p)
        p.emit("CONST", 5, immediate=0)
        for i in range(6):
            a, b = rng.choice(A3_EDGES), rng.choice(A3_EDGES)
            if rng.random() < 0.3:
                b = a
            a3_cmp_br(p, rng, "t%d" % i, a, b, rng.randrange(1, 8))
            p.emit("CONST", 6, immediate=1 << (i % 8))
            p.emit("ADD", 5, 5, 6)        # fallthrough marker
            p.label("t%d" % i)
            p.emit("ADD", 5, 5, 5)        # always: shift history
        a1_signatures(p, [5])
        p.emit("RET")
        return p.finish(), 4
    if family == "A3_04":
        # Back-to-back branches reusing one NZP; forward skips of 0..2 instructions.
        p = Program()
        index(p)
        p.emit("CONST", 5, immediate=rng.randrange(256))
        for i in range(5):
            a3_cmp_br(p, rng, "a%d" % i)
            p.branch(rng.randrange(1, 8), "b%d" % i)   # BR right after BR, same NZP
            p.branch(rng.randrange(1, 8), "b%d" % i)
            for _ in range(rng.randrange(0, 3)):
                p.emit("ADD", 5, 5, 15)
            p.label("a%d" % i)
            p.emit("MUL", 5, 5, 5)
            p.label("b%d" % i)
            p.emit("ADD", 5, 5, 0)
        a1_signatures(p, [5])
        p.emit("RET")
        return p.finish(), 4
    if family == "A3_05":
        # Counted loop; NZP must survive intervening ALU/LDR (only CMP writes it).
        p = Program()
        index(p)
        p.emit("CONST", 1, immediate=0)
        p.emit("CONST", 2, immediate=rng.randrange(1, 20))
        p.emit("CONST", 3, immediate=1)
        p.emit("CONST", 4, immediate=rng.randrange(256))
        p.emit("CONST", 5, immediate=0)
        p.emit("CONST", 7, immediate=16*rng.randrange(4))
        p.emit("ADD", 7, 7, 0)
        p.label("loop")
        p.emit("ADD", 1, 1, 3)
        p.emit("CMP", rs=1, rt=2)
        p.emit("ADD", 5, 5, 4)           # ALU between CMP and BR
        p.emit("LDR", 6, 7)              # load between CMP and BR
        p.emit("MUL", 6, 6, 5)
        p.branch(4, "loop")
        a1_signatures(p, [1, 5, 6])
        p.emit("RET")
        return p.finish(), 4
    if family == "A3_07":
        return a3_mixed_program(rng), 4
    raise ValueError("unknown A3 random family: " + family)


A3_GOALS = {
    "A3_01": "dense random ALU/CONST/DIV with extreme operands; combinational write-back",
    "A3_02": "each ALU op on edge operand pairs (0/1/127/128/255, MUL wrap, DIV)",
    "A3_03": "CMP immediately before BR on edge operands, all seven masks",
    "A3_04": "back-to-back BRs on one NZP; short forward skips; next_pc from current_pc",
    "A3_05": "counted loops; NZP held across ALU/LDR between CMP and BR",
    "A3_06": "edges: RET only, BR/CMP first, branch to PC 0 region, long 8-bit-PC program",
    "A3_07": "memory backpressure (1-8 cycle responses) with mixed program",
    "A3_08": "partial blocks and redispatch; disabled lanes silent",
    "A3_09": "reset during a stalled read/write, then relaunch",
    "A3_10": "matmul/matadd workloads with random data",
}


def generate_a3_cases(trials=100, seed_offset=0):
    """A3 suite: random families use `trials` instances; corner families are fixed."""
    if not isinstance(trials, int) or trials < 1:
        raise ValueError("trials must be a positive integer")
    if not isinstance(seed_offset, int) or seed_offset < 0:
        raise ValueError("seed offset must be a nonnegative integer")
    cases = []

    def seed_of(family):
        return 4000 + int(family[-2:]) + seed_offset

    for family in ["A3_01", "A3_02", "A3_03", "A3_04", "A3_05", "A3_07"]:
        seed = seed_of(family)
        rng = random.Random(seed)
        for trial in range(trials):
            memory = initial_memory(rng)
            program, threads = a3_random_program(family, rng, memory)
            cases.append(make_case("%s_%04d" % (family, trial), family, A3_GOALS[family],
                                   program, memory, threads, seed=seed,
                                   delay_max=8 if family == "A3_07" else 1))

    def add(name, family, program, threads=4, memory=None, **kwargs):
        cases.append(make_case(name, family, A3_GOALS[family], program,
                               memory if memory is not None else initial_memory(),
                               threads, **kwargs))

    # A3_06: PC and completion edges
    p = Program()
    p.emit("RET")
    for n in [1, 4, 8]:
        add("A3_06_ret_only_threads_%d" % n, "A3_06", p.finish(), n)
    p = Program()
    p.emit("CMP", rs=13, rt=13)      # first instruction: CMP (Z), then BR
    p.branch(2, "z")
    p.emit("CONST", 1, immediate=11)
    p.label("z")
    p.emit("CONST", 2, immediate=22)
    index(p)
    a1_signatures(p, [1, 2])
    p.emit("RET")
    add("A3_06_cmp_br_first", "A3_06", p.finish())
    p = Program()
    p.emit("CONST", 1, immediate=0)  # loop body starts at PC 0
    p.label("top")
    p.emit("CONST", 2, immediate=3)
    p.emit("ADD", 1, 1, 2)           # lane-independent counter: convergent loop
    p.emit("CONST", 3, immediate=60)
    p.emit("CMP", rs=1, rt=3)
    p.branch(4, "top")               # backward branch to PC 1
    index(p)
    a1_signatures(p, [1])
    p.emit("RET")
    add("A3_06_branch_to_pc1", "A3_06", p.finish(), 1)
    p = Program()
    index(p)
    p.emit("CONST", 1, immediate=1)
    p.emit("CONST", 3, immediate=3)
    p.emit("CMP", rs=3, rt=1)
    p.branch(1, "far")               # P: jump over ~220 instructions
    for i in range(220):
        p.emit("ADD", 1, 1, 1)
    p.label("far")
    for i in range(20):              # executes through PC ~250
        p.emit("ADD", 1, 1, 3)
    a1_signatures(p, [1])
    p.emit("RET")
    add("A3_06_far_branch_high_pc", "A3_06", p.finish())
    p = Program()
    index(p)
    for i in range(200):             # straight-line program filling most of 8-bit PC space
        p.emit(["ADD", "SUB", "MUL"][i % 3], 1 + i % 8, 1 + (i + 3) % 8, 15)
    a1_signatures(p, [1, 4, 8])
    p.emit("RET")
    add("A3_06_long_straight_line", "A3_06", p.finish())

    # A3_08: one mixed program at partial-block and multi-block thread counts
    rng = random.Random(seed_of("A3_08"))
    memory = initial_memory(rng)
    for i in range(64):
        memory[i] = rng.randrange(256)
    program = a3_mixed_program(rng)
    for n in [1, 3, 5, 7, 12, 13]:
        add("A3_08_threads_%d" % n, "A3_08", program, n, memory=list(memory),
            seed=seed_of("A3_08"))

    # A3_09: reset while a memory request is stalled, then a full relaunch
    rng = random.Random(seed_of("A3_09"))
    for variant in range(2):
        memory = initial_memory(rng)
        for i in range(64):
            memory[i] = rng.randrange(256)
        program = a3_mixed_program(rng)
        for kind in [1, 2]:
            add("A3_09_reset_%s_%d" % ("read" if kind == 1 else "write", variant), "A3_09",
                program, memory=list(memory), seed=seed_of("A3_09"),
                reset_kind=kind, delay_min=8, delay_max=8)

    # A3_10: real kernels with random data
    seed = seed_of("A3_10")
    rng = random.Random(seed)
    for trial in range(trials):
        memory = initial_memory(rng)
        memory[:8] = [rng.randrange(256) for _ in range(8)]
        cases.append(make_case("A3_10_matmul_%04d" % trial, "A3_10", A3_GOALS["A3_10"],
                               matmul_program(), memory, 4, seed=seed))
        memory = initial_memory(rng)
        memory[:16] = [rng.randrange(256) for _ in range(16)]
        cases.append(make_case("A3_10_matadd_%04d" % trial, "A3_10", A3_GOALS["A3_10"],
                               matadd_program(8), memory, 8, seed=seed))
    return cases


SUITES = {
    "midterm": generate_cases,
    "a1": generate_a1_cases,
    "a2": generate_a2_cases,
    "a3": generate_a3_cases,
    "all": lambda trials=100, seed_offset=0: (generate_cases(trials, seed_offset)
                                              + generate_a1_cases(trials, seed_offset)
                                              + generate_a2_cases(trials, seed_offset)
                                              + generate_a3_cases(trials, seed_offset)),
}
