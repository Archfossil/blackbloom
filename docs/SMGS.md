# Adapting Silver Moons & Golden Suns

The Black Bloom is becoming the digital version of the tabletop RPG *Silver Moons & Golden Suns*. The working title stays.

## Sources

- **Rules:** https://sm-gs.tiddlyhost.com/. The wiki wins any disagreement.
- **Handoff, wiki export and examples of play:** in the "SM&GS Co-Writer" folder on the author's PC, not in this repository. Start with `HANDOFF-Godot.md`; its section 5 has the naming rules.
- Each example of play ends with snags that were ruled on later. Check the wiki before trusting one.
- Rules gaps go to the user as a numbered list. Don't settle them in code.

## Decided (2026-12-20)

- **Combat:** real-time four-direction duels stay. SM&GS attributes, HP, DEF and ATK supply the numbers.
- **First build:** two contracts. The Harrow Barrow first, then Fernhollow (Thornwick, a four-card Forest journey, the root cellar, the trip home).
- **Heroes:** players create their own. Four-player co-op in dungeons is the goal; AI fills empty places until then.
- **Presentation:** 3D everywhere. Journey cards appear between places, and every landmark on a card is a small 3D area to walk around and interact with.

## Rulings (2026-12-21)

**We are adapting, not recreating one to one.** Dice, turns and rounds are tabletop abstractions. The game has real clocks, so it uses timers, conditions and animation states instead.

- **No dice in combat.** A blow that connects always lands, for static damage. Different attacks and combos may deal different amounts.
- **Omen comes from decisions, not rolls.** Shrines offer boosts for the next node. Taking one gives the dungeon Omen, which it spends on more dangerous nodes.
- A negative CON bonus can lower total starting HP, never to zero.
- A duplicate trained skill can be swapped for any skill. A character can start in any Faction.
- **Skritt** stays, as goblin street slang. Urghal is gone. Orcs who are a people speak Madaic and can be played; the Bloom's orcs can't speak.
- **Friendly fire** is on between heroes. (Half damage is a starting value, not a ruling.)
- The sheet shows armor as the share of a hit it stops, not the tabletop's d20.
- **Tension** stays the 0-100 meter, raised and lowered as it is now. No Tension Die, no Dungeon Turns.
- **Clocks:** a patrol every 5 minutes, a torch lasts 10, a lantern 30. Sprinting doesn't stop them, but makes traps harder to notice.
- **At 0 health** a hero is down and can crawl. Anything that would keep them standing gives a few timed seconds first.
- **The fallen** are stabilized, or healed back onto their feet (2026-12-22), then carried to the entrance by heroes, porters or crew. The dead are raised in town, for 50 coin more and a point more Exhaustion every time they die (it rests away; it's a countdown); at 10 they stay dead. Only a body carried out can be raised. A hero left standing inside is Lost unless you play their daring escape; the downed and dead left inside are lost with them (2026-12-22).
- **Contracts have deadlines** on an in-game calendar. The steward only asks for what's owed once the time is up (2026-12-22).
- **Exhaustion and Dread** are conditions: weaker skills, less damage dealt, more taken. Camping ends Exhaustion. Dread stays until you leave the dungeon.
- **The dread meter** fills in the dark, faster at high Tension, and empties in the light. Full, it adds a point of Dread.
- **Torches take a hand** and light far better than a lantern. Lanterns are poor lights that last longer and leave both hands free. Both are bought in town.
- **Leaving with heroes still inside** hands you one of them. In multiplayer you spectate whoever is left instead.
- **Denizens execute the fallen** once no hero is left standing.
- Hidden randomness is fine outside combat.
- Noise traps give the dungeon Omen, and monsters may spend Omen on their own moves.
- Shrines may offer Nemesis rituals.

## Rulings (2026-12-22, Fernhollow)

- Fernhollow is its own choice on the title screen, starting in Thornwick. A campaign linking the towns comes later.
- The reeve lends the town's wagon. Buying wagons waits for Holdings and the Workshops.
- The deadline is 15 days.
- **The Wolf Pack** can be fought, defended against, run from, or fed (10 Camp Supplies a wolf). Killing or feeding them settles them for the whole trip: on the way home they're passed with no test. Defending or running doesn't.
- Side paths are in: The Grove, Webbed Hollow, Tangled Trails.
- The Quartermaster post: everyone eats 5 Camp Supplies instead of 10, and the Quartermaster forages 1d6 x 10 as their camp task.
- Every town has the Common (inn, outfitter, healer, tavern) and its own districts. Thornwick has the Market and the Workshops; the Workshops sell nothing yet.

## Rulings (2026-12-22, co-op)

- Online play connects by IP address for now. Steam lobbies can come later.
- Split screen is its own option, not only a stepping stone: a shared camera tethering the party fights the directional combat.
- The host decides the party's choices: menus, cards and the screens between places.
- Each player owns their hero's backpack, their hero's rolls, their hero's parley lines, and creating their own character.
- Heroes nobody holds stay AI party members.

## Rulings (2026-12-22, levelling and gear)

- **Permadeath.** Heroes carry over between runs. The dead and the Lost leave the roster for good. Companions come in at the average level of the heroes chosen.
- **Experience is capped per dungeon node**, so monster spawners can't be farmed: up to 20 a node, 10 for entering and 2 a deed (a foe killed, a pack talked past or yielding, a trap disarmed, a shrine's boon taken). Each room of the Barrow and the cellar is a node. On the road, a night's camp gives 10, out of that day's 20.
- Training costs 20 coin x the new level and takes 5 days, at the inn. Levels stop at 5 for now.
- **Dice are shown.** Outside combat, skill checks and Hit Dice roll in a dice tray on screen. Combat has no dice.
- Hit points and the class features heroes already have grow with level. Level 4 brings an Improvement: +1 to two attributes, or a Skill Advance. Level 5 brings a Skill Advance. New class features come one class at a time, each brought for an OK; subclasses and Talents after that.
- **Gear catalogues.** Every class's Arsenal, Armory and Equipment is imported. The outfitter sells Simple and Advanced pieces from the party's own classes; Elite and Masterwork come later. Starting kits stay fixed.
- **Weapons in duels.** The moveset stays the body's. The weapon in hand sets the blow next to the kit's: its average damage scales damage, Light swings faster, Heavy slower and harder, and Defensive makes blocks cheaper. Thrown and Ranged weapons don't yet give a throw or a shot.
- **Shields** have a guard of their own: hold the special to raise it. Blows on a covered side chip the guard instead of stamina, it refills while lowered, and when it breaks the bearer is jarred as if parried. Large shields cover all four directions, medium shields three with Low always among them, and small shields Low and the guard's direction.
- **Only your own gear.** A hero can't wear gear from another class's catalogues, or a tier they haven't trained for.
- **Selling gear** back starts at 25% of its price; a good CHA (Oration) haggle raises it, to 75% at most, never 100%.

## Stages

1. **Characters.** Rules import, sheets, creation screen, party of four. *Done, with the gaps below.*
2. **Combat on SM&GS numbers.** Monster stats, shrines, Omen, falling and carrying, Exhaustion, Dread, light, patrols, bandits: *done*, see [DESIGN.md](DESIGN.md). The level 1 class features that act in a fight are in too. Left at level 1: Oath, Domain and Fighter Calling, Fighter Feats, Specialist, Wilderness Explorer, and choosing spells.
3. **The Harrow Barrow.** Eight rooms, damage types, six new denizens, Omen moves and the duel with the king: *built and tested headless, not yet played by a person*. See [DESIGN.md](DESIGN.md).
4. **Nemesis.** A shrine ritual pours Tension into one hunter that stalks the party between nodes: *the Hound Below is in*. See [DESIGN.md](DESIGN.md).
5. **Treasure and Factions.** Ten types and five qualities replace relics, Factions buy them at the end of a run, and heroes carry them in backpack grids sized by STR: *in*. See [DESIGN.md](DESIGN.md).
6. **Journey.** Deck, Caravan and a 3D area per landmark: *the barrow's River Road is in*, there and back. See [DESIGN.md](DESIGN.md).
7. **Town and Quarters.** Walkable: contracts, Factions, supplies (torches and lanterns among them), crew, and a healer who raises the dead: *Harrow's Ford is in*, for the first visit. See [DESIGN.md](DESIGN.md).
8. **Fernhollow.** Thornwick, the Wolfswood (four cards, three side paths, Threat cards) and the root cellar with Wenna and the seed chest: *built and tested headless, not yet played by a person*. See [DESIGN.md](DESIGN.md).
9. **Co-op.** *Split screen is in*, for up to four on one PC: a seat per controller or the keyboard, a pane each, everyone choosing their own hero, joining or leaving mid-run from the pause menu, the AI covering for a controller that drops out, and watching another hero once yours is gone. *Online play is in*: by IP address, the host running the game and guests mirroring every place, dungeons, road and towns, with each guest choosing their hero, speaking in parleys and packing their backpack on their own screen, and watching the host's menus and chart. Next: playing it on two real machines. See [DESIGN.md](DESIGN.md).
10. **Levelling and gear.** Heroes carry over and die for good, Experience capped per node, training at the inn up to level 5, a dice tray for rolls outside combat, every class catalogue at the outfitter, worn gear setting a hero's defence and blows, the shield guard, and gear sold back at the market: *in, tested headless, not yet played by a person*. See [DESIGN.md](DESIGN.md).

## How characters work

`tools/import_rules.py` reads the wiki export and writes `data/rules/*.json`. Never edit the JSON: fix the wiki, export, import again.

| Script in `scripts/rules/` | Job |
|---|---|
| `rulebook.gd` | Reads the JSON; modifier and Phase tables |
| `character_sheet.gd` | One character's choices, and every number worked out from them |
| `hero_kits.gd` | Playable classes, their gear, the four companions, and sheet to fighter |
| `roster.gd` | Saved characters, `user://characters.json` |

The sheet holds only tabletop rules. The conversion to real time is all in `HeroKits.fighter_data()`:

| In a duel | Comes from |
|---|---|
| Health | HP x 8 |
| Damage | +5% per Mod Value of the class's attack attribute |
| Damage reduction | 1.5% per point of average Defense bonus |
| Speed, stamina | DEX and lineage speed; CON |
| Spotting traps, noise, disarming | PER; Stealth; Sleight of Hand |
| Parley | INT, CHA, STR |

**To make another class playable**, add it to `HeroKits.KITS` with a body from `Characters`, an attack attribute and starting gear. All 23 are already imported.

## How monsters work

All 65 wiki monsters are imported to `data/rules/monsters.json`. `Enemies` in `scripts/data/enemies.gd` turns an entry into a fighter and adds what a stat block can't say (weapon, AI skill, looks).

| In a duel | Comes from |
|---|---|
| Health | HP x 8, the same as heroes |
| Damage reduction | 2% per point of DEF over 10 |
| Heavy hit | The attack's average damage x 8 x ATK/20 |
| Light hit | The weapon's own light/heavy ratio |
| Minion | Any real blow kills. One point of pack budget buys two |

In the dungeon so far: Goblin Raider, Goblin Boss, Hobgoblin, Bandit, Bandit Captain, Orc, Orc Warchief. In the Harrow Barrow: Giant Rat, Skeleton, Zombie, Ghoul, Bloom Ooze and Wight. **To add another**, give it an entry in `Enemies.DATA`.

## Not in yet

- Many monster traits and all second attacks: no Zombie Grab, no Ooze Engulf, no skeleton archers. The goblins, bandits and orcs have no Omen moves. Resistances that magic gets round are imported (`resists_mundane`) but not used. Leaders don't yet raise their followers' ATK.
- Levelling past 5, new class features at each level, subclasses and Talents. Elite and Masterwork gear. Thrown and Ranged weapons acting as such in hand. A guest's own hero isn't saved after an online run.
- Playable classes: Cleric, Fighter, Paladin, Ranger, Rogue and Wizard. Apart from the class features, their abilities are still Black Bloom's.
- Creation doesn't yet offer: hybrids, buying your own gear, spells and subclasses, Specialist, or the choices inside traits (Goblin mutation, Shifter form, the Tiriande talent).
- The other four Nemeses (Hollow King, Stone Warden, Fallen Saint, Lantern-Eater). Rituals from scrolls or class lists, and outrunning it at a Fast Pace. Neither contract dungeon has a shrine, so no Nemesis there.
- Treasure: the Treasure Limit (150 a level per Term: left out on purpose), Affinity Materials and Faction Standing. The pack is a grid of shapes rather than counted slots (STR still sets its size), and Bulky and Lightweight are in the shapes. Coin takes no room. Rummaging and pack order are left out.
- Town: Lifestyles and Quarters between Terms, the contract terms Fame, Standing, Influence and Good Word, Faction Standing lost on a failed job, debts when an Advance can't be paid back, the lent wagon's return, and a second visit. Rumours that teach nothing (the barrow's 2 to 6, Fernhollow's 2, 4, 5 and 6) are only words for now. Raising the dead has no wiki rule: the price is a ruling.
- The Journey: the Profile 6+ and 8+ variants (a d4 never reaches them), the Dire Wolf, The Thing in the Wolfswood and the Unicorn, the Grove's mana for druids, a Negotiator recruiting travellers as crew, Wayfarers turning hostile, Officers who are Followers, upgrades, Convoys, crew loss, Partial Rests, lingering in camp, and the biome decks beyond the River Road's three cards. Tend isn't a camp task yet: a night's rest heals everyone anyway.
- Balance (2026-12-21): an AI party of four wins 10 runs of the endless dungeon in 12. The barrow (2026-12-22, starting at Tension 40) is easier: 12 in 12, and 11 in 12 if they arrive late (Tension 60, a patrol due). Fernhollow's cellar too: 8 in 8, and 4 in 4 late. Every loss in the endless dungeon is in the last node. Small samples, the same seed can end differently, and an AI party isn't a player.
