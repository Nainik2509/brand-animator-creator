# MoviePy: beat-synced cuts, crossfades and scripted edits

MoviePy edits video from a short Python script. Use it to cut clips on the beat of a song, to crossfade, and for any edit you will repeat.

## When should I use it?

- Cuts that land on the beat of the music.
- Crossfades between clips.
- The same edit for many videos.
- Speed changes, picture-in-picture or layered clips.

Use [LosslessCut](../losslesscut/README.md) to trim by eye, and [FFmpeg](../ffmpeg/README.md) to join clips with straight cuts.

## How do I run it?

```bash
./studio moviepy tools/moviepy/beat_cut.py a.mp4 b.mp4 c.mp4 --music song.mp3 --every 4 --out output/cut.mp4
./studio moviepy tools/moviepy/crossfade.py a.mp4 b.mp4 --fade 0.5 --out output/cut.mp4
./studio moviepy my_edit.py
```

Both scripts scale every clip to the reel size. Copy one as a starting point for your own edits; `reel.py` holds the parts they share.

## How do I cut a video to the beat of a song?

1. Trim the song so that it starts where the video should start.
2. Run `beat_cut.py` with your clips in order. It finds the beats and changes clip every 4 beats, or every `--every` beats.
3. Mix with the same song: `./studio ffmpeg --video output/cut.mp4 --music song.mp3 --out output/reel.mp4`.

In testing on a 100 BPM track, every cut landed on its beat. Use 4 beats per clip for a calm pace and 2 for a lively one.

## What are its limits?

- It is slower than FFmpeg, because every frame passes through Python.
- Both scripts leave sound out. Add voice and music in the final mix.
- `beat_cut.py` needs a steady rhythm and clips that are long enough. It stops with a message if either is missing.
- It finds beats, not the first beat of each bar. If the cuts feel late or early, trim the start of the song by one beat.
- Examples written for MoviePy 1 do not work. This studio uses version 2.

## What comes before and after it?

Before: every scene rendered to its own clip. After: the final mix in [FFmpeg](../ffmpeg/README.md).
