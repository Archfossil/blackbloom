"""The Lantern-Eater's upper body: a stooped, hooded shadow in a shroud of tatters, its ribs open at the
front and the lanterns it swallowed glowing dimly through them. Faces -z.

It hangs from Rig's spine ("Spine", origin at the waist), over the code-built body, whose long arms and
legs still do the moving; the spine's own stoop bends it. Sized for the Eater's bulk of 0.8. The glow is
only looks: it isn't light for stealth or Dread, like the heroes' glow."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
shade = kit.mat("Shade", kit.hexcol("0d0c10"), 1.0)
shade_dusk = kit.mat("ShadeDusk", kit.hexcol("16141b"), 1.0)
rib = kit.mat("Rib", kit.hexcol("221f29"), 0.8)
void = kit.mat("Void", kit.hexcol("030304"), 1.0)
lamp = kit.mat("SwallowedLight", kit.hexcol("6a5cff"), 0.4, glow=3.5)
brass = kit.mat("SwallowedBrass", kit.hexcol("3b3326"), 0.5, metal=0.6)
eye = kit.mat("Eye", kit.hexcol("6a5cff"), 0.4, glow=6.0)

spine = kit.empty("Spine")
# The hollow trunk: a dark husk, narrow at the waist, with the lanterns sitting inside its front.
kit.ball("Husk", (0.22, 0.32, 0.17), (0, 0.3, 0.02), shade, segments=10, rings=6, parent=spine)
for i, (x, y, r) in enumerate([(-0.06, 0.36, 0.055), (0.07, 0.24, 0.045), (0.0, 0.14, 0.04)]):
    kit.cylinder(f"Lantern{i}", r, r * 2.2, (x, y, -0.135), lamp, sides=6, bevel=0.0, parent=spine)
    kit.cylinder(f"LanternCap{i}", r * 1.1, r * 0.5, (x, y + r * 1.35, -0.135), brass, sides=6, top_radius=r * 0.4,
                 bevel=0.0, parent=spine)
# Ribs: bars curving round the open front, gaps between them for the light.
for i in range(5):
    y = 0.12 + i * 0.075
    half = 0.17 - 0.012 * abs(i - 2)
    for side in (-1, 1):
        bar = kit.box(f"Rib{i}", (half, 0.026, 0.03), (side * half / 2, y, -0.17 + 0.01 * abs(i - 2)), rib,
                      bevel=0.0, parent=spine)
        kit.turn(bar, y=side * 0.35, z=side * -0.25)
kit.box("Sternum", (0.035, 0.36, 0.03), (0, 0.27, -0.185), rib, bevel=0.0, parent=spine)
# The shroud: a hump over the shoulders and tatters hanging from it, longest at the back.
kit.ball("Hump", (0.27, 0.13, 0.22), (0, 0.53, 0.03), shade_dusk, segments=9, rings=4, parent=spine)
for i in range(11):
    a = -2.2 + i * 0.44
    x, z = 0.24 * math.sin(a), 0.03 + 0.2 * math.cos(a)
    length = 0.35 + 0.35 * (0.5 + 0.5 * math.cos(a)) + 0.08 * ((i * 7) % 3)
    tatter = kit.box(f"Tatter{i}", (0.1, length, 0.02), (x * 1.05, 0.5 - length / 2, z * 1.05),
                     shade if i % 2 else shade_dusk, bevel=0.0, parent=spine)
    kit.turn(tatter, y=a, x=0.1 * math.cos(a), z=-0.12 * math.sin(a))
# The hood: deep, drooping forward past the face, and nothing inside it but two points of violet.
kit.ball("Hood", (0.2, 0.22, 0.24), (0, 0.74, 0.01), shade_dusk, segments=10, rings=6, parent=spine)
kit.box("Peak", (0.3, 0.05, 0.14), (0, 0.87, -0.17), shade_dusk, bevel=0.01, parent=spine)
for side in (-1, 1):
    kit.box("Cheek", (0.04, 0.24, 0.12), (side * 0.15, 0.75, -0.17), shade_dusk, bevel=0.01, parent=spine)
kit.box("Face", (0.22, 0.24, 0.04), (0, 0.72, -0.205), void, bevel=0.0, parent=spine)
for x in (-0.05, 0.05):
    kit.box("Eye", (0.03, 0.03, 0.02), (x, 0.76, -0.226), eye, bevel=0.0, parent=spine)

kit.finish(subject_height=1.2, faces="-z")
