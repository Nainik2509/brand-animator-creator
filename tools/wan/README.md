# Wan 2.2: cinematic AI video clips on a Mac

Wan 2.2 turns a text prompt, or a still image, into a clip of 1 to 5 seconds. Use it for mood, people, nature and places, where the exact details do not matter.

## When should I use it?

| Need | Mode | Engine |
| --- | --- | --- |
| Mood shots and B-roll | Text only | FastMetal-5B on MLX: three steps, fast |
| A keyframe that comes alive | With `--image` | Wan 2.2 5B on mlx-video: slower, keeps the look of the image |

Use [Blender](../blender/README.md) instead when a product must stay exact, open, turn or follow a planned camera move.

## How do I run it?

```bash
./studio wan --fast --prompt "The camera moves forward slowly toward a steaming cup on a wooden table, warm side light" --out output/cup.mp4
./studio wan --image output/still.png --prompt "Dust drifts in the light, the light warms slowly" --out output/move.mp4
```

Draft with `--fast` or a small `--size`, keep the `--seed`, then render at full size.

## How do I write a good prompt?

- Describe one shot: subject, action, camera move, light, lens.
- Use plain words for the camera: "the camera moves forward slowly". In testing, "slow dolly" put an animal in the shot.
- With `--image`, ask only for light, dust, haze, fabric or water to move. The image already sets the scene.

## How long does it take?

Measured on an M5 Pro with 24 GB:

| Clip | Time |
| --- | --- |
| Text, `--fast`, 2 seconds at 704x1280 | 1 min 17 s |
| Image, 3 seconds at 480x832 | 10 min 48 s |
| Image, 1 second at 704x1280 | 6 min 52 s |

## What are its limits?

- It redraws products. In testing, "the lid opens" turned a small box into a bowl.
- It cannot write text, prices or logos. Add them with [HyperFrames](../hyperframes/README.md).
- Camera moves are weak, even when the prompt asks for them.
- It needs most of the memory on a 24 GB Mac. Stop ComfyUI first.

## What comes before and after it?

Before: a keyframe from [ComfyUI](../comfyui/README.md), if you start from an image. After: titles in [HyperFrames](../hyperframes/README.md), then the final mix in [FFmpeg](../ffmpeg/README.md).
