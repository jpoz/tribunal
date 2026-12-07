#!/usr/bin/env bash
# Usage: rounds/wait-for-reports.sh <round-dir> [timeout-min] [agents...]
# Waits until each agent's <name>.md ends with END OF REPORT. Agents default to: claude codex agy.
dir="$1"; limit=$(( ${2:-90} * 60 )); shift 2 2>/dev/null || shift $#
agents="${*:-claude codex agy}"; n=$(echo $agents | wc -w | tr -d ' '); start=$(date +%s)
while true; do
  done=0
  for f in $agents; do tail -3 "$dir/$f.md" 2>/dev/null | grep -qx 'END OF REPORT' && done=$((done+1)); done
  [ $done -eq $n ] && { echo "all $n reports done"; exit 0; }
  [ $(( $(date +%s) - start )) -gt $limit ] && { echo "timeout: $done of $n done"; exit 1; }
  sleep 30
done
