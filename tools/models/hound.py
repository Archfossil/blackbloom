"""The Hound Below: a black hound the size of a cart, of roots and smoke. Faces -z, as the game's bodies do.
Built at the size CreatureRig builds it (look.scale 1.0), so it drops in for the code-built one.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           drops open to bite
The smoke off its back is left to the game: it's see-through and drifts."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
hide = kit.mat("Hide", kit.hexcol("161417"), 0.95)
hide2 = kit.mat("HideDusk", kit.hexcol("1f1a1c"), 0.95)
root = kit.mat("Root", kit.hexcol("3a2a1c"), 0.85)
bark = kit.mat("Bark", kit.hexcol("2a2018"), 0.9)
eye = kit.mat("Eye", kit.hexcol("d9472b"), 0.5, glow=6.0)
fang = kit.mat("Fang", kit.hexcol("8f8570"), 0.6)

# The body: a deep chest, a tucked waist, haunches, and a hump of muscle over the shoulders.
kit.ball("Chest", (0.55, 0.6, 0.62), (0, 1.32, -0.45), hide, segments=12, rings=8)
kit.ball("Hump", (0.5, 0.42, 0.5), (0, 1.62, -0.5), hide2, segments=10, rings=6)
kit.ball("Waist", (0.4, 0.42, 0.6), (0, 1.3, 0.25), hide, segments=10, rings=6)
kit.ball("Haunch", (0.5, 0.52, 0.5), (0, 1.32, 0.68), hide2, segments=10, rings=6)
# The neck reaching forward and down, and the long head.
kit.turn(kit.cylinder("Neck", 0.3, 0.6, (0, 1.6, -0.95), hide, top_radius=0.24, sides=9), x=-0.9)
kit.ball("Skull", (0.3, 0.27, 0.36), (0, 1.78, -1.2), hide2, segments=10, rings=6)
kit.turn(kit.cylinder("Muzzle", 0.2, 0.5, (0, 1.68, -1.52), hide, top_radius=0.12, axis="z", sides=8), x=0.12)
kit.ball("Nose", (0.09, 0.07, 0.07), (0, 1.7, -1.78), bark, segments=8, rings=4)
for x in (-0.13, 0.13):
    kit.box("Eye", (0.07, 0.03, 0.03), (x, 1.86, -1.43), eye, bevel=0.0)
    kit.box("Brow", (0.12, 0.05, 0.1), (x, 1.9, -1.38), hide, bevel=0.01)
    kit.turn(kit.cylinder("Ear", 0.09, 0.42, (x * 1.5, 2.05, -1.05), hide2, top_radius=0.0, sides=4), x=0.75, z=-x * 2.2)
    for i in range(3):  # fangs over the lip
        kit.turn(kit.cylinder("Fang", 0.022, 0.12, (x * (0.4 + 0.25 * i), 1.56, -1.55 - 0.08 * i), fang, top_radius=0.0,
                              sides=4, bevel=0.0), x=3.14)
# The jaw, hinged under the skull.
jaw = kit.empty("Jaw", (0, 1.6, -1.25))
kit.turn(kit.cylinder("Jawbone", 0.15, 0.48, (0, -0.06, -0.24), root, top_radius=0.08, axis="z", sides=7, parent=jaw), x=0.08)
for x in (-0.07, 0.07):
    kit.cylinder("LowFang", 0.02, 0.1, (x, 0.0, -0.4), fang, top_radius=0.0, sides=4, bevel=0.0, parent=jaw)
# Roots: ridges of black wood along the spine and ribs, and thorns along the back.
for i in range(7):
    z = -0.75 + 0.27 * i
    kit.turn(kit.cylinder(f"Thorn{i}", 0.07, 0.4 - 0.03 * abs(i - 2), (0, 1.86 - 0.05 * abs(i - 2), z), bark,
                          top_radius=0.0, sides=4, bevel=0.0), x=0.55)
for side in (-1, 1):
    for i in range(4):
        kit.turn(kit.cylinder(f"Rib{side}{i}", 0.045, 0.75, (side * (0.52 - 0.04 * i), 1.3 - 0.04 * i, -0.5 + 0.28 * i), root,
                              top_radius=0.02, sides=5, bevel=0.0), z=side * 0.3, x=0.35)

# Legs: a thigh from the hip and a shin with a broad paw from the knee, straight down. The game bends them.
L = 1.05
for name, x, z, hind in (("LF", -0.41, -0.55, False), ("LB", -0.41, 0.65, True),
                         ("RF", 0.41, -0.55, False), ("RB", 0.41, 0.65, True)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.15, upper, (0, -upper / 2, 0), hide, top_radius=0.24 if hind else 0.2, sides=8, parent=hip)
    kit.turn(kit.cylinder("Twist", 0.035, upper * 1.1, (0.08 * (1 if x > 0 else -1), -upper / 2, -0.05), root,
                          top_radius=0.02, sides=5, bevel=0.0, parent=hip), z=0.3, x=0.2)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.13, 0.13, 0.13), (0, 0, 0), hide2, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.09, lower, (0, -lower / 2, 0), hide, top_radius=0.13, sides=7, parent=knee)
    kit.box("Paw", (0.26, 0.1, 0.34), (0, -lower + 0.05, -0.07), bark, bevel=0.025, parent=knee)
    for t in (-0.08, 0.0, 0.08):
        kit.turn(kit.cylinder("Claw", 0.025, 0.11, (t, -lower + 0.04, -0.27), fang, top_radius=0.0, sides=4,
                              bevel=0.0, parent=knee), x=-1.5)

tail = kit.empty("Tail", (0, 1.45, 1.0))
kit.turn(kit.cylinder("TailRoot", 0.12, 1.1, (0, 0.18, 0.5), root, top_radius=0.03, axis="z", sides=6, parent=tail), x=0.35)
kit.turn(kit.cylinder("TailThorn", 0.05, 0.25, (0, 0.33, 0.75), bark, top_radius=0.0, sides=4, bevel=0.0, parent=tail), x=0.9)

kit.finish(subject_height=2.4, faces="-z")
