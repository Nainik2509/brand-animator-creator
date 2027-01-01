# Brand Animator Creator: make brand reels and promo videos on a Mac

Brand Animator Creator is a local video studio for Apple Silicon Macs. It turns a brand, product or topic into a vertical reel using seven tools behind one command: Wan 2.2, ComfyUI, Blender, Manim, Three.js, HyperFrames and FFmpeg. The tools and models run on your own machine, so there is no per-clip fee.

## Which tool should I use?

| You need | Use | Command |
| --- | --- | --- |
| A cinematic clip from a text prompt | [Wan 2.2](tools/wan/README.md) | `./studio wan --prompt "..." --out clip.mp4` |
| A still image that starts moving | [Wan 2.2](tools/wan/README.md) with `--image` | `./studio wan --image still.png --prompt "..." --out clip.mp4` |
| A keyframe or background image | [ComfyUI](tools/comfyui/README.md) with FLUX or SDXL | `./studio comfyui image --prompt "..." --out still.png` |
| A real product shot in a 3D film set | [Blender](tools/blender/README.md) | `./studio blender --model product.glb --out shot.mp4` |
| A chart, formula or concept explained | [Manim](tools/manim/README.md) | `./studio manim scene.py SceneName clip.mp4` |
| 3D that people can drag and rotate | [Three.js](tools/threejs/README.md) | `./studio threejs live` |
| Titles, captions, prices and logos | [HyperFrames](tools/hyperframes/README.md) | `./studio hyperframes render my-title -o title.mp4` |
| The finished reel with sound | [FFmpeg](tools/ffmpeg/README.md) | `./studio ffmpeg --video a.mp4 --video b.mp4 --voice voice.wav --out reel.mp4` |

Each link opens that tool's guide: when to use it, commands, limits, and what comes before and after it. If the product, logo, price or text must be exact, choose Blender, Three.js or HyperFrames, not an AI model.

## How do I install it?

You need an Apple Silicon Mac with at least 24 GB of memory, [Homebrew](https://brew.sh) and about 75 GB of free disk space.

```bash
git clone https://github.com/Nainik2509/brand-animator-creator.git
cd brand-animator-creator
./setup.sh
./studio doctor
```

`./setup.sh` can be run again at any time. It skips finished steps and resumes downloads. Model weights are about 62 GB and are stored in `~/StudioTools`, outside this repository.

## How does a reel get made?

1. Write the script and split it into scenes.
2. Pick one tool per scene from the table above.
3. Render each scene to its own clip.
4. Add titles and captions with HyperFrames.
5. Join the clips and mix voice and music with `./studio ffmpeg`.
6. Publish with the [publishing checklist](docs/publishing.md).

The final file is 1080×1920 at 30 fps, H.264, with 48 kHz stereo sound at about -14 LUFS. Change these values in [`studio.env`](studio.env).

## Questions

### Can Wan 2.2 run on a Mac with 24 GB of memory?

Yes, through MLX. The studio uses FastMetal-5B, a version of Wan 2.2 5B built for Apple Silicon. Its authors measured a five-second 720p clip at about 200 seconds on an M5 MacBook Air with 24 GB, and about 91 seconds in fast mode ([source](https://haoailab.com/blogs/fastmetal/)). In this studio, a two-second clip took 77 seconds on an M5 Pro with 24 GB.

### Why not run Wan 2.2 inside ComfyUI on a Mac?

Wan 2.2 5B in ComfyUI produces corrupted video on M4 and M5 Macs. The [bug report](https://github.com/Comfy-Org/ComfyUI/issues/15793) is open and the fault is in PyTorch's Metal support. ComfyUI makes the images here, and MLX makes the motion.

### Can AI video show my exact product?

Not reliably. Video models redraw the product and change small details. Use Blender with a 3D model, or real photos in HyperFrames, whenever the product must be accurate.

### Can I use the videos commercially?

Wan 2.2, FastMetal-5B and FLUX.2 klein 4B are released under Apache 2.0, which allows commercial use. SDXL uses the OpenRAIL++ licence, which adds use restrictions. Check each licence before you publish.

## Project layout

```text
studio               One command for every tool
studio.env           Paths, pinned versions and video settings
setup.sh             Installs everything
doctor.sh            Checks the installation
.nvmrc               Node LTS version
tools/<name>/        One folder per tool: README.md and run.sh
docs/publishing.md   Checklist for publishing a video
output/              Your renders (not tracked by Git)
```
