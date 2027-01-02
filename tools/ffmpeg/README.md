# FFmpeg: join clips, mix sound and export the reel

FFmpeg makes the finished file. Use it last on every video: it joins the clips, mixes voice and music, and exports in reel format.

## When should I use it?

- Clips from different tools need to become one video.
- A voice, music or captions need to be added.
- The video needs the right size, frame rate and loudness.

## How do I run it?

```bash
./studio ffmpeg \
  --video output/scene-1.mp4 --video output/scene-2.mp4 \
  --voice voice.wav --music bed.mp3 --captions captions.srt \
  --out output/product-launch-reel.mp4
```

| Option | Effect |
| --- | --- |
| `--video` | Repeat it to join clips in order. Mixed sizes and frame rates are fine. |
| `--voice` | Main sound |
| `--music` | A track you have the right to use. Repeats to fill the video and drops while the voice speaks |
| `--captions` | Burns in an `.srt` file, placed above the app buttons, or an `.ass` file with its own style |
| `--fit crop` | Fills the frame (default) |
| `--fit pad` | Keeps the whole picture |

## What does it export?

H.264 video at 1080x1920 and 30 fps, with 48 kHz stereo AAC sound at about -14 LUFS. Change these values in [`studio.env`](../../studio.env).

## What are its limits?

- Joined clips lose their own sound. Add a voice or music track.
- Clips join with straight cuts. For crossfades or cuts on the beat, join them first with [MoviePy](../moviepy/README.md).
- Very short clips can land 1 to 2 LUFS away from the target.

## What comes before and after it?

Before: every scene rendered to its own clip, a voice track from [Chatterbox](../chatterbox/README.md) and captions from [WhisperX](../whisperx/README.md). After: the [publishing checklist](../../docs/publishing.md).
