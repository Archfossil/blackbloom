"""A pegasus: a white horse with great feathered wings, met wild at a Goathorns aerie and ridden as a mount
(Mounts). Faces -z, as the game's bodies do, at life size (look.scale 1.0). The game recolours Coat and Mane.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
The rider sits bareback, about 1.7 m up."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
coat = kit.mat("Coat", kit.hexcol("eeeae4"), 0.8)
coat_dark = kit.mat("CoatDark", kit.hexcol("d8d2c8"), 0.85)
mane = kit.mat("Mane", kit.hexcol("c8c4bc"), 0.95)
hoof = kit.mat("Hoof", kit.hexcol("8a8070"), 0.6)
feather = kit.mat("Feather", kit.hexcol("f4f2ee"), 0.9)
feather_tip = kit.mat("FeatherTip", kit.hexcol("c8ccd8"), 0.9)
eye = kit.mat("Eye", kit.hexcol("2a3a5a"), 0.3)

# The body: a deep chest, the barrel, and the rounded hindquarters.
kit.ball("Chest", (0.34, 0.42, 0.4), (0, 1.3, -0.55), coat, segments=12, rings=8)
kit.ball("Barrel", (0.38, 0.4, 0.86), (0, 1.26, 0.02), coat, segments=12, rings=8)
kit.ball("Rump", (0.37, 0.4, 0.42), (0, 1.33, 0.6), coat_dark, segments=12, rings=8)
kit.ball("Withers", (0.22, 0.2, 0.3), (0, 1.52, -0.5), coat, segments=10, rings=6)
# The neck rising forward, and the long head angled down.
kit.turn(kit.cylinder("Neck", 0.22, 0.85, (0, 1.75, -0.92), coat, top_radius=0.15, sides=10), x=-0.65)
kit.turn(kit.cylinder("Head", 0.15, 0.6, (0, 1.95, -1.35), coat, top_radius=0.09, axis="z", sides=9), x=2.59)  # the muzzle forward and down
kit.ball("Jowl", (0.13, 0.15, 0.16), (0, 2.02, -1.2), coat_dark, segments=8, rings=5)
kit.ball("Muzzle", (0.1, 0.09, 0.1), (0, 1.76, -1.58), coat_dark, segments=8, rings=5)
for x in (-0.12, 0.12):
    kit.box("Eye", (0.03, 0.05, 0.06), (x, 2.04, -1.3), eye, bevel=0.0)
    kit.turn(kit.cylinder("Ear", 0.045, 0.18, (x * 0.6, 2.2, -1.15), coat_dark, top_radius=0.0, sides=4), x=-0.2, z=-x * 1.5)
# A long pale mane and forelock: no bridle, no saddle. It carries a rider bareback, by its own choice.
kit.turn(kit.box("Mane", (0.08, 0.18, 0.9), (0, 1.88, -0.78), mane, bevel=0.02), x=0.93)
kit.box("Forelock", (0.09, 0.14, 0.07), (0, 2.14, -1.25), mane, bevel=0.01)

# Wings from the withers, raised and half open, a fan of long white flight feathers off each.
for side, tag in ((-1, "L"), (1, "R")):
    wing = kit.empty("Wing" + tag, (side * 0.3, 1.6, -0.45))
    kit.turn(wing, z=side * 0.6, y=side * -0.2)
    kit.cylinder("Arm", 0.07, 1.3, (side * 0.65, 0, 0), feather, axis="x", top_radius=0.045, sides=7, parent=wing)
    kit.box("Coverts", (1.3, 0.06, 0.4), (side * 0.65, -0.01, 0.19), feather, parent=wing)
    for i in range(7):
        t = (i + 0.5) / 7
        length = 0.55 + 0.7 * t
        f = kit.box(f"Primary{i}", (0.24, 0.03, length), (side * (0.1 + 1.2 * t), -0.03, 0.28 + length / 2),
                    feather, bevel=0.01, parent=wing)
        kit.turn(f, y=side * (-0.05 - 0.4 * t))
        kit.box(f"Tip{i}", (0.24, 0.028, 0.12), (side * (0.1 + 1.2 * t), -0.035, 0.28 + length - 0.04), feather_tip,
                bevel=0.0, parent=wing).rotation_euler = f.rotation_euler

# Legs: a thigh from the hip and a shin and hoof from the knee, straight down. The game bends them.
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

kit.finish(subject_height=2.6, faces="-z")
