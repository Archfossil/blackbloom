# The Blackbloom – Replacing the Placeholder Characters and Animations

*Updated 2026-12-03 for the character sheet system (classes, ability scores, character creation).*

## Overview

To replace a placeholder, swap the **Model** node under a fighter and point its **Animator** at the new model's AnimationPlayer. The combat code and the character sheets never touch the model, so nothing in `CombatFighter.cs` or `CharacterSheet.cs` changes.

Each fighter in `scenes/arena.tscn` has four layers:

| Layer | Node / file | What it does | Changes when you swap models? |
| --- | --- | --- | --- |
| Stats | `Sheet` on the fighter (`CharacterSheet.cs`) | Class, the six ability scores, and the health, damage and speed they produce | No |
| Gameplay | `Player` / `Enemy` (CharacterBody3D + `CombatFighter.cs`) | Movement, guard, attacks, health, collision capsule | No |
| Bridge | `Animator` (Node + `FighterAnimator.cs`) | Reads the fighter's state each frame and plays the matching animation by name | Only its player references (and optional name map) |
| Visual | `Model` (instance of `characters/placeholder/placeholder_blue.tscn` or `placeholder_red.tscn`) | Meshes, skeleton and AnimationPlayer(s) | Yes, this is what you replace |

The only rule a new model must follow is the **animation name contract** below. If an animation is called `heavy_left`, the Animator plays it when the fighter winds up a heavy from the left. Missing animations fall back to simpler ones, so a model with only `idle` still works.

The placeholders live in `characters/placeholder/`:

- `placeholder_blue.tscn` and `placeholder_red.tscn`: the two model scenes. They are identical except for their colours.
- `placeholder_body_anims.tres`: the upper-body animation library.
- `placeholder_legs_anims.tres`: the legs animation library.
- `tools/gen_placeholder.py` regenerates all four files if you want to tweak the poses in code.

### Project files at a glance

```
blackbloom/
├── scripts/
│   ├── CombatFighter.cs       # combat: guard, attacks, blocking, parry, movement, camera
│   ├── CharacterSheet.cs      # class + six ability scores -> health, damage, speed...
│   ├── CharacterCreation.cs   # start screen: class pick + 27-point buy
│   ├── GameSession.cs         # carries the created character into the arena
│   ├── FighterAnimator.cs     # plays animations by name from the fighter's state
│   └── OctagonArena.cs        # arena walls
├── characters/placeholder/    # placeholder models + animation libraries
├── scenes/
│   ├── character_creation.tscn  # main scene (F5 starts here)
│   └── arena.tscn               # the fight
└── docs/REPLACING_PLACEHOLDERS.md
```

## Animation name contract

A replacement model needs animations with these exact names, lowercase with underscores. Only `idle` is strictly required. Everything else falls back, but each missing one makes combat harder to read.

**Body player** (upper body, or full body if there's no legs player). Sides are from the character's own point of view.

| Name | Plays when | Loop | Falls back to |
| --- | --- | --- | --- |
| `idle` | Free mode, standing still | Yes | (required) |
| `run` | Free mode, moving | Yes | `idle` |
| `guard_left`, `guard_top`, `guard_right` | Locked on, holding that guard | Yes | `guard_top`, then `idle` |
| `guard_walk` | Locked on and moving, full-body models only | Yes | `guard_top` |
| `light_left`, `light_top`, `light_right` | Light attack from that side | No | `light_top`, then `idle` |
| `heavy_left`, `heavy_top`, `heavy_right` | Heavy attack from that side | No | `light_<side>` |
| `guard_break` | Guard break attempt | No | `light_top` |
| `block_left`, `block_top`, `block_right` | Just blocked a hit on that side | No | `guard_<side>` |
| `hit` | Took a clean hit | No | `idle` |
| `stagger` | Got parried or guard-break-countered | No | `hit` |
| `guard_broken` | Got guard broken (open to a free hit) | No | `stagger` |
| `death` | Health reached 0 (holds the last frame) | No | `idle` |

**Legs player** (optional lower-body layer):

| Name | Plays when | Loop |
| --- | --- | --- |
| `stand` | Not moving | Yes |
| `walk` | Moving; playback speeds up with movement speed | Yes |

**Attack timing rule:** in every `light_*`, `heavy_*` and `guard_break` animation, the blow must land at **0.6 s** (`AttackImpactTime` on the Animator). The Animator speeds the clip up or slows it down so that 0.6 s lines up with the moment the game resolves the hit. Everything after 0.6 s plays as follow-through during recovery.

This also handles character sheets automatically. A high-Agility Rogue has shorter windups than a Warrior, and the Animator simply plays the same clip faster. You never need separate "fast" attack animations per class.

## Preparing a real model

Export each character as one **.glb** file that contains the mesh, the skeleton and all its animations. Godot imports .glb best of all formats.

1. **Facing and scale:** in Godot, the character must face **-Z** (the direction the fighter walks forward). It should stand on Y = 0 at its feet and be about **1.8 m** tall to match the collision capsule. In Blender, use 1 unit = 1 m, face the character toward -Y, and export with "+Y Up" on (the default).
2. **Animation names:** name each action exactly as in the contract (`idle`, `light_left`, …). In Blender, make one Action per animation and push each down to the NLA so the exporter includes them all. Clips with other names (Mixamo's "Sword And Shield Slash" and so on) don't need renaming: map them in the Animator's **Animation Name Map** (step 6 of the swap below).
3. **Root motion off:** animations must play in place. The game moves the CharacterBody3D itself, so a walk that also moves the model will drift away from the collision capsule. In Mixamo, tick "In Place" when downloading.
4. **Loops:** set loop on `idle`, `run`, `guard_*`, `guard_walk`, `stand` and `walk`. You can also do this per animation in Godot's import dialog.
5. **Attack clips:** time each `light_*`, `heavy_*` and `guard_break` clip so the weapon connects at 0.6 s. If a clip's impact is at another time, change `AttackImpactTime` on that fighter's Animator to match. There is one value per fighter, so keep all of one character's attacks consistent.
6. **Team colours:** if blue and red should share one model, give it one material for the team colour. Then use a material override in Godot instead of making two models.

Free sources for test models: [Mixamo](https://www.mixamo.com) (rigged characters + animations, Adobe account needed), [Quaternius](https://quaternius.com) and [Kenney](https://kenney.nl/assets) (CC0 packs).

## Swapping a placeholder in Godot

This example replaces the blue placeholder with `knight.glb`. Do the same for the Enemy.

1. **Import:** create `characters/knight/` in the FileSystem panel and drag `knight.glb` into it.
2. **Set loops:** double-click `knight.glb` to open Advanced Import Settings. Select each looping animation (see the contract table), set **Loop Mode** to **Linear**, then click **Reimport**.
3. **Make an editable scene:** right-click `knight.glb` → **New Inherited Scene**, and save it as `characters/knight/knight.tscn`. This is where you later add materials, a team colour or a weapon.
4. **Replace the node:** open `scenes/arena.tscn`. Right-click **Player → Model** → **Delete**. Select **Player**, press **Ctrl+Shift+A** (Instantiate Child Scene), pick `knight.tscn`, and rename the new node to **Model**.
5. **Point the Animator at it:** right-click the new **Model** and tick **Editable Children** so its AnimationPlayer shows. Select **Player → Animator**. In the Inspector, set **Body Player** to `Model/AnimationPlayer` and **clear Legs Player** (a .glb usually has full-body animations).
6. **Map clip names (if needed):** if the clips aren't named per the contract, open **Animation Name Map** on the Animator and add pairs, for example `light_left` → `Sword Slash Left`. The left side is the contract name, and the right side is the clip name shown in the AnimationPlayer.
7. **Fix orientation and size:** if the knight faces you instead of away, set Model's **Rotation Y** to 180. If it floats or sinks, adjust **Position Y**. Keep it inside the collision capsule (radius 0.4 m, height 1.8 m).
8. **Test:** with `arena.tscn` open, press **F6** (Run Current Scene) to jump straight into the fight. **F5** now starts at character creation; that works too, but takes longer. Then check each state: walk around in free mode, press Q, change guard, do each attack, block, get parried, get guard broken and die.

Once both fighters use real models, you can delete `characters/placeholder/`.

**What stays connected:** the fighter's **Sheet** (class and stats), `TargetPath`, `GuardIndicator`, `StatusLabel` and the camera all belong to the fighter node, not the model. Swapping the model doesn't touch them. The label keeps showing the character's name and class from its sheet.

## Layered vs full-body animation, weapons and helpers

**Two setups work:**

| Setup | Players | Legs while attacking or guarding | Best for |
| --- | --- | --- | --- |
| Layered (the placeholders) | Body Player animates the spine, arms and sword. Legs Player animates the hips and legs. | Keep walking | Simple rigs with separate upper and lower bones |
| Full body (most .glb / Mixamo) | Body Player only; Legs Player empty | Stand still in the attack pose; locked-on movement uses `guard_walk` | Getting a real model in quickly |

The two layers must never animate the same node. Placeholder body clips only key `Rig`, `Spine`, the shoulders and `Hand`, and leg clips only key `Hips`, `HipL` and `HipR`. To get walking legs under full-body attacks later, replace the Animator's direct `Play` calls with an **AnimationTree** that blends an upper-body filter over a locomotion state machine. The animation names stay the same.

**Weapons:** in `knight.tscn`, add a **BoneAttachment3D** under the Skeleton3D and set its **Bone Name** to the right-hand bone. Put the sword mesh under it, and it will follow the hand in every animation.

**Gameplay helpers to keep:** `GuardIndicator` (the box that shows guard side) and `StatusLabel` (the text overhead) belong to the fighter, not the model, so they survive the swap. Delete or hide them when you add a real HUD; the code simply skips them if they are missing.

## One model per class (Warrior, Rogue, Mage)

Right now, the **scene** decides which model a fighter wears: the Player is always blue and the Enemy always red, whatever class their sheet says. If each class should have its own look (heavy armour for the Warrior, a cloak for the Rogue, robes for the Mage):

1. Make each class model the same way as above, for example `characters/warrior/warrior.tscn`, `characters/rogue/rogue.tscn` and `characters/mage/mage.tscn`.
2. Give every class model the same structure: the AnimationPlayer at the same path, the same animation names (or the same name map), and the same facing and size.
3. Choosing the model by class at runtime needs a small script. When the fight starts, it reads the fighter's `Sheet.Class`, removes the `Model` node, instantiates the matching class scene in its place, and points the Animator at the new AnimationPlayer. Ask for it when you have at least one real class model, and it can be added without changing the combat code.

Until then, for testing, you can do it by hand: swap the Enemy's Model to match the class on its sheet.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Model is frozen in T-pose | Animator's Body Player isn't set, or no clip matches `idle` | Set Body Player (step 5); check the Output panel for "BodyPlayer is not set"; add an `idle` mapping |
| One move never animates | Clip name doesn't match the contract | Compare the name in the AnimationPlayer's dropdown with the contract table; add a mapping |
| Model faces backwards | Exported facing +Z | Model → Rotation Y = 180, or re-export facing -Z |
| Model slides away from the capsule while walking | Root motion left in the clips | Re-download "In Place" (Mixamo) or remove root bone movement in Blender |
| Idle or walk plays once then freezes | Loop not set on import | Advanced Import Settings → Loop Mode = Linear → Reimport |
| Hit lands before or after the swing visually | Clip's impact isn't at `AttackImpactTime` | Retime the clip, or change `AttackImpactTime` on that Animator |
| Legs and arms fight / jitter | Both players animate the same bones | Full-body model: clear Legs Player |
| F5 opens character creation instead of the arena | `character_creation.tscn` is the main scene (intended) | Open `arena.tscn` and press F6 to test the fight directly |
| Label shows "Player" / "Enemy" instead of a name | No Sheet on that fighter (or you ran the arena with F6, so no character was created) | Expected when using F6 for the Player; for an enemy, drag a CharacterSheet `.tres` onto its Sheet field |
| Changes don't show up after editing C# | Project not rebuilt | Click Build (hammer icon), then F5 |
