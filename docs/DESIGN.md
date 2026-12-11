# Design and tuning

How the slice works today and where the numbers are. The [white sheet](WHITE_SHEET.md) is the long-term vision; where the two disagree, this file describes the code.

## Combat: `scripts/combat/`

Four directions: **High** (overhead), **Left**, **Right** (side swings), **Low** (thrust, or a sweep for weapons that can't stab). Directions are named from the attacker's own side, so your opponent's Right is blocked on your Left. `Dir.mirror()` is the only place that flip happens.

| Direction | Strength | Weakness |
|---|---|---|
| High | Most damage | Narrow, one target |
| Left / Right | Wide, up to 3 targets | Clangs off nearby walls for 40% damage |
| Low thrust | Longest reach; a heavy goes through 2 bodies | Less damage, very narrow |
| Low sweep (mauls) | Wide | Short, least damage |

- Block: guard matches. Costs stamina; heavies chip 15%. Running dry breaks your guard.
- Parry: heavy in the last 0.24s with a matching guard. Staggers for 1.25s.
- Feint: dodge button in the first 70% of a heavy.
- Exhausted (stamina hit 0): slow weak lights, no dodges, until 35% is back.
- Unaware victims take 2.5x. The Scout's Cutthroat kills them outright, elites excepted.

### Ranged stance: Mage and Ranger

Special 1 switches between melee and ranged. In ranged stance the direction picks the shot, and you can't block or parry.

| Direction | Mage (staff) | Ranger (bow) |
|---|---|---|
| High | Fire: burns | Head shot: 1.35x damage |
| Left | Frost: slows | Snap shot: fast |
| Right | Lightning: chains to one more | Snap shot: fast |
| Low | Stone: extra stagger | Leg shot: slows |

Magic can't be blocked. Arrows can, by a guard that matches their direction. Tune in the `ranged` blocks of `data/weapons.gd`.

Tune: feel in the constants at the top of `fighter.gd`, weapons in `data/weapons.gd`, specials and abilities in `data/abilities.gd`.

Everything that moves a body writes to an `Intent`. Player, partner AI and denizens use the same one, so co-op means sending Intents, not rewriting combat.

## Denizens: `scripts/control/`

Each belongs to a `Pack` with one disposition and one decision. A pack that spots you usually **challenges** first and gives you about 9 seconds to talk, back off or draw. Very hostile or Bloom-touched packs skip that.

Only one denizen attacks a given hero at a time (two from Tension 50). Others circle.

Sight depends on your light: standing with the lantern out, near a torch, or crouched with it hooded. Torches can be snuffed. Walls muffle noise.

Tune: stats and AI skill in `data/enemies.gd`, senses at the top of `enemy_brain.gd`.

## Node phases: `scripts/dungeon/node_level.gd`

| Phase | What it's for |
|---|---|
| Casing | Scout marks foes and disarms traps from a distance; Mage dispels wards; Ranger reads tracks; Warrior can smash traps, or charge in to cover with To My Side. Useful abilities get a blue frame. |
| Loud | The alarm is up. Everyone you marked takes +25% damage for 25s. |
| Secured | All dead, gone or bought. Rest here from the chart. |

Leaving without securing counts as **bypassed**: you can move on but not rest. Doing it unseen lowers Tension.

**Doors** (`dungeon_door.gd`). The exit has a glowing bloom and cold light, and won't open mid-fight. The entrance has a lantern and works at any time. Retreating through it costs 10 Tension (`Tension.RETREAT`), free once the node is clear. Downed allies are dragged out at 15% health; the dead stay dead. The node remembers you: the dead stay dead, opened chests stay open and sprung traps stay sprung.

**Traps** (`trap.gd`). Once spotted, anyone can hold interact to disarm one silently. Being hit resets the hold. Seconds per hero are `disarm` in `data/characters.gd`:

| | Tripwire | Spikes | Ward |
|---|---|---|---|
| Scout | 0.9 | 0.9 | 1.1 |
| Ranger | 1.5 | 1.5 | 2.6 |
| Mage | 3.0 | 3.0 | 1.0 |
| Warrior | 3.2 | 3.2 | 3.6 |

The Scout's Deft Hands does it instantly from up to 10 m.

## Tension: `scripts/core/tension.gd`

0-100, shared by the run. Every push on the meter is a named constant at the top of the file.

| Raises | Lowers |
|---|---|
| Time, fighting time, kills, alarms, traps, retreating, resting, travel | Parley, driving foes off, passing unseen, securing a node |

| Tier | From | Effect |
|---|---|---|
| Dormant | 0 | Baseline |
| Stirring | 25 | Parley gets harder |
| Bloodthirsty | 50 | Two attackers at once, extra enemies, hunters sent after you |
| In Bloom | 75 | Nobody talks. More hunters |

Damage, health, trap chance and loot all scale smoothly with the value.

## Language and parley: `scripts/parley/`

Goblins speak **Skritt**, orcs speak **Urghal**. Every word has one permanent foreign form. Words you've learned read as English, and they persist between runs.

Each turn the spokesperson speaks from a hidden mood: proud, greedy, nervous or curious. Follow about half the line and you can see the mood. Answer it well (honour, tribute, calm, a tale) and disposition climbs; at 25 or so, asking for passage becomes a good bet. Asking about a word costs a turn but teaches you some. Word stones in the dungeon teach more.

Fluency also decides how well your own words land. Wits speeds learning, Charisma helps every approach, Might helps threats.

Odds from 1000 simulated talks each, at low Tension:

| | No words | Fluent |
|---|---|---|
| Scout to goblins / orcs | 56% / 46% | 99% / 99% |
| Warrior to goblins / orcs | 24% / 14% | 96% / 96% |

Add lines in `parley_lines.gd`; new words join the vocabulary automatically.

## Dungeons: `scripts/dungeon/`

`DungeonMap` makes the node chart from a seed. `Stitcher` chains tiles door to door inside a node: all three appear in random order before any repeats, leftover doorways become dead ends with loot or get rubbled over. Same seed, same dungeon.
