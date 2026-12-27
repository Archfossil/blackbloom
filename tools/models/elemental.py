"""The Earth Elemental's upper body: the mountain's own red rock heaved up into a torso, a slab for a head
with two cold silver eyes, boulders for shoulders, and veins of raw silver running through it where the
Workings cut too deep. Faces -z.

It hangs from Rig's spine ("Spine", origin at the waist), over the code-built body, whose arms and legs
(in the stone shader) still do the moving. Sized for its bulk of 1.7."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
rocks = [kit.mat("Rock", kit.hexcol("6a4232"), 0.95), kit.mat("RockDark", kit.hexcol("4a2e24"), 0.95),
         kit.mat("RockLight", kit.hexcol("7e5440"), 0.95)]
silver = kit.mat("Silver", kit.hexcol("c8d0dc"), 0.35, metal=0.3, glow=0.8)
eye = kit.mat("Eye", kit.hexcol("c8d8f0"), 0.4, glow=4.0)
grit = kit.mat("Grit", kit.hexcol("3a2a22"), 1.0)

spine = kit.empty("Spine")
# The trunk: big rough stones heaped up, narrow at the waist and broad across the top.
heap = [(-0.12, 0.08, 0.0, 0.3, 0.22, 0.34), (0.14, 0.1, 0.02, 0.28, 0.24, 0.32), (0.0, 0.3, -0.02, 0.5, 0.24, 0.44),
        (-0.26, 0.42, 0.04, 0.3, 0.26, 0.38), (0.28, 0.44, 0.0, 0.32, 0.26, 0.4), (0.0, 0.52, 0.06, 0.46, 0.22, 0.42)]
for i, (x, y, z, rx, ry, rz) in enumerate(heap):
    stone = kit.ball(f"Stone{i}", (rx, ry, rz), (x, y, z), rocks[i % 3], segments=7, rings=4, parent=spine)
    kit.turn(stone, x=0.2 * ((i % 3) - 1), y=0.5 * i, z=0.15 * ((i * 2 % 3) - 1))
# Silver veins across the chest, catching the light.
veins = [(-0.2, 0.2, 0.18, 0.7), (0.05, 0.3, 0.26, -0.3), (0.22, 0.44, 0.2, 0.9), (-0.08, 0.5, 0.16, -1.1),
         (0.12, 0.12, 0.14, 0.2)]
for i, (x, y, length, tilt) in enumerate(veins):
    kit.turn(kit.box(f"Vein{i}", (length, 0.03, 0.04), (x, y, -0.36 - 0.01 * (i % 2)), silver, bevel=0.005, parent=spine), z=tilt)
# Shoulders: two boulders, the right one bigger, scree trickling off them.
for side, big in ((-1, 0.27), (1, 0.31)):
    kit.turn(kit.ball("Shoulder", (big, big * 0.85, big), (side * 0.56, 0.6, 0.02), rocks[1], segments=7, rings=4,
                      parent=spine), y=0.6 * side, z=0.25 * side)
    for j in range(3):
        kit.ball("Scree", (0.05, 0.04, 0.05), (side * (0.42 + 0.06 * j), 0.82 - 0.05 * j, -0.12 + 0.08 * j), grit,
                 segments=5, rings=3, parent=spine)
# The head: a wedge of rock sunk between the shoulders, two silver eyes under a heavy brow.
head = kit.box("Head", (0.34, 0.28, 0.32), (0, 0.8, -0.06), rocks[2], bevel=0.05, parent=spine)
kit.turn(head, x=0.12, z=-0.06)
kit.box("Brow", (0.42, 0.1, 0.14), (0, 0.9, -0.17), rocks[0], bevel=0.03, parent=spine)
for side in (-1, 1):
    kit.ball("Eye", (0.035, 0.025, 0.02), (side * 0.08, 0.83, -0.225), eye, segments=6, rings=3, parent=spine)
kit.box("Jaw", (0.26, 0.08, 0.2), (0, 0.67, -0.12), rocks[1], bevel=0.03, parent=spine)

kit.finish(subject_height=1.5, faces="-z")
