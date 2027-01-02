# WhisperX: accurate captions and subtitles for reels

WhisperX listens to a voice track or video and writes an `.srt` file with captions timed to the words. Use it on every video with speech.

## When should I use it?

- Short captions for a reel.
- A caption file to upload with the video, so that its words can be read as text.
- Checking what an AI voice really said.

## How do I run it?

```bash
./studio whisperx --input output/voice.wav --script script.txt --out output/captions.srt
./studio whisperx --input talk.mp4 --language hi --line-width 42 --out output/subtitles.srt
```

When you have the script, always pass it with `--script`. The captions then use your exact words, which keeps brand names, prices and Hindi spelling right.

Always set `--language` for speech that is not English. Use a `--line-width` of about 22 for reels and 42 for wide video.

## How long does it take?

Measured on an M5 Pro, for a 7-second voice track: 6 seconds with `--script` and 16 seconds without.

## What are its limits?

- Without `--script` it writes what it hears, and it can mishear. In testing it misspelled two Hindi words that were spoken correctly. Check the `.srt` file before you burn it in.
- With `--script`, the words must match the recording exactly.
- It runs on the processor, not the graphics chip, because WhisperX does not support Apple graphics.
- The first run in a new language downloads a small timing model. English and Hindi use free, licensed models. Check the licence before you use another language.

## What comes before and after it?

Before: the final voice track from [Chatterbox](../chatterbox/README.md), or your own recording. After: [FFmpeg](../ffmpeg/README.md) with `--captions`, or designed captions in [HyperFrames](../hyperframes/README.md).
