#!/usr/bin/env bash

set -euo pipefail

# a) Validate the arguments and input directory
if [[ "$#" -ne 2 ]]; then
    echo "Usage: $0 INPUT_DIRECTORY REPORT.csv" >&2
    exit 1
fi

INPUT_DIR=$1
REPORT_FILE=$2

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "Error: directory '$INPUT_DIR' does not exist" >&2
    exit 2
fi

mkdir -p "$(dirname -- "$REPORT_FILE")"
printf '%s\n' 'filename,size_kB,had_x' > "$REPORT_FILE"

# b) Find files other than .sh files
checked=0
changed=0

while IFS= read -r -d '' file; do
    ((checked += 1))

    # c) Check whether the file has an execute bit
    if [[ -x "$file" ]]; then
        had_x="YES"
        # d) Remove the execute bit
        chmod a-x -- "$file"
        ((changed += 1))
    else
        had_x="NO"
    fi

    filename="${file##*/}"
    bytes=$(wc -c < "$file")
    size_kb=$(awk -v bytes="$bytes" 'BEGIN { printf "%.2f", bytes / 1024 }')

    # e) Write a row to the CSV report
    printf '%s,%s,%s\n' "$filename" "$size_kb" "$had_x" >> "$REPORT_FILE"
done < <(find "$INPUT_DIR" -type f ! -name '*.sh' -print0)

# f) Print a summary
printf 'Files checked: %d\n' "$checked"
printf 'Files with the execute bit removed: %d\n' "$changed"
