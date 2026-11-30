#!/bin/bash
# netlist_shards.sh <name> <run_dir> <period>: one sim.run process per test family
#   SUITE=all (default) | midterm | a1 | a2 | a3 selects the suite; every family of that suite
#   becomes its own shard (merge with `python3 -m sim.compare_cycles DIR_A DIR_B`, which
#   reads */manifest.json). The family list comes from sim/cases.py, so new suites need
#   no edit here.
#   OUT_ROOT=<dir> (default build/verification) puts the per-case scratch elsewhere, e.g. a
#   local /tmp: each case leaves ~6 files, and the home NFS has a file-count quota.
cd "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1   # repository root
export PATH=$HOME/.local/bin:$PATH
N=$1; R=$2; P=$3; M=$PWD/build/saed_models; O=${OUT_ROOT:-$PWD/build/verification}/netlist_$N
SUITE=${SUITE:-all}
mkdir -p $O
FAMILIES=$(python3 -c "from sim.cases import SUITES
print(' '.join(sorted({c.family for c in SUITES['$SUITE'](1)})))")
run() { python3 -m sim.run --mode netlist --suite $SUITE --netlist $R/out/gpu_netlist_eco.v \
  --cell-model $M/saed32nm_lvt.v --cell-model $M/saed32nm_hvt.v --period $P --timeout 300 \
  --out $O/$1 "${@:2}" > $O/$1.log 2>&1; }
for f in $FAMILIES; do run $f --case $f & done
wait
echo ALL_SHARDS_DONE > $O/DONE
