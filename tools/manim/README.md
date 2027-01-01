# Manim: animated maths, charts and concepts

Manim draws exact animations from Python code. Use it to explain a number, a formula or a process.

## When should I use it?

- A curve, graph or formula has to be correct.
- A value changes on screen and the picture must follow it.
- A process is easier to show step by step than to describe.

Use [HyperFrames](../hyperframes/README.md) instead for titles and layouts.

## How do I run it?

```bash
./studio manim tools/manim/example.py ConceptReel output/concept.mp4
./studio manim my_scene.py MyScene output/draft.mp4 --resolution 540,960
```

The arguments are the scene file, the class name and the output file. Anything after them goes to Manim.

## How do I write a vertical scene?

- Set `config.frame_height = 16` and `config.frame_width = 9`, as `example.py` does.
- Drive changing numbers with `ValueTracker`, so that the value and the picture always agree.
- Show live numbers with `DecimalNumber(value, mob_class=Text)`, which works without LaTeX.

## What are its limits?

- `MathTex` needs LaTeX: `brew install --cask mactex-no-gui`.
- It is not made for photos, footage or realistic 3D.

## What comes before and after it?

Before: one idea per scene, with real figures. After: join it with the other clips in [FFmpeg](../ffmpeg/README.md).
