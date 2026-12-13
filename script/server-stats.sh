#!/usr/bin/env bash
set -euo pipefail

MOUNT_PATH="${1:-/}"
HOST_NAME="$(hostname)"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S %Z')"
LINE="======================================================================"

section() {
  printf "\n[%s]\n" "$1"
  printf "%s\n" "----------------------------------------------------------------------"
}

get_cpu_procstat() {
  local u1 n1 s1 i1 w1 irq1 sirq1 st1 t1 idle1
  local u2 n2 s2 i2 w2 irq2 sirq2 st2 t2 idle2

  read -r _ u1 n1 s1 i1 w1 irq1 sirq1 st1 _ < /proc/stat
  idle1=$((i1 + w1))
  t1=$((u1 + n1 + s1 + i1 + w1 + irq1 + sirq1 + st1))

  sleep 1

  read -r _ u2 n2 s2 i2 w2 irq2 sirq2 st2 _ < /proc/stat
  idle2=$((i2 + w2))
  t2=$((u2 + n2 + s2 + i2 + w2 + irq2 + sirq2 + st2))

  awk -v t="$((t2 - t1))" -v i="$((idle2 - idle1))" 'BEGIN {
    if (t > 0) printf "%.2f", ((t - i) / t) * 100; else print "0.00"
  }'
}

get_memory_stats() {
  awk '
    /^MemTotal:/     { total_kb = $2 }
    /^MemAvailable:/ { avail_kb = $2 }
    /^MemFree:/      { free_kb  = $2 }
    END {
      if (avail_kb == "") avail_kb = free_kb
      used_kb = total_kb - avail_kb
      if (used_kb < 0) used_kb = 0

      pct = (total_kb > 0) ? (used_kb / total_kb) * 100 : 0

      total_mib = total_kb / 1024
      used_mib  = used_kb / 1024
      avail_mib = avail_kb / 1024

      printf "  Total: %.1f MiB | Used: %.1f MiB (%.2f%%) | Free/Available: %.1f MiB\n",
        total_mib, used_mib, pct, avail_mib
    }
  ' /proc/meminfo
}

get_disk_stats() {
  local path="$1"

  df -kP "$path" | awk '
    NR == 2 {
      total_kb = $2
      used_kb  = $3
      avail_kb = $4

      pct = (total_kb > 0) ? (used_kb / total_kb) * 100 : 0

      total_gib = total_kb / (1024 * 1024)
      used_gib  = used_kb  / (1024 * 1024)
      avail_gib = avail_kb / (1024 * 1024)

      printf "  Mount (%s): Total %.2f GiB | Used %.2f GiB (%.2f%%) | Free %.2f GiB\n",
        $6, total_gib, used_gib, pct, avail_gib
    }
  '
}

get_top_cpu_processes() {
  ps -eo pid,comm,%cpu --sort=-%cpu | awk '
    NR == 1 { printf "  %-8s %-24s %8s\n", "PID", "COMMAND", "%CPU" }
    NR >= 2 && NR <= 6 { printf "  %-8s %-24s %7.2f%%\n", $1, $2, $3 }
  '
}

get_top_mem_processes() {
  ps -eo pid,comm,%mem --sort=-%mem | awk '
    NR == 1 { printf "  %-8s %-24s %8s\n", "PID", "COMMAND", "%MEM" }
    NR >= 2 && NR <= 6 { printf "  %-8s %-24s %7.2f%%\n", $1, $2, $3 }
  '
}

printf "%s\n" "$LINE"
printf "SERVER PERFORMANCE REPORT | Host: %s | Time: %s\n" "$HOST_NAME" "$TIMESTAMP"
printf "%s\n" "$LINE"

section "CPU"
printf "  Total CPU Usage: %s%%\n" "$(get_cpu_procstat)"

section "MEMORY"
get_memory_stats

section "DISK"
get_disk_stats "$MOUNT_PATH"

section "TOP 5 PROCESSES (CPU)"
get_top_cpu_processes

section "TOP 5 PROCESSES (MEMORY)"
get_top_mem_processes

printf "\n%s\n" "$LINE"