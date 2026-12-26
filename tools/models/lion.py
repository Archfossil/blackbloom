"""A lion of the open plains: tawny, long in the body, a heavy mane. Faces -z, as the game's bodies do,
at life size (look.scale 1.0).

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           drops open to bite"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
coat = kit.mat("Coat", kit.hexcol("b08a50"), 0.85)
coat_dark = kit.mat("CoatDark", kit.hexcol("9a7442"), 0.9)
mane = kit.mat("Mane", kit.hexcol("6a4a28"), 0.95)
pale = kit.mat("Pale", kit.hexcol("d8c8a0"), 0.9)
nose = kit.mat("Nose", kit.hexcol("2a1a14"), 0.5)
eye = kit.mat("Eye", kit.hexcol("e8c040"), 0.4, glow=2.0)
fang = kit.mat("Fang", kit.hexcol("e8e0c8"), 0.5)

# A long, low body: the chest, the belly, and narrow hips.
kit.ball("Chest", (0.34, 0.38, 0.42), (0, 0.98, -0.45), coat, segments=12, rings=8)
kit.ball("Belly", (0.3, 0.32, 0.62), (0, 0.92, 0.1), coat, segments=12, rings=8)
kit.ball("Hips", (0.3, 0.33, 0.34), (0, 0.98, 0.62), coat_dark, segments=10, rings=6)
kit.ball("Underside", (0.22, 0.12, 0.6), (0, 0.66, 0.05), pale, segments=8, rings=5)
# The mane, a great ruff round the neck and shoulders.
kit.ball("Ruff", (0.46, 0.5, 0.42), (0, 1.15, -0.72), mane, segments=12, rings=8)
kit.ball("RuffTop", (0.34, 0.26, 0.4), (0, 1.36, -0.6), mane, segments=10, rings=6)
# The head, broad and short-muzzled.
kit.ball("Skull", (0.24, 0.24, 0.26), (0, 1.22, -0.98), coat, segments=10, rings=6)
kit.ball("Muzzle", (0.15, 0.13, 0.16), (0, 1.12, -1.16), pale, segments=8, rings=5)
kit.ball("Nose", (0.07, 0.05, 0.05), (0, 1.17, -1.3), nose, segments=8, rings=4)
for x in (-0.1, 0.1):
    kit.box("Eye", (0.05, 0.025, 0.03), (x, 1.3, -1.17), eye, bevel=0.0)
    kit.ball("Ear", (0.06, 0.07, 0.04), (x * 1.5, 1.44, -0.9), coat_dark, segments=6, rings=4)
    kit.turn(kit.cylinder("Fang", 0.018, 0.08, (x * 0.45, 1.04, -1.24), fang, top_radius=0.0, sides=4, bevel=0.0), x=3.14)
jaw = kit.empty("Jaw", (0, 1.06, -1.05))
kit.ball("Chin", (0.12, 0.06, 0.14), (0, -0.02, -0.08), pale, segments=8, rings=4, parent=jaw)

# Legs: thick forelegs, longer hind legs, broad paws. The game bends them.
L = 0.82
for name, x, z, hind in (("LF", -0.2, -0.48, False), ("LB", -0.2, 0.62, True),
                         ("RF", 0.2, -0.48, False), ("RB", 0.2, 0.62, True)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.09, upper, (0, -upper / 2, 0), coat, top_radius=0.17 if hind else 0.14, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.08, 0.08, 0.08), (0, 0, 0), coat_dark, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.065, lower, (0, -lower / 2, 0), coat, top_radius=0.08, sides=7, parent=knee)
    kit.ball("Paw", (0.1, 0.06, 0.13), (0, -lower + 0.04, -0.04), coat_dark, segments=8, rings=4, parent=knee)

tail = kit.empty("Tail", (0, 1.05, 0.92))
kit.turn(kit.cylinder("TailRope", 0.035, 0.85, (0, -0.22, 0.32), coat, top_radius=0.025, axis="z", sides=6, parent=tail), x=0.55)
kit.ball("Tuft", (0.07, 0.07, 0.1), (0, -0.46, 0.7), mane, segments=6, rings=4, parent=tail)

kit.finish(subject_height=1.6, faces="-z")
