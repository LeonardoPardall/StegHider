#!/usr/bin/env bash
# Build + test runner for ImageHider (Linux)
set -euo pipefail
cd "$(dirname "$0")"

# Ensure build script exists
if [ ! -x ./build.sh ]; then
  chmod +x ./build.sh || true
fi

echo "Building..."
./build.sh

# substitute with your test files and expected outputs
MSG_FILE=message.txt
IN_IMG=basico.bmp
OUT_IMG=fcul_mod_S_test.bmp
EXTRACT_OUT=extracted.txt

if [ ! -f "$MSG_FILE" ]; then
  echo "Message file $MSG_FILE not found" >&2
  exit 1
fi
if [ ! -f "$IN_IMG" ]; then
  echo "Input image $IN_IMG not found" >&2
  exit 1
fi

echo "Embedding message into $OUT_IMG..."
./aplicar s "$MSG_FILE" "$IN_IMG" "$OUT_IMG"

echo "Extracting message from $OUT_IMG..."

./detetar x "$OUT_IMG" > "$EXTRACT_OUT"

echo "Extraction result saved to $EXTRACT_OUT"
cat "$EXTRACT_OUT"

echo "Test complete."
