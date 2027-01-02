# Chatterbox: AI voice-over for commercial videos

Chatterbox turns a script into speech on your own Mac. Use it as the main voice for brand videos: its MIT licence allows commercial use, and it speaks 23 languages, including English and Hindi.

## When should I use it?

- Any voice-over for a brand, product or paid campaign.
- The same script in several languages.
- A voice you have permission to copy from a short recording.

## How do I run it?

```bash
./studio chatterbox --text "Made by hand. Made to last." --out output/voice.wav
./studio chatterbox --script script.txt --language hi --out output/voice-hi.wav
./studio chatterbox --script script.txt --voice my-recording.wav --out output/voice.wav
```

| Option | Effect |
| --- | --- |
| `--script` | A text file with one sentence per line |
| `--pause` | Seconds of silence between lines (default 0.3) |
| `--emotion` | 0 is calm, 1 is strong |
| `--seed` | Change it to get a different take |

## How do I write a script it reads well?

- Put one short sentence on each line.
- Write numbers and prices as words, the way they should be spoken.
- Write Hindi in Devanagari, not in English letters.

## How long does it take?

Measured on an M5 Pro: about 4 seconds for a 5-second Hindi voice-over. The first run downloads a 0.5 GB helper file.

## What are its limits?

- Check every take. Names and brand words may need a respelling that matches their sound.
- Copy a voice only with the speaker's permission.
- The project is [no longer maintained](https://github.com/resemble-ai/chatterbox) since August 2026. The model keeps working, but it will not improve.

## What comes before and after it?

Before: the final script. After: captions from the same script in [WhisperX](../whisperx/README.md), then the mix in [FFmpeg](../ffmpeg/README.md) with `--voice`.
