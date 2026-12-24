"""Helpers for the model scripts in this folder. Each script builds one model in Blender's Python, then
calls kit.finish(), which exports it as glTF for Godot and renders a preview picture to check it by.

Run them through tools/models.sh, not by hand: it passes the output paths.

The style follows docs/DESIGN.md (Art): chunky low poly, desaturated, bevelled edges that catch the
torchlight, and grime painted into the vertex colours (procedural textures don't survive export;
vertex colours do, and Godot multiplies them into the albedo). Units are metres, +Y up in Godot
(Blender's +Z up is converted on export), and the model's front faces Blender's -Y, which is Godot's +Z.
"""
import math
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector, noise


def args() -> tuple[str, str]:
    """The .glb to write and the preview .png, from after the `--` on Blender's command line."""
    rest = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if len(rest) < 2:
        raise SystemExit("usage: blender --background --python <model>.py -- <out.glb> <preview.png>")
    return rest[0], rest[1]


def reset() -> None:
    """An empty scene."""
    bpy.ops.wm.read_factory_settings(use_empty=True)


_materials: dict[str, bpy.types.Material] = {}


def mat(name: str, color: tuple[float, float, float], rough: float = 0.85, metal: float = 0.0,
        glow: float = 0.0) -> bpy.types.Material:
    """A material whose base colour comes from the mesh's vertex colours: grime() paints the colour given
    here into them, darkened where dirty. (glTF can't carry "colour times vertex colour" through a node,
    so the colour is baked in, and the exported base colour is white.) Colours are sRGB triples, 0..1,
    as in the Godot scripts."""
    if name in _materials:
        return _materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nodes = m.node_tree.nodes
    links = m.node_tree.links
    bsdf = nodes["Principled BSDF"]
    lin = [srgb_to_linear(c) for c in color]
    bsdf.inputs["Base Color"].default_value = (*lin, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if glow > 0.0:  # exported as glTF emission, which Godot reads
        bsdf.inputs["Emission Color"].default_value = (*lin, 1.0)
        bsdf.inputs["Emission Strength"].default_value = glow
    attr = nodes.new("ShaderNodeVertexColor")
    attr.layer_name = "Col"
    links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    m["paint"] = lin
    _materials[name] = m
    return m


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hexcol(h: str) -> tuple[float, float, float]:
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def box(name: str, size, at, material, bevel: float = 0.012, parent=None) -> bpy.types.Object:
    """A box of the given size (x, y, z in Godot's frame: y up, z towards the front), centred at `at`."""
    obj = _new_mesh(name, parent)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=_to_blender(size, scale=True), verts=bm.verts)
    bm.to_mesh(obj.data)
    bm.free()
    return _place(obj, at, material, bevel)


def cylinder(name: str, radius: float, depth: float, at, material, axis: str = "y", sides: int = 10,
             top_radius: float | None = None, bevel: float = 0.01, parent=None, half: bool = False) -> bpy.types.Object:
    """A cylinder (or a cone, with top_radius) along Godot's x, y or z axis, its top towards +axis. half
    keeps only what's above its centre, for an arched lid."""
    obj = _new_mesh(name, parent)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=radius,
                          radius2=radius if top_radius is None else top_radius, depth=depth)
    # Built along Blender's z (Godot's y). Turn it onto the axis asked for.
    turn = {"x": Matrix.Rotation(math.pi / 2, 3, "Y"), "y": Matrix.Identity(3),
            "z": Matrix.Rotation(math.pi / 2, 3, "X")}[axis]
    bmesh.ops.rotate(bm, verts=bm.verts, matrix=turn)
    if half:
        for v in bm.verts:
            v.co.z = max(v.co.z, 0.0)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bm.to_mesh(obj.data)
    bm.free()
    return _place(obj, at, material, bevel)


def ball(name: str, radii, at, material, segments: int = 10, rings: int = 6, bevel: float = 0.0,
         parent=None) -> bpy.types.Object:
    """An ellipsoid with the given radii (Godot x, y, z), faceted like the rest."""
    obj = _new_mesh(name, parent)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1.0)
    bmesh.ops.scale(bm, vec=_to_blender(radii, scale=True), verts=bm.verts)
    bm.to_mesh(obj.data)
    bm.free()
    return _place(obj, at, material, bevel)


def turn(obj: bpy.types.Object, x: float = 0.0, y: float = 0.0, z: float = 0.0) -> bpy.types.Object:
    """Rotate as Godot's `rotation = Vector3(x, y, z)` would (Euler YXZ, in Godot's axes)."""
    obj.rotation_mode = "YXZ"
    obj.rotation_euler = (x, -z, y)
    return obj


def _new_mesh(name: str, parent) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    if parent is not None:
        obj.parent = parent
    return obj


def _place(obj, at, material, bevel: float) -> bpy.types.Object:
    obj.location = _to_blender(at)
    obj.data.materials.append(material)
    if bevel > 0.0:
        mod = obj.modifiers.new("Bevel", "BEVEL")
        mod.width = bevel
        mod.segments = 1
        mod.limit_method = "ANGLE"
    for poly in obj.data.polygons:
        poly.use_smooth = False
    return obj


def _to_blender(v, scale: bool = False) -> Vector:
    """Godot (x, y up, z front) to Blender (x, -z front... ): x stays, Godot y is Blender z, Godot z is Blender -y."""
    x, y, z = v
    return Vector((x, z, y)) if scale else Vector((x, -z, y))


def empty(name: str, at=(0, 0, 0), parent=None) -> bpy.types.Object:
    """A node to hang moving parts from, such as a lid on its hinge."""
    obj = bpy.data.objects.new(name, None)
    obj.location = _to_blender(at)
    bpy.context.scene.collection.objects.link(obj)
    if parent is not None:
        obj.parent = parent
    return obj


STEP = 0.3  # the longest edge grime leaves unsplit; a script can raise it for a big, plain model


def grime(obj: bpy.types.Object, amount: float = 0.45, scale: float = 3.0, low: float = 0.25, step: float = 0.0) -> None:
    """Paint dirt into the vertex colours: blotchy noise, darker low down. Bevels are applied first, and
    long edges split until no edge is longer than `step`, so the dirt has vertices to land on."""
    for mod in list(obj.modifiers):
        with bpy.context.temp_override(object=obj, active_object=obj):
            bpy.ops.object.modifier_apply(modifier=mod.name)
    step = step or STEP
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    for _ in range(4):
        long = [e for e in bm.edges if e.calc_length() > step]
        if not long:
            break
        bmesh.ops.subdivide_edges(bm, edges=long, cuts=1, use_grid_fill=True)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    bm.to_mesh(obj.data)
    bm.free()
    mesh = obj.data
    for poly in mesh.polygons:
        poly.use_smooth = False
    layer = mesh.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    world = obj.matrix_world
    points = [world @ v.co for v in mesh.vertices]
    # Each corner's own colour, from its face's material.
    colours = [list(m["paint"]) if m is not None and "paint" in m else [0.8, 0.8, 0.8] for m in mesh.materials]
    paints = [None] * len(mesh.loops)
    for poly in mesh.polygons:
        for li in poly.loop_indices:
            paints[li] = colours[poly.material_index] if colours else [0.8, 0.8, 0.8]
    base_z = min(p.z for p in points)
    top_z = max(p.z for p in points)
    for loop in mesh.loops:
        p = points[loop.vertex_index]
        # Perlin noise sits mostly near zero: stretch it so the blotches read.
        n = noise.noise(p * scale) * 1.6 + noise.noise(p * scale * 3.1) * 0.6
        dirt = min(1.0, max(0.0, 0.5 + n))
        height = (p.z - base_z) / max(top_z - base_z, 0.01)
        shade = 1.0 - amount * dirt - low * (1.0 - min(height * 2.0, 1.0))
        shade = max(0.15, min(1.0, shade))
        paint = paints[loop.index]
        layer.data[loop.index].color = (paint[0] * shade, paint[1] * shade, paint[2] * shade, 1.0)


def join_by_parent() -> None:
    """One mesh per moving part: every mesh with the same parent (none, or an empty such as a hinge) is
    joined into one object, named after its first piece's parent ("Body" at the root)."""
    groups: dict = {}
    for obj in bpy.context.scene.objects:
        if obj.type == "MESH":
            groups.setdefault(obj.parent, []).append(obj)
    for parent, pieces in groups.items():
        if len(pieces) > 1:
            with bpy.context.temp_override(active_object=pieces[0], object=pieces[0],
                                           selected_editable_objects=pieces, selected_objects=pieces):
                bpy.ops.object.join()
        pieces[0].name = "Body" if parent is None else parent.name + "Mesh"
        pieces[0].data.name = pieces[0].name


def finish(subject_height: float = 1.0, faces: str = "+z") -> None:
    """Grime every mesh not already painted, join each moving part into one mesh, export the scene,
    and render previews: three-quarters from the front (props face Godot's +z, bodies -z), and
    side-on, as <preview>_side.png."""
    glb, png = args()
    for obj in list(bpy.context.scene.objects):
        if obj.type == "MESH" and "Col" not in obj.data.color_attributes:
            grime(obj)
    join_by_parent()
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_apply=True, export_yup=True,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False,
                              export_cameras=False, export_lights=False)
    _preview(png, subject_height, faces)


def _preview(png: str, height: float, faces: str) -> None:
    scene = bpy.context.scene
    meshes = [o for o in scene.objects if o.type == "MESH"]
    lo = Vector((min((o.matrix_world @ Vector(c)).x for o in meshes for c in o.bound_box),
                 min((o.matrix_world @ Vector(c)).y for o in meshes for c in o.bound_box),
                 min((o.matrix_world @ Vector(c)).z for o in meshes for c in o.bound_box)))
    hi = Vector((max((o.matrix_world @ Vector(c)).x for o in meshes for c in o.bound_box),
                 max((o.matrix_world @ Vector(c)).y for o in meshes for c in o.bound_box),
                 max((o.matrix_world @ Vector(c)).z for o in meshes for c in o.bound_box)))
    centre = (lo + hi) * 0.5
    size = max((hi - lo).length, height)
    cam_data = bpy.data.cameras.new("Preview")
    cam_data.lens = 50
    cam = bpy.data.objects.new("Preview", cam_data)
    scene.collection.objects.link(cam)
    # Three-quarters from the front and a little above, as the game's camera sees things.
    front = -1.0 if faces == "+z" else 1.0  # Godot's +z is Blender's -y
    cam.location = centre + Vector((size * 0.95, front * size * 1.45, size * 0.75))
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    key = bpy.data.objects.new("Torch", bpy.data.lights.new("Torch", "POINT"))
    key.data.energy = 120.0 * size * size
    key.data.color = (1.0, 0.72, 0.45)
    key.location = centre + Vector((-size * 0.9, -size * 1.1, size * 0.9))
    fill = bpy.data.objects.new("Fill", bpy.data.lights.new("Fill", "SUN"))
    fill.data.energy = 0.6
    fill.data.color = (0.55, 0.62, 0.8)
    fill.rotation_euler = (math.radians(55), 0.0, math.radians(140))
    for light in (key, fill):
        scene.collection.objects.link(light)
    floor = bpy.data.objects.new("Floor", bpy.data.meshes.new("Floor"))
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=size * 4)
    bm.to_mesh(floor.data)
    bm.free()
    floor.location = (centre.x, centre.y, lo.z)
    floor.data.materials.append(mat("PreviewFloor", (0.16, 0.15, 0.145), 0.95))
    scene.collection.objects.link(floor)
    world = bpy.data.worlds.new("Dark")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.02, 0.02, 0.025, 1.0)
    scene.world = world
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scene.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 640
    scene.render.resolution_y = 640
    scene.render.filepath = png
    scene.view_settings.view_transform = "AgX" if "AgX" in [v.identifier for v in
        type(scene.view_settings).bl_rna.properties["view_transform"].enum_items] else "Filmic"
    bpy.ops.render.render(write_still=True)
    cam.location = centre + Vector((size * 1.7, 0.0, size * 0.3))
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    key.location = centre + Vector((size * 1.0, front * size * 0.8, size * 0.9))
    scene.render.filepath = png[:-4] + "_side.png"
    bpy.ops.render.render(write_still=True)
