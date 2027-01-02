# Visual style: techniques that make 3D scenes look realistic and cinematic

Use this list when planning any scene. Pick only the techniques the shot needs. A realistic product shot usually needs one or two from each group, and a flat title card needs none.

## Which techniques should every 3D shot have?

1. PBR materials with roughness variation
2. One soft main light from the side, plus HDRI lighting
3. Soft shadows and ambient occlusion
4. Depth of field on the subject
5. A color grade at the end

Add the rest to match the story: fog for mood, rain for drama, particles for magic, water for freshness.

## In what order should I build a 3D scene?

Each step makes the last one more believable. Check a still frame after every step, and stop when the shot works.

1. **Shape:** start with a scan of the real object (photogrammetry) or a clean model.
2. **World:** shape the ground with ridged noise. A cone becomes a volcano.
3. **Sky:** add HDRI lighting, so that a real sky lights everything.
4. **Contact:** add shadow maps. Now the object sits on the ground.
5. **Age:** add edge wear, rust, chips and dirt.
6. **Air:** add volumetric smoke or fog. Now the volcano erupts.
7. **Traces:** add skid decals, so that every slide leaves a mark.
8. **Debris:** add instanced particles, such as dirt flying off the tires.
9. **Film:** add motion blur and one color grade. Now it is a movie.

The same order makes a good reel: show the scene improving one step at a time.

## How do I make surfaces look real?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| PBR materials and textures | Metal, skin, stone and glass that react to light correctly | Principled BSDF | `MeshPhysicalMaterial` |
| Procedural noise | Natural color variation: noise texture into base color | Noise Texture, Color Ramp, Base Color | `SimplexNoise` or a noise shader |
| Bump mapping | Fine relief: noise into bump into normal | Noise Texture, Bump, Normal | `bumpMap` |
| Normal maps | Detailed relief without extra geometry | Normal Map node | `normalMap` |
| Roughness variation and maps | Smudges, wear and uneven shine | Noise or image into Roughness | `roughnessMap` |
| Ambient occlusion | Darker creases and contact points | Automatic with ray tracing, or the Ambient Occlusion node | `aoMap` |
| 3D model | The subject itself, with correct shape and scale | Model it, scan it or import GLB, OBJ or USDZ | `GLTFLoader` |
| Detailed geometry | Bevels and real edges that catch light | Bevel and Subdivision modifiers | Model it in Blender, load as GLB |
| Edge wear, rust, chips and dirt | A used, believable object | Pointiness (Cycles) mixed with noise, as a mask between clean and worn materials | Wear baked into the textures in Blender |
| Photogrammetry | A real object, such as a car, turned into a 3D model from photos | Import the scan as USDZ or GLB, then clean and simplify it | `GLTFLoader` |
| Refraction | Bent light through glass, liquid and gems | Transmission with IOR: glass 1.5, diamond 2.42 | `transmission` and `ior` |

## How do I light the scene?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Softbox light | Large, soft light from one side | Area light | `RectAreaLight` |
| HDRI lighting and sky | Real reflections and natural fill | Environment Texture in the World | `HDRLoader` into `scene.environment` |
| Practical lights | Visible lamps, candles and signs that light the scene | Emission material plus a small light | `emissive` plus a `PointLight` |
| Soft shadows | Shadows that soften with distance | Larger area light | `VSMShadowMap` |
| Shadow maps | The object sits on the ground instead of floating | Automatic | `castShadow` and `receiveShadow`; `CSM` for large scenes |
| Volumetric light | Visible beams through a window, trees or dust | Volume Scatter with a spot light | Additive cone mesh |
| Planar reflection | Mirror-like floors, wet streets | Low roughness with ray tracing | `Reflector` |
| Emission bloom | Glow around bright parts | Glare node set to Bloom | `UnrealBloomPass` |

## How do I add atmosphere?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Volumetric fog | Depth and mood | Principled Volume, low density | `FogExp2` |
| Volumetric steam | Hot food and drinks, breath | Principled Volume shaped by noise | Soft sprites |
| Volumetric smoke | Eruptions, exhaust, explosions | Fluid domain set to Gas, baked first | Layered soft sprites |
| Rain | Drama, wet reflections | Particle system with streaks | `InstancedMesh` streaks |
| Particles | Dust, sparks, petals, snow | Particle system or Geometry Nodes | `Points` or `InstancedMesh` |
| Instanced debris | Dirt and stones thrown off tires | Instance on Points, driven by the wheel | `InstancedMesh`, each path calculated from time |

## How do I make water look real?

Real water needs movement, reflection and white water together. Any one alone looks like plastic.

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Gerstner waves | Rolling waves with sharp crests and wide troughs | Ocean modifier with Choppiness, or a wave formula in Geometry Nodes | Several Gerstner waves added in a vertex shader |
| Fresnel reflections | Clear when you look down, mirror-like toward the horizon | Automatic in Principled BSDF with IOR 1.33; Fresnel node for control | Automatic in `MeshPhysicalMaterial`; a Fresnel term in custom shaders |
| Foam and spray | White water on crests, shores and around objects | Ocean modifier foam and spray, baked first, plus particles | Foam texture where waves are steep, plus `Points` for spray |
| Water refraction | Shapes bend and fade with depth | Transmission with IOR 1.33 and a light Volume Absorption | `transmission`, `ior` and `attenuationColor` |

## How do I build worlds and movement?

| Technique | What it adds | Blender | Three.js |
| --- | --- | --- | --- |
| Instance scattering | Thousands of stones, leaves, trees or grass blades | Distribute Points on Faces, Instance on Points | `InstancedMesh` with `MeshSurfaceSampler` |
| Terrain deformation | Hills, dunes, tracks in sand or snow | Displace modifier, Dynamic Paint | Vertices moved by noise |
| Ridged noise | Turns a plain cone into a volcano or mountain | Noise Texture set to Ridged Multifractal, into Displacement | `1 - abs(noise)`, added over several sizes |
| Skid decals | Every slide leaves a mark | Thin strip with a Shrinkwrap modifier and a transparent tire texture | `DecalGeometry` |
| Suspension physics | Vehicles that bounce and settle | Rigid body with Generic Spring constraints | Spring formula based on time |
| Cloth simulation | Flags, curtains, dresses and packaging that fold and fall | Cloth and Collision modifiers, baked first | Simulate in Blender, load as an animated GLB |
| Soft body | Jelly, rubber, cushions and food that squash and bounce | Soft Body modifier, baked first | Squash and stretch based on time |
| Motion capture | Real human movement on a 3D character | Import BVH or FBX, then link it to the character's armature | `BVHLoader` or GLB, played with `AnimationMixer.setTime` |
| Crowd simulation | Streets, stadiums and queues full of people | Instance on Points with a few animated characters, each with a different start time | `SkeletonUtils.clone` for a few, `InstancedMesh` for many |
| Particle simulation | Smoke, fluid, collisions | Fluid and particle systems, baked first | Calculate once, then look up by time |

## How do I make a scene look like a video game?

Build it in this order, so that each step gives the next one a purpose. This makes video that looks like a game, not a playable game.

| Step | What to add | How to make it |
| --- | --- | --- |
| 1. Procedural terrain | Flat ground becomes mountains, with a village in the valley | Ridged noise into Displacement; scatter houses with Instance on Points, on gentle slopes only |
| 2. Grass and foliage | Grass and trees sway in the wind | Scattered grass and trees, moved by noise and time, more at the tips than at the roots |
| 3. Character and weapon | A real character replaces the placeholder box | Rigged model, motion capture, and the prop linked to the hand bone |
| 4. Enemy behavior | Opponents hide, flank and surround | Planned paths and timing between cover points; nothing has to think in a video |
| 5. Combat effects | Muzzle flash, recoil, shells, dust and camera shake | Flash and light for one or two frames, recoil in the same frame, then a quick return |
| 6. Safe zone | A glowing blue wall closes in | Transparent cylinder with Fresnel glow and scrolling noise, scaled down over time |
| 7. Game HUD | Map, health and ammunition on screen | [HyperFrames](../tools/hyperframes/README.md) layer with values that match the action |

Design your own characters, map, weapons and HUD. Do not copy a real game's look, names or logos. Platforms may limit adverts that show weapons, so check their rules first.

## How do I finish the shot?

| Technique | What it adds | Blender | Three.js | On a finished clip |
| --- | --- | --- | --- | --- |
| Miniature depth of field | Tiny-world look, focus on the subject | Camera depth of field, low f-stop | `BokehPass` | – |
| Motion blur | Natural fast movement | Render setting | Average several frames | – |
| Color grading | One mood across every clip | Color Balance and Curves nodes | `LUTPass` | FFmpeg `lut3d` |
| Camera effects | Lens distortion, color fringing, vignette | Lens Distortion node | Shader pass | FFmpeg `vignette` |

## How do I scan a real object for free?

Take 50 or more sharp, overlapping photos from every side in soft, even light. Build the model on a Mac with Apple's free [Object Capture](https://developer.apple.com/documentation/realitykit/creating-3d-objects-from-photographs), which needs a small developer sample app. Shiny, clear and plain surfaces scan badly, so model gems, glass and polished metal in Blender instead. Scan only objects you own or have permission to use.

## How do I ask for a realistic scene?

"Make it realistic" gives a tool nothing to act on. Name one technique, where it goes and how strong it is, then ask for one change at a time.

| Instead of | Ask for |
| --- | --- |
| "Make the sea realistic" | "Add Gerstner waves half a meter high, Fresnel reflections, and foam only on the crests" |
| "Make the forest realistic" | "Add volumetric light from the left through the trees, and let the leaves sway gently" |
| "Make the product realistic" | "Use brushed metal with uneven roughness, one large softbox on the left, and a soft contact shadow" |

## What should I avoid?

- **Everything at once.** Heavy fog, bloom and blur together hide the product.
- **Strong bloom on products.** Keep it to the brightest points, so that detail survives.
- **Borrowed models and movement without a licence.** Check that every 3D model, scan and motion capture file allows commercial use.
- **Identical crowds.** Vary height, color, pace and start time, or the copies show.
- **Random values without a seed.** Simulations must look the same on every render, so bake or calculate them first.
- **Grading each clip differently.** Apply one grade to the whole video.

Commands and limits: [Blender](../tools/blender/README.md), [Three.js](../tools/threejs/README.md), [FFmpeg](../tools/ffmpeg/README.md). To prompt the same looks in AI clips, name the light, lens and atmosphere in [Wan](../tools/wan/README.md) or [ComfyUI](../tools/comfyui/README.md).
