"""A wyvern: a lean two-legged dragon of the Goathorns, scaled rust and umber, with leathery wings, a horned
head on a long neck and a barbed sting at the end of its tail. Faces -z, as the game's bodies do, at life size
(look.scale 1.0). The game lifts it into the air whole, as it does the griffon.

It walks as a bat does, on its hind legs and the knuckles of its folded wings: the front "legs" are the wing
wrists, so the rig's four legs still have four feet on the ground.

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   each leg's top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           the lower jaw opens"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
scale = kit.mat("Scale", kit.hexcol("7a3a26"), 0.7)
scale_dark = kit.mat("ScaleDark", kit.hexcol("4a2a1e"), 0.75)
belly = kit.mat("Belly", kit.hexcol("b08a5a"), 0.8)
membrane = kit.mat("Membrane", kit.hexcol("8a4a30"), 0.85)
horn = kit.mat("Horn", kit.hexcol("d8c8a0"), 0.5)
claw = kit.mat("Claw", kit.hexcol("2a2420"), 0.5)
eye = kit.mat("Eye", kit.hexcol("e8c040"), 0.4, glow=2.0)

# A deep chest and a body that tapers back into the tail.
kit.ball("Chest", (0.42, 0.46, 0.52), (0, 1.3, -0.35), scale, segments=16, rings=10)
kit.ball("Belly", (0.34, 0.3, 0.5), (0, 1.12, -0.3), belly, segments=14, rings=8)
kit.ball("Body", (0.36, 0.4, 0.7), (0, 1.22, 0.3), scale, segments=16, rings=10)
for i in range(6):  # a ridge of spines down the back
    kit.turn(kit.cylinder(f"Spine{i}", 0.06, 0.24, (0, 1.68 - 0.04 * i, -0.5 + 0.22 * i), scale_dark, top_radius=0.0, sides=4, bevel=0.0), x=-0.5)

# The long neck curving up and forward, and the wedge of a head with swept-back horns.
kit.turn(kit.cylinder("Neck", 0.2, 0.8, (0, 1.72, -0.82), scale, top_radius=0.13, sides=10), x=-0.75)
kit.turn(kit.cylinder("Neck2", 0.14, 0.45, (0, 2.08, -1.12), scale, top_radius=0.12, sides=9), x=-0.35)
kit.turn(kit.cylinder("Skull", 0.15, 0.42, (0, 2.26, -1.36), scale, top_radius=0.09, axis="z", sides=8), x=0.15)
kit.turn(kit.cylinder("Snout", 0.09, 0.3, (0, 2.22, -1.66), scale_dark, top_radius=0.05, axis="z", sides=7), x=0.2)
for x in (-0.09, 0.09):
    kit.box("Eye", (0.04, 0.035, 0.06), (x * 1.1, 2.33, -1.42), eye, bevel=0.0)
    kit.turn(kit.cylinder("Horn", 0.04, 0.4, (x, 2.42, -1.18), horn, top_radius=0.0, sides=5, bevel=0.0), x=1.2, z=-x * 2.5)
jaw = kit.empty("Jaw", (0, 2.14, -1.3))
kit.turn(kit.cylinder("LowJaw", 0.07, 0.38, (0, -0.02, -0.2), scale_dark, top_radius=0.04, axis="z", sides=7, parent=jaw), x=0.12)
for t in (-0.04, 0.04):
    kit.turn(kit.cylinder("Fang", 0.012, 0.06, (t, 0.02, -0.34), horn, top_radius=0.0, sides=4, bevel=0.0, parent=jaw), x=3.1)

# Wings from the shoulders, raised and spread: an arm, three long fingers fanning back, and leather between.
for side, tag in ((-1, "L"), (1, "R")):
    wing = kit.empty("Wing" + tag, (side * 0.34, 1.62, -0.45))
    kit.turn(wing, z=side * 0.5, y=side * -0.2)
    kit.cylinder("Arm", 0.07, 1.3, (side * 0.65, 0, 0), scale_dark, axis="x", top_radius=0.05, sides=7, parent=wing)
    for i, (spread, length) in enumerate(((0.25, 1.7), (0.7, 1.5), (1.15, 1.2))):
        finger = kit.empty(f"Finger{i}", (side * 1.3, 0, 0), parent=wing)
        kit.turn(finger, y=side * -spread)
        kit.cylinder("Bone", 0.035, length, (side * length / 2, 0, 0), scale_dark, axis="x", top_radius=0.012, sides=5, bevel=0.0, parent=finger)
        kit.box("Leather", (length, 0.025, 0.55), (side * length / 2, -0.01, 0.28), membrane, bevel=0.0, parent=finger)
    kit.box("Inner", (1.3, 0.025, 0.9), (side * 0.65, -0.01, 0.42), membrane, bevel=0.0, parent=wing)

# Legs: strong hind legs with taloned feet, and in front the knuckles of the folded wings, a hooked claw on each.
L = 1.0
for name, x, z, hind in (("LF", -0.34, -0.55, False), ("LB", -0.26, 0.45, True),
                         ("RF", 0.34, -0.55, False), ("RB", 0.26, 0.45, True)):
    upper = L * (0.55 if hind else 0.5)
    lower = L * (0.45 if hind else 0.5)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Thigh", 0.08 if hind else 0.05, upper, (0, -upper / 2, 0), scale, top_radius=0.17 if hind else 0.07, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (0.07, 0.07, 0.07), (0, 0, 0), scale_dark, segments=8, rings=4, parent=knee)
    kit.cylinder("Shin", 0.05 if hind else 0.035, lower, (0, -lower / 2, 0), scale_dark, top_radius=0.07 if hind else 0.045, sides=7, parent=knee)
    toes = (-0.07, 0.0, 0.07) if hind else (0.0,)
    for t in toes:
        kit.turn(kit.cylinder("Toe", 0.025, 0.18, (t, -lower + 0.02, -0.08), scale_dark, top_radius=0.015, sides=4, bevel=0.0, parent=knee), x=-1.45)
        kit.turn(kit.cylinder("Talon", 0.018, 0.09, (t, -lower + 0.0, -0.19), claw, top_radius=0.0, sides=4, bevel=0.0, parent=knee), x=-2.2)

# The tail: long, held out behind and curling up, and the barbed sting at its end.
tail = kit.empty("Tail", (0, 1.2, 0.92))
kit.turn(kit.cylinder("Tail1", 0.17, 0.9, (0, -0.05, 0.42), scale, top_radius=0.1, axis="z", sides=8, parent=tail), x=0.1)
kit.turn(kit.cylinder("Tail2", 0.1, 0.8, (0, 0.05, 1.2), scale, top_radius=0.06, axis="z", sides=7, parent=tail), x=-0.25)
kit.turn(kit.cylinder("Tail3", 0.06, 0.6, (0, 0.32, 1.72), scale_dark, top_radius=0.04, axis="z", sides=6, parent=tail), x=-0.75)
kit.turn(kit.cylinder("Sting", 0.08, 0.32, (0, 0.6, 1.95), horn, top_radius=0.0, sides=5, bevel=0.0, parent=tail), x=-0.4)
for s in (-1, 1):
    kit.turn(kit.cylinder("Barb", 0.03, 0.14, (s * 0.06, 0.52, 1.92), horn, top_radius=0.0, sides=4, bevel=0.0, parent=tail), z=s * 1.2)

kit.finish(subject_height=2.5, faces="-z")
