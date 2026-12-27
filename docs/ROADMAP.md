# Roadmap

The order of work is now in [SMGS.md](SMGS.md). This is the state of the original slice.

## In the slice

- Four-direction combat: light, heavy, block, parry, dodge, two specials and eight abilities per hero
- Created characters in a party of four: one driven by you, the rest by AI, swappable at any time
- Level 1 class features for the six playable classes; all six classes' to level 5, in place of the old powers, with mana and Divine, Primordial and Arcane spells
- Orders for the AI party: hold, move forward, regroup, retreat, two phases each
- Melee / ranged stances for the Ranger's bow and the Wizard's crossbow
- Goblin Raiders and their Boss, Hobgoblins and their Warlord, Bandits and their Captain, Orcs and their Warchief; Elites of their kind at high Tension
- Crawling, stabilizing and carrying the fallen; last stands; Exhaustion and Dread
- Torches, lantern oil and patrols on real clocks; a dread meter that follows the light
- Heroes leave one by one when it goes wrong, and denizens finish off the fallen
- Shrines, boons and Omen
- The Hound Below, a Nemesis called up at a shrine
- Friendly fire between heroes
- The Harrow Barrow: a hand-made dungeon with a contract, a boss who will duel you, and damage types
- Harrow's Ford, a town to walk about: the steward's terms, light and supplies, rumours and crew, Faction counters, and a healer who raises the dead
- Fernhollow: Thornwick, the Wolfswood with Threat cards and side paths, and the root cellar with its hidden door and Wenna
- Three stitched tiles, a camp room, four nodes per map, deeper maps after the gate
- Casing phase, traps anyone can disarm, light and noise stealth
- Retreat through the entrance door; nodes remember what you did
- Tension meter and its effects
- Parley wheel, Skritt, disposition and standing
- Full controller support
- Split screen for up to four, a controller each
- A name in each town: Limelight, Influence, ill repute, favours, and prices that follow it; dice in the back room, theft, and the watch
- Heroes who carry over between runs and die for good, Experience, training to level 5, a dice tray, and gear bought, worn and sold
- Online play everywhere (dungeons, road, towns), by IP address, with guests' own hero choice, parleys and backpacks, the host's screens between places shown to them, and shots and dropped piles drawn for them

## Placeholder or missing

- **Art, animation, sound.** Bodies, creatures, stone and props are low-poly shapes built in code, with code poses. Real models and skeletal animation would go in behind `Rig`. Sound is synthesised (`tools/sounds.py`) and nobody has listened to it yet; no music.
- **Levelling.** Up to level 5. Class features past what level 1 has only grow in strength; new ones come later.
- **Town.** Harrow's Ford and Thornwick, linked by a road; a town whose job is done offers no new one. The endless dungeon has no town.

## Next, roughly in order

1. Subclasses and Talents, one class at a time (every class's done, and the first 23 Talents), rebinding powers to buttons and swapping a Talent at a rest (done)
2. Gear: Thrown and Ranged weapons in hand, AI companions raising shields, buying gear at creation, and Masterwork armour and shields (done)
3. A campaign linking the towns: the road between them, second visits, debts and the lent wagon's return, Lifestyles (done)
4. The other four Nemeses; more monster traits and Omen moves (done, with Tension Elites, Skeleton Archers, corrosion, the hobgoblins' Volley and Warlord)
5. Ranger: beasts, treats and bonding (done)
6. More tiles, elevation, secret doors; Tension reshaping cleared ground between visits (in: the Undercroft, the Pit and the Crypt, falls and plunges, hidden doors and searching, doors between rooms, reclaimed ground, and three more tiles: the Cells, the Audience Hall and the Well)
7. Support crew: porters, guards, engineers, scribes, morale and supply lines (done: Soldiers, Checkpoints and patrols, the supply line, Followers in six posts, Loyalty and wages, and Followers who fight at the party's side or at a broken Checkpoint)
8. Combat feel pass and art, from playtesting (in: hit-stop, recoil, spray, camera kick; low-poly art for people, creatures, Nemeses, stone and props; Blender models for the chest, torch, door, shrine and all five Nemeses; a faint glow round heroes; sound: blows, shots, spells, cries, footsteps, each place's air and a drone that follows Tension, on four volume channels)
   - Tougher fights and Jaquaysed dungeons (in: Grit health, poise and swarms; crawlways, barred shortcuts and the back way; the Overlook and the Collapsed Hall; guards facing the way in; places leaning to fight or stealth; weenies)
9. Online co-op: in everywhere; last, a playtest on two real machines

## The plan from here (2026-12-27)

The Adventure, Journey and Quarters pillars are in, with the Quarters roadmap done (the Silver City, Holdings, the Estate and Legacy). Next:

1. **Ready for playtests.** A fix to how the playthrough reports a lost party, starting a new household, a How to play page and first-town hints, online on two machines (a build check, clearer join errors, [PLAYING_ONLINE.md](PLAYING_ONLINE.md)), a Windows build (`bash tools/export.sh`), and [PLAYTEST.md](PLAYTEST.md).
2. **Random contracts and procedural dungeons.** A contract board in every town, with clients and rank dice from d4 to d12 (pay, Limelight and deadlines from the Quest Contracts tables); procedural contract dungeons built for the job, their size, Tension die and roster from the die and their look from the region; quest kinds beyond Banish (Hunt, Retrieve, Survey); longer, deeper dungeons for the bigger dice; and balance runs at each die. (Batch a in: the board, rank dice, clients and their terms, region dungeons with new crypt and ruin tiles, and a heart at the bottom of each. Batch b in: Hunt, Retrieve and Survey.)
3. **Magic items and Estate Raids.** Enchanted arms and armour from hoards (and the Disenchant ritual with them), and Raids fought in the Estate's yard.
4. **Alchemy and crafting with materials.** The Alchemy Lifestyle, Cultivate Ingredients, the Herbalist post, blade poisons, and Enchantments.
5. **Journey loose ends.** House standing on the road (and a Sworn House's nobility at its checkpoints), convoys, the biomes no road crosses yet, and the Negotiator.
6. **Look and feel.** Better textures, the backpack and camp as scenes, and rebinding buttons at a rest, steered by what the playtests find.
