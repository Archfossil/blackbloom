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

# An eagle's breast in front, a lion's body behind.
kit.ball("Breast", (0.4, 0.48, 0.44), (0, 1.22, -0.45), white, segments=12, rings=8)
kit.ball("Body", (0.36, 0.38, 0.62), (0, 1.14, 0.1), feather, segments=12, rings=8)
kit.ball("Hindquarters", (0.34, 0.36, 0.36), (0, 1.1, 0.6), coat, segments=10, rings=6)
# The head: white feathers, a hooked golden beak.
kit.turn(kit.cylinder("Neck", 0.22, 0.45, (0, 1.6, -0.72), white, top_radius=0.17, sides=9), x=-0.6)
kit.ball("Head", (0.2, 0.2, 0.24), (0, 1.86, -0.92), white, segments=10, rings=6)
kit.turn(kit.cylinder("Beak", 0.09, 0.3, (0, 1.82, -1.18), beak, top_radius=0.02, axis="z", sides=6), x=0.35)
for x in (-0.11, 0.11):
    kit.box("Eye", (0.04, 0.03, 0.04), (x, 1.92, -1.02), eye, bevel=0.0)
    kit.box("Brow", (0.08, 0.03, 0.08), (x, 1.96, -1.0), feather_dark, bevel=0.01)
    kit.turn(kit.cylinder("Tuft", 0.04, 0.2, (x * 0.8, 2.04, -0.84), white, top_radius=0.0, sides=4), x=0.9)
jaw = kit.empty("Jaw", (0, 1.76, -1.06))
kit.turn(kit.cylinder("LowBeak", 0.05, 0.18, (0, -0.02, -0.08), beak, top_radius=0.01, axis="z", sides=6, parent=jaw), x=0.1)
# Wings: three ranks of feathers each side, from the shoulders back along the flanks, lifted a little.
for side in (-1, 1):
    for i in range(3):
        kit.turn(kit.box(f"Wing{i}", (0.06, 0.42 - 0.08 * i, 1.15 - 0.2 * i), (side * (0.4 + 0.04 * i), 1.5 - 0.1 * i, 0.15 + 0.1 * i),
                         feather_dark if i == 2 else feather, bevel=0.01), z=side * (0.35 + 0.15 * i), x=-0.12)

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
kit.turn(kit.cylinder("TailRope", 0.035, 0.8, (0, -0.2, 0.3), coat, top_radius=0.025, axis="z", sides=6, parent=tail), x=0.5)
kit.ball("Tuft", (0.07, 0.07, 0.1), (0, -0.42, 0.66), feather_dark, segments=6, rings=4, parent=tail)

kit.finish(subject_height=2.2, faces="-z")
