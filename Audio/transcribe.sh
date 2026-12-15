#!/usr/bin/env bash
# قالب تفريغ صوت لنص + ملف ترجمة جاهز
#
# الاستخدام:
#   bash Audio/transcribe.sh output/voice.wav output/
#   bash Audio/transcribe.sh output/voice.wav output/ medium ar
#
# المحرك: faster-whisper (MIT). لو مش مثبت، بيحاول whisper.cpp.

set -euo pipefail

INPUT="${1:-}"
OUTDIR="${2:-output/}"
MODEL="${3:-small}"
LANG="${4:-ar}"

if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "الاستخدام: bash Audio/transcribe.sh <ملف الصوت> [مجلد المخرجات] [الموديل] [اللغة]" >&2
  exit 1
fi

mkdir -p "$OUTDIR"

if command -v faster-whisper >/dev/null 2>&1; then
  faster-whisper "$INPUT" --model "$MODEL" --language "$LANG" \
    --output_dir "$OUTDIR" --output_format srt --output_format txt \
    --vad_filter True
elif command -v whisper-cli >/dev/null 2>&1; then
  BASE="$(basename "${INPUT%.*}")"
  whisper-cli -m "models/ggml-${MODEL}.bin" -f "$INPUT" -l "$LANG" \
    -osrt -otxt -of "$OUTDIR/$BASE"
else
  echo "مفيش محرك تفريغ مثبت. ثبّت واحد من دول:" >&2
  echo "  pip install faster-whisper" >&2
  echo "  أو whisper.cpp من https://github.com/ggml-org/whisper.cpp" >&2
  exit 1
fi

echo "تم التفريغ في: $OUTDIR"
