# MoviePy: video edits written in Python

MoviePy edits video from a short Python script. Use it for edits that repeat, or that need more than a straight cut.

## When should I use it?

- Crossfades between clips.
- The same edit for many videos.
- Speed changes, picture-in-picture or layered clips.

Use [LosslessCut](../losslesscut/README.md) to trim by eye, and [FFmpeg](../ffmpeg/README.md) to join clips with straight cuts.

## How do I run it?

```bash
./studio moviepy tools/moviepy/crossfade.py a.mp4 b.mp4 --fade 0.5 --out output/cut.mp4
./studio moviepy my_edit.py
```

`crossfade.py` scales every clip to the reel size and fades each one into the next. Copy it as a starting point for your own edits.

## What are its limits?

- It is slower than FFmpeg, because every frame passes through Python.
- `crossfade.py` leaves sound out. Add voice and music in the final mix.
- Examples written for MoviePy 1 do not work. This studio uses version 2.

## What comes before and after it?

Before: every scene rendered to its own clip. After: the final mix in [FFmpeg](../ffmpeg/README.md).
