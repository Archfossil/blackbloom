"""The dungeon chest: a planked box bound in iron, an arched lid on a hinge, a brass lock.
The same size as Chest's code-built one (0.9 x 0.44 x 0.55 body), front towards +z.
The lid hangs from the node "Hinge", at the back top edge, so turning it about x opens it."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
wood = kit.mat("Wood", kit.hexcol("4a3321"), 0.9)
wood_dark = kit.mat("WoodDark", kit.hexcol("3a2818"), 0.92)
iron = kit.mat("Iron", kit.hexcol("2e2c2a"), 0.55, 0.7)
brass = kit.mat("Brass", kit.hexcol("a07e38"), 0.4, 0.85)

W, H, D = 0.9, 0.44, 0.55
gap = 0.008
# Front and back: four horizontal planks each, a hair apart, alternating shades.
planks = 4
ph = (H - 0.04) / planks
for side, z in (("Front", D / 2 - 0.02), ("Back", -D / 2 + 0.02)):
    for i in range(planks):
        kit.box(f"{side}Plank{i}", (W - 0.04, ph - gap, 0.04), (0, 0.04 + ph * (i + 0.5), z),
                wood if i % 2 == 0 else wood_dark, bevel=0.008)
# Ends: vertical boards.
for x in (-W / 2 + 0.02, W / 2 - 0.02):
    for i, dz in enumerate((-0.14, 0.0, 0.14)):
        kit.box(f"End{x:+.0f}{i}", (0.04, H - 0.04, 0.14 - gap), (x, 0.04 + (H - 0.04) / 2, dz),
                wood_dark if i == 1 else wood, bevel=0.008)
kit.box("Bottom", (W, 0.04, D), (0, 0.02, 0), wood_dark)
# Iron: corner straps, two bands round the body, and feet.
for x in (-W / 2, W / 2):
    for z in (-D / 2, D / 2):
        kit.box("CornerA", (0.09, H, 0.012), (x - 0.035 * (1 if x > 0 else -1), H / 2, z + 0.006 * (1 if z > 0 else -1)), iron, 0.004)
        kit.box("CornerB", (0.012, H, 0.09), (x + 0.006 * (1 if x > 0 else -1), H / 2, z - 0.035 * (1 if z > 0 else -1)), iron, 0.004)
        kit.box("Foot", (0.1, 0.04, 0.1), (x - 0.04 * (1 if x > 0 else -1), -0.015, z - 0.04 * (1 if z > 0 else -1)), iron, 0.006)
for x in (-0.28, 0.28):
    kit.box("BandFront", (0.06, H + 0.01, 0.012), (x, H / 2, D / 2 + 0.006), iron, 0.004)
    kit.box("BandBack", (0.06, H + 0.01, 0.012), (x, H / 2, -D / 2 - 0.006), iron, 0.004)
    for y in (0.08, 0.22, 0.36):  # rivets
        kit.cylinder("Rivet", 0.012, 0.012, (x, y, D / 2 + 0.014), iron, axis="z", sides=6, bevel=0.0)
# The lock plate and its keyhole.
kit.box("LockPlate", (0.13, 0.16, 0.015), (0, H - 0.06, D / 2 + 0.008), brass, 0.005)
kit.box("Keyhole", (0.018, 0.05, 0.01), (0, H - 0.07, D / 2 + 0.016), kit.mat("Dark", (0.02, 0.02, 0.02), 1.0), 0.0)

# The lid, built hanging from its hinge at the back top edge.
hinge = kit.empty("Hinge", (0, H, -D / 2))
lid_z = D / 2  # the lid's centre, from the hinge
kit.box("LidBoard", (W + 0.02, 0.04, D + 0.02), (0, 0.02, lid_z), wood_dark, parent=hinge)
kit.cylinder("LidArch", D / 2 + 0.005, W, (0, 0.04, lid_z), wood, axis="x", sides=12, half=True, parent=hinge)
for x in (-0.28, 0.28):
    kit.cylinder("LidBand", D / 2 + 0.018, 0.06, (x, 0.04, lid_z), iron, axis="x", sides=12, half=True, parent=hinge, bevel=0.004)
kit.box("Hasp", (0.07, 0.12, 0.015), (0, -0.02, D + 0.012), brass, 0.004, parent=hinge)

kit.finish(subject_height=0.8)
