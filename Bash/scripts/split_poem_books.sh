#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
INPUT_FILE="$SCRIPT_DIR/../data/pan_tadeusz.txt"
OUTPUT_DIR="${1:-$SCRIPT_DIR/../outputs/pan-tadeusz-books}"

if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: input file not found: $INPUT_FILE" >&2
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

awk -v output_dir="$OUTPUT_DIR" '
    /^[Kk][Ss][Ii][Ęę][Gg][Aa]/ {
        book_number++
        output_file = output_dir "/ksiega_" book_number ".txt"
    }

    # Copy each line ($0) to the corresponding output file
    book_number > 0 {
        print $0 > output_file
    }
' "$INPUT_FILE"

echo "Splitting complete. Files were saved to: $OUTPUT_DIR"
find "$OUTPUT_DIR" -maxdepth 1 -type f -name 'ksiega_*.txt' -printf '%f\n' | sort

