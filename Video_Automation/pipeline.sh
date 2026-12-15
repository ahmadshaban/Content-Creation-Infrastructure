#!/usr/bin/env bash
# قالب الخط الكامل: من نص مكتوب لفيديو بترجمة، بأمر واحد.
#
# الاستخدام:
#   bash Video_Automation/pipeline.sh script.txt images/ output/
#
# الخطوات:
#   1) تعليق صوتي (Audio/voiceover.sh)
#   2) تفريغ الصوت لترجمة (Audio/transcribe.sh)
#   3) تركيب الفيديو (Video_Automation/assemble.sh)
#   4) دمج الترجمة (Video_Automation/subtitles.sh)
#
# كل خطوة بتتخطى لو مخرجها موجود بالفعل، عشان إعادة التشغيل تبقى رخيصة.

set -euo pipefail

SCRIPT="${1:-}"
IMAGES="${2:-}"
OUTDIR="${3:-output}"
ENGINE="${VOICE_ENGINE:-piper}"
VOICE="${VOICE_NAME:-ar_JO-kareem-medium}"

if [ -z "$SCRIPT" ] || [ -z "$IMAGES" ] || [ ! -f "$SCRIPT" ] || [ ! -d "$IMAGES" ]; then
  echo "الاستخدام: bash Video_Automation/pipeline.sh <ملف النص> <مجلد الصور> [مجلد المخرجات]" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$OUTDIR"

VOICE_FILE="$OUTDIR/voice.wav"
VIDEO_RAW="$OUTDIR/video_raw.mp4"
VIDEO_FINAL="$OUTDIR/video_final.mp4"

echo "[1/4] تعليق صوتي"
if [ -f "$VOICE_FILE" ]; then
  echo "  موجود بالفعل: $VOICE_FILE"
else
  bash "$ROOT/Audio/voiceover.sh" "$SCRIPT" "$VOICE_FILE" "$ENGINE" "$VOICE"
fi

echo "[2/4] تفريغ الصوت لترجمة"
if ls "$OUTDIR"/*.srt >/dev/null 2>&1; then
  echo "  ملف ترجمة موجود بالفعل"
else
  bash "$ROOT/Audio/transcribe.sh" "$VOICE_FILE" "$OUTDIR" small ar || \
    echo "  تنبيه: التفريغ ما نجحش، هنكمل من غير ترجمة"
fi
SRT="$(ls "$OUTDIR"/*.srt 2>/dev/null | head -1 || true)"

echo "[3/4] تركيب الفيديو"
if [ -f "$VIDEO_RAW" ]; then
  echo "  موجود بالفعل: $VIDEO_RAW"
else
  bash "$ROOT/Video_Automation/assemble.sh" "$IMAGES" "$VOICE_FILE" "$VIDEO_RAW"
fi

echo "[4/4] دمج الترجمة"
if [ -n "$SRT" ] && [ -f "$SRT" ]; then
  bash "$ROOT/Video_Automation/subtitles.sh" "$VIDEO_RAW" "$SRT" "$VIDEO_FINAL"
  echo "تم: $VIDEO_FINAL"
else
  cp "$VIDEO_RAW" "$VIDEO_FINAL"
  echo "تم من غير ترجمة: $VIDEO_FINAL"
fi
