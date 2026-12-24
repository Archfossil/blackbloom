"""A wall sconce and its torch: an iron plate on the wall, a twisted bracket, a ring cup, and a
pitch-wrapped stick. The flame is left to the game (Torch), which lights and snuffs it.
Origin as Torch's: the top of the stick; the wall is just behind, at z -0.05."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
iron = kit.mat("Iron", kit.hexcol("2a2724"), 0.6, 0.7)
wood = kit.mat("Wood", kit.hexcol("3a2818"), 0.9)
pitch = kit.mat("Pitch", kit.hexcol("1a1410"), 0.7)

kit.box("Plate", (0.13, 0.26, 0.02), (0, -0.36, -0.04), iron, 0.006)
for y in (-0.27, -0.45):
    kit.cylinder("Nail", 0.014, 0.012, (0, y, -0.026), iron, axis="z", sides=6, bevel=0.0)
kit.box("Arm", (0.035, 0.035, 0.1), (0, -0.32, -0.005), iron, 0.006)
kit.box("Strut", (0.025, 0.13, 0.025), (0, -0.39, 0.0), iron, 0.005)
kit.cylinder("Cup", 0.05, 0.09, (0, -0.3, 0.02), iron, top_radius=0.075, sides=8, bevel=0.006)
kit.cylinder("CupRim", 0.08, 0.015, (0, -0.255, 0.02), iron, sides=8, bevel=0.004)
kit.cylinder("Stick", 0.03, 0.36, (0, -0.12, 0.02), wood, top_radius=0.04, sides=7, bevel=0.0)
for i, y in enumerate((-0.02, 0.02, 0.06)):
    kit.cylinder(f"Wrap{i}", 0.052 + 0.004 * i, 0.045, (0, y, 0.02), pitch, sides=7, bevel=0.005)

kit.finish(subject_height=0.6)
