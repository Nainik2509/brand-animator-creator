# Visual style: techniques that make a 3D scene look cinematic

Use this list when planning any scene. Pick only the techniques the shot needs. A realistic product shot usually needs one or two from each group, and a flat title card needs none.

## Which techniques should every 3D shot have?

1. PBR materials with roughness variation
2. One soft main light from the side, plus HDRI lighting
3. Soft shadows and ambient occlusion
4. Depth of field on the subject
5. A color grade at the end

Add the rest to match the story: fog for mood, rain for drama, particles for magic, water for freshness.

## How do I make surfaces look real?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| PBR materials and textures | Metal, skin, stone and glass that react to light correctly | Principled BSDF | `MeshPhysicalMaterial` |
| Procedural noise | Natural color variation: noise texture into base color | Noise Texture, Color Ramp, Base Color | `SimplexNoise` or a noise shader |
| Bump mapping | Fine relief: noise into bump into normal | Noise Texture, Bump, Normal | `bumpMap` |
| Normal maps | Detailed relief without extra geometry | Normal Map node | `normalMap` |
| Roughness variation and maps | Smudges, wear and uneven shine | Noise or image into Roughness | `roughnessMap` |
| Ambient occlusion | Darker creases and contact points | Automatic with ray tracing, or the Ambient Occlusion node | `aoMap` |
| Detailed geometry | Bevels and real edges that catch light | Bevel and Subdivision modifiers | Model it in Blender, load as GLB |
| Water refraction | Bent light through water, glass and gems | Transmission with IOR: water 1.33, glass 1.5, diamond 2.42 | `transmission` and `ior` |

## How do I light the scene?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Softbox light | Large, soft light from one side | Area light | `RectAreaLight` |
| HDRI lighting and sky | Real reflections and natural fill | Environment Texture in the World | `HDRLoader` into `scene.environment` |
| Practical lights | Visible lamps, candles and signs that light the scene | Emission material plus a small light | `emissive` plus a `PointLight` |
| Soft shadows | Shadows that soften with distance | Larger area light | `VSMShadowMap` |
| Volumetric lighting | Visible beams of light | Volume Scatter with a spot light | Additive cone mesh |
| Planar reflection | Mirror-like floors, wet streets | Low roughness with ray tracing | `Reflector` |
| Emission bloom | Glow around bright parts | Glare node set to Bloom | `UnrealBloomPass` |

## How do I add atmosphere?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Volumetric fog | Depth and mood | Principled Volume, low density | `FogExp2` |
| Volumetric steam | Hot food and drinks, breath | Principled Volume shaped by noise | Soft sprites |
| Rain | Drama, wet reflections | Particle system with streaks | `InstancedMesh` streaks |
| Particles | Dust, sparks, petals, snow | Particle system or Geometry Nodes | `Points` or `InstancedMesh` |

## How do I build worlds and movement?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Instance scattering | Thousands of stones, leaves or grass blades | Distribute Points on Faces, Instance on Points | `InstancedMesh` with `MeshSurfaceSampler` |
| Terrain deformation | Hills, dunes, tracks in sand or snow | Displace modifier, Dynamic Paint | Vertices moved by noise |
| Suspension physics | Vehicles that bounce and settle | Rigid body with Generic Spring constraints | Spring formula based on time |
| Particle simulation | Smoke, fluid, collisions | Fluid and particle systems, baked first | Calculate once, then look up by time |

## How do I finish the shot?

| Technique | What it adds | Blender | Three.js | On a finished clip |
| --- | --- | --- | --- | --- |
| Miniature depth of field | Tiny-world look, focus on the subject | Camera depth of field, low f-stop | `BokehPass` | – |
| Motion blur | Natural fast movement | Render setting | Average several frames | – |
| Color grading | One mood across every clip | Color Balance and Curves nodes | `LUTPass` | FFmpeg `lut3d` |
| Camera effects | Lens distortion, color fringing, vignette | Lens Distortion node | Shader pass | FFmpeg `vignette` |

## What should I avoid?

- **Everything at once.** Heavy fog, bloom and blur together hide the product.
- **Strong bloom on products.** Keep it to the brightest points, so that detail survives.
- **Random values without a seed.** Simulations must look the same on every render, so bake or calculate them first.
- **Grading each clip differently.** Apply one grade to the whole video.

Commands and limits: [Blender](../tools/blender/README.md), [Three.js](../tools/threejs/README.md), [FFmpeg](../tools/ffmpeg/README.md). To prompt the same looks in AI clips, name the light, lens and atmosphere in [Wan](../tools/wan/README.md) or [ComfyUI](../tools/comfyui/README.md).
