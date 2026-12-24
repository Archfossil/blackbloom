"""A room door's leaf: vertical planks, two iron straps with nail heads, a ring pull on each face.
3.0 x 3.0 doorway, the leaf 2.9 x 2.95 x 0.16, centred on its origin (RoomDoor swings it from a hinge)."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
kit.STEP = 0.75  # a big leaf, seen whole: coarse dirt is enough
woods = [kit.mat("Wood", kit.hexcol("4a3322"), 0.9), kit.mat("WoodDark", kit.hexcol("3c2a1b"), 0.92),
         kit.mat("WoodLight", kit.hexcol("54392a"), 0.9)]
iron = kit.mat("Iron", kit.hexcol("2a2a2c"), 0.5, 0.7)

W, H, D = 2.9, 2.95, 0.16
planks = 7
pw = W / planks
for i in range(planks):
    kit.box(f"Plank{i}", (pw - 0.012, H - 0.02 * (i % 2), D), (-W / 2 + pw * (i + 0.5), 0, 0), woods[(i * 2) % 3], 0.012)
for y in (-0.9, 0.9):
    for z in (D / 2 + 0.012, -D / 2 - 0.012):
        kit.box("Strap", (W - 0.16, 0.13, 0.024), (0, y, z), iron, 0.006)
        for i in range(planks):
            kit.cylinder("Nail", 0.022, 0.02, (-W / 2 + pw * (i + 0.5), y, z + (0.012 if z > 0 else -0.012)), iron,
                         axis="z", sides=6, bevel=0.0)
for z in (D / 2 + 0.03, -D / 2 - 0.03):
    kit.cylinder("Boss", 0.06, 0.03, (W / 2 - 0.45, 0, z), iron, axis="z", sides=8, bevel=0.006)
    kit.cylinder("Ring", 0.09, 0.025, (W / 2 - 0.45, -0.1, z + (0.02 if z > 0 else -0.02)), iron, axis="z", sides=10, bevel=0.0)

kit.finish(subject_height=3.0)
