# HyperFrames: titles and motion graphics from HTML

HyperFrames turns an HTML page into an MP4. Use it for every word, price, logo and layout in a reel, because the text stays exact.

## When should I use it?

- Titles, prices, offers and calls to action.
- Designed captions, timed from a [WhisperX](../whisperx/README.md) file.
- Logos and real product photos in a designed layout.
- One design reused for many brands.

Use [Manim](../manim/README.md) instead for graphs and formulas.

## How do I run it?

```bash
./studio hyperframes render tools/hyperframes/example -o output/title.mp4
./studio hyperframes render tools/hyperframes/example -o output/title.mp4 --variables '{"headline":"Now open"}'
./studio hyperframes render my-overlay --format mov -o output/overlay.mov   # transparent
./studio hyperframes check my-overlay
```

## How do I make a design reusable?

- Keep words and brand colours in `data-composition-variables`, as the example does.
- Change them for each brand with `--variables`.

## What are its limits?

- Keep key text inside the middle 80% of the frame. App buttons cover the edges.
- Animations must follow the timeline. Do not use timers or unseeded random numbers.
- Run `check` before the final render.
- Transparent output needs a page with no background colour.
- `./studio ffmpeg` joins clips but does not layer them. To put titles over a clip, place the clip in the HyperFrames page as a `<video>`.

## What comes before and after it?

Before: final wording, brand colours and logo files. After: join it with the other clips in [FFmpeg](../ffmpeg/README.md).
