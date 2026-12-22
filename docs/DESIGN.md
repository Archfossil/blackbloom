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
- No feints: only AI would ever face them. A swing, once started, is committed.
- Changing target: a tap of B / F while locked on takes the nearest visible foe you haven't locked since you last locked on; when you've been round them all it starts over. Held longer than `TAP_TIME`, B is for orders.
- Flanks: a hero locked onto one foe blocks (or parries) anything from another foe to the left with a Left guard, to the right with a Right guard, whatever the swing. "Flank" is anywhere outside the front 90 degrees (`FRONT_ARC`), behind included. Denizens can't do this, so surrounding them pays.
- Out of stamina: slow weak lights, no dodges, until 35% is back.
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

Heroes get their numbers from a character sheet: see [SMGS.md](SMGS.md).

**Reading a duel.** The foe's ring is on their body, yours on yours. The locked camera (constants in `camera_rig.gd`) turns inward so the two sit side by side at nearly the same height; `Hud.RINGS_APART` keeps them from overlapping when walls squeeze it. Stick-forward still means "towards the foe". Flank attacks show as a petal on that side of your own ring.

Everything that moves a body writes to an `Intent`. Player, partner AI and denizens use the same one, so co-op means sending Intents, not rewriting combat.

### Falling, crawling and being carried

At 0 health a hero goes down but can still crawl (`CRAWL_SPEED`). They bleed out in 40 seconds (`BLEED_OUT`).

1. **Stabilize.** Hold interact beside them for 2.5 seconds. They stop dying. Any healing gets them back on their feet with what it healed: Mend, Lay on Hands, Field Dressing, the Mending boon.
2. **Carry.** Press interact to lift them, and again to put them down. You walk at 70% pace, and being staggered or downed drops them.
3. **Hand over.** Porters wait at the entrance. A hero carried there, or who crawls there, is safe and out of this level. They're in the next one with 25% health.

- In a secured node the porters fetch anyone stable, so you can leave without carrying them.
- You stay with a fallen hero until you swap. Holding interact with nobody standing gives in, and whoever is still inside dies.
- AI heroes stabilize the nearest fallen friend, and carry once the fight is over or you call a retreat. On firm Hold or Retreat they leave the fallen alone.

**Getting out** (`NodeLevel.go_out`). With no fight on and nobody down, the party goes through a door as one. Otherwise:

- The hero using the door gets out, with whoever is standing within 6 m (`GATHERED`). The prompt names who stays.
- You then play on as someone still inside: a standing hero if there is one, or else a fallen one. The same happens when your hero dies or is handed over.
- Once a hero has gone on through the far door, the fallen can crawl or be carried to that one too, and the run continues from the far side.
- In co-op, a player with nobody left inside will spectate. `_take_over_inside()` is the place for it.

**No mercy.** Denizens ignore the fallen while any hero in the level stands. After that, those hunting the party wait 1.5 seconds (`MERCY`), then walk up and finish off whoever they can see. The blow takes as long as any heavy, so crawling out of reach or out of sight can save you. If the party is all down, everyone still inside dies after 40 seconds anyway (`LAST_CRAWL`).

### Class features: `scripts/combat/class_features.gd`

Strength is in `HeroKits.FEATURES`: dice become their average, and a tabletop point becomes 8 health, like everything else. `SWAPS` puts a class's own abilities in place of the body's.

| Class | Feature | In a duel |
|---|---|---|
| Paladin | Divine Challenge (for War Cry) | One foe within 10 m. It goes for the paladin for 3 s and prefers them after. Attacking anyone else, hit or miss, costs it 32 health, at most every 6 s |
| Paladin | Lay on Hands (for Second Wind) | A pool of 40 health, by touch, for the worst hurt or yourself. The fallen come first, and it gets them up |
| Fighter | Battle Stamina | Second Wind in two thirds of the time, for 48 instead of 40 |
| Cleric | Divine Healer | Mend restores 44 instead of 28 |
| Rogue | Sneak Attack | +28 on a clean hit, at most every 6 s, if the foe hasn't noticed them or a friend stands within 2.5 m of it |
| Ranger | Favoured Quarry (for Barbed Arrow) | One foe, seen through walls: +20 from heavies, +10 from light blows, arrows and thrown weapons |
| Wizard | Arcane Recovery (for Hush) | Once per camp, clears every cooldown and refills stamina |

What's been used is in `Fighter.spent`, carried between nodes and cleared by camping. AI heroes use all of them, and don't waste a challenge or quarry on minions.

**Last stands.** Some heroes keep fighting for a few seconds after their health runs out, then go down: Fighters for 8 (Last Stand), orcs for 5 (Relentless). Once per camp. Tune `LAST_STAND` and `LINEAGE_STAND` in `hero_kits.gd`.

### Exhaustion and Dread

Two conditions with the same effect. Each point, up to 10 for both together, costs 2.5% (`STRAIN_COST`): less damage dealt, more damage taken, longer cooldowns, slower disarming, worse trap spotting.

| | Comes from | Goes away |
|---|---|---|
| Exhaustion | 2 for going down, 0.1 a minute | Camping |
| Dread | 1 each time the dread meter fills | Only by leaving the dungeon |

**The dread meter** is each hero's own, the violet bar under their stamina. It fills in the dark and empties in the light, and brightens while it's filling.

| Where you are | Effect |
|---|---|
| No light at all | Fills in 150, 110, 75 or 45 seconds, by Tension tier (`DREAD_FILL`) |
| Crouching with a hooded lantern | Fills at half that speed |
| Lantern out | Empties in 2 minutes |
| Holding a torch, or right beside a wall torch | Empties in 30 seconds (`DREAD_EASE`). Less the farther you are |

Tension only speeds up the filling. Camping empties the meter, but keeps the points.

This Exhaustion isn't the short "out of stamina" state in the list above.

### Damage types

Every blow, shot, spell and trap has one of the wiki's damage types. A monster's come from its stat block: **vulnerable** doubles the damage, **resistant** halves it, **immune** stops it. A word over its head says so when it happens. A weapon's type is `type` in `data/weapons.gd`, with `thrust_type` for a Low thrust; a monster's is its attack's. So a mace breaks skeletons, and arrows rattle off them.

### Friendly fire: `scripts/combat/friendly_fire.gd`

Heroes hurt each other with swings, shots, throws and bursts, for half damage, stagger and effect time (`SHARE`). Denizens don't hit their own.

- A friend squarely between you and your target takes the blow. Otherwise the target is hit first, then whoever is nearest.
- Friends get the benefit of the doubt: a narrower arc, no extra reach, and a shot has to really touch them.
- A friend's blow can be blocked or dodged, not parried. Your own bursts never hurt you, but your glyph does if you stand on it.
- Lightning only jumps to foes.
- **What you see.** Amber body and name: a swing or shot from here would hit them. Red: one is on its way. Companions between the camera and you, or you and your foe, turn see-through (`CameraRig.FADE`), less so while you could hit them. With a wall at your back, you and any companion near the camera do too.
- **What AI heroes do.** They pick a direction that misses friends, step round if there isn't one, leave a clear lane for shots, and hold back spells that would catch someone. They step out of a friend's swing or spell after a moment to notice it, so quick blows still land.

## Party orders: `scripts/control/squad.gd`

Hold B / F and the D-Pad gives orders to every AI hero. The same order again is its second, firm phase. Each hero's `AllyBrain` holds and carries out their own order; `Squad` hands them out.

**Who.** LB + B (Alt + F) turns the D-Pad into a picker: the other heroes in party order on left, up and right, and Down is always everyone. The choice (`Squad.selected`) sticks until you pick again, or until that hero falls, leaves or becomes the one you drive; that is only noticed when you next press B, so an order for one hero never spills onto the rest. An order counts as a repeat when everyone receiving it already has it from you.

| Order | First | Again |
|---|---|---|
| Hold | Wait. Released by a fight that starts after the order, and once the node is secured | Wait regardless; only defends itself within 3.5 m |
| Move forward | The best talker of those sent sneaks ahead and parleys. If they won't talk, those sent come back | The hardest to kill walks ahead and attacks each pack on sight |
| Regroup | Walk back, fighting only what's on them | Sprint back, ignoring foes |
| Retreat | Back off to the entrance, guard up, and make a stand there | Pauses to confirm. Sprint out and leave the level |

- The front hero stops `MAX_LEAD` (11 m) ahead of the player, so you're never left behind. With every pack dealt with, they go to the exit.
- AI speakers use the same `ParleySession` as you, but never spend coin.
- With somebody down, AI heroes on any soft order see to them first.
- AI heroes don't set off traps. Sent forward, they spot them for you.
- After a rout, heroes who got out are safe (`Fighter.escaped`). If everyone still inside falls, the fallen die, the survivors take over the run, and it counts as a retreat.
- Arriving by casing puts the party on a soft hold. Once regrouped, they follow.

## Denizens: `scripts/control/`

Each belongs to a `Pack` with one disposition and one decision. A pack that spots you usually **challenges** first and gives you about 9 seconds to talk, back off or draw. Very hostile or Bloom-touched packs skip that.

Only one denizen attacks a given hero at a time (two from Tension 50). Others circle.

Sight depends on your light: standing with the lantern out, near a wall torch, or crouched with it hooded. Wall torches can be snuffed. Walls muffle noise.

- **Goblins** talk, in Skritt.
- **Bandits** talk, in Madaic. At half health one may give up and run (60%), unless their captain is standing.
- **Orcs** here are the Bloom's own. They can't speak or be spoken to. They charge from a distance, and may repeat the last words of someone they killed. Orc heroes are a people, and nothing like them.

Goblins hold the first layer, orcs the gate, and any of the three the nodes between.

The Harrow Barrow has its own, and they never turn up in the endless dungeon:

| | What to know |
|---|---|
| Giant Rat | Dies to any real blow. One more of them may attack at once |
| Skeleton | Weak to Crush and Radiant, resists Pierce |
| Zombie | Slow. Gets up once, unless a heavy, an ambush or Radiant killed it |
| Ghoul | Fast. Its heavies stagger for longer |
| Bloom Ooze | Lies unseen until you're within 3 m or someone spots it. Slash and Shock split it while it has 80 health or more. Each hit takes 24 off your maximum health |
| The barrow-king | Talks, even In Bloom. His Low thrust takes as much off your maximum health as it hurts |

Lost maximum health comes back when you camp, and draining always leaves a quarter of it.

**Omen moves.** After 6 seconds of fighting (`OMEN_AFTER`), a pack may spend a point of the dungeon's Omen, once: more rats, zombies, a ghoul or an ooze arrive, the king calls two skeletons, or a fallen skeleton stands again. Bones that were crushed or burnt by Radiant stay down.

Tune: stats and AI skill in `data/enemies.gd`, senses at the top of `enemy_brain.gd`.

## Node phases: `scripts/dungeon/node_level.gd`

| Phase | What it's for |
|---|---|
| Casing | Scout marks foes and disarms traps from a distance; Mage dispels wards; Ranger reads tracks; Warrior can smash traps, or charge in to cover with To My Side. Useful abilities get a blue frame. |
| Loud | The alarm is up. Everyone you marked takes +25% damage for 25s. |
| Secured | All dead, gone or bought. Camp here from the chart: health and Exhaustion recover, Dread doesn't. |

Leaving without securing counts as **bypassed**: you can move on but not camp. Doing it unseen lowers Tension.

**Doors** (`dungeon_door.gd`). The exit has a glowing bloom and cold light, and won't open mid-fight. The entrance has a lantern and works at any time. Retreating through it costs 10 Tension (`Tension.RETREAT`), free once the node is clear. The node remembers you: the dead stay dead, opened chests stay open and sprung traps stay sprung.

**Traps** (`trap.gd`). Once spotted, anyone can hold interact to disarm one silently. Being hit resets the hold. Seconds per hero are `disarm` in `data/characters.gd`:

| | Tripwire | Spikes | Ward |
|---|---|---|---|
| Scout | 0.9 | 0.9 | 1.1 |
| Ranger | 1.5 | 1.5 | 2.6 |
| Mage | 3.0 | 3.0 | 1.0 |
| Warrior | 3.2 | 3.2 | 3.6 |

The Scout's Deft Hands does it instantly from up to 10 m.

How far off a hero notices a trap depends on PER, their light, their conditions and their pace: sprinting cuts it to 35% (`SPRINT_SIGHT`). A tripwire also gives the dungeon 1 Omen.

**Light** (`run_state.gd`). Lanterns or one torch, burning in real time while you're in a level. G swaps, or LB + R3.

| | Lasts | Spare at the start | Reach | Spotting traps | Stealth | Hands |
|---|---|---|---|---|---|---|
| Lanterns, one on every belt | 30 min | 1 filling | 6.5 m | 0.85x | Can be hooded by crouching | Free |
| Torch, one for the party | 10 min | 3 | 16 m | 1.6x for anyone within 8 m of it | Bearer always in full view | One |
| Nothing | | | | 0.3x | Hard to see | Free |

- Whoever lights the torch holds it, and keeps it when you swap hero. If they fall or leave, someone standing takes it up.
- With a torch lit the lanterns are out, so heroes far from it are in the dark.
- A new one lights itself while you have spares. Chests sometimes hold more. Both will be bought in town.

What a torch costs its bearer (`one_handed` in `data/weapons.gd`), besides blocking at 1.5x the stamina:

| Weapon | Lost |
|---|---|
| Sword and shield | Shield Bash, Brace |
| Twin daggers | One blade: 20% less damage |
| Staff | Magic stance, 30% less damage |
| Bow | Shooting, every arrow ability, 30% less damage |

**Patrols** (`node_level.gd`). Every 5 minutes, unless the node is secured, a patrol comes in by the door farther from you, walks every room and leaves. The higher the Tension, the worse it can be. Sometimes it's only footsteps outside.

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

## Shrines and Omen: `scripts/dungeon/shrine.gd`

A shrine offers two boons for the next node you haven't seen, or the Nemesis ritual below; you may take one, or walk away. The first node always has one, later ones half the time, the surface and the gate never. The chart marks them with a violet diamond. A shrine left in a secured node is out of reach.

Taking a boon gives the dungeon Omen. When you first enter a new node the dungeon spends up to 3, and keeps the rest. So the boon and the danger it paid for usually meet you in the same place.

| Boon | Omen | Next node |
|---|---|---|
| Gilded Road | 1 | Two more chests |
| Soft Tread | 1 | Steps carry a third as far |
| Red Edge | 2 | Party attacks +25% |
| Stone Skin | 2 | Party takes 20% less |
| Mending | 2 | Full health on entry; each fallen hero rises once |

| The dungeon buys | Omen | Effect |
|---|---|---|
| Gathered Host | 1 | More denizens |
| Laid Snares | 1 | Far more traps |
| Blood Frenzy | 1 | Seeing a friend die: +30% damage for 8s |
| Champion | 2 | A pack has its leader with it |

Tension is separate: it's how awake the dungeon is, and it moves with what you do. Omen only ever comes from a bargain. Tune in `data/boons.gd` and `data/omens.gd`.

## The Nemesis: `scripts/data/nemeses.gd`

The dungeon's Tension given a body: one hunter that always knows where the party is and can't be killed for good. Only the Hound Below so far.

**Calling it.** A shrine offers *Call the Hound Below* instead of a boon, at Charge 2, 4 or 6. A point of Charge is 5 Tension (`PER_CHARGE`: the tabletop's d20 is this meter's 100), and the dungeon must keep at least 5. The Tension drops at once. It costs 10 coin a point of Charge, and ten minutes of light, torch after torch if need be (`Run.pass_time`). A second ritual feeds the one that walks: more Charge, same shape. It stays with the run until you descend.

**How strong.** Level 1 plus half the Charge, rounded up. Health is four times that level's baseline plus 10 a point of Charge, times 8, so Charge 4 is a level 3 monster with 1216 health. Damage, armour and accuracy are the level's baseline numbers.

**The hunt.** Every 5 minutes in a level, secured or not (`Run.hunt_in`), it may find you: a d4 against the number of checks since it woke, plus 1 for the Hound's Scent of Fear. By the fourth check it always comes, in by whichever door is farther from you. Light, sneaking and Vanish don't hide you from it.

| | In a duel |
|---|---|
| Bite | Pierce. A heavy bite staggers for 1.2 s, for being knocked down |
| Pack Leader | 25% more damage to a hero who is staggered |
| Pounce | It rushes in from 3.5 to 9 m, like an orc's charge |
| Howl | Once a fight, within 25 m: a dread meter fills by 0.7, less 0.1 per point of Wits, at least 0.2 |

- Fighting only the Nemesis doesn't raise Tension, it doesn't stop a node counting as secured, and the far door still opens: running for it is a choice.
- It never parleys, and it leaves the fallen alone while anyone stands.
- Leaving a node doesn't heal it.

**Putting it down.** At 0 health it falls apart and sinks into the floor, and the hunt starts over. Each time, the Tension drops and it leaves Flora, worth less each time:

| Time | Tension | Treasure |
|---|---|---|
| First | Its whole Charge | A piece per point of Charge |
| Second | Half | One piece |
| Third | 5 | One piece |
| After | Nothing | Nothing |

The quality is Good up to Charge 2, High to 5, Amazing from 6.

## Language and parley: `scripts/parley/`

Goblins speak **Skritt**, a street slang. Bandits speak Madaic: you always follow them, but good answers move them less (`STUBBORN` in `parley_lines.gd`). Orcs don't talk. Every Skritt word has one permanent foreign form. Words you've learned read as English, and they persist between runs.

Each turn the spokesperson speaks from a hidden mood: proud, greedy, nervous or curious. Follow about half the line and you can see the mood. Answer it well (honour, tribute, calm, a tale) and disposition climbs; at 25 or so, asking for passage becomes a good bet. Asking about a word costs a turn but teaches you some. Word stones in the dungeon teach more.

Exhaustion and Dread lower your chance of being granted passage by 1% a point.

Fluency also decides how well your own words land. Wits speeds learning, Charisma helps every approach, Might helps threats.

Odds from 1000 simulated talks each, at low Tension:

| | No words | Fluent |
|---|---|---|
| Scout to goblins | 56% | 99% |
| Warrior to goblins | 24% | 96% |

Bandits, where words don't matter: Scout 80%, Warrior 67%.

Add lines in `parley_lines.gd`; new words join the vocabulary automatically.

## Dungeons: `scripts/dungeon/`

`DungeonMap` makes the node chart from a seed. `Stitcher` chains tiles door to door inside a node: all three appear in random order before any repeats, leftover doorways become dead ends with loot or get rubbled over. Same seed, same dungeon.

## The Harrow Barrow: `scripts/dungeon/barrow/`

A contract: one hand-made dungeon with its own chart (the wagon and the barrow), its own patrols and one goal. Steward Venn pays 100 to have it banished. It starts at Tension 40 (`Run.CONTRACTS`).

`BarrowLevel` is a `NodeLevel` that lays eight fixed rooms with `Stitcher.fixed()` and overrides the hooks for arrival, patrols, camping and leaving. `NodeLevel.open()` picks the class.

| Room | What's in it |
|---|---|
| The Mound | Open sky. The way in and out |
| The Long Passage | A lintel that falls and a floor that gives way |
| The Ossuary | Three skeletons standing still. Searching the niches, or a loud noise, wakes them. From Tension 50 they don't wait |
| The Rat Warren | Off to the side. Rats, a nest with gold in it, and a tunnel to the well for Small heroes |
| The Hall of Kings | Three paintings of the king's life. Press the three faces in that order for the alcove. A wrong one costs Tension and wakes the hill |
| The Embalmers' Room | Bar the door with everyone inside and you can camp. A patrol leaves a barred door alone 60% of the time, or else breaks it down in 20 seconds |
| The Bloom Well | The ooze, and a frost glyph that wakes at Tension 50 |
| The King's Chamber | The king, up to two zombies (none for a party of three, one for four, two for five), and the black flower |

**Cutting the flower** takes 4 seconds, even mid-fight, and ends it all: the dead crumble, Tension drops 40, and the flower's place becomes the way out. Clearing the rooms isn't enough, though each one lowers Tension. Retreating keeps everything you've done and costs 10 Tension as usual.

**The duel** (`Pack.begin_duel`). Talk to the king and offer to fight him alone; it's harder than getting passage out of a goblin. Studying his painting tells you his name, worth 30 disposition. While it lasts nobody else can hit or be hit by him. At half health he kneels, and he and his court stand aside. If the champion falls or goes more than 14 m away, or anyone else strikes his court, everyone fights.

**Treasure** is named pieces with a type and a quality (`Run.finds`), worth 25, 50 or 100 each. Selling them waits for the town.
