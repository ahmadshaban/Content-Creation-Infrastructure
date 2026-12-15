#!/usr/bin/env bash
# قالب إزالة الخلفية على دفعة صور
#
# الاستخدام:
#   bash Visuals/remove_bg.sh images/ output/no_bg
#   bash Visuals/remove_bg.sh images/photo.png output/no_bg     # صورة واحدة
#
# المحرك: rembg (MIT). الموديل الافتراضي isnet-general-use، وبيتنزل أول مرة بس.

set -euo pipefail

INPUT="${1:-}"
OUTDIR="${2:-output/no_bg}"
MODEL="${3:-isnet-general-use}"

if [ -z "$INPUT" ] || [ ! -e "$INPUT" ]; then
  echo "الاستخدام: bash Visuals/remove_bg.sh <مجلد أو صورة> [مجلد المخرجات] [الموديل]" >&2
  exit 1
fi

if ! command -v rembg >/dev/null 2>&1; then
  echo "rembg مش مثبت: pip install rembg" >&2
  echo "(لو بتستخدم GPU: pip install rembg[gpu])" >&2
  exit 1
fi

mkdir -p "$OUTDIR"

if [ -d "$INPUT" ]; then
  rembg p "$INPUT" "$OUTDIR" --model "$MODEL"
else
  NAME="$(basename "${INPUT%.*}")"
  rembg i --model "$MODEL" "$INPUT" "$OUTDIR/$NAME.png"
fi

echo "تم: $OUTDIR"
