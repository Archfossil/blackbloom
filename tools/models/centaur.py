"""A centaur of the plains herd-clans: a horse's body, a rider's torso where the neck would be, a lance and a
bow on the back. Faces -z, as the game's bodies do, at life size (look.scale 1.0). CreatureRig's horse form
recolours Coat and Mane.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
coat = kit.mat("Coat", kit.hexcol("7a5a3a"), 0.8)
coat_dark = kit.mat("CoatDark", kit.hexcol("664a30"), 0.85)
mane = kit.mat("Mane", kit.hexcol("3a2a1e"), 0.95)
skin = kit.mat("Skin", kit.hexcol("a87a58"), 0.8)
hoof = kit.mat("Hoof", kit.hexcol("2a2420"), 0.6)
leather = kit.mat("Leather", kit.hexcol("5a3a22"), 0.7)
cloth = kit.mat("Cloth", kit.hexcol("6a7a3a"), 0.9)
wood = kit.mat("Wood", kit.hexcol("6b4a2b"), 0.8)
iron = kit.mat("Iron", kit.hexcol("9a9a94"), 0.4, metal=0.8)
eye = kit.mat("Eye", kit.hexcol("15100c"), 0.3)

# The horse: chest, barrel and rump.
kit.ball("Chest", (0.34, 0.42, 0.4), (0, 1.3, -0.55), coat, segments=12, rings=8)
kit.ball("Barrel", (0.38, 0.4, 0.86), (0, 1.26, 0.02), coat, segments=12, rings=8)
kit.ball("Rump", (0.37, 0.4, 0.42), (0, 1.33, 0.6), coat_dark, segments=12, rings=8)
# The rider's waist grows out of the withers: a belt, the torso, shoulders, the head.
kit.ball("Waist", (0.26, 0.26, 0.24), (0, 1.66, -0.68), skin, segments=10, rings=6)
kit.box("Belt", (0.5, 0.1, 0.44), (0, 1.74, -0.7), leather, bevel=0.02)
kit.ball("Torso", (0.27, 0.34, 0.2), (0, 2.06, -0.72), skin, segments=10, rings=6)
kit.box("Vest", (0.5, 0.36, 0.34), (0, 2.02, -0.71), cloth, bevel=0.04)
kit.ball("Shoulders", (0.36, 0.13, 0.17), (0, 2.32, -0.72), skin, segments=10, rings=5)
kit.cylinder("NeckH", 0.07, 0.12, (0, 2.44, -0.72), skin, sides=8)
kit.ball("HeadH", (0.13, 0.15, 0.14), (0, 2.6, -0.74), skin, segments=10, rings=6)
kit.ball("Hair", (0.14, 0.1, 0.15), (0, 2.7, -0.7), mane, segments=10, rings=5)
kit.box("Braid", (0.06, 0.4, 0.06), (0, 2.5, -0.58), mane, bevel=0.02)
for x in (-0.05, 0.05):
    kit.box("EyeH", (0.025, 0.02, 0.02), (x, 2.62, -0.87), eye, bevel=0.0)
# Arms: the right holds the lance upright, the left rests on the hip.
kit.turn(kit.cylinder("ArmR", 0.05, 0.5, (0.36, 2.1, -0.8), skin, top_radius=0.06, sides=7), x=0.5)
kit.ball("HandR", (0.06, 0.06, 0.06), (0.36, 1.9, -0.94), skin, segments=6, rings=4)
kit.turn(kit.cylinder("ArmL", 0.05, 0.5, (-0.36, 2.06, -0.66), skin, top_radius=0.06, sides=7), z=-0.4)
kit.cylinder("Lance", 0.025, 2.6, (0.36, 2.3, -0.96), wood, sides=6, bevel=0.0)
kit.turn(kit.cylinder("LanceHead", 0.05, 0.28, (0.36, 3.72, -0.96), iron, top_radius=0.0, sides=4, bevel=0.0), x=0.0)
# A bow and a quiver across the back.
kit.turn(kit.cylinder("Bow", 0.02, 1.0, (0, 2.1, -0.52), wood, sides=5, bevel=0.0), z=0.9)
kit.cylinder("Quiver", 0.07, 0.45, (0.15, 2.1, -0.5), leather, sides=7)
# The horse's tail and a plain blanket.

L = 1.08
for name, x, z, hind in (("LF", -0.2, -0.55, False), ("LB", -0.22, 0.62, True),
                         ("RF", 0.2, -0.55, False), ("RB", 0.22, 0.62, True)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.075, upper, (0, -upper / 2, 0), coat, top_radius=0.17 if hind else 0.13, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.07, 0.07, 0.07), (0, 0, 0), coat_dark, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.05, lower, (0, -lower / 2, 0), coat_dark, top_radius=0.06, sides=7, parent=knee)
    kit.cylinder("Fetlock", 0.08, 0.1, (0, -lower + 0.1, 0), mane, top_radius=0.06, sides=7, parent=knee)
    kit.cylinder("Hoof", 0.075, 0.08, (0, -lower + 0.04, -0.01), hoof, top_radius=0.06, sides=8, parent=knee)

tail = kit.empty("Tail", (0, 1.5, 0.98))
kit.turn(kit.cylinder("Dock", 0.06, 0.2, (0, -0.02, 0.02), coat_dark, top_radius=0.07, sides=6, parent=tail), x=0.6)
kit.turn(kit.cylinder("Switch", 0.11, 0.8, (0, -0.42, 0.14), mane, top_radius=0.05, sides=7, parent=tail), x=0.2)

kit.finish(subject_height=3.0, faces="-z")
