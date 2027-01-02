"""Join clips with a crossfade between each pair."""

import argparse
import os
from pathlib import Path

from moviepy import CompositeVideoClip, VideoFileClip, vfx

SIZE = (int(os.environ["VIDEO_WIDTH"]), int(os.environ["VIDEO_HEIGHT"]))
FPS = int(os.environ["VIDEO_FPS"])


def fill_frame(clip):
    """Scale the clip to cover the reel, then crop it to size from the centre."""
    clip = clip.resized(max(SIZE[0] / clip.w, SIZE[1] / clip.h))
    return clip.cropped(x_center=clip.w / 2, y_center=clip.h / 2, width=SIZE[0], height=SIZE[1])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("clips", nargs="+", type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--fade", type=float, default=0.5, help="Seconds (default %(default)s)")
    args = parser.parse_args()

    layers, start = [], 0
    for path in args.clips:
        clip = fill_frame(VideoFileClip(path)).with_start(start)
        layers.append(clip.with_effects([vfx.CrossFadeIn(args.fade)]) if layers else clip)
        start = clip.end - args.fade

    args.out.parent.mkdir(parents=True, exist_ok=True)
    CompositeVideoClip(layers, size=SIZE).write_videofile(
        args.out, fps=FPS, codec="libx264", audio=False, ffmpeg_params=["-crf", "16"], logger=None
    )
    print(args.out)


if __name__ == "__main__":
    main()
