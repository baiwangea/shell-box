#!/usr/bin/env bash
# one.sh - 并行执行单条或多条命令的轻量封装
# Usage: one.sh --cmd 'command1' [--cmd 'command2'] [--parallel N]

set -euo pipefail
IFS=$'\n\t'

PARALLEL=4
CMDS=()
LOGDIR="/tmp/one_sh_logs_$(date +%s)"

print_usage(){
  cat <<EOF
Usage: $0 --cmd 'command' [--cmd 'command2'] [--parallel N]

Options:
  --cmd 'command'  Command to run (can be passed multiple times)
  --parallel N     Number of concurrent jobs (default 4)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cmd)
      CMDS+=("$2"); shift 2;;
    --parallel)
      PARALLEL="$2"; shift 2;;
    -h|--help)
      print_usage; exit 0;;
    *) echo "Unknown arg: $1"; print_usage; exit 2;;
  esac
done

if [[ ${#CMDS[@]} -eq 0 ]]; then
  echo "No commands provided."; print_usage; exit 2
fi

mkdir -p "$LOGDIR"

# run commands with limited concurrency
run_cmd(){
  cmd="$1"
  idx="$2"
  logfile="$LOGDIR/job_${idx}.log"
  echo "Starting job $idx: $cmd"
  bash -lc "$cmd" > "$logfile" 2>&1 || echo "Job $idx failed (see $logfile)"
  echo "Finished job $idx"
}

# simple worker pool
pids=()
i=0
for cmd in "${CMDS[@]}"; do
  i=$((i+1))
  run_cmd "$cmd" "$i" &
  pids+=("$!")
  # throttle
  while [[ $(jobs -rp | wc -l) -ge $PARALLEL ]]; do
    sleep 0.2
  done
done

# wait for all
wait

echo "All jobs finished. Logs in $LOGDIR"
