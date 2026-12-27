"""A griffon: an eagle's head, breast and taloned forelegs, a lion's hindquarters, and wings held half open.
Faces -z, as the game's bodies do, at life size (look.scale 1.0). The game lifts it into the air whole.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           the lower beak opens"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
feather = kit.mat("Feather", kit.hexcol("8a6a40"), 0.9)
feather_dark = kit.mat("FeatherDark", kit.hexcol("5a4228"), 0.9)
white = kit.mat("White", kit.hexcol("e8e0d0"), 0.85)
coat = kit.mat("Coat", kit.hexcol("b08a50"), 0.85)
beak = kit.mat("Beak", kit.hexcol("e0b040"), 0.5)
talon = kit.mat("Talon", kit.hexcol("d8b040"), 0.6)
claw = kit.mat("Claw", kit.hexcol("2a2420"), 0.5)
eye = kit.mat("Eye", kit.hexcol("e8a030"), 0.4, glow=2.0)

# An eagle's breast in front, a lion's body behind, joined smoothly.
kit.ball("Breast", (0.4, 0.5, 0.46), (0, 1.24, -0.42), white, segments=16, rings=10)
kit.ball("Body", (0.36, 0.4, 0.66), (0, 1.16, 0.1), feather, segments=16, rings=10)
kit.ball("Hindquarters", (0.36, 0.38, 0.38), (0, 1.1, 0.58), coat, segments=14, rings=8)
for i in range(4):  # the line where feathers give way to fur
    kit.turn(kit.cylinder(f"Ruff{i}", 0.09, 0.26, ((i - 1.5) * 0.18, 1.32, 0.34), feather, top_radius=0.0, sides=4, bevel=0.0), x=1.9)
# The head: white feathers, a hooked golden beak, a crest swept back.
kit.turn(kit.cylinder("Neck", 0.24, 0.5, (0, 1.62, -0.7), white, top_radius=0.17, sides=10), x=-0.55)
kit.ball("Head", (0.21, 0.22, 0.27), (0, 1.9, -0.92), white, segments=12, rings=8)
kit.turn(kit.cylinder("Beak", 0.1, 0.32, (0, 1.86, -1.2), beak, top_radius=0.025, axis="z", sides=6), x=0.3)
kit.turn(kit.cylinder("Hook", 0.04, 0.12, (0, 1.78, -1.36), beak, top_radius=0.0, sides=5, bevel=0.0), x=2.6)
for x in (-0.12, 0.12):
    kit.box("Eye", (0.05, 0.035, 0.045), (x, 1.95, -1.03), eye, bevel=0.0)
    kit.box("Brow", (0.09, 0.035, 0.1), (x, 2.0, -1.01), feather_dark, bevel=0.01)
for i, x in enumerate((-0.08, 0.0, 0.08)):
    kit.turn(kit.cylinder(f"Crest{i}", 0.05, 0.34, (x, 2.06, -0.74), white, top_radius=0.0, sides=4), x=1.15)
jaw = kit.empty("Jaw", (0, 1.8, -1.08))
kit.turn(kit.cylinder("LowBeak", 0.06, 0.2, (0, -0.02, -0.09), beak, top_radius=0.01, axis="z", sides=6, parent=jaw), x=0.1)

# Wings, half open and raised: an arm out from each shoulder, and a fan of long flight feathers off its back
# edge, longest at the tip. Big enough to read from the side and from below while it circles.
for side, tag in ((-1, "L"), (1, "R")):
    wing = kit.empty("Wing" + tag, (side * 0.32, 1.6, -0.25))
    kit.turn(wing, z=side * 0.55, y=side * -0.25)   # up and out, swept a little back
    kit.cylinder("Arm", 0.08, 1.4, (side * 0.7, 0, 0), feather, axis="x", top_radius=0.05, sides=7, parent=wing)
    kit.box("Coverts", (1.4, 0.07, 0.42), (side * 0.7, -0.01, 0.2), feather, parent=wing)
    for i in range(7):
        t = (i + 0.5) / 7
        length = 0.6 + 0.75 * t
        f = kit.box(f"Primary{i}", (0.26, 0.035, length), (side * (0.12 + 1.3 * t), -0.03, 0.3 + length / 2),
                    feather_dark if i >= 4 else feather, bevel=0.01, parent=wing)
        kit.turn(f, y=side * (-0.05 - 0.4 * t))   # splayed, the outer ones fanning out
        kit.box(f"Tip{i}", (0.26, 0.03, 0.12), (side * (0.12 + 1.3 * t), -0.035, 0.3 + length - 0.04), white if i < 2 else feather_dark,
                bevel=0.0, parent=wing).rotation_euler = f.rotation_euler

# Taloned eagle legs in front, a lion's legs behind.
L = 0.95
for name, x, z, hind in (("LF", -0.22, -0.45, False), ("LB", -0.22, 0.6, True),
                         ("RF", 0.22, -0.45, False), ("RB", 0.22, 0.6, True)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.09, upper, (0, -upper / 2, 0), coat if hind else feather, top_radius=0.17 if hind else 0.14, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.07, 0.07, 0.07), (0, 0, 0), coat if hind else talon, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.05, lower, (0, -lower / 2, 0), coat if hind else talon, top_radius=0.065, sides=7, parent=knee)
    if hind:
        kit.ball("Paw", (0.1, 0.06, 0.12), (0, -lower + 0.04, -0.04), coat, segments=8, rings=4, parent=knee)
    else:
        for t in (-0.06, 0.0, 0.06):
            kit.turn(kit.cylinder("Toe", 0.02, 0.16, (t, -lower + 0.02, -0.08), talon, top_radius=0.015, sides=4, bevel=0.0, parent=knee), x=-1.45)
            kit.turn(kit.cylinder("Talon", 0.016, 0.07, (t, -lower + 0.0, -0.17), claw, top_radius=0.0, sides=4, bevel=0.0, parent=knee), x=-2.2)

tail = kit.empty("Tail", (0, 1.12, 0.9))
kit.turn(kit.cylinder("TailRope", 0.04, 0.85, (0, -0.2, 0.32), coat, top_radius=0.028, axis="z", sides=6, parent=tail), x=0.5)
kit.ball("Tuft", (0.09, 0.09, 0.14), (0, -0.44, 0.7), feather_dark, segments=8, rings=5, parent=tail)

kit.finish(subject_height=2.6, faces="-z")
