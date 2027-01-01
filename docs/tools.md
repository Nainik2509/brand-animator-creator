# Tool guide: settings, limits and combinations

Each tool has one job. Pick the simplest tool that can show the idea accurately.

## How to choose

1. **Must the product, logo, price or text be exact?** Use Blender, Three.js or HyperFrames. AI models cannot be trusted with them.
2. **Is it an idea, number or process?** Use Manim.
3. **Is it mood, people, nature or a place?** Use Wan 2.2.
4. **Does the viewer need to interact?** Use Three.js.
5. **Is it a title, caption or layout?** Use HyperFrames.

Use FFmpeg last on every video.

## Wan 2.2: cinematic clips

| Mode | Engine | Use it for |
| --- | --- | --- |
| Text only | FastMetal-5B on MLX | Mood shots and B-roll. Three steps, fast. |
| With `--image` | Wan 2.2 5B on mlx-video | Animating a keyframe so that the look stays consistent. Slower. |

```bash
./studio wan --fast --prompt "The camera moves forward slowly toward a silk box on dark marble, warm side light" --out output/box.mp4
./studio wan --image output/still.png --prompt "Dust drifts in the light, the light warms slowly" --out output/move.mp4
```

- Write one shot per prompt: subject, action, camera move, light, lens.
- Describe camera moves in plain words: "the camera moves forward slowly". In testing, "slow dolly" put an animal in the shot.
- In image mode, ask only for light, dust, haze, fabric or water to move. The image already sets the scene.
- Do not ask an object to open, turn or change. In testing, "the lid opens" turned a jewellery box into a bowl. Use Blender for that.
- Draft with `--fast` or a small `--size`, keep the seed, then render at full size.
- Measured on an M5 Pro with 24 GB:

  | Clip | Time |
  | --- | --- |
  | Text, `--fast`, 2 seconds at 704x1280 | 1 min 17 s |
  | Image, 3 seconds at 480x832 | 10 min 48 s |
  | Image, 1 second at 704x1280 | 6 min 52 s |

- Clips run 1 to 5 seconds. Build longer sequences from several shots.
- Close other heavy apps first. Do not run Wan and ComfyUI at the same time on 24 GB.
- Never ask for readable text or logos. Add them later with HyperFrames.

## ComfyUI: keyframe images and reusable pipelines

```bash
./studio comfyui serve     # leave running, opens at http://127.0.0.1:8188
./studio comfyui image --prompt "..." --out output/still.png
./studio comfyui image --model sdxl --size 832x1216 --prompt "..." --out output/alt.png
```

- FLUX.2 klein 4B is the default: four steps and good prompt following.
- SDXL suits work that depends on its large library of LoRA styles.
- Workflows are plain files in `tools/comfyui/workflows/`. Values in `{{double braces}}` are filled by the command.
- Do not use the Wan nodes on a Mac. Their output is corrupted ([open bug](https://github.com/Comfy-Org/ComfyUI/issues/15793)). Use `./studio wan --image` for the motion step.

The full pipeline, mapped to this studio:

| Stage | Command |
| --- | --- |
| Keyframe image | `./studio comfyui image` |
| Motion clip | `./studio wan --image` |
| Voice and effects, 48 kHz stereo | `./studio ffmpeg --voice --music` |
| 3D and final export | `./studio blender`, then `./studio ffmpeg` |

## Blender: 3D film set

```bash
./studio blender --out output/test.png                          # one still, fast check
./studio blender --model product.glb --out output/shot.mp4      # dolly shot
./studio blender --model product.glb --engine cycles --out output/hero.mp4
./studio blender --save-blend output/set.blend --out output/test.png
./studio blender open output/set.blend
```

- The set has a seamless backdrop, a key, fill and rim softbox, and a camera that pushes in with focus locked on the product.
- Check a still before rendering a clip.
- Eevee is quick. Cycles is slower and better for glass, gems and polished metal.

**Building scenes from prompts.** `setup.sh` registers [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) in `.mcp.json`, with telemetry off. Install its add-on once, with Blender closed:

```bash
uvx mcp-for-blender==2.7.1 install-addon
```

Then enable **MCP for Blender** in Blender's add-on preferences. The agent can run any Python code inside Blender, so save your work first and keep private files out of the session.

## Manim: maths and concept animation

```bash
./studio manim tools/manim/example.py ConceptReel output/concept.mp4
./studio manim my_scene.py MyScene output/draft.mp4 --resolution 540,960
```

- Set `config.frame_height = 16` and `config.frame_width = 9` in vertical scenes, as the example does.
- Drive changing numbers with `ValueTracker`, so that the value and the picture always agree.
- `Text` works as installed. For live numbers use `DecimalNumber(value, mob_class=Text)`. `MathTex` needs LaTeX: `brew install --cask mactex-no-gui`.

## Three.js: live 3D in the browser

```bash
./studio threejs live
./studio threejs render output/scene.mp4
```

- `scene.js` is shared by the live page and the video, so they always match.
- `render(t)` must depend only on `t`. No clocks and no unseeded random numbers, or video frames will not repeat.
- Use Three.js for web pages and quick 3D. Use Blender for realistic light.

## HyperFrames: titles and motion graphics

```bash
./studio hyperframes render tools/hyperframes/example -o output/title.mp4
./studio hyperframes render tools/hyperframes/example -o output/title.mp4 --variables '{"headline":"Now open"}'
./studio hyperframes render my-overlay --format mov -o output/overlay.mov   # transparent
./studio hyperframes check my-overlay
```

- Keep words and brand colours in `data-composition-variables`, so that one design serves many brands.
- Keep key text inside the middle 80% of the frame. App buttons cover the edges.
- Run `check` before the final render.

## FFmpeg: final mix

```bash
./studio ffmpeg --video output/scene-1.mp4 --video output/scene-2.mp4 --voice voice.wav --music bed.mp3 --captions captions.srt --out output/reel.mp4
```

- Repeat `--video` to join clips in order. Mixed sizes and frame rates are fine.
- Music drops automatically while the voice speaks.
- The sound is 48 kHz stereo, aimed at -14 LUFS. Very short clips can land 1 to 2 LUFS away.
- `--fit crop` fills the frame. `--fit pad` keeps the whole picture.

## Search and discovery for each video

Prepare these with every video, so that people, search engines and AI assistants can find it and describe it correctly:

- **Title:** the topic or brand first, in the words people search for, and true to the video.
- **First line of the description:** one sentence that answers what the video shows.
- **Captions:** upload the `.srt` file as well as burning captions in. Platforms index the file.
- **File name:** descriptive words with hyphens, such as `gold-ring-launch-reel.mp4`.
- **On a web page:** add a text summary, a transcript and `VideoObject` structured data that match the video.
- **First two seconds:** show the payoff or the question, so that viewers who arrive from search stay.
