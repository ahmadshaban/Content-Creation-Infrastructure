#!/usr/bin/env bash
# قالب تعليق صوتي جاهز: Piper (محلي) أو edge-tts (أونلاين)
#
# الاستخدام:
#   bash Audio/voiceover.sh script.txt output/voice.wav
#   bash Audio/voiceover.sh script.txt output/voice.mp3 edge ar-EG-SalmaNeural
#
# المحرك الأول (افتراضي): piper. المحرك الثاني: edge.
# المخرج بيتوحّد على مستوى صوت -16 LUFS لو ffmpeg موجود.

set -euo pipefail

INPUT="${1:-}"
OUTPUT="${2:-output/voice.wav}"
ENGINE="${3:-piper}"
VOICE="${4:-ar_JO-kareem-medium}"

if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "الاستخدام: bash Audio/voiceover.sh <ملف النص> [ملف الصوت الناتج] [piper|edge] [اسم الصوت]" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT")"
RAW="$(mktemp -d)/raw.wav"

case "$ENGINE" in
  piper)
    if ! command -v piper >/dev/null 2>&1; then
      echo "piper مش مثبت. نزّله من https://github.com/rhasspy/piper" >&2
      echo "وبعدين نزّل صوت عربي: piper --download-dir voices --model $VOICE" >&2
      exit 1
    fi
    MODEL="${VOICE}"
    [ -f "${VOICE}.onnx" ] && MODEL="${VOICE}.onnx"
    piper --model "$MODEL" --output_file "$RAW" < "$INPUT"
    ;;
  edge)
    if ! command -v edge-tts >/dev/null 2>&1; then
      echo "edge-tts مش مثبت: pip install edge-tts" >&2
      exit 1
    fi
    edge-tts --voice "$VOICE" --file "$INPUT" --write-media "$RAW"
    ;;
  *)
    echo "محرك غير معروف: $ENGINE (استخدم piper أو edge)" >&2
    exit 1
    ;;
esac

if command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -hide_banner -loglevel error -y -i "$RAW" \
    -af "loudnorm=I=-16:TP=-1.5:LRA=11" -ar 48000 "$OUTPUT"
else
  cp "$RAW" "$OUTPUT"
  echo "تنبيه: ffmpeg مش موجود، فالصوت اتنقل من غير توحيد مستوى." >&2
fi

echo "تم: $OUTPUT"
