#!/usr/bin/env bash

set -u
export LC_ALL=C.utf8

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
INPUT_FILE="$SCRIPT_DIR/../data/pan_tadeusz.txt"

if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: input file not found: $INPUT_FILE" >&2
    exit 1
fi

# a) Count lines and words
printf 'Line count: '
wc -l < "$INPUT_FILE"
printf 'Word count: '
wc -w < "$INPUT_FILE"

# b) Count the different forms of "Litwa"
printf 'Forms of "Litwa": '
grep -Eio '\<litw(a|o|y|ie|ę|ą)\>' "$INPUT_FILE" | wc -l

# c) Find the 20 most common words starting with a capital letter
grep -oE '[[:alpha:]]+' "$INPUT_FILE" | grep '^[[:upper:]]' | sort | uniq -c | sort -nr | sed -n '1,20p'

# d) Print numbered lines containing a form of "Ojczyzna" in uppercase
grep -Ein '\<(ojczyzn(a|o|y|ę|ą)|ojczyźnie)\>' "$INPUT_FILE" | sed 's/.*/\U&/'
