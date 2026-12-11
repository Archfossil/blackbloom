# The Black Bloom

Co-op tactical dungeon crawler in **Godot 4.7** (GDScript). Four-direction duels, torch-lit dungeons stitched from hand-made tiles, a casing phase before every fight, and denizens you can talk to if you learn their language.

This is the first **vertical slice**. Art is greybox built in code; sound is synthesised placeholders.

## Run it

Open the folder in Godot 4.7+ and press **F5**.

## Controls

| Action | Xbox | Keyboard / mouse |
|---|---|---|
| Move | Left stick | WASD |
| Camera, or guard direction while locked on | Right stick | Mouse (flick for guard), arrows |
| Lock on | LT (hold; toggle in the pause menu) | Tab or middle click |
| Light / heavy attack | RB / RT | Left / right click |
| Special 1 / 2 (Mage and Ranger: 1 switches melee / ranged) | X / Y | Q / R |
| Dodge; feint during your own heavy | B | Space |
| Swap target; interact, parley or signal your partner when not fighting. Hold to disarm a trap or use a door | A | E |
| Abilities 1-4 / 5-8 | D-Pad / LB + D-Pad | 1-4 / Alt + 1-4 |
| Sprint / crouch | L3 / R3 | Shift / C |
| Swap hero / pause | View / Menu | V / Esc |
| Back, in any menu | B | Esc |

**Block** by matching your guard to the side the blow comes from on your screen. **Parry** by pressing heavy as the petal turns white, guard matching. A red ring means unblockable: dodge.

**Ranged stance:** your direction picks the shot (Frost, Fire, Lightning, Stone; or head, snap and leg shots). You can't block in it, so switch back when they close in.

**Traps:** a spotted trap is marked on screen. Stand by it and hold interact. Any hero can do it, the Scout fastest.

## A run

1. Pick a hero, Warrior, Scout, Mage or Ranger, then a partner for the AI to play. **Random** picks for you on either screen.
2. On the node chart, pick an adjacent node and an approach: **Case it** (go in quietly, partner waits) or **Breach** (go in together, foes off balance, Tension up).
3. Fight, sneak or talk your way to the far door, the one with the glowing bloom. In trouble? The lantern-lit door you came in by lets you **retreat**, even mid-fight, for +10 Tension. Deal with every denizen and the node is **secured**: safe to rest in.
4. Past the gate, extract with the haul or descend.

**Tension** runs the whole time. It makes denizens stronger and loot richer, and at 75 nobody will talk to you.

## Docs

- [docs/DESIGN.md](docs/DESIGN.md): how each system works and which numbers to turn
- [docs/MAKING_TILES.md](docs/MAKING_TILES.md): building a dungeon tile by hand
- [docs/ROADMAP.md](docs/ROADMAP.md): what's in the slice, what isn't
- [docs/WHITE_SHEET.md](docs/WHITE_SHEET.md): the original vision document

## Tests

```
bash tools/test.sh                      # every system, headless
bash tools/test.sh playthrough -- 20    # AI plays 20 full maps
```

Set `GODOT` to your Godot binary if it isn't in `~/tools/godot`.
