#!/bin/bash
# select_period.sh <sweep_csv> <run_prefix> <expect_matmul_cycles>
#
# Period selection for the re-test, rounds 3 and 4 (results/retest/README.md). Takes the DC-passing periods from a
# syn/sweep.sh CSV in ascending order and runs scripts/post_synth.sh on each (gate-level
# identity check, PrimeTime ECO, PrimeTime timing probe, ECO netlist export) until one
# signs off: setup and hold >= 0 and no violators of any kind in pt_probe/violators.rpt.
# This is the same rule as round 1, applied to every passing grid point instead of only
# the binary-search result.
#
#   scripts/select_period.sh build/sweeps_r2/sweep_ss_lh_cg_a12_nossr.csv \
#       build/sweeps_r2/ss_lh_cg_a12_nossr 414
#
# Prints one line per period tried and "SELECTED <period>" (exit 0), or "NONE" (exit 1).
set -u
cd "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1   # repository root
CSV=$1; PREFIX=$2; EXP=$3
for p in $(awk -F, 'NR > 1 && $NF == "PASS" {print $1}' "$CSV" | sort -n); do
    R=$PWD/${PREFIX}_$p
    bash scripts/post_synth.sh "$R" "$p" "$EXP" > /dev/null 2>&1
    if grep -q IDENTITY_FAIL "$R/post_synth.log"; then
        echo "$p IDENTITY_FAIL"; continue
    fi
    s=$(awk '$1 == "setup_wns" {print $2}' "$R/pt_probe/summary.rpt")
    h=$(awk '$1 == "hold_wns" {print $2}' "$R/pt_probe/summary.rpt")
    v=$(grep -c VIOLATED "$R/pt_probe/violators.rpt")
    echo "$p setup_wns=$s hold_wns=$h violators=$v"
    if [ "$v" = 0 ] && awk -v s="$s" -v h="$h" 'BEGIN {exit !(s >= 0 && h >= 0)}'; then
        echo "SELECTED $p"; exit 0
    fi
done
echo NONE; exit 1
