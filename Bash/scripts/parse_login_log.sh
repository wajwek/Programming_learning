#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
LOG_FILE="$SCRIPT_DIR/../data/sample_access.log"

# Check that the input file exists
if [[ ! -f "$LOG_FILE" ]]; then
    echo "Error: input file not found: $LOG_FILE" >&2
    exit 1
fi

echo "--- a) Formatted entries ---"
while read -r month day time host user ip; do
    host="${host%:}"
    echo "timestamp: $month $day $time, host: $host, user: $user, ip_address: $ip;"
done < "$LOG_FILE"

echo -e "\n--- b) User ranking ---"
awk '{print $5}' "$LOG_FILE" | sort | uniq -c | sort -nr | sed 's/^[[:space:]]*//'
