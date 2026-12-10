#!/usr/bin/env bash
CPU_MAX=${CPU_MAX:-80}
MEM_MAX=${MEM_MAX:-80}
DISK_MAX=${DISK_MAX:-80}
PROC_MAX=${PROC_MAX:-300}
LOG=${LOG:-system_health.log}

cpu_sample() {
  read -r _ u n s i w q sq st _ < /proc/stat
  echo "$((u+n+s+i+w+q+sq+st)) $((i+w))"
}

read -r t1 i1 <<< "$(cpu_sample)"
sleep 1
read -r t2 i2 <<< "$(cpu_sample)"

cpu=$(( 100 * ((t2-t1) - (i2-i1)) / (t2-t1) ))
mem=$(free | awk '/^Mem:/ {printf "%d", ($2-$7)*100/$2}')
disk=$(df -P / | awk 'NR==2 {print $5+0}')
procs=$(ps -e --no-headers | wc -l)

check() {
  local status="OK"
  (( $2 > $3 )) && status="ALERT"
  echo "$(date '+%F %T') $status $1=$2 (limit $3)" | tee -a "$LOG"
}

check CPU% "$cpu" "$CPU_MAX"
check MEM% "$mem" "$MEM_MAX"
check DISK% "$disk" "$DISK_MAX"
check PROCESSES "$procs" "$PROC_MAX"
