#!/bin/sh
# Measures startup time. Usage: scripts/bench.sh [file to open] [runs]
# Prints the median of all runs, plus the slowest steps of the last run.
file=${1:-}
runs=${2:-20}
log=$(mktemp)
times=""

for _ in $(seq "$runs"); do
  rm -f "$log"
  nvim --headless --startuptime "$log" $file -c 'qa!' >/dev/null 2>&1
  times="$times $(grep 'NVIM STARTED' "$log" | cut -d' ' -f1)"
done

echo "$times" | tr ' ' '\n' | grep . | sort -n | awk '{ t[NR] = $1 } END { printf "median: %.1f ms (%d runs)\n", t[int((NR + 1) / 2)], NR }'
echo
echo "slowest steps (self ms):"
grep -E '^[0-9]' "$log" | sort -k3 -n -r | head -n 10
rm -f "$log"
