#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
OUTPUT_FILE="${1:-$SCRIPT_DIR/../outputs/system_metrics.csv}"
mkdir -p "$(dirname -- "$OUTPUT_FILE")"

if [[ ! -f "$OUTPUT_FILE" ]]; then
    printf '%s\n' 'TIMESTAMP,CPU_LOAD,MEM_USED,MEM_FREE,USERS,TOP_PROC' > "$OUTPUT_FILE"
fi

# 1. TIMESTAMP in the required format
TIMESTAMP=$(date "+%a %Y-%m-%d %H:%M:%S")

# 2. CPU_LOAD - first load average value
CPU_LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d',' -f1 | xargs)

# 3. MEM_USED i MEM_FREE
MEM_USED=$(free -m | awk '/^Mem:/ {print $3}')
MEM_FREE=$(free -m | awk '/^Mem:/ {print $4}')

# 4. USERS - unique users currently logged in
USERS=$(who | awk '{print $1}' | sort | uniq | paste -s -d' ')

# 5. TOP_PROC - five processes with the highest CPU usage
TOP_PROC=$(ps -eo comm= --sort=-%cpu | head -n 5 | paste -sd' ' -)

printf '"%s",%s,%s,%s,"%s","%s"\n' \
    "$TIMESTAMP" "$CPU_LOAD" "$MEM_USED" "$MEM_FREE" "$USERS" "$TOP_PROC" >> "$OUTPUT_FILE"

echo "Metrics for $TIMESTAMP were written to $OUTPUT_FILE"
