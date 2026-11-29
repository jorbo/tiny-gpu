#!/bin/bash
# mem_sweep.sh [wait:cycle:banks ...]: kernel cycle counts per design variant under the
# SRAM-like memory model in sim/legacy/tb_gpu.v (+mem_wait, +mem_cycle, +data_banks).
# RTL simulation with Icarus; prints CSV. Default configs: ideal memory, response delays
# 2/4/8, and the SAED32 SRAM1RW256x8 timings (6 ns cycle / 3 ns access -> 1:3, and the
# general 3 ns / 2 ns spec -> 0:2) with 1, 2, 4 banks and with one port per channel (0).
set -eu
cd "$(dirname -- "${BASH_SOURCE[0]}")/.."
CONFIGS=${*:-"0:1:0 1:1:0 3:1:0 7:1:0 1:3:0 1:3:4 1:3:2 1:3:1 0:2:0 0:2:4 0:2:2 0:2:1"}
B=build/mem_sweep; mkdir -p $B
echo "variant,kernel,mem_wait,mem_cycle,data_banks,cycles,status"
for v in baseline a1 a2 a3 a123; do
  make -s compile VARIANT=$v > $B/compile_$v.log 2>&1
  G=build/gpu.v; [ $v = baseline ] || G=build/gpu_$v.v
  for k in matmul matadd; do
    D=""; [ $k = matadd ] && D=-DMATADD
    iverilog -g2012 -o $B/${v}_$k.vvp -s tb_gpu $D $G sim/legacy/tb_gpu.v
    for c in $CONFIGS; do
      IFS=: read -r w cy bk <<< "$c"
      out=$(vvp $B/${v}_$k.vvp +mem_wait=$w +mem_cycle=$cy +data_banks=$bk)
      cyc=$(grep -oP 'Completed in \K[0-9]+' <<< "$out" || true)
      st=FAIL; grep -q '^PASS' <<< "$out" && st=PASS
      echo "$v,$k,$w,$cy,$bk,$cyc,$st"
    done
  done
done
