#!/usr/bin/env bash

set -euo pipefail

TARGET_DIR="$HOME/Zad1"

mkdir -p "$TARGET_DIR"
touch "$TARGET_DIR/plik1" "$TARGET_DIR/etc.txt" "$TARGET_DIR/abc.txt"
printf '%s\n' 'Adam Mickiewicz was a great poet.' > "$TARGET_DIR/abc.txt"
chmod 640 "$TARGET_DIR/plik1"
ls -A /etc > "$TARGET_DIR/etc.txt"
cp "$TARGET_DIR/abc.txt" "$HOME/zad1.txt"
rm -f "$TARGET_DIR/plik1"

