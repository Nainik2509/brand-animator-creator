"""Cut from clip to clip exactly on the beats of a music track."""

import argparse
import json
import os
import subprocess
from pathlib import Path

from moviepy import VideoFileClip, concatenate_videoclips
from reel import FPS, export, fill_frame

FEWEST_BEATS = 8  # Fewer than this is noise, not a rhythm


def find_beats(music):
    command = [f"{os.environ['STUDIO_ROOT']}/studio", "hyperframes", "beats", music, "--json"]
    result = subprocess.run(command, capture_output=True, text=True)
    track = json.loads(result.stdout) if result.returncode == 0 else {"count": 0}
    if track["count"] < FEWEST_BEATS:
        raise SystemExit(f"No steady beat found in {music}. Use crossfade.py instead.")
    return track


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("clips", nargs="+", type=Path)
    parser.add_argument("--music", required=True, help="The track used in the final mix")
    parser.add_argument("--every", type=int, default=4, help="Beats per clip (default %(default)s)")
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()

    track = find_beats(args.music)
    print(f"{track['bpm']} BPM, {track['count']} beats")
    cuts = track["beatTimes"][args.every :: args.every][: len(args.clips)]
    if len(cuts) < len(args.clips):
        raise SystemExit(f"The music has room for only {len(cuts)} clips at --every {args.every}.")

    parts, start = [], 0
    for path, cut in zip(args.clips, cuts, strict=True):
        end = round(cut * FPS)  # Whole frames, so that small errors never add up
        length = (end - start) / FPS
        clip = VideoFileClip(path)
        if clip.duration < length:
            raise SystemExit(f"{path} is {clip.duration:.1f} s but needs {length:.1f} s.")
        parts.append(fill_frame(clip.subclipped(0, length)))
        start = end
    export(concatenate_videoclips(parts), args.out)


if __name__ == "__main__":
    main()
