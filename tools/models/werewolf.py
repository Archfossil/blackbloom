"""The Thing in the Wolfswood: a werewolf in its hybrid form, hunched over and running on its long arms
as much as its legs. Faces -z, as the game's bodies do, at life size (look.scale 1.0).

Joints CreatureRig drives, by name:
  HipLF, HipLB, HipRF, HipRB   the arms (F) and legs (B) from the top; its child Knee.. bends below it
  Tail                          sways
  Jaw                           drops open to bite"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import kit  # noqa: E402

kit.reset()
fur = kit.mat("Fur", kit.hexcol("7a7068"), 0.95)
fur_dark = kit.mat("FurDark", kit.hexcol("5a524a"), 0.95)
skin = kit.mat("Skin", kit.hexcol("5a4a40"), 0.8)
rag = kit.mat("Rag", kit.hexcol("5a4a3a"), 0.95)
eye = kit.mat("Eye", kit.hexcol("e8d040"), 0.4, glow=5.0)
fang = kit.mat("Fang", kit.hexcol("d8d0b8"), 0.5)

# A body pitched forward: broad hunched shoulders, a narrow waist, haunches low behind.
kit.turn(kit.ball("Ribcage", (0.42, 0.46, 0.52), (0, 1.5, -0.3), fur, segments=12, rings=8), x=-0.5)
kit.ball("Hunch", (0.48, 0.36, 0.42), (0, 1.86, -0.38), fur_dark, segments=10, rings=6)
kit.ball("Waist", (0.3, 0.32, 0.36), (0, 1.25, 0.2), fur, segments=10, rings=6)
kit.ball("Haunch", (0.34, 0.34, 0.32), (0, 1.12, 0.42), fur_dark, segments=10, rings=6)
kit.box("Breeches", (0.6, 0.3, 0.5), (0, 1.06, 0.36), rag, bevel=0.06)  # what's left of the man's clothes
# The wolf's head, low and forward of the shoulders.
kit.turn(kit.cylinder("Neck", 0.22, 0.4, (0, 1.86, -0.72), fur, top_radius=0.18, sides=8), x=-1.1)
kit.ball("Skull", (0.24, 0.22, 0.28), (0, 1.9, -0.95), fur_dark, segments=10, rings=6)
kit.turn(kit.cylinder("Muzzle", 0.14, 0.42, (0, 1.82, -1.22), fur, top_radius=0.07, axis="z", sides=8), x=0.15)
kit.ball("Nose", (0.05, 0.04, 0.05), (0, 1.84, -1.43), skin, segments=6, rings=4)
for x in (-0.1, 0.1):
    kit.box("Eye", (0.055, 0.025, 0.03), (x, 1.98, -1.13), eye, bevel=0.0)
    kit.turn(kit.cylinder("Ear", 0.07, 0.3, (x * 1.3, 2.14, -0.88), fur_dark, top_radius=0.0, sides=4), x=0.4, z=-x * 2.0)
    for i in range(2):
        kit.turn(kit.cylinder("Fang", 0.018, 0.1, (x * (0.45 + 0.3 * i), 1.72, -1.3 - 0.07 * i), fang, top_radius=0.0,
                              sides=4, bevel=0.0), x=3.14)
jaw = kit.empty("Jaw", (0, 1.74, -1.0))
kit.turn(kit.cylinder("Jawbone", 0.1, 0.38, (0, -0.04, -0.2), skin, top_radius=0.05, axis="z", sides=7, parent=jaw), x=0.08)
# A ridge of bristling fur down the spine.
for i in range(5):
    kit.turn(kit.cylinder(f"Bristle{i}", 0.06, 0.26, (0, 2.08 - 0.16 * i, -0.4 + 0.16 * i), fur_dark, top_radius=0.0,
                          sides=4, bevel=0.0), x=0.7)

# Arms in front (long, clawed), legs behind (bent like a wolf's). The game swings them as legs.
for name, x, z, hind, L, top, low in (("LF", -0.42, -0.5, False, 1.65, 0.13, 0.09), ("RF", 0.42, -0.5, False, 1.65, 0.13, 0.09),
                                      ("LB", -0.28, 0.42, True, 1.1, 0.16, 0.08), ("RB", 0.28, 0.42, True, 1.1, 0.16, 0.08)):
    upper = L * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
    lower = L * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
    hip = kit.empty("Hip" + name, (x, L, z))
    kit.cylinder("Upper", low, upper, (0, -upper / 2, 0), fur, top_radius=top, sides=8, parent=hip)
    knee = kit.empty("Knee" + name, (0, -upper, 0), parent=hip)
    kit.ball("Joint", (low, low, low), (0, 0, 0), fur_dark, segments=8, rings=4, parent=knee)
    kit.cylinder("Lower", low * 0.8, lower, (0, -lower / 2, 0), skin if not hind else fur, top_radius=low, sides=7, parent=knee)
    kit.box("Hand" if not hind else "Foot", (0.18, 0.07, 0.24), (0, -lower + 0.035, -0.06), skin, bevel=0.02, parent=knee)
    for t in (-0.06, 0.0, 0.06):
        kit.turn(kit.cylinder("Claw", 0.018, 0.12, (t, -lower + 0.03, -0.2), fang, top_radius=0.0, sides=4,
                              bevel=0.0, parent=knee), x=-1.5)

tail = kit.empty("Tail", (0, 1.2, 0.62))
kit.turn(kit.cylinder("TailFur", 0.1, 0.7, (0, -0.15, 0.3), fur_dark, top_radius=0.03, axis="z", sides=6, parent=tail), x=0.4)

kit.finish(subject_height=2.3, faces="-z")
