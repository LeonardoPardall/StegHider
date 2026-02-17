#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

echo "Cleaning build artifacts in $(pwd)"

find . -type f -name '*.o' -print -delete || true

rm -f aplicar detetar || true

rm -f extracted.txt || true

rm -f fcul_mod_*.bmp || true

echo "Remaining files:"
ls -1

echo "Clean complete."
