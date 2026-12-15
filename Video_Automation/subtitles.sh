#!/usr/bin/env bash
# قالب الترجمة: تحويل وتنسيق ودمج (FFmpeg + libass)
#
# الاستخدام:
#   bash Video_Automation/subtitles.sh output/final.mp4 output/sub.srt output/final_subs.mp4
#   bash Video_Automation/subtitles.sh output/final.mp4 output/sub.srt output/final_subs.mp4 26
#
# الخرج: نسخة جديدة من الفيديو بترجمة مدموجة (الفيديو الأصلي مش بيتغير).

set -euo pipefail

IN="${1:-}"
SRT="${2:-}"
OUT="${3:-}"
SIZE="${4:-22}"

if [ -z "$IN" ] || [ -z "$SRT" ] || [ -z "$OUT" ] || [ ! -f "$IN" ] || [ ! -f "$SRT" ]; then
  echo "الاستخدام: bash Video_Automation/subtitles.sh <الفيديو> <ملف الترجمة> <الفيديو الناتج> [حجم الخط]" >&2
  exit 1
fi

command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg مش مثبت" >&2; exit 1; }
mkdir -p "$(dirname "$OUT")"

STYLE="FontName=Cairo,FontSize=${SIZE},PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0,MarginV=45,Alignment=2"

ffmpeg -hide_banner -y -i "$IN" \
  -vf "subtitles=${SRT}:force_style='${STYLE}'" \
  -c:v libx264 -crf 20 -preset medium \
  -c:a copy -movflags +faststart \
  "$OUT"

echo "تم: $OUT"
