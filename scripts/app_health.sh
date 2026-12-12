#!/usr/bin/env bash
# Checks CPU, memory, disk and process count. Exit code 1 if any threshold is exceeded.
CPU_MAX=${CPU_MAX:-80}
MEM_MAX=${MEM_MAX:-80}
DISK_MAX=${DISK_MAX:-80}
PROC_MAX=${PROC_MAX:-300}
LOG_FILE=${LOG_FILE:-system_health.log}
status=0

log() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"; }

check() { # name value limit unit
  if (( $2 > $3 )); then
    log "ALERT $1 is $2$4 (limit $3$4)"
    status=1
  else
    log "OK    $1 is $2$4"
  fi
}

cpu_times() { # prints: total idle
  awk '/^cpu /{t=0; for (i=2;i<=9;i++) t+=$i; print t, $5+$6}' /proc/stat
}

read -r t1 i1 < <(cpu_times)
sleep 1
read -r t2 i2 < <(cpu_times)
dt=$(( t2 - t1 ))
cpu=$(( dt > 0 ? 100 * (dt - (i2 - i1)) / dt : 0 ))
mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2{sub("%","",$5); print $5}')
procs=$(ps -e --no-headers | wc -l)

check "CPU usage" "$cpu" "$CPU_MAX" "%"
check "Memory usage" "$mem" "$MEM_MAX" "%"
check "Disk usage (/)" "$disk" "$DISK_MAX" "%"
check "Running processes" "$procs" "$PROC_MAX" ""

log "Top processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6 | tee -a "$LOG_FILE"
exit $status