"""A shrine: a weathered stone altar on a stepped plinth, a niche carved in its front with a worn figure
in it, a cracked capstone with a bowl for the flame, candle stubs on the step, and lichen. Faces +z, as
props do. The flame and its light stay in the game (Shrine), so they can go out once it's used."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
stone = kit.mat("Stone", kit.hexcol("413e46"), 0.95)
stone_dark = kit.mat("StoneDark", kit.hexcol("333139"), 0.95)
stone_light = kit.mat("StoneLight", kit.hexcol("4e4b55"), 0.95)
void = kit.mat("Niche", kit.hexcol("141217"), 1.0)
wax = kit.mat("Wax", kit.hexcol("a69a7c"), 0.7)
wick = kit.mat("Wick", kit.hexcol("1a1512"), 1.0)
lichen = kit.mat("Lichen", kit.hexcol("4a5236"), 1.0)
soot = kit.mat("Soot", kit.hexcol("1d1b1f"), 1.0)

# The plinth, two steps, each a little out of true.
kit.turn(kit.box("Step0", (1.2, 0.16, 0.92), (0, 0.08, 0), stone_dark, bevel=0.03), y=0.02)
kit.turn(kit.box("Step1", (0.96, 0.14, 0.72), (0, 0.23, -0.02), stone, bevel=0.03), y=-0.03)
# The altar block, with the niche in its front and a worn figure standing in it.
kit.box("Altar", (0.56, 0.78, 0.44), (0, 0.69, -0.04), stone_light, bevel=0.035)
kit.box("NicheBack", (0.26, 0.4, 0.04), (0, 0.72, 0.17), void, bevel=0.0)
kit.cylinder("NicheArch", 0.13, 0.04, (0, 0.92, 0.17), void, axis="z", sides=8, bevel=0.0, half=True)
kit.cylinder("FigureBody", 0.06, 0.26, (0, 0.66, 0.15), stone, sides=6, top_radius=0.035)
kit.ball("FigureHead", (0.045, 0.05, 0.045), (0, 0.84, 0.15), stone, segments=6, rings=4)
for side in (-1, 1):
    kit.box("Jamb", (0.05, 0.46, 0.05), (side * 0.155, 0.74, 0.18), stone, bevel=0.01)
# The capstone, cracked across, and the bowl the flame burns in, sooted.
kit.turn(kit.box("CapLeft", (0.44, 0.12, 0.62), (-0.21, 1.14, -0.03), stone, bevel=0.03), z=0.03)
kit.turn(kit.box("CapRight", (0.4, 0.12, 0.62), (0.22, 1.13, -0.03), stone, bevel=0.03), z=-0.04)
kit.cylinder("Bowl", 0.16, 0.1, (0, 1.24, -0.02), stone_dark, sides=8, top_radius=0.19, bevel=0.015)
kit.cylinder("Ash", 0.15, 0.02, (0, 1.29, -0.02), soot, sides=8, bevel=0.0)
# Candle stubs on the upper step, guttered down to different heights.
for i, (x, z, tall) in enumerate([(-0.4, 0.22, 0.12), (-0.33, 0.28, 0.07), (0.36, 0.25, 0.1), (0.42, 0.18, 0.05)]):
    kit.cylinder(f"Candle{i}", 0.03, tall, (x, 0.3 + tall / 2, z), wax, sides=6, bevel=0.0)
    kit.box(f"Wick{i}", (0.008, 0.02, 0.008), (x, 0.31 + tall, z), wick, bevel=0.0)
    kit.cylinder(f"Drip{i}", 0.05, 0.012, (x, 0.306, z), wax, sides=6, bevel=0.0)
# Lichen in the corners, and a fallen chip of the capstone.
for i, (x, y, z) in enumerate([(-0.28, 0.4, 0.17), (0.27, 1.06, 0.26), (0.5, 0.17, 0.3), (-0.55, 0.17, -0.2)]):
    kit.ball(f"Lichen{i}", (0.09, 0.025, 0.07), (x, y, z), lichen, segments=6, rings=3)
kit.turn(kit.box("Chip", (0.14, 0.08, 0.11), (0.48, 0.04, 0.55), stone, bevel=0.02), y=0.6, z=0.2)

kit.finish(subject_height=1.4, faces="+z")
