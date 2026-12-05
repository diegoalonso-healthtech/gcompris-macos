#!/usr/bin/env bash
# GCompris on macOS expects AAC audio files next to the OGG originals
# (upstream does the same conversion for its macOS builds).
set -euo pipefail

SRC="$1"
COUNT=0
while IFS= read -r -d '' f; do
  out="${f%.ogg}.aac"
  [ -f "$out" ] && continue
  ffmpeg -nostdin -loglevel error -i "$f" -c:a aac -b:a 128k "$out"
  COUNT=$((COUNT + 1))
done < <(find "$SRC/src" -name '*.ogg' -print0)
echo "Converted $COUNT files"
