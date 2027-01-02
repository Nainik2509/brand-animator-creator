# Three.js: live 3D in the browser

Three.js shows a 3D scene that people can drag and zoom on a web page. The same scene can also be rendered to video.

## When should I use it?

- Visitors should rotate or explore something themselves.
- One scene has to serve both a web page and a reel.
- You want a quick 3D look without a long render.

Use [Blender](../blender/README.md) instead for realistic light and materials.

## How do I run it?

```bash
./studio threejs live
./studio threejs render output/scene.mp4
```

## How is it organised?

| File | Job |
| --- | --- |
| `scene.js` | The scene itself, shared by both versions |
| `live.html` | Interactive page with drag and zoom |
| `index.html` | Video version, rendered by HyperFrames |

## What are its limits?

- `render(t)` must depend only on `t`. Clocks and unseeded random numbers make video frames differ between renders.
- If you change the length, change `DURATION` in `scene.js` and both `data-duration` values in `index.html`.

Choose materials, light and atmosphere from the [visual style guide](../../docs/visual-style.md).

## What comes before and after it?

Before: a simple scene idea with one main object. After: publish the live page, or send the video to [FFmpeg](../ffmpeg/README.md).
