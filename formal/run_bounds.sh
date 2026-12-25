#!/usr/bin/env bash
# Optional: run TLC for several bounds and save one configuration and one log per run.
# Usage (from inside formal/, with tla2tools.jar in this folder):  bash run_bounds.sh
set -e
mkdir -p ../logs/bounds
for b in 2 4 6 8 10; do
  for r in TRUE FALSE; do
    cfg=../logs/bounds/Withdrawal_${r}_bound${b}.cfg
    sed "s/MaxActions = 6/MaxActions = ${b}/" Withdrawal_${r}.cfg > "$cfg"
    java -cp tla2tools.jar tlc2.TLC -deadlock -config "$cfg" Withdrawal.tla > ../logs/bounds/tlc_${r}_bound${b}.log 2>&1 || true
    echo "bound $b referee=$r: $(grep -E 'No error|is violated' ../logs/bounds/tlc_${r}_bound${b}.log | head -1)"
  done
done
