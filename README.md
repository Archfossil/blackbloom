# The Black Bloom

Co-op tactical dungeon crawler in **Godot 4.8** (GDScript). Four-direction duels, torch-lit dungeons stitched from hand-made tiles, a casing phase before every fight, and denizens you can talk to if you learn their language.

This is the first **vertical slice**. Art is greybox built in code; sound is synthesised placeholders.

## Run it

Open the folder in Godot 4.8+ and press **F5**. For a Windows build to hand to playtesters, `bash tools/export.sh` (it needs Godot's Windows export templates) makes `export/BlackBloom.exe`; see [docs/PLAYTEST.md](docs/PLAYTEST.md) and [docs/PLAYING_ONLINE.md](docs/PLAYING_ONLINE.md).

## Controls

| Action | Xbox | Keyboard / mouse |
|---|---|---|
| Move | Left stick | WASD |
| Camera, or guard direction while locked on | Right stick | Mouse (flick for guard), arrows |
| Lock on | LT (hold; toggle in the pause menu) | Tab or middle click |
| Light / heavy attack | RB / RT | Left / right click |
| Special 1 / 2 (Mage and Ranger: 1 switches melee / ranged) | X / Y | Q / R |
| Dodge | A | Space |
| Next target, while locked on: the nearest you haven't locked yet | B | F |
| Order the party | Hold B + D-Pad | Hold F + 1-4 |
| Choose who gets the orders: one hero, or everyone (Down) | Hold LB + B + D-Pad | Hold Alt + F + 1-4 (3 = everyone) |
| Interact or parley. Hold to disarm a trap or use a door | A, when not locked on and a prompt shows (parley works locked on) | E |
| Abilities 1-4 / 5-8 | D-Pad / LB + D-Pad | 1-4 / Alt + 1-4 |
| Sprint / crouch | L3 / R3 | Shift / C |
| Swap hero / pause | View / Menu | V / Esc |
| Back, in any menu | B | Esc (Space in a talk) |

**Block** by matching your guard to the side the blow comes from on your screen. **Parry** by pressing heavy as the petal turns white, guard matching. A red ring means unblockable: dodge.

Their ring is on them, yours is on you: light the same side. **Flanks:** while locked on, a left or right guard also stops everything coming from that whole side, whatever the swing. A petal closing on the side of your own ring warns you.

**Orders.** Give the same one again for its second form. They go to everyone until you choose one hero, whose name turns gold, and then to that hero until you choose again.

| Hold B, then | Once | Again |
|---|---|---|
| Up / 1 | **Move forward:** they sneak ahead and try to talk | **Push on:** the toughest leads, weapons out |
| Right / 2 | **Regroup:** they walk back to you | **To me!** They run, ignoring everything |
| Down / 3 | **Retreat!** They back off to the entrance, guard up | **Every man for himself:** asks first, then they sprint out and are gone (one hero: **Run for it**) |
| Left / 4 | **Hold:** they wait, and come if a fight starts | **Hold fast:** they wait whatever happens |

**Ranged stance:** your direction picks the shot (Frost, Fire, Lightning, Stone; or head, snap and leg shots). You can't block in it, so switch back when they close in.

**Traps:** a spotted trap is marked on screen. Stand by it and hold interact. Any hero can do it, the Scout fastest.

**Fallen friends:** hold interact to stabilize them, press it to carry them, and take them to the entrance, where porters wait. If you go down yourself you can crawl, or swap to another hero. With nobody standing, denizens finish off the fallen.

**Light:** G (LB + R3) swaps lantern and torch; hold it to douse your light, and again to light it. A torch is much brighter, but takes up a hand and shows you to everyone. Both burn down. The dark fills your dread meter, and light empties it.

## A run

1. Create a character by the *Silver Moons & Golden Suns* rules, or pick one of four companions. Three more go with you, played by the AI until co-op arrives. Swap between them at any time.
2. On the node chart, pick an adjacent node and an approach: **Case it** (go in quietly, the others wait) or **Breach** (go in together, foes off balance, Tension up).
3. Fight, sneak or talk your way to the far door, the one with the glowing bloom. In trouble? The lantern-lit door you came in by lets you **retreat**, even mid-fight, for +10 Tension. Leave while others are in trouble and you play on as one of them. Deal with every denizen and the node is **secured**: safe to camp in.
4. Past the gate, extract with the haul or descend. Everything you carry has a shape and must fit in your backpack grid (I, or LB + View); walking out, you choose who in town buys each piece.

**The Harrow Barrow**, on the title screen, is a single hand-made dungeon instead. Find the black flower at the bottom, hold interact to cut it down, and walk out paid.

**Tension** runs the whole time. It makes denizens stronger and loot richer, and at 75 nobody will talk to you.

## Docs

- [docs/SMGS.md](docs/SMGS.md): the plan for adapting the tabletop game, and how characters work
- [docs/DESIGN.md](docs/DESIGN.md): how each system works and which numbers to turn
- [docs/MAKING_TILES.md](docs/MAKING_TILES.md): building a dungeon tile by hand
- [docs/ROADMAP.md](docs/ROADMAP.md): what's in the slice, what isn't
- [docs/WHITE_SHEET.md](docs/WHITE_SHEET.md): the original vision document

## Tests

```
bash tools/test.sh                      # every system, headless
bash tools/test.sh playthrough -- 20    # AI plays 20 full maps
bash tools/test.sh playthrough -- 12 four barrow    # and the Harrow Barrow
```

Set `GODOT` to your Godot binary if it isn't in `~/tools/godot`.
