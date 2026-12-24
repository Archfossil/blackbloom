"""The Fallen Saint's upper body: blackened plate under a pale vestment, a high collar, a cowl over the
helm with the face in shadow, eyes that weep light, a broken halo standing behind the head and a censer
hanging at the hip. Faces -z.

It hangs from Rig's spine ("Spine", origin at the waist), over the code-built body, whose arms, legs and
cloak still do the moving. Sized for the Saint's bulk of 1.2, big enough to cover the code-built chest,
pauldrons and helm beneath it. The halo glows but casts no light: the Saint's Halo is the game's."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
black = kit.mat("Blackened", kit.hexcol("26232a"), 0.55, metal=0.55)
black_dark = kit.mat("BlackenedDark", kit.hexcol("19171c"), 0.6, metal=0.5)
vestment = kit.mat("Vestment", kit.hexcol("b5ad86"), 0.95)
vestment_dark = kit.mat("VestmentDark", kit.hexcol("8d8667"), 0.95)
gilt = kit.mat("Gilt", kit.hexcol("a8904a"), 0.5, metal=0.6)
void = kit.mat("Void", kit.hexcol("08070a"), 1.0)
light = kit.mat("Light", kit.hexcol("fff6c8"), 0.4, glow=4.0)
halo = kit.mat("Halo", kit.hexcol("e8dca0"), 0.4, glow=2.5)
ember = kit.mat("Ember", kit.hexcol("d98a3a"), 0.6, glow=2.0)

spine = kit.empty("Spine")
# Blackened plate: a broad cuirass, a fauld and heavy rounded pauldrons.
chest = kit.cylinder("Cuirass", 0.3, 0.56, (0, 0.28, 0), black, sides=10, top_radius=0.33, bevel=0.02, parent=spine)
chest.scale = (1.0, 0.72, 1.0)
kit.box("Fauld", (0.64, 0.09, 0.45), (0, 0.02, 0), black_dark, bevel=0.02, parent=spine)
for side in (-1, 1):
    pad = kit.ball("Pauldron", (0.22, 0.13, 0.21), (side * 0.34, 0.52, 0.0), black, segments=9, rings=4, parent=spine)
    kit.turn(pad, z=-side * 0.32)
    kit.turn(kit.box("PauldronTrim", (0.34, 0.025, 0.36), (side * 0.37, 0.46, 0.0), gilt, bevel=0.006, parent=spine),
             z=-side * 0.32)
# The vestment over it: a long front panel, gilt-edged, with a sun cut in it, and the back panel.
kit.box("Vestment", (0.3, 0.72, 0.02), (0, 0.19, -0.24), vestment, bevel=0.004, parent=spine)
kit.box("VestmentBack", (0.34, 0.8, 0.02), (0, 0.16, 0.24), vestment_dark, bevel=0.004, parent=spine)
for x in (-0.16, 0.16):
    kit.box("Edge", (0.025, 0.72, 0.025), (x, 0.19, -0.245), gilt, bevel=0.0, parent=spine)
kit.cylinder("Sun", 0.07, 0.02, (0, 0.34, -0.255), gilt, axis="z", sides=8, bevel=0.0, parent=spine)
for i in range(8):
    a = math.tau * i / 8
    ray = kit.box(f"Ray{i}", (0.02, 0.07, 0.015), (0.1 * math.sin(a), 0.34 + 0.1 * math.cos(a), -0.255), gilt,
                  bevel=0.0, parent=spine)
    kit.turn(ray, z=-a)
# The high collar, standing up round the jaw, and the cowl over the helm.
kit.cylinder("Collar", 0.2, 0.16, (0, 0.6, -0.02), black_dark, sides=10, top_radius=0.22, bevel=0.01, parent=spine)
cowl = kit.ball("Cowl", (0.2, 0.22, 0.22), (0, 0.78, 0.0), vestment_dark, segments=10, rings=6, parent=spine)
kit.box("Face", (0.2, 0.22, 0.03), (0, 0.75, -0.205), void, bevel=0.0, parent=spine)
kit.turn(kit.box("Brow", (0.26, 0.06, 0.08), (0, 0.88, -0.18), vestment_dark, bevel=0.01, parent=spine), x=0.3)
# Eyes, and the light running down from them like tears.
for x in (-0.045, 0.045):
    kit.box("Eye", (0.04, 0.02, 0.02), (x, 0.78, -0.222), light, bevel=0.0, parent=spine)
    kit.box("Tear", (0.012, 0.09, 0.012), (x + 0.004, 0.72, -0.224), light, bevel=0.0, parent=spine)
# The broken halo: a ring of gilt light behind the head, a quarter of it gone.
for i in range(16):
    if i in (3, 4, 5, 6):
        continue
    a = math.tau * i / 16
    seg = kit.box(f"Halo{i}", (0.11, 0.032, 0.025), (0.34 * math.cos(a), 0.84 + 0.34 * math.sin(a), 0.22), halo,
                  bevel=0.0, parent=spine)
    kit.turn(seg, z=a + math.pi / 2)
kit.turn(kit.box("HaloShard", (0.06, 0.025, 0.02), (0.22, 1.2, 0.23), halo, bevel=0.0, parent=spine), z=0.9)
# The censer at the left hip, on its chain, smouldering.
kit.box("Chain", (0.012, 0.22, 0.012), (-0.3, -0.06, -0.08), gilt, bevel=0.0, parent=spine)
kit.ball("Censer", (0.065, 0.075, 0.065), (-0.3, -0.21, -0.08), gilt, segments=8, rings=5, parent=spine)
kit.cylinder("CenserCap", 0.04, 0.04, (-0.3, -0.13, -0.08), gilt, sides=8, top_radius=0.0, bevel=0.0, parent=spine)
kit.box("Smoulder", (0.09, 0.018, 0.02), (-0.3, -0.2, -0.143), ember, bevel=0.0, parent=spine)

kit.finish(subject_height=1.3, faces="-z")
