# ComfyUI: AI keyframe images with FLUX and SDXL

ComfyUI makes still images on your own Mac. Use it for keyframes, backgrounds and style tests before anything moves.

## When should I use it?

| Need | Model |
| --- | --- |
| A keyframe that follows the prompt closely | FLUX.2 klein 4B (default): four steps |
| A different look, or a LoRA style | SDXL, with `--model sdxl` |

Use real photos instead when the picture must show your actual product.

## How do I run it?

Start the server in one terminal and leave it running. It opens at `http://127.0.0.1:8188`.

```bash
./studio comfyui serve
```

Then generate from another terminal:

```bash
./studio comfyui image --prompt "..." --out output/still.png
./studio comfyui image --model sdxl --size 832x1216 --prompt "..." --out output/alt.png
```

The default size, 704x1280, matches full-size Wan clips.

## How do I reuse or change a workflow?

Workflows are plain files in `workflows/`, in ComfyUI's API format. The command fills in the values written as `{{double braces}}`: prompt, width, height and seed.

## How long does it take?

Measured on an M5 Pro with 24 GB: FLUX took 60 seconds for the first image and 9 seconds for the next. SDXL took 47 seconds for its first image.

## What are its limits?

- Do not use its Wan video nodes on a Mac. Their output is corrupted ([open bug](https://github.com/Comfy-Org/ComfyUI/issues/15793)). Use [Wan](../wan/README.md) through `./studio wan --image`.
- It invents logos and lettering. In testing, SDXL put fake brand marks on a jewellery box. Check every image.
- Stop the server before running Wan on a 24 GB Mac.

## What comes before and after it?

Before: a script with one clear picture per scene. After: [Wan](../wan/README.md) to add motion, or [HyperFrames](../hyperframes/README.md) to add titles.
