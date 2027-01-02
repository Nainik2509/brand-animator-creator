# LosslessCut: trim videos by eye without losing quality

LosslessCut is a desktop app that cuts video without re-encoding it. Use it to remove the parts you do not want before editing starts.

## When should I use it?

- Picking the best seconds from a long recording.
- Cutting dead time from the start and end of a clip.
- Splitting one file into several.

Use [MoviePy](../moviepy/README.md) for edits that should run by themselves.

## How do I run it?

```bash
./studio losslesscut footage.mp4
```

Press `I` at the start of the part to keep, `O` at the end, then choose Export.

## What are its limits?

- A lossless cut can only start on a keyframe, so it may begin slightly before the point you chose. For an exact start, trim with [FFmpeg](../ffmpeg/README.md) or MoviePy.
- It needs a person. It is not part of the automatic steps.

## What comes before and after it?

Before: raw footage. After: [MoviePy](../moviepy/README.md) or [HyperFrames](../hyperframes/README.md) for the edit.
