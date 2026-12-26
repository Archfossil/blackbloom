"""A unicorn: a slender white horse with a silver mane, cloven hooves and a long spiral horn. Faces -z, as the
game's bodies do, at life size (look.scale 1.0). CreatureRig's horse form recolours Coat and Mane.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
coat = kit.mat("Coat", kit.hexcol("eeeae2"), 0.7)
coat_dark = kit.mat("CoatDark", kit.hexcol("d8d4cc"), 0.75)
mane = kit.mat("Mane", kit.hexcol("c8c8d8"), 0.6, metal=0.2)
horn = kit.mat("Horn", kit.hexcol("f4e8c0"), 0.3, metal=0.4, glow=0.6)
hoof = kit.mat("Hoof", kit.hexcol("b8a878"), 0.4, metal=0.3)
eye = kit.mat("Eye", kit.hexcol("4a5a8a"), 0.3, glow=1.0)

kit.ball("Chest", (0.3, 0.38, 0.36), (0, 1.32, -0.52), coat, segments=12, rings=8)
kit.ball("Barrel", (0.33, 0.35, 0.8), (0, 1.28, 0.02), coat, segments=12, rings=8)
kit.ball("Rump", (0.33, 0.36, 0.38), (0, 1.34, 0.58), coat_dark, segments=12, rings=8)
kit.turn(kit.cylinder("Neck", 0.19, 0.9, (0, 1.78, -0.9), coat, top_radius=0.13, sides=10), x=-0.55)
kit.turn(kit.cylinder("Head", 0.13, 0.55, (0, 2.02, -1.32), coat, top_radius=0.08, axis="z", sides=9), x=2.65)
kit.ball("Jowl", (0.11, 0.13, 0.14), (0, 2.1, -1.18), coat_dark, segments=8, rings=5)
for x in (-0.1, 0.1):
    kit.box("Eye", (0.03, 0.045, 0.05), (x, 2.11, -1.28), eye, bevel=0.0)
    kit.turn(kit.cylinder("Ear", 0.04, 0.16, (x * 0.6, 2.27, -1.13), coat_dark, top_radius=0.0, sides=4), x=-0.2, z=-x * 1.5)
# The horn, rising forward from the brow in three twisted stages.
for i in range(3):
    kit.turn(kit.cylinder(f"Horn{i}", 0.045 - 0.013 * i, 0.22, (0, 2.28 + 0.18 * i, -1.33 - 0.09 * i), horn,
                          top_radius=0.032 - 0.012 * i if i < 2 else 0.0, sides=5, bevel=0.0), x=-0.45, y=0.5 * i)
kit.turn(kit.box("Mane", (0.06, 0.2, 0.9), (0, 1.92, -0.78), mane, bevel=0.03), x=0.8)
kit.box("Forelock", (0.07, 0.16, 0.06), (0, 2.2, -1.25), mane, bevel=0.01)
kit.ball("Beard", (0.04, 0.09, 0.04), (0, 1.8, -1.5), mane, segments=6, rings=4)

L = 1.12
for name, x, z, hind in (("LF", -0.18, -0.52, False), ("LB", -0.19, 0.6, True),
                         ("RF", 0.18, -0.52, False), ("RB", 0.19, 0.6, True)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.065, upper, (0, -upper / 2, 0), coat, top_radius=0.15 if hind else 0.11, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.06, 0.06, 0.06), (0, 0, 0), coat_dark, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.042, lower, (0, -lower / 2, 0), coat, top_radius=0.05, sides=7, parent=knee)
    kit.cylinder("Feather", 0.07, 0.14, (0, -lower + 0.12, 0), mane, top_radius=0.05, sides=7, parent=knee)
    for s in (-0.025, 0.025):  # cloven
        kit.cylinder("Hoof", 0.032, 0.07, (s, -lower + 0.035, -0.01), hoof, top_radius=0.026, sides=6, parent=knee)

tail = kit.empty("Tail", (0, 1.5, 0.92))
kit.turn(kit.cylinder("Dock", 0.05, 0.2, (0, -0.02, 0.02), coat_dark, top_radius=0.06, sides=6, parent=tail), x=0.6)
kit.turn(kit.cylinder("Switch", 0.1, 0.9, (0, -0.45, 0.16), mane, top_radius=0.03, sides=7, parent=tail), x=0.2)

kit.finish(subject_height=2.6, faces="-z")
