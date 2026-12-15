#!/usr/bin/env bash
# قالب تركيب فيديو من صور + تعليق صوتي (FFmpeg)
#
# الاستخدام:
#   bash Video_Automation/assemble.sh images/ output/voice.wav output/final.mp4
#   bash Video_Automation/assemble.sh images/ output/voice.wav output/final.mp4 output/sub.srt
#
# مدة كل صورة بتتحسب تلقائيًا: مدة الصوت ÷ عدد الصور.
# المقاس الافتراضي 1920x1080، ولو حابب عمودي: VIDEO_SIZE=1080x1920

set -euo pipefail

IMAGES="${1:-}"
AUDIO="${2:-}"
OUTPUT="${3:-output/final.mp4}"
SUBS="${4:-}"
SIZE="${VIDEO_SIZE:-1920x1080}"
FPS="${VIDEO_FPS:-30}"

if [ -z "$IMAGES" ] || [ -z "$AUDIO" ] || [ ! -d "$IMAGES" ] || [ ! -f "$AUDIO" ]; then
  echo "الاستخدام: bash Video_Automation/assemble.sh <مجلد الصور> <ملف الصوت> [الفيديو الناتج] [ملف الترجمة]" >&2
  exit 1
fi

command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg مش مثبت" >&2; exit 1; }
command -v ffprobe >/dev/null 2>&1 || { echo "ffprobe مش مثبت" >&2; exit 1; }

mkdir -p "$(dirname "$OUTPUT")"
WORK="$(mktemp -d)"

# ترتيب الصور أبجديًا (بيشتغل على bash 3 كمان)
FILES=()
while IFS= read -r f; do
  FILES+=("$f")
done < <(find "$IMAGES" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
COUNT=${#FILES[@]}
if [ "$COUNT" -eq 0 ]; then
  echo "مفيش صور في $IMAGES" >&2
  exit 1
fi

# مدة الصوت بالثواني
DUR="$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$AUDIO")"
PER="$(awk -v d="$DUR" -v n="$COUNT" 'BEGIN { printf "%.3f", d / n }')"

# ملف قائمة بمدد الصور
LIST="$WORK/list.txt"
: > "$LIST"
for f in "${FILES[@]}"; do
  echo "file '$f'" >> "$LIST"
  echo "duration $PER" >> "$LIST"
done
# آخر صورة بتتكرر مرة عشان concat يقفل صح
echo "file '${FILES[0]}'" >> "$LIST"

VF="scale=${SIZE}:force_original_aspect_ratio=decrease,pad=${SIZE}:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p"
if [ -n "$SUBS" ] && [ -f "$SUBS" ]; then
  VF="${VF},subtitles=${SUBS}:force_style='FontSize=22,Outline=2,Shadow=0,MarginV=45,Alignment=2'"
fi

ffmpeg -hide_banner -y \
  -f concat -safe 0 -i "$LIST" \
  -i "$AUDIO" \
  -vf "$VF" \
  -c:v libx264 -crf 20 -preset medium -r "$FPS" \
  -c:a aac -b:a 160k -ar 48000 \
  -shortest -movflags +faststart \
  "$OUTPUT"

echo "تم: $OUTPUT (${COUNT} صورة، ${PER} ثانية لكل صورة)"
