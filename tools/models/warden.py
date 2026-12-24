"""The Stone Warden's upper body: courses of dungeon masonry for a chest, boulders for shoulders, a
lintel-stone head with a furnace glow in its slit, and cracks that glow the same. Faces -z.

It hangs from Rig's spine ("Spine", origin at the waist), over the code-built body, whose arms and legs
(in the stone shader) still do the moving. Sized for the Warden's bulk of 1.6."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
stones = [kit.mat("Stone", kit.hexcol("45423c"), 0.95), kit.mat("StoneDark", kit.hexcol("36332f"), 0.95),
          kit.mat("StoneLight", kit.hexcol("524e47"), 0.95)]
moss = kit.mat("Moss", kit.hexcol("3a4230"), 1.0)
ember = kit.mat("Ember", kit.hexcol("e0913a"), 0.6, glow=5.0)

spine = kit.empty("Spine")
# The chest: four courses of blocks, wider at the shoulders, each block a little out of true.
courses = [(0.02, 0.62, 0.42, 2), (0.17, 0.72, 0.46, 3), (0.32, 0.84, 0.5, 3), (0.47, 0.9, 0.52, 2)]
for row, (y, width, depth, count) in enumerate(courses):
    w = width / count
    for i in range(count):
        x = -width / 2 + w * (i + 0.5) + (0.03 if row % 2 else -0.03)
        block = kit.box(f"Course{row}{i}", (w - 0.02, 0.14, depth), (x, y + 0.07, 0.0), stones[(row + i) % 3],
                        bevel=0.025, parent=spine)
        kit.turn(block, x=0.03 * ((i + row) % 3 - 1), y=0.04 * ((i * 2 + row) % 3 - 1))
# Cracks between courses, glowing as if something burns inside.
cracks = [(-0.18, 0.17, 0.14, 0.5), (-0.07, 0.2, 0.12, -0.6), (0.16, 0.31, 0.16, 0.35), (0.05, 0.36, 0.1, -0.9),
          (-0.12, 0.47, 0.13, 0.2)]
for i, (x, y, length, tilt) in enumerate(cracks):
    kit.turn(kit.box(f"Crack{i}", (length, 0.016, 0.02), (x, y, -0.25 - 0.006 * i), ember, bevel=0.0, parent=spine), z=tilt)
# Boulders for shoulders, a capstone over the neck, moss in the joints.
for side in (-1, 1):
    kit.turn(kit.ball("Shoulder", (0.24, 0.2, 0.24), (side * 0.5, 0.56, 0.0), stones[1], segments=7, rings=4,
                      bevel=0.0, parent=spine), z=side * 0.3, y=0.4)
    kit.ball("Moss", (0.12, 0.05, 0.14), (side * 0.38, 0.64, 0.05), moss, segments=6, rings=3, parent=spine)
kit.box("Capstone", (0.5, 0.1, 0.36), (0, 0.6, 0.02), stones[2], bevel=0.03, parent=spine)
# The head: a lintel stone with a slit of furnace light, set low between the shoulders.
head = kit.box("Head", (0.36, 0.3, 0.34), (0, 0.76, -0.04), stones[0], bevel=0.035, parent=spine)
kit.turn(head, z=0.05)
kit.box("Slit", (0.24, 0.03, 0.02), (0, 0.78, -0.215), ember, bevel=0.0, parent=spine)
kit.box("Brow", (0.42, 0.08, 0.1), (0, 0.86, -0.17), stones[1], bevel=0.02, parent=spine)

kit.finish(subject_height=1.4, faces="-z")
