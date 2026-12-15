#!/usr/bin/env python3
"""قالب معالجة صور جاهز: توحيد المقاس، تحويل 16:9، مصغّرات، علامة مائية.

الاستخدام:
  python3 Visuals/images.py --input images/ --output output/visuals --width 1920 --height 1080
  python3 Visuals/images.py --input images/ --output output/visuals --thumbnails
  python3 Visuals/images.py --input images/ --output output/visuals --logo brand/logo.png

بيستخدم Pillow بس (MIT-CMU). الصور بتتحول لـ JPG بجودة 90.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

try:
    from PIL import Image, ImageOps
except ImportError:  # pragma: no cover
    sys.exit("Pillow مش مثبت. ثبته بالأمر: pip install pillow")

EXTS = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".tif", ".tiff"}
BG_DEFAULT = (255, 255, 255)


def fit_cover(img: Image.Image, size: tuple[int, int]) -> Image.Image:
    """قص من المنتصف لتغطية المقاس المطلوب بدون تشويه."""
    return ImageOps.fit(img, size, method=Image.LANCZOS, centering=(0.5, 0.5))


def fit_contain(img: Image.Image, size: tuple[int, int], bg: tuple[int, int, int]) -> Image.Image:
    """تحط الصورة كاملة جوه المقاس مع حدود بلون الخلفية."""
    canvas = Image.new("RGB", size, bg)
    thumb = ImageOps.contain(img, size, method=Image.LANCZOS)
    canvas.paste(thumb, ((size[0] - thumb.width) // 2, (size[1] - thumb.height) // 2))
    return canvas


def add_logo(img: Image.Image, logo_path: Path, margin_ratio: float = 0.04) -> Image.Image:
    """علامة مائية في الركن الأيمن السفلي."""
    logo = Image.open(logo_path).convert("RGBA")
    target_w = max(1, int(img.width * 0.16))
    logo = logo.resize((target_w, int(logo.height * target_w / logo.width)), Image.LANCZOS)
    if "A" in logo.getbands():
        alpha = logo.getchannel("A").point(lambda a: int(a * 0.85))
        logo.putalpha(alpha)
    margin = int(img.width * margin_ratio)
    pos = (img.width - logo.width - margin, img.height - logo.height - margin)
    out = img.convert("RGBA")
    out.alpha_composite(logo, pos)
    return out.convert("RGB")


def process(path: Path, out_dir: Path, args) -> Path:
    img = Image.open(path)
    img = ImageOps.exif_transpose(img)
    if img.mode not in ("RGB", "L"):
        img = img.convert("RGB")
    size = (args.width, args.height)
    if args.fit == "cover":
        img = fit_cover(img, size)
    else:
        img = fit_contain(img, size, BG_DEFAULT)
    if args.logo:
        img = add_logo(img, Path(args.logo))
    out_path = out_dir / f"{path.stem}.jpg"
    img.save(out_path, "JPEG", quality=args.quality, optimize=True)
    if args.thumbnails:
        thumb_dir = out_dir / "thumbs"
        thumb_dir.mkdir(parents=True, exist_ok=True)
        thumb = fit_cover(img, (1280, 720))
        thumb.save(thumb_dir / f"{path.stem}.jpg", "JPEG", quality=80, optimize=True)
    return out_path


def main() -> None:
    p = argparse.ArgumentParser(description="توحيد مقاس الصور وتجهيزها للفيديو")
    p.add_argument("--input", required=True, help="مجلد الصور الأصلية")
    p.add_argument("--output", required=True, help="مجلد المخرجات")
    p.add_argument("--width", type=int, default=1920)
    p.add_argument("--height", type=int, default=1080)
    p.add_argument("--fit", choices=["cover", "contain"], default="cover")
    p.add_argument("--logo", help="مسار ملف العلامة المائية (PNG شفاف أفضل)")
    p.add_argument("--thumbnails", action="store_true", help="مصغّرات 1280x720")
    p.add_argument("--quality", type=int, default=90)
    args = p.parse_args()

    src = Path(args.input)
    out_dir = Path(args.output)
    out_dir.mkdir(parents=True, exist_ok=True)

    files = sorted(f for f in src.rglob("*") if f.suffix.lower() in EXTS)
    if not files:
        sys.exit(f"مفيش صور في {src}")

    done = 0
    for f in files:
        try:
            process(f, out_dir, args)
            done += 1
        except Exception as exc:  # noqa: BLE001
            print(f"تخطي {f.name}: {exc}", file=sys.stderr)
    print(f"تم تجهيز {done} صورة من {len(files)} في {out_dir}")


if __name__ == "__main__":
    main()
