"""Join clips with a crossfade between each pair."""

import argparse
from pathlib import Path

from moviepy import CompositeVideoClip, VideoFileClip, vfx
from reel import SIZE, export, fill_frame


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
    export(CompositeVideoClip(layers, size=SIZE), args.out)


if __name__ == "__main__":
    main()
