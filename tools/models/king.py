"""The Hollow King's upper body: barrow-plate gone dark, a cracked breastplate, broad pauldrons, a burial
mantle in tatters over the shoulders, and a closed helm under a tall jagged crown, pale light in its
visor. Faces -z.

It hangs from Rig's spine ("Spine", origin at the waist), over the code-built body, whose arms, legs and
cloak still do the moving. Sized for the King's bulk of 1.1, big enough to cover the code-built chest,
pauldrons and helm beneath it."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
plate = kit.mat("Plate", kit.hexcol("4a443d"), 0.6, metal=0.5)
plate_dark = kit.mat("PlateDark", kit.hexcol("332f2b"), 0.65, metal=0.45)
gold = kit.mat("GraveGold", kit.hexcol("a88536"), 0.55, metal=0.6)
shroud = kit.mat("Shroud", kit.hexcol("4b453a"), 1.0)
shroud_dark = kit.mat("ShroudDark", kit.hexcol("39342c"), 1.0)
void = kit.mat("Void", kit.hexcol("0c0a0b"), 1.0)
eye = kit.mat("Eye", kit.hexcol("c9f0ff"), 0.4, glow=5.0)

spine = kit.empty("Spine")
# The breastplate: a tapered drum, flattened front to back, with a ridge down the middle.
chest = kit.cylinder("Breastplate", 0.27, 0.56, (0, 0.28, 0), plate, sides=10, top_radius=0.31, bevel=0.02, parent=spine)
chest.scale = (1.0, 0.72, 1.0)
kit.box("Ridge", (0.05, 0.5, 0.04), (0, 0.3, -0.215), plate, bevel=0.012, parent=spine)
kit.box("Fauld", (0.6, 0.09, 0.42), (0, 0.02, 0), plate_dark, bevel=0.02, parent=spine)
kit.box("Buckle", (0.1, 0.08, 0.03), (0, 0.03, -0.215), gold, bevel=0.008, parent=spine)
# A crack across the breastplate, dark, where a blade went in long ago.
cracks = [(-0.08, 0.36, 0.16, 0.6), (0.03, 0.31, 0.12, -0.4), (0.1, 0.25, 0.1, 0.9)]
for i, (x, y, length, tilt) in enumerate(cracks):
    kit.turn(kit.box(f"Crack{i}", (length, 0.018, 0.02), (x, y, -0.222), void, bevel=0.0, parent=spine), z=tilt)
# Pauldrons, layered, with a gold rim.
for side in (-1, 1):
    for tier, (dy, r) in enumerate([(0.0, 0.2), (-0.08, 0.19)]):
        pad = kit.ball(f"Pauldron{tier}", (r, 0.11, 0.19), (side * (0.31 + 0.02 * tier), 0.52 + dy, 0.0),
                       plate if tier == 0 else plate_dark, segments=9, rings=4, bevel=0.0, parent=spine)
        kit.turn(pad, z=-side * 0.35)
    kit.turn(kit.box("Rim", (0.26, 0.025, 0.26), (side * 0.36, 0.47, 0.0), gold, bevel=0.006, parent=spine), z=-side * 0.35)
# The burial mantle: a collar of cloth over the shoulders, hanging in strips at the back and sides.
kit.cylinder("Mantle", 0.36, 0.12, (0, 0.56, 0.02), shroud, sides=10, top_radius=0.2, bevel=0.01, parent=spine)
for i in range(7):
    x = -0.3 + i * 0.1
    length = 0.32 + 0.12 * ((i * 3) % 4) / 3
    strip = kit.box(f"Strip{i}", (0.085, length, 0.025), (x, 0.52 - length / 2, 0.2 + 0.04 * abs(x)),
                    shroud if i % 2 else shroud_dark, bevel=0.0, parent=spine)
    kit.turn(strip, x=0.12, z=0.06 * (i - 3) / 3)
# The helm: a closed barrel over the code-built head, a domed top, a T of darkness and pale eyes in it.
kit.cylinder("Gorget", 0.15, 0.1, (0, 0.6, -0.02), plate_dark, sides=9, top_radius=0.13, parent=spine)
kit.cylinder("Helm", 0.18, 0.32, (0, 0.74, -0.03), plate, sides=10, top_radius=0.175, bevel=0.015, parent=spine)
kit.ball("Dome", (0.175, 0.09, 0.175), (0, 0.9, -0.03), plate, segments=10, rings=4, parent=spine)
kit.box("Visor", (0.24, 0.032, 0.02), (0, 0.77, -0.206), void, bevel=0.0, parent=spine)
kit.box("Nasal", (0.04, 0.13, 0.02), (0, 0.7, -0.206), void, bevel=0.0, parent=spine)
for x in (-0.06, 0.06):
    kit.box("Eye", (0.05, 0.022, 0.02), (x, 0.77, -0.21), eye, bevel=0.0, parent=spine)
# The crown: a band of grave-gold and tall uneven points, two of them broken off.
kit.cylinder("Band", 0.188, 0.07, (0, 0.88, -0.03), gold, sides=10, top_radius=0.195, bevel=0.008, parent=spine)
for i in range(8):
    a = math.tau * i / 8 + math.pi / 8
    tall = [0.2, 0.13, 0.17, 0.07, 0.19, 0.12, 0.05, 0.15][i]
    x, z = 0.185 * math.sin(a), -0.03 - 0.185 * math.cos(a)
    point = kit.cylinder(f"Point{i}", 0.032, tall, (x, 0.915 + tall / 2, z), gold, sides=4, top_radius=0.0,
                         bevel=0.0, parent=spine)
    kit.turn(point, y=-a, x=-0.12 * math.cos(a), z=0.12 * math.sin(a))

kit.finish(subject_height=1.2, faces="-z")
