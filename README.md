# Brand Animator Creator: make brand reels and promo videos on a Mac

Brand Animator Creator is a local video studio for Apple Silicon Macs. It turns any business, product or topic into a vertical reel using eleven free tools behind one command: Wan 2.2, ComfyUI, Blender, Manim, Three.js, HyperFrames, Chatterbox, WhisperX, MoviePy, LosslessCut and FFmpeg. Everything runs on your own machine, so there is no subscription and no per-clip fee.

## Which tool should I use?

| You need | Use | Command |
| --- | --- | --- |
| A cinematic clip from a text prompt | [Wan 2.2](tools/wan/README.md) | `./studio wan --prompt "..." --out clip.mp4` |
| A still image that starts moving | [Wan 2.2](tools/wan/README.md) with `--image` | `./studio wan --image still.png --prompt "..." --out clip.mp4` |
| A keyframe or background image | [ComfyUI](tools/comfyui/README.md) with FLUX or SDXL | `./studio comfyui image --prompt "..." --out still.png` |
| A real product shot in a 3D film set | [Blender](tools/blender/README.md) | `./studio blender --model product.glb --out shot.mp4` |
| A chart, formula or concept explained | [Manim](tools/manim/README.md) | `./studio manim scene.py SceneName clip.mp4` |
| 3D that people can drag and rotate | [Three.js](tools/threejs/README.md) | `./studio threejs live` |
| Titles, prices, logos and designed captions | [HyperFrames](tools/hyperframes/README.md) | `./studio hyperframes render my-title -o title.mp4` |
| A voice-over in English, Hindi or 21 other languages | [Chatterbox](tools/chatterbox/README.md) | `./studio chatterbox --script script.txt --out voice.wav` |
| Captions timed to the voice | [WhisperX](tools/whisperx/README.md) | `./studio whisperx --input voice.wav --script script.txt --out captions.srt` |
| Clips cut to the beat of a song, or crossfaded | [MoviePy](tools/moviepy/README.md) | `./studio moviepy tools/moviepy/beat_cut.py a.mp4 b.mp4 --music song.mp3 --out cut.mp4` |
| The best part of a long recording | [LosslessCut](tools/losslesscut/README.md) | `./studio losslesscut footage.mp4` |
| The finished reel with sound | [FFmpeg](tools/ffmpeg/README.md) | `./studio ffmpeg --video a.mp4 --video b.mp4 --voice voice.wav --out reel.mp4` |

Each link opens that tool's guide: when to use it, commands, limits, and what comes before and after it. If the product, logo, price or text must be exact, choose Blender, Three.js or HyperFrames, not an AI model.

## How do I install it?

You need an Apple Silicon Mac with at least 24 GB of memory, [Homebrew](https://brew.sh) and about 90 GB of free disk space.

```bash
git clone https://github.com/Nainik2509/brand-animator-creator.git
cd brand-animator-creator
./setup.sh
./studio doctor
```

`./setup.sh` can be run again at any time. It skips finished steps and resumes downloads. Model weights are about 68 GB and are stored in `~/StudioTools`, outside this repository.

## How does a reel get made?

1. Select or create the brand's folder with `./studio brand use`, and check its brief.
2. Write the script with the four-step [story loop](docs/storytelling.md), then split it into scenes.
3. Pick one tool per scene from the table above, and its look from the [visual style guide](docs/visual-style.md).
4. Render each scene to its own clip.
5. Record the voice-over with Chatterbox, and time the captions with WhisperX.
6. Add titles with HyperFrames.
7. Join the clips and mix in voice, music and captions with `./studio ffmpeg`.
8. Publish with the [publishing checklist](docs/publishing.md).

The final file is 1080×1920 at 30 fps, H.264, with 48 kHz stereo sound at about -14 LUFS. Change these values in [`studio.env`](studio.env).

## Questions

### Which businesses can use it?

Any business. Nothing in the studio is tied to one brand or industry. Shops, restaurants, clinics, software companies, schools, trades and charities can use the same tools with their own words, colors, photos and 3D models. Each brand gets its own private folder, and files that any brand can use are kept apart in `common/`. `./studio brand use "Corner Cafe"` selects the folder, or creates it the first time. The [brand folder guide](tools/brand/README.md) shows what goes where.

### Can Wan 2.2 run on a Mac with 24 GB of memory?

Yes, through MLX. The studio uses FastMetal-5B, a version of Wan 2.2 5B built for Apple Silicon. Its authors measured a five-second 720p clip at about 200 seconds on an M5 MacBook Air with 24 GB, and about 91 seconds in fast mode ([source](https://haoailab.com/blogs/fastmetal/)). In this studio, a two-second clip took 77 seconds on an M5 Pro with 24 GB.

### Why not run Wan 2.2 inside ComfyUI on a Mac?

Wan 2.2 5B in ComfyUI produces corrupted video on M4 and M5 Macs. The [bug report](https://github.com/Comfy-Org/ComfyUI/issues/15793) is open and the fault is in PyTorch's Metal support. ComfyUI makes the images here, and MLX makes the motion.

### Can AI video show my exact product?

Not reliably. Video models redraw the product and change small details. Use Blender with a 3D model, or real photos in HyperFrames, whenever the product must be accurate.

### How do I make a 3D scene look realistic?

Ask for specific techniques, one at a time, instead of "make it realistic". Start with uneven roughness, one soft side light, real sky lighting and contact shadows. The [visual style guide](docs/visual-style.md) lists techniques for surfaces, light, water, weather, movement and game scenes, with how to make each in Blender and Three.js.

### How do I write a reel people keep watching?

Keep one question open at all times. The [story loop](docs/storytelling.md) does this in four steps: stakes, big question, head fake and rehook. Research favors suspense over surprise, so the open question matters more than the twist. Rewrite any line that answers the last open question without raising a new one, and test three openings for free with Instagram trial reels.

### Can it make Hindi voice-overs and captions?

Yes. Chatterbox reads a Hindi script written in Devanagari, and WhisperX times the captions to the voice using the same script, so the spelling stays exact. A five-second Hindi voice-over took about 4 seconds to make on an M5 Pro.

### Is everything here free, including for commercial videos?

Yes. No tool needs a paid licence or an account, and tools whose licence blocks commercial use are left out.

| Tool or model | Licence |
| --- | --- |
| Wan 2.2, FastMetal-5B, FLUX.2 klein 4B, HyperFrames | Apache 2.0 |
| Chatterbox, Whisper large-v3, Manim, MoviePy, Three.js | MIT |
| WhisperX | BSD 2-Clause |
| Blender, ComfyUI, LosslessCut, MCP for Blender, Comfy MCP | GPL or AGPL. It covers the software, not the videos you make. |
| FFmpeg | LGPL or GPL. It covers the software, not the videos you make. |
| SDXL | OpenRAIL++. Free, with rules against harmful uses. |
| GSAP, used in HyperFrames pages | [Standard no-charge licence](https://gsap.com/standard-license) |

Music is not included. Use tracks you have the right to use.

## Project layout

```text
studio               One command for every tool
studio.env           Paths, pinned versions and video settings
setup.sh             Installs everything
doctor.sh            Checks the installation
.nvmrc               Node LTS version
tools/<name>/        One folder per tool: README.md and run.sh
docs/storytelling.md The four-step story loop for scripts
docs/visual-style.md Lighting, material and camera techniques
docs/publishing.md   Checklist for publishing a video
common/              Files any brand can use (only its README is on GitHub)
brands/              One private folder per brand (not tracked by Git)
output/              Tests and drafts (not tracked by Git)
```
