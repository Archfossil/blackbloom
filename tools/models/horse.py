"""A saddled horse for the road (Mounts): the Riding Horse and the Warhorse share it. Faces -z, as the game's
bodies do, at life size (look.scale 1.0). The game recolours Coat and Mane per horse.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
The rider sits on the saddle, about 1.7 m up."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
coat = kit.mat("Coat", kit.hexcol("6b4a30"), 0.8)
coat_dark = kit.mat("CoatDark", kit.hexcol("5a3e28"), 0.85)
mane = kit.mat("Mane", kit.hexcol("2a1e18"), 0.95)
hoof = kit.mat("Hoof", kit.hexcol("2a2420"), 0.6)
leather = kit.mat("Leather", kit.hexcol("4a2e1a"), 0.7)
blanket = kit.mat("Blanket", kit.hexcol("7a2a22"), 0.9)
iron = kit.mat("Iron", kit.hexcol("8a8a86"), 0.4, metal=0.8)
eye = kit.mat("Eye", kit.hexcol("15100c"), 0.3)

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
# The mane along the top of the neck, a forelock, and the bridle.
kit.turn(kit.box("Mane", (0.07, 0.14, 0.85), (0, 1.88, -0.78), mane, bevel=0.02), x=0.93)
kit.box("Forelock", (0.08, 0.12, 0.06), (0, 2.14, -1.25), mane, bevel=0.01)
kit.turn(kit.box("Noseband", (0.24, 0.04, 0.24), (0, 1.84, -1.48), leather, bevel=0.005), x=0.55)
kit.turn(kit.box("Cheekpiece", (0.26, 0.32, 0.03), (0, 1.98, -1.32), leather, bevel=0.005), x=0.3)
for x in (-0.13, 0.13):
    kit.turn(kit.cylinder("Rein", 0.012, 0.75, (x, 1.75, -1.05), leather, sides=4, bevel=0.0), x=1.1)

# The saddle on a blanket, its girth, and the stirrups hanging either side.
kit.box("Blanket", (0.66, 0.04, 0.72), (0, 1.62, -0.14), blanket, bevel=0.01)
kit.box("Saddle", (0.5, 0.1, 0.56), (0, 1.67, -0.14), leather, bevel=0.03)
kit.box("Pommel", (0.3, 0.12, 0.1), (0, 1.76, -0.4), leather, bevel=0.03)
kit.box("Cantle", (0.36, 0.14, 0.08), (0, 1.77, 0.12), leather, bevel=0.03)
kit.turn(kit.cylinder("Girth", 0.39, 0.08, (0, 1.25, -0.25), leather, axis="z", sides=14, bevel=0.0), x=0.0)
for x in (-0.37, 0.37):
    kit.cylinder("Leather", 0.015, 0.5, (x, 1.42, -0.18), leather, sides=4, bevel=0.0)
    kit.box("Stirrup", (0.1, 0.06, 0.12), (x, 1.15, -0.18), iron, bevel=0.01)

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

kit.finish(subject_height=2.3, faces="-z")
