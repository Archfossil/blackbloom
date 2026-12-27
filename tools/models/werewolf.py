"""The Thing in the Wolfswood: a werewolf in its hybrid form, a wolf's head and mane on a man's hunched frame,
running on its long arms as much as on its wolf-bent legs. Faces -z, as the game's bodies do, at life size
(look.scale 1.0).

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   the arms (F) and legs (B) from the top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           drops open to bite"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
fur = kit.mat("Fur", kit.hexcol("8a7e70"), 0.95)
fur_dark = kit.mat("FurDark", kit.hexcol("5e544a"), 0.95)
belly = kit.mat("Belly", kit.hexcol("b0a490"), 0.95)
skin = kit.mat("Skin", kit.hexcol("4a3a32"), 0.8)
mouth = kit.mat("Mouth", kit.hexcol("6a2a28"), 0.7)
rag = kit.mat("Rag", kit.hexcol("4e4234"), 0.95)
eye = kit.mat("Eye", kit.hexcol("e8d040"), 0.4, glow=5.0)
fang = kit.mat("Fang", kit.hexcol("e0d8c0"), 0.5)

# A man's frame pitched forward: a deep chest, a narrow waist, haunches low behind.
kit.turn(kit.ball("Chest", (0.4, 0.5, 0.42), (0, 1.62, -0.32), fur, segments=14, rings=10), x=-0.6)
kit.turn(kit.ball("Breast", (0.3, 0.36, 0.2), (0, 1.5, -0.56), belly, segments=12, rings=8), x=-0.6)
kit.ball("Waist", (0.27, 0.3, 0.34), (0, 1.3, 0.14), fur, segments=12, rings=8)
kit.ball("Haunch", (0.32, 0.32, 0.3), (0, 1.16, 0.4), fur_dark, segments=12, rings=8)
kit.box("Breeches", (0.58, 0.26, 0.46), (0, 1.1, 0.36), rag, bevel=0.06)  # what's left of the man's clothes
kit.box("Tatter", (0.12, 0.3, 0.04), (0.2, 0.9, 0.12), rag, bevel=0.0)
# A shaggy mane round the neck and shoulders: what makes it a wolf, from any side.
for ring, (y, z, r, length) in enumerate(((1.98, -0.5, 0.36, 0.42), (1.84, -0.3, 0.42, 0.36), (1.7, -0.12, 0.36, 0.3))):
    for k in range(9):
        a = -1.25 + 2.5 * k / 8   # round the top and both sides
        import math
        x, up = math.sin(a) * r, math.cos(a) * r
        kit.turn(kit.cylinder(f"Mane{ring}_{k}", 0.09, length, (x, y + up * 0.55, z), fur_dark if (k + ring) % 2 else fur,
                              top_radius=0.0, sides=4, bevel=0.0), x=1.25, z=-a * 0.9)
# Bristles down the spine to the tail.
for i in range(4):
    kit.turn(kit.cylinder(f"Bristle{i}", 0.06, 0.24, (0, 1.6 - 0.1 * i, 0.06 + 0.13 * i), fur_dark, top_radius=0.0,
                          sides=4, bevel=0.0), x=1.2)

# The head: a wolf's, long in the muzzle, ears up, low and forward of the shoulders.
kit.turn(kit.cylinder("Neck", 0.22, 0.42, (0, 1.9, -0.7), fur, top_radius=0.18, sides=8), x=-1.1)
kit.ball("Skull", (0.23, 0.22, 0.26), (0, 1.98, -0.92), fur, segments=12, rings=8)
for x in (-0.16, 0.16):  # cheek ruffs
    kit.turn(kit.cylinder("Cheek", 0.08, 0.22, (x, 1.88, -0.9), fur_dark, top_radius=0.0, sides=4, bevel=0.0), z=-x * 9.0, x=0.6)
kit.box("Muzzle", (0.2, 0.16, 0.44), (0, 1.94, -1.22), fur, bevel=0.05)
kit.box("Snout", (0.14, 0.1, 0.12), (0, 1.97, -1.46), fur_dark, bevel=0.03)
kit.ball("Nose", (0.06, 0.045, 0.05), (0, 2.0, -1.52), skin, segments=6, rings=4)
kit.box("Gums", (0.18, 0.04, 0.38), (0, 1.86, -1.22), mouth, bevel=0.01)
for x in (-0.1, 0.1):
    kit.box("Eye", (0.06, 0.03, 0.03), (x, 2.06, -1.08), eye, bevel=0.0)
    kit.box("Brow", (0.1, 0.04, 0.08), (x, 2.1, -1.06), fur_dark, bevel=0.01)
    kit.turn(kit.cylinder("Ear", 0.08, 0.36, (x * 1.15, 2.26, -0.86), fur_dark, top_radius=0.0, sides=4), x=0.25, z=-x * 2.2)
    for i in range(3):  # upper fangs along the gum line
        kit.turn(kit.cylinder("Fang", 0.02, 0.12 if i == 0 else 0.07, (x * 0.85, 1.81, -1.36 + 0.12 * i), fang, top_radius=0.0,
                              sides=4, bevel=0.0), x=3.14)
jaw = kit.empty("Jaw", (0, 1.82, -1.0))
kit.box("Jawbone", (0.16, 0.08, 0.4), (0, -0.04, -0.2), fur, bevel=0.02, parent=jaw)
for x in (-0.06, 0.06):
    kit.cylinder("LowFang", 0.018, 0.09, (x, 0.03, -0.34), fang, top_radius=0.0, sides=4, bevel=0.0, parent=jaw)

# Arms in front: long and clawed, shaggy at the elbow. The game swings them as legs.
for name, x in (("LF", -0.44), ("RF", 0.44)):
    L = 1.6
    upper, lower = L * 0.5, L * 0.5
    hip = kit.empty("Hip" + name, (x, L, -0.5))
    kit.cylinder("Upper", 0.1, upper, (0, -upper / 2, 0), fur, top_radius=0.15, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Elbow", (0.1, 0.1, 0.1), (0, 0, 0), fur_dark, segments=8, rings=4, parent=knee)
    kit.turn(kit.cylinder("ElbowTuft", 0.07, 0.2, (0, -0.02, 0.1), fur_dark, top_radius=0.0, sides=4, bevel=0.0, parent=knee), x=2.0)
    kit.cylinder("Forearm", 0.07, lower, (0, -lower / 2, 0), fur, top_radius=0.09, sides=7, parent=knee)
    kit.box("Hand", (0.2, 0.07, 0.26), (0, -lower + 0.035, -0.06), skin, bevel=0.02, parent=knee)
    for t in (-0.07, -0.023, 0.023, 0.07):
        kit.turn(kit.cylinder("Claw", 0.02, 0.15, (t, -lower + 0.03, -0.22), fang, top_radius=0.0, sides=4,
                              bevel=0.0, parent=knee), x=-1.5)

# Legs behind, bent like a wolf's: a thigh forward, a long shin back down to the hock, then up on its toes.
for name, x in (("LB", -0.28), ("RB", 0.28)):
    L = 1.1
    upper, lower = L * 0.45, L * 0.55
    hip = kit.empty("Hip" + name, (x, L, 0.42))
    kit.turn(kit.cylinder("Thigh", 0.1, upper * 1.05, (0, -upper / 2, -0.08), fur_dark, top_radius=0.17, sides=8, parent=hip), x=0.3)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.turn(kit.cylinder("Shin", 0.065, lower * 0.62, (0, -lower * 0.3, 0.1), fur, top_radius=0.09, sides=7, parent=knee), x=-0.35)
    kit.ball("Hock", (0.07, 0.07, 0.07), (0, -lower * 0.6, 0.2), fur_dark, segments=6, rings=4, parent=knee)
    kit.turn(kit.cylinder("Pastern", 0.045, lower * 0.45, (0, -lower * 0.8, 0.1), skin, top_radius=0.06, sides=6, parent=knee), x=0.45)
    kit.box("Foot", (0.16, 0.06, 0.24), (0, -lower + 0.03, -0.02), skin, bevel=0.02, parent=knee)
    for t in (-0.05, 0.0, 0.05):
        kit.turn(kit.cylinder("Claw", 0.016, 0.1, (t, -lower + 0.025, -0.17), fang, top_radius=0.0, sides=4,
                              bevel=0.0, parent=knee), x=-1.5)

# A heavy brush of a tail, carried low.
tail = kit.empty("Tail", (0, 1.24, 0.62))
kit.turn(kit.ball("TailFur", (0.13, 0.13, 0.42), (0, -0.18, 0.36), fur_dark, segments=8, rings=6, parent=tail), x=0.5)
kit.turn(kit.cylinder("TailTip", 0.09, 0.22, (0, -0.4, 0.74), fur, top_radius=0.0, axis="z", sides=6, parent=tail), x=0.5)

kit.finish(subject_height=2.4, faces="-z")
