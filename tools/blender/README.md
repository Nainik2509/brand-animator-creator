# Blender: a 3D film set for exact product shots

Blender films a 3D model of your product in a virtual studio with softboxes and a moving camera. Use it whenever the product must look exactly right.

## When should I use it?

- The product has to keep its exact shape, material and proportions.
- The camera must follow a planned move.
- An object must open, turn or come apart, built as an animation in Blender.

Use [Three.js](../threejs/README.md) instead for 3D that people interact with on a web page.

## How do I run it?

```bash
./studio blender --model product.glb --out output/test.png      # one still, fast check
./studio blender --model product.glb --out output/shot.mp4      # moving shot
./studio blender --model product.glb --engine cycles --out output/hero.mp4
./studio blender --save-blend output/set.blend --out output/test.png
./studio blender open output/set.blend
```

Check a still before you render a clip. Without `--model`, a placeholder shape is used.

## What is on the set?

- A seamless backdrop, and a key, fill and rim softbox.
- A camera that pushes in, with focus locked on the product.
- Models in `.glb`, `.gltf`, `.obj`, `.stl` or `.fbx`, centred and scaled to fit.

Eevee is quick. Cycles is slower and better for glass, gems and polished metal.

## How do I build a scene from prompts?

`setup.sh` registers [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) in `.mcp.json`, with telemetry off. Install its add-on once, with Blender closed:

```bash
(source studio.env && uvx "mcp-for-blender==$MCP_FOR_BLENDER_VERSION" install-addon)
```

Then enable **MCP for Blender** in Blender's add-on preferences.

## What are its limits?

- It needs a 3D model of the product. A photo is not enough.
- The ready-made set moves only the camera. Animate the product in Blender itself.
- An agent connected through MCP can run any Python code in Blender. Save your work first and keep private files out of the session.

Choose materials, light and atmosphere from the [visual style guide](../../docs/visual-style.md).

## What comes before and after it?

Before: a clean 3D model. After: titles in [HyperFrames](../hyperframes/README.md), then the final mix in [FFmpeg](../ffmpeg/README.md).
