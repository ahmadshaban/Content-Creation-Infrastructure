#!/usr/bin/env python3
"""قالب مونتاج ببايثون (MoviePy): صور + تعليق صوتي + تدريج بين الصور.

الاستخدام:
  python3 Video_Automation/make_video.py --images output/visuals --audio output/voice.wav --output output/final.mp4
  python3 Video_Automation/make_video.py --images output/visuals --audio output/voice.wav --vertical --fade

المطلوب: pip install "moviepy>=2"
الترجمة بتتدمج بعد كده بأمر ffmpeg في subtitles.sh (MoviePy مش بيعرض نص عربي بشكل موثوق).
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

try:
    from moviepy import AudioFileClip, ImageClip, concatenate_videoclips
except ImportError:  # pragma: no cover
    sys.exit('MoviePy مش مثبت. ثبته بالأمر: pip install "moviepy>=2"')

EXTS = {".jpg", ".jpeg", ".png", ".webp"}


def main() -> None:
    p = argparse.ArgumentParser(description="تركيب فيديو من صور وتعليق صوتي")
    p.add_argument("--images", required=True, help="مجلد الصور")
    p.add_argument("--audio", required=True, help="ملف التعليق الصوتي")
    p.add_argument("--output", default="output/final.mp4")
    p.add_argument("--vertical", action="store_true", help="مقاس 1080x1920 بدل 1920x1080")
    p.add_argument("--fade", action="store_true", help="تدريج ظهور لكل صورة")
    p.add_argument("--fps", type=int, default=30)
    args = p.parse_args()

    files = sorted(f for f in Path(args.images).glob("*") if f.suffix.lower() in EXTS)
    if not files:
        sys.exit(f"مفيش صور في {args.images}")

    size = (1080, 1920) if args.vertical else (1920, 1080)

    audio = AudioFileClip(args.audio)
    per = audio.duration / len(files)

    clips = []
    for f in files:
        clip = ImageClip(str(f)).with_duration(per).resized(size)
        if args.fade:
            try:
                from moviepy import vfx

                clip = clip.with_effects([vfx.CrossFadeIn(0.4)])
            except Exception:  # noqa: BLE001
                pass
        clips.append(clip)

    video = concatenate_videoclips(clips, method="compose")
    video = video.with_audio(audio).with_duration(audio.duration)

    Path(args.output).parent.mkdir(parents=True, exist_ok=True)
    video.write_videofile(
        args.output,
        fps=args.fps,
        codec="libx264",
        audio_codec="aac",
        preset="medium",
        threads=4,
    )
    print(f"تم: {args.output} ({len(files)} صورة، {per:.2f} ثانية لكل صورة)")


if __name__ == "__main__":
    main()
