"""Product film set: cyclorama, three softboxes and a dolly camera.

Runs inside Blender through ./studio blender. Pass --model to shoot a real
product file; without it a placeholder shape is used.
"""

import argparse
import math
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

HERO_SIZE = 2.0  # Every model is scaled to this height or width, in metres
HERO_CENTRE = Vector((0, 0, 1.3))


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(prog="./studio blender", description=__doc__)
    parser.add_argument("--out", required=True, help="MP4 file, or PNG for one still frame")
    parser.add_argument("--model", help="Product file: .glb, .gltf, .obj, .stl or .fbx")
    parser.add_argument("--seconds", type=float, default=4)
    parser.add_argument("--engine", choices=["eevee", "cycles"], default="eevee")
    parser.add_argument("--samples", type=int, default=64)
    parser.add_argument("--save-blend", help="Also save the scene for editing in Blender")
    return parser.parse_args(argv)


def material(name, colour, **inputs):
    mat = bpy.data.materials.new(name)
    shader = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = (*colour, 1)
    for key, value in inputs.items():
        shader.inputs[key.replace("_", " ")].default_value = value
    return mat


def aim(obj, target):
    obj.rotation_euler = (target - obj.location).to_track_quat("-Z", "Y").to_euler()


def add_backdrop():
    """Seamless floor-to-wall sweep, as in a photo studio."""
    curve = [(-8, 0), (4, 0)]
    curve += [
        (4 + 3 * math.sin(a), 3 - 3 * math.cos(a))
        for a in (math.radians(step * 7.5) for step in range(1, 13))
    ]
    curve += [(7, 14)]
    vertices = [(x, y, z) for x in (-16, 16) for y, z in curve]
    count = len(curve)
    faces = [(i, i + 1, count + i + 1, count + i) for i in range(count - 1)]
    mesh = bpy.data.meshes.new("Backdrop")
    mesh.from_pydata(vertices, [], faces)
    mesh.shade_smooth()
    backdrop = bpy.data.objects.new("Backdrop", mesh)
    bpy.context.collection.objects.link(backdrop)
    mesh.materials.append(material("Backdrop", (0.05, 0.055, 0.075), Roughness=0.6))


def add_placeholder():
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=1)
    shape = bpy.context.object
    shape.data.materials.append(
        material("Placeholder", (0.75, 0.05, 0.12), Roughness=0.08, Metallic=0.6, Coat_Weight=1.0)
    )
    return [shape]


def import_model(path):
    importers = {
        ".glb": bpy.ops.import_scene.gltf,
        ".gltf": bpy.ops.import_scene.gltf,
        ".obj": bpy.ops.wm.obj_import,
        ".stl": bpy.ops.wm.stl_import,
        ".fbx": bpy.ops.import_scene.fbx,
    }
    suffix = Path(path).suffix.lower()
    if suffix not in importers:
        raise SystemExit(f"Unsupported model type: {suffix}")
    before = set(bpy.data.objects)
    importers[suffix](filepath=os.path.abspath(path))
    return [obj for obj in bpy.data.objects if obj not in before]


def place_hero(objects):
    """Centre the model, scale it to HERO_SIZE and parent it to one pivot."""
    bpy.context.view_layer.update()
    corners = [
        obj.matrix_world @ Vector(corner)
        for obj in objects
        if obj.type == "MESH"
        for corner in obj.bound_box
    ]
    if not corners:
        raise SystemExit("The model has no mesh to show")
    low = Vector(min(c[axis] for c in corners) for axis in range(3))
    high = Vector(max(c[axis] for c in corners) for axis in range(3))
    scale = HERO_SIZE / max(high - low)

    pivot = bpy.data.objects.new("Hero", None)
    bpy.context.collection.objects.link(pivot)
    for obj in objects:
        if obj.parent not in objects:
            obj.parent = pivot
    pivot.scale = (scale,) * 3
    pivot.location = HERO_CENTRE - (low + high) / 2 * scale


def add_softbox(name, location, size, power, colour):
    light = bpy.data.lights.new(name, "AREA")
    light.shape = "RECTANGLE"
    light.size, light.size_y = size
    light.energy = power
    light.color = colour
    box = bpy.data.objects.new(name, light)
    box.location = location
    bpy.context.collection.objects.link(box)
    aim(box, HERO_CENTRE)


def add_lights():
    add_softbox("Key", (-4, -4, 5), (3, 4), 420, (1.0, 0.93, 0.84))
    add_softbox("Fill", (5, -3, 2.5), (3, 3), 90, (0.8, 0.88, 1.0))
    add_softbox("Rim", (2.5, 4, 5), (1, 5), 650, (0.85, 0.92, 1.0))


def add_dolly_camera(scene):
    """Push in while drifting sideways, always aimed and focused on the hero."""
    focus = bpy.data.objects.new("Focus", None)
    focus.location = HERO_CENTRE
    bpy.context.collection.objects.link(focus)

    data = bpy.data.cameras.new("Dolly")
    data.lens = 60
    data.dof.use_dof = True
    data.dof.focus_object = focus
    data.dof.aperture_fstop = 2.8
    camera = bpy.data.objects.new("Dolly", data)
    bpy.context.collection.objects.link(camera)
    track = camera.constraints.new("TRACK_TO")
    track.target = focus

    moves = [(scene.frame_start, (-2.6, -10.5, 1.5)), (scene.frame_end, (1.2, -7.0, 2.2))]
    for frame, location in moves:
        camera.location = location
        camera.keyframe_insert("location", frame=frame)
    scene.camera = camera


def configure_render(scene, args):
    render = scene.render
    render.resolution_x = int(os.environ["VIDEO_WIDTH"])
    render.resolution_y = int(os.environ["VIDEO_HEIGHT"])
    render.fps = int(os.environ["VIDEO_FPS"])
    scene.frame_start = 1
    scene.frame_end = max(1, round(args.seconds * render.fps))

    if args.engine == "cycles":
        render.engine = "CYCLES"
        preferences = bpy.context.preferences.addons["cycles"].preferences
        preferences.compute_device_type = "METAL"
        preferences.get_devices()
        for device in preferences.devices:
            device.use = True
        scene.cycles.device = "GPU"
        scene.cycles.samples = args.samples
    else:
        render.engine = "BLENDER_EEVEE"
        scene.eevee.taa_render_samples = args.samples
        scene.eevee.use_raytracing = True

    scene.world = bpy.data.worlds.new("Studio")
    scene.world.color = (0.01, 0.01, 0.015)


def render_output(scene, out):
    out = os.path.abspath(out)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    settings = scene.render.image_settings
    is_still = out.lower().endswith(".png")
    if is_still:
        settings.file_format = "PNG"
        scene.frame_set((scene.frame_start + scene.frame_end) // 2)
    else:
        settings.media_type = "VIDEO"
        settings.file_format = "FFMPEG"
        scene.render.ffmpeg.format = "MPEG4"
        scene.render.ffmpeg.codec = "H264"
        scene.render.ffmpeg.constant_rate_factor = "HIGH"
    scene.render.use_file_extension = False
    scene.render.filepath = out
    bpy.ops.render.render(animation=not is_still, write_still=is_still)
    print(out)


def main():
    args = parse_args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    configure_render(scene, args)
    add_backdrop()
    place_hero(import_model(args.model) if args.model else add_placeholder())
    add_lights()
    add_dolly_camera(scene)
    if args.save_blend:
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(args.save_blend))
    render_output(scene, args.out)


if __name__ == "__main__":
    main()
