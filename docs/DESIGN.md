# Design and tuning

How the slice works today and where the numbers are. The [white sheet](WHITE_SHEET.md) is the long-term vision; where the two disagree, this file describes the code.

## Art direction

Every asset is made by code: models from Blender scripts (`tools/models.sh`), materials as shaders or baked procedural textures, effects as particles. No asset packs. CC0 textures may be used as references or baked into our own variants.

- **The world:** low-to-mid poly, chunky shapes that read at a glance, worn procedural materials, and the mood carried by light: torch shadows, volumetric fog, global illumination, particles and weather. Light and atmosphere before detail.
- **The weight:** fighters should feel physical. Heavy swings carry momentum and commit you; blows shove and unbalance by their direction and weight; staggers have visible stumbles and recovery steps; gear and cloaks swing; the fallen crumple as they fell. But animation stays in charge, so telegraphs stay readable and co-op stays in sync: authored key poses, procedural motion over them (planted feet, leaning into turns, head tracking), and physics layered on top. Not a fully simulated body.
- **Out of scope:** photorealism, and hand-keyed animation at a large studio's polish.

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

### Ranged stance: bow and crossbow

Special 1 switches between melee and ranged. In ranged stance the direction picks the shot, and you can't block or parry.

| Direction | Ranger (bow) | Wizard (light crossbow) |
|---|---|---|
| High | Head shot: 1.35x damage | Aimed bolt: 1.3x, slower |
| Left | Snap shot: fast | Quick bolt: fast |
| Right | Snap shot: fast | Quick bolt: fast |
| Low | Leg shot: slows | Leg bolt: slows |

The battle staff's magic shots (fire, frost, lightning, stone) are no longer on any hero. Arrows and bolts can be blocked, by a guard that matches their direction. Tune in the `ranged` blocks of `data/weapons.gd`.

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
- **The dead** can be carried too, and need no stabilizing. A body carried out (or lying in a node that's secured, where the porters fetch it) goes back to town for the healer. A body left in a dungeon that's still awake is lost. The AI carries the living first, and bodies only while denizens remain.
- You stay with a fallen hero until you swap. Holding interact with nobody standing gives in, and whoever is still inside dies.
- AI heroes stabilize the nearest fallen friend, and carry once the fight is over or you call a retreat. On firm Hold or Retreat they leave the fallen alone.

**Getting out** (`NodeLevel.go_out`). With no fight on and nobody down, the party goes through a door as one. Otherwise:

- The hero using the door gets out, with whoever is standing within 6 m (`GATHERED`). The prompt names who stays.
- If you got out and anyone is still standing inside, you're asked (`stranded`): one of them makes a **daring escape**, played by you, or you leave them to the dark. Left, they're **lost**: no body comes home, and there's nothing for the healer to raise. Anyone down or dead inside when the last standing hero leaves is lost too: the downed get no escape.
- When your hero dies, or is handed over to the porters while others are still in the fight, you play on as someone still inside: a standing hero if there is one, or else a fallen one.
- Once a hero has gone on through the far door, the fallen can crawl or be carried to that one too, and the run continues from the far side.
- Sharing a screen, a player whose hero is out or dead takes a hero nobody holds. With none free, they watch another hero inside until the level ends (`PlayerController.watch`).

**No mercy.** Denizens ignore the fallen while any hero in the level stands. After that, those hunting the party wait 1.5 seconds (`MERCY`), then walk up and finish off whoever they can see. The blow takes as long as any heavy, so crawling out of reach or out of sight can save you. If the party is all down, everyone still inside dies after 40 seconds anyway (`LAST_CRAWL`).

### Class features: `scripts/combat/class_features.gd`

Strength is in `HeroKits.FEATURES`: dice become their average, and a tabletop point becomes 8 health, like everything else. 
| Class | Feature | In a duel |
|---|---|---|
| Paladin | Divine Challenge (for War Cry) | One foe within 10 m. It goes for the paladin for 3 s and prefers them after. Attacking anyone else, hit or miss, costs it 32 health, at most every 6 s |
| Paladin | Lay on Hands (for Second Wind) | A pool of 40 health, by touch, for the worst hurt or yourself. The fallen come first, and it gets them up |
| Fighter | Battle Stamina | Second Wind in two thirds of the time, for 48 instead of 40 |
| Cleric | Divine Healer | Mend restores 44 instead of 28 |
| Rogue | Sneak Attack | +28 a die on a hit with a Finesse, Precision or ranged weapon, at most every 4 s, if the foe hasn't noticed them, is guided or blinded, or a friend stands within 2.5 m of it |
| Ranger | Favoured Quarry (on Y, the bar once there are cantrips) | One foe, seen through walls: +20 from heavies and shots, +10 from light blows; a d8's worth for a Monster Slayer on what they hunt |
| Wizard | Arcane Recovery | When a node is secured, a Burned mana die back (two at level 5), once per camp |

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

Every blow, shot, spell and trap has one of the wiki's damage types. A monster's come from its stat block: **vulnerable** doubles the damage, **resistant** halves it, **immune** stops it. A word over its head says so when it happens. A hero holding a catalogue weapon swings its types (below); otherwise a weapon's type is `type` in `data/weapons.gd`, with `thrust_type` for a Low thrust; a monster's is its attack's. So a mace breaks skeletons, and arrows rattle off them.

### Rolled damage, each way by the weapon

Blows aren't fixed. Every hit lands evenly between 75% and 125% of its usual weight (`Weapons.SPREAD`, rolled in `Fighter._start` with the fighter's own RNG, after the multipliers and before what's added flat: a style, Vigour's share of it, a ranged bonus). Monsters roll too. Averages don't move. Nothing is shown as dice: the backpack's item card gives each way's range in plain numbers, and your own hits put a small number off the upper right of your reticle (or over whoever you hit when you aren't locked on), a little larger and gold for a heavy. The number is what came off, after armour and wards (`Events.damage_dealt`, relayed online so each guest sees their own); when a rule drops the foe outright (a minion, an ambush on the unaware) it's still the blow's own damage through the same armour, not the foe's whole health. Nobody else's numbers show.

A catalogue weapon in a hero's hand also sets how hard each direction lands and what type it is, from its damage text (`Weapons.profile_of`, kept on the hand by `Catalog.hand`): a blade that cuts and stabs ("Slash or Pierce") is even all round, ×1.1 top, ×1.0 side, ×0.9 down, its first type from above and the sides and its second low; a cutting edge (Slash, and Rend) ×1.2, ×1.0, ×0.4; a crushing head ×1.2, ×1.0, ×0.3; a point ×0.6, ×0.7, ×1.2. These replace the direction's damage share only (`Weapons.swing`); reach, arc and how many a blow can hit still come from `TOP_MOD` and the rest. A mace is the thing to bring down on a head, and a spear is the thing to thrust.

The card's table (`ItemCards.blows`) runs the same sums as the swing: the kit's light or heavy blow, the profile, the hand, `damage_mult`, Vigour and a torch in the other hand, the spread, then the style. It leaves out what comes and goes in a fight: tiring, a chain's later blows, the saddle, blessings, curses, an oil's separate hit. A test checks the two agree each way. The tests turn rolling off (`Weapons.rolling`) so numbers come out the same every run.

A stat block's "resistant unless magical" is `resists_mundane`; `silver_bites` marks the ones whose stat block names silver too, for Monster Lore (a Silvered arrow counts as magic anyway). `Fighter.type_share` halves those types unless `_magical(source)`: a hit through `take_magic` (spells, oils, reagents, heritage magic), a Silvered arrow, or an attacker under Sacred Weapon, Searing Smite or an oil. Damage that should count as magic calls `take_magic` instead of `take_damage`.

### Diseases: `scripts/data/disease.gd`

`Disease.DATA` holds each one (only Rat Fever so far). A monster carries one as `data.disease` (the Rat King). `Fighter.disease` holds a hero's while a level runs and the party member's `disease` between levels (`Disease.carry_in`/`carry_out` in `NodeLevel`). `Disease.bitten`, after `Alchemy.oiled` in the blow, rolls the save once per hero for each biter (its `bit` meta). Rests call `Disease.shake_off` (on the tray through `Journey.hero_test` when there's a road, else a quiet roll) and keep the Exhaustion with `after_rest`: `JourneyLevel.rest_party` and `Run.rest`. Lay on Hands counts it as an ailment (`ClassFeatures._ailing`); `main._healer` cures it for `HEALER_PRICE`; the HUD lists it with Exhaustion.

### Ammunition: `scripts/data/ammo.gd`

A case is gear with a count: `{kind: "gear", name, shots}`, full without `shots`; `Ammo.CASES` gives each the weapon group it feeds (the ranged mode's `label`), what it holds and its price. Only a fighter with a pack and a sheet counts (`Ammo.counts`). `Fighter._land_attack` calls `Ammo.spend` after any shot that isn't `magic`; `can_shoot` asks `Ammo.has_shot`, so Ready Bow refuses and `AllyBrain` stays in melee when it's dry. `NodeLevel.short_rest` calls `Ammo.recover` (half the fighter's `loosed` meta); `Run.rest` and the road's morning call `Ammo.fletch_party`. `Ammo.show` sets the arrows on the rig's quiver (`Rig.show_arrows`), from `Exploits.refit` and every spend. `main._ammo_shop` is the outfitter's shelf.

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

**Omen moves.** After 6 seconds of fighting (`OMEN_AFTER`), a pack may spend a point of the dungeon's Omen, once (`enemies.gd` `omen_move`, spent in `NodeLevel._spend_omen`). Counts are rolled on the level's dice.

| People | Omen move |
|---|---|
| Giant rats | 1d6 more pour out of the walls |
| Zombies | 1d4 more shamble in |
| Skeletons | A fallen one stands again, unless it was crushed or burnt by Radiant |
| Ghoul, Bloom ooze | One more |
| The barrow-king | Two skeletons climb out of the walls |
| Goblins | Scatter: every goblin darts off at once |
| Hobgoblins | Form Up: they close up beside one another |
| Bandits | Ambush: 1d4 more step out of hiding |
| Orcs | Blood Frenzy: for the rest of the fight, an orc that sees a friend fall swings a heavy at once |
| Wolves | Howl: 1d4 more arrive 6 seconds later, from the far way in |
| Giant spiders | Drop: spent as the fight starts, not after 6 s. It lands on a hero, who staggers for 1.5 s |

**Moves you can see coming** (`scripts/combat/monster_moves.gd`). A wiki save is a wind-up in the cast state (`Fighter.monster_cast`): a blow that staggers the monster spoils it, and a hero who dodged in the last 0.6 s (`"dodged"`) is clear of it. The zombie Grabs and the ooze Engulfs from beside you; the spider Webs from 3 to 9 m.

**Held** (`MonsterMoves.hold`, the `"grabbed"` effect, `Fighter.held_by`/`holding`/`hold_kind`): no moving or dodging, for at most 3 s. A dodge press is a wriggle that takes 0.4 s off, and 0.1 more a point of Might. A friend's blow on whatever holds you frees you; a friend beside you cuts a web four times as fast. A zombie's Slam on whoever it holds does 45% more; inside an ooze it's 24 Toxic a second. AI companions wriggle.

**Traits.** Wolves' Pack Hunter: 15% more with another wolf on the same hero. Hobgoblins' Shield Wall: 2% armour for each beside it, up to two. Goblins are Slippery: they hop back out of reach after their turn. A goblin Boss or orc Warchief standing raises the rest's ATK by 1, which is (ATK+1)/ATK more damage; a Hobgoblin Warlord raises only the hobgoblins' (`raises_only`). Hobgoblins never break and run: they aren't Minions and don't yield.

**Elites of their kind** (`upgrade` in `Enemies.DATA`, `Enemies.data_now`). A monster's wiki Elite section applies to any of its kind that appears while Tension is at least ten times its "Tension N+": checked as it appears (`NodeLevel._add_foe`), never mid-fight. Its body, trim and skin lean a quarter toward Bloom purple, and its eyes glow purple.

| Kind | From | Elite |
|---|---|---|
| Skeleton | 50 | Reassemble: one fallen to anything but Crush or Radiant gets up 1 time in 3, after 3 s, with a quarter of its health (`NodeLevel._reassemble`) |
| Skeleton Archer | 50 | Its Pinning Shot (Low) comes three times as often as each other shot |
| Bloom Ooze | 60 | +7 health (×8, ×Grit); a weapon that hits it corrodes: 5% less a blow, up to 15% (`Fighter.corroded`, `MonsterMoves.corrode`). Shots and spells don't. A rest in the dungeon or the outfitter (5 coin a point) mends it, and it goes with the hero between places |
| Giant Spider | 60 | +6 health; its bite Blights (the ooze's drain, 24 max health until camp) |
| Zombie | 60 | +5 health; its Slam Blights |

**Skeleton Archers** (`grave_bow`, `EnemyBrain._keep_distance`) shoot a longbow (24 m), stepping back from anyone within 2.5 m. After 1.5 s of that they draw a rusted knife, and keep to it until there's 4 m of room. The Low shot is the Pinning Shot: slowed 3 s. Each direction of an AI's shot now follows its `dirs` weights (`Brain.fight_at_range`). Two guard the far corners of the barrow's Ossuary.

**Volley** (`Pack._volley`, `EnemyBrain._loose_volley`). Every 15 s of a fight, the first hobgoblin calls it on the hero nearest it. Every hobgoblin within 9 m of it that can see that hero and has no hero within 2.5 m draws its bow (`hob_sword`): a shout, 0.8 s to the word, then one heavy shot each, which can be blocked. Then the bows go away.

**Hobgoblin Warlord.** From Tension 70 (the wiki's Profile 7+), a goblin warband led by a Boss that has hobgoblins in it is led by the Warlord instead (`Enemies.compose`): level 4, 40 HP, DEF 16, ATK 17, 2d8+2.

Tune: stats and AI skill in `data/enemies.gd`, senses at the top of `enemy_brain.gd`.

## Node phases: `scripts/dungeon/node_level.gd`

| Phase | What it's for |
|---|---|
| Casing | Scout marks foes and disarms traps from a distance; a Wizard's Dispelling Touch unmakes wards; Warrior can smash traps, or charge in to cover with To My Side. Useful abilities get a blue frame. |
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

**Light** (`run_state.gd`). Lanterns or one torch, burning in real time while you're in a level. G, or LB + R3: a tap swaps torch and lantern, or with only one of them douses it and lights it again; a 0.4 s hold douses whatever is lit, or lights again what was doused (`Run.douse_or_relight`, `Run.doused`). Doused light keeps its time, and a torch found while dark on purpose isn't lit.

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
| Bloodlust | 1 | Seeing a friend die: +30% damage for 8s |
| Champion | 2 | A pack has its leader with it |

Heroes add to it too: `Journey._omen` asks the player on a failed check, after Luck and Seize the Day, how many Omen dice to call on (from the fewest that could save it up to `Run.OMEN_MOST`, or none), each one rolled into `Run.omen`; a 1 sets `Run.reckoning`, and `Run.settle_omen` then lets `Omens.buy` spend past `LIMIT` once. With nobody to ask (`Journey.chooser` unset: tests and playthroughs) `Run.omen_call` decides. The pause menu's "Luck and Omen" (`Main._choose_omen`) turns the questions off: `Run.ask_omen` off is never Omen.

Tension is separate: it's how awake the dungeon is, and it moves with what you do. Omen only ever comes from a bargain. Tune in `data/boons.gd` and `data/omens.gd`.

## Treasure and Factions: `scripts/data/treasure.gd`, `scripts/data/factions.gd`

Loot is named pieces of Treasure (`Run.finds`), each of one of the wiki's ten types and five qualities. Coin is only what you spend in the dungeon: tribute and rituals.

| Quality | Reduced | Base | Favoured |
|---|---|---|---|
| Junk | 0 | 5 | 10 |
| Low | 10 | 25 | 50 |
| Good | 25 | 50 | 100 |
| High | 50 | 100 | 200 |
| Amazing | 100 | 250 | 500 |

- **Chests** hold one piece of a random type and a few coin. The quality climbs with Tension: mostly Junk and Low when the dungeon is quiet, with Good, High and now and then Amazing as it wakes (`Treasure.quality_for`). Denizens still drop coin.
- **Backpacks** (`scripts/core/backpack.gd`, items in `scripts/data/items.gd`). Each hero has a grid 5 squares tall and half their STR score wide, rounded up, at least 3: Mott and Ysolde 4, Hrodna 7, Tamsin 8. Everything carried has a shape and must fit around everything else; it can be turned. Treasure's shape comes from its type (Stones and Coins one square, Heirlooms two, Flora a corner, Memento Mori an L, Enigmas an S, Anomalies a T, Vestiges a 2x2 block, Luxuries 2x3); quality never changes the size. Coin takes no room: it lives in the purse.
- **The figure.** Kit that is worn sits on a figure beside the pack, not in the grid: head, neck, body, arms, hands, waist, feet, two rings, main hand, off hand and two holster places (the wiki's Gear Slots). A fresh kit puts itself on; the rest (tools, pellets, the tabard) goes in the grid. Body armour and shield only turn blows while worn: with a shield in the kit, the body armour is 70% of its armour and the shield 30% (`Backpack.armour_share`). Weapons on the figure don't change the duel yet.
- **Light.** Spare torches sit in three tubes on the side of the pack, and flasks of oil in the lantern hanging under it (two). They go nowhere else, and a pack without a lantern takes no oil. A torch or lantern burning out is refilled from the bearer's pack first, then anyone's (`Run.spare`, `Run._refill`). Starting in town, the party buys its light; the endless dungeon (and a test that skips the town) starts everyone with a lantern, and three torches and a flask between them.
- **Finding things.** A find goes wherever it fits in the finder's pack, or the pack of the nearest standing friend it fits in. If it fits nowhere it stays on the floor as a pile (`TreasurePile`, `NodeLevel.stow`). The downed can't take anything. Holding interact on a pile packs what fits.
- **The open pack** (`CaseScreen`: I, or LB + View; also in the pause menu) pauses the game. Move with the stick, D-Pad or WASD (or the mouse); A picks up and places, Y turns, X drops on the ground, View packs it tight (biggest first), LB and RB look into the other heroes' packs, B puts back what's in hand or closes. Over exactly one thing, a placed piece swaps with it. A friend's pack can be reached into within 4 m. Beside the pack is a grid of ground: piles within 2.5 m are laid out on it when the pack opens, it's free space for sorting, and whatever is still on it when the pack closes is left as a pile at your feet.
- **Item cards.** Rest the cursor on anything for a quarter of a second (`ItemCard.DELAY`), or pick it up, and its card comes up beside the grid, on the side away from the cursor: its grade (an enchantment's tier, worn magic and its level, Masterwork, a Quality, or the catalogue's tier), name and kind, up to four numbers beside a slowly turning model of it, for a weapon a damage table (Top, Side and Down, light and heavy, as this hero lands them: see Rolled damage), what it does, its qualities as tags, and where it goes. The numbers and warnings are the pack owner's: a badge says "Needs level 3", "Needs Expert to work" or "Works for you", and treasure shows the best price a Faction in this town pays. What a card says is `ItemCards.card(item, proficiency, hero)`; `ItemCard` draws it and runs the picture, a SubViewport with its own small world; `ItemModel.build` makes the model from plain shapes (weapons and armour by name and catalogue entry, worn items by slot, treasure by type), magic glowing in its tier's colour. In split screen the card drops the picture. **Against what's worn:** `ItemCards.worn_against(item, worn, slot)` finds the piece it would replace ([slot, piece or {}]: the piece's first place, as a weapon's main hand, a free one of two alike first, or the place it's held over); `CaseScreen._against` leaves out a piece already worn or just taken off. `ItemCard.show_item(..., against)` marks the numbers with `ItemCards.compare` (a stat gets "+2"/"-1" or "was X" and a colour; blow rows get `light_delta`/`heavy_delta` from the middle of each range; `NOT_COMPARED` skips price and Quality) and fills `beside`, a plain ItemCard (no picture) headed "WORN NOW · BODY". The screen draws it under the main card if there's room, else beside it, else across the screen, never over the cursor, and not in split screen. The outfitter's panel uses `ItemCards.against_text`. The look is the backpack's chalk, not anyone else's: the structure (grade, name, numbers and picture, text, tags, uses) is all it borrows from item cards in general.
- **Losing it.** A hero who dies spills their Treasure and spare light where they fall; their kit stays on them. Piles left on the floor when the party leaves a node are gone, and so is whatever the dead or the abandoned carried out of it (`Run.lose_packs`).
- **The wagon.** In a contract, walking out through the entrance hands every piece of Treasure to the porters: it's safe on the wagon (`Run.wagon`) and the packs have room again. `Run.finds` is everything on the wagon and in the packs.
- **Selling** happens when the run ends well. You choose the buyer for each piece: a Faction that favours its type pays double, one that takes it reduced pays half, one that rejects it isn't asked, and the market pays Base Price for anything. Each piece starts on its best offer, and choosing it moves it to the next buyer. Once Faction Standing is in, who you sell to will matter beyond the price. The barrow's town has the Granges and the Saltway Company. The endless dungeon's town has two of the thirty Factions, picked by the run's seed.
- What the screens and the HUD call "worth" is the Base Price.
- If the party is lost, so is the Treasure.

## The Nemesis: `scripts/data/nemeses.gd`

The dungeon's Tension given a body: one hunter that always knows where the party is and can't be killed for good. Five shapes.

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
- Sprinting, with every player's hero running, the hunt's clock stands still (`NodeLevel.outrunning`): the wiki's Fast Pace.

**Which shape.** Each shrine's ritual raises one shape, by the level's seed (`Shrine.shape`). With a Cleric or Wizard in the party you choose among all five. Whoever kneels performs it (`Run.nemesis.sworn`). The Harrow Barrow (the embalmers' room) and Fernhollow's cellar (the bunkroom) each have a shrine for the ritual alone (`FixedLevel._ritual_shrine`).

| Shape | In a fight |
|---|---|
| The Hollow King | Slow. A zombie a point of Charge (at most 6) walks with him and falls when he's put down. Undead within 9 m shrug off half of any condition. Anything that dies within 9 m gets up in his court; a hero's body walks, then lies down again to be raised |
| The Stone Warden | A boss for a party of level 3 or more: no shrine offers it before then. Very slow; 1 off the hunt. Resists Slash and Pierce. Its blows push. Quake: a stomp, 4.5 m, Crush and knocked down unless dodged. Kept out of sight or 10 m off for 2.5 s, it bursts through the wall to 3.5 m from you |
| The Fallen Saint | Sworn against whoever performed the ritual: always goes for them, winding up 20% faster. When they fall, the Vow passes to whoever hurt it most. Halo: a light 9 m round it, which eases dread like a torch, and nobody in it can hide. Radiant. Penance: chains of light out to 18 m, held up to 2 s, less with Attunement |
| The Lantern-Eater | Within 9 m, the party's light reaches half as far. Out of the light, heroes do half damage to it. Snuff: once a fight, the burning light goes out and the next comes from the packs. Whispers like the Hound howls. Eldritch |

**Putting it down.** At 0 health it falls apart and sinks into the floor, and the hunt starts over. Each time, the Tension drops and it leaves its ritual's Treasure (the Hound Flora, the King Memento Mori, the Warden Vestiges, the Saint Ornaments, the Lantern-Eater Enigmas), worth less each time:

| Time | Tension | Treasure |
|---|---|---|
| First | Its whole Charge | A piece per point of Charge |
| Second | Half | One piece |
| Third | 5 | One piece |
| After | Nothing | Nothing |

The quality is Good up to Charge 2, High to 5, Amazing from 6.

## The Journey: `scripts/core/journey.gd`, `scripts/dungeon/road/`

The road between town and a contract's dungeon: a deck of Overworld cards (`JourneyCards`), each one an 8-hour leg and a stretch of open country to cross (`JourneyLevel`, the card's own tile in `scenes/tiles/road`, the country round it in `scenes/tiles/wild`). Two roads so far: the barrow's River Road (Waystone, Fellow Travellers, Rutted Road) and Fernhollow's Wolfswood (Crossroads Shrine, Deadfall, Woodcutters' Camp, Wolf Pack, and three side paths), each with its own camp. Forest tiles come from `tools/build_forest_tiles.gd`. Rolls on the road are hidden but real (no dice in a fight, and this isn't one): a hero's test is d20 + their attribute's modifier die + a d4 if trained (`Journey.hero_test`); the wagon's is d20 + Mobility, + the Guide. **Odds before a check:** `Journey.spread` is every total a check can reach (d20 high or low with advantage or disadvantage, plus `bonus_dice` and a flat bonus), before Luck, Omen and second chances; `chance` sums it against a DC, `percent` words it, `odds(who, skill, dc, adv, dis, flat)` adds the journey's own advantage (`_with_adv`, shared with `hero_test`) for a choice with one DC ("65% with advantage"), and `range_text` gives a graded check's middle 80% ("most rolls 9 to 20") for camp work, reading a Lost way and every Lifestyle. `main._heroes_who_can` takes the card's DC. No ": " in either, because a long menu label splits there. `dice_sources` lists where `bonus_dice` comes from, a line each; `odds_detail` (with the journey's `_adv_reasons` and `Heritage.counsellor`, which looks without spending) and `range_detail` are the panel text beside those buttons. Buttons carry only the chance or range; the dice and DC live in the panel. `MenuScreen` shortens a long "Name: text" label to its name even when the entry has its own detail, and shows both in the panel, unless another button in the list would shorten to the same name: then both keep their whole label, cut at the edge. So a list of like choices names what tells them apart before the ": " ("Trade, a venture of 50 coin: ...", "Work with STR (Athletics): ...", "Faction Work for X: ...").

- **A card's country** (`Wilds`, `scenes/tiles/wild`, built by `tools/build_wild_tiles.gd`): `JourneyLevel._lay_out` asks `Wilds.plan(seed, place, look, back)` for 5 to 10 road pieces (`LENGTH`) with the card's own tile (`event_tile()`, index `_event`) among them, then 1 to 3 side pieces (`SIDES`). Every kit piece is 24 m square, with openings in the middle of its sides; "Road" openings carry the road and "Path" openings lead off it. The card's own tile joins by its DoorS and DoorN. The seed is `Journey.ground(id)`, kept in `Journey.grounds`, so `info.back` (the way home) lays the same plan and reverses the road. `stitched()` is false for camps and towns, which keep their single tile. `_seal_doors` puts growth across every opening nothing joins, both ends included.
- **The rolling wagon** (`CaravanWagon`, an AnimatableBody3D): `road` is `Wilds.way` (each piece's entry, middle and exit); it moves `PACE` while a hero is within `NEAR`, stops for a hostile pack within `FIGHT_NEAR`, waits at `hold_at` (the card's place plus `HOLD_INTO`) while `JourneyLevel.blocked()`, and at the far end, with everyone standing near, calls `wagon_through` → `travel_on`. The RoadMark at the far end (`_on`, `_road_on`) raises `road_end` wherever the wagon is. `JourneyLevel.why_not_on` says why the party can't rush on (`blocked`, `_foes_about` within `FIGHT_REACH`, Break Rank), `met_on_the_way` uncovers what was rushed into, and `gather_at_fire` puts everyone round the camp's fire. `_reach_the_event` opens the card's blocking mark (`_event_mark`, the first non-fire `_mark`) once, when a player comes within `EVENT_REACH`. It moves by setting its transform with `sync_to_physics` off: synced, the physics body put it back each frame. It keeps the horses' `HorseBrain.wagon` up to date. Threats set on "at the wagon" come where it stands now.
- **The road chart** (`RoadChart`, a `MenuScreen` with the chart drawn beside its buttons): `RoadChart.steps(j, underway)` turns `behind` and `deck` into steps (walked, here, known, suit, unknown), with `Journey.notes` for what became of each, and `wagon_at` places the wagon. `Main._next_leg` shows it between cards. On a card or at camp, `_road_chart_here(first, back)` shows it over the paused road with every choice: `_rush_on` (checks `why_not_on`, then `_onward`, which sets `_go_on` so the level's `finished` turns the next card over), `_camp_now` (`_camp_here`, `gather_at_fire`, `_camp`), `_fingerpost_entries`, the land reading and `_outrider_news` (`_ride_ahead` fills `_ahead` and `_ahead_lines` once a day). `_end_of_card` (from `road_end`), `show_road_chart` (pause menu, wagon) and the road chart key (`road_chart` in Controls, or LB+Menu: `PlayerController.chart_wanted` → `NodeLevel.chart_wanted` → `Main._chart_wanted`) all open it; in a Lost area, for a guest or in town it's read-only. `_show_card` goes straight to `_enter_road` and says the card's news over the road. `_road_lines` is the side text. `Journey.start` and `goal` name the ends (swapped by `way_home`); `Journey.log` is the trip, a line a card from `_note_card`.
- **Camping at a card's end:** `Wilds.plan(..., camp)` keeps room for a camp clearing at both ends of the road and builds the one ahead (`camp_tile()`, index `_camp_at`, right after the road). `JourneyLevel.make_camp_here` turns the level into a camp in place (`card = "camp"`, the fire mark, the wagon to the clearing's Wagon spot) and sets `Journey.camp_here`, which a guest's level follows. `Main._new_area` resets the one-a-place state for a fresh area or a camp made.
- **Beasts at the wagon:** `EnemyBrain._combat` asks `level.wagon_prey(beast)` first (INF on any level but the road); `JourneyLevel.wagon_prey` picks out a Threat's or raid's beast with nobody guarding the wagon, and `worry_wagon` rolls each blow every `GNAW_EVERY`. `Journey.hold` (`wagon_hold()`, Armor × `HOLD_EACH`) and `limping` (half pace in `CaravanWagon`) are mended by `Journey.rest`. `CaravanWagon.ring` is a flat band at `NEAR`, top-level so it lies flat, shown only while the wagon has a road.
- **Finds off the road:** `Wilds.plan` returns `finds` ([{tile, side, kind}], kinds from `RoadFinds.pick`); `JourneyLevel._spawn_finds` puts `RoadFinds.lure` (decor only, after the bake) at each side piece's Find1 spot with a RoadMark beside it, unless `Journey.taken[card]` has its side. The mark raises `find_requested`; `Main._on_find` offers the choice and the `_gather_herbs`/`_search_*`/`_kneel_shrine`/`_climb_vantage` handlers call `take_find`. `wake_den` makes a one-beast pack.
- **The Caravan's orders:** a tap of B (`PlayerController._orders`, not locked on) calls `JourneyLevel.ask_orders`, which raises `orders_requested` within `ORDERS_REACH` of the wagon; `Main._caravan_orders` and `_choose_guide` set `Journey.guide`, `held` and `double`. `CaravanWagon.limit` stops for `held`; `pace()` doubles for `double` and sets `Journey.hurried`, charged in `Main._note_card`. `AllyBrain._guide` walks to `level.guide_spot` (INF for anyone but the guide, or a player's hero) and fights within `GUIDE_GUARD`. Riding: `Fighter.aboard` (the wagon) and `seat_index`, placed by `CaravanWagon.seat` in `Fighter._move`; `JourneyLevel.climb_aboard`/`climb_down`/`riders`, and `_mind_the_riders` gets them down for a fight, a push of the stick or the guide's post. Retreat uses `level.retreat_point()` and `retreat_leaves()`, which on the road are the wagon's side and false.
- **The wagon.** Before setting out, each hero can take one post: Guide (+1 Mobility, and you can't get Lost), Warden (the camp is harder to find), Wainwright (+1 Armor, mends the wagon each night) or Quartermaster (everyone eats 5 Camp Supplies a camp instead of 10, and their foraging finds 1d6 x 10). The client lends the wagon: Armor 5, Mobility 5, 3 crew, 50 Camp Supplies a hero, 20 cargo slots. A party that owns a wagon (Holdings) takes its own.
- **Between legs** a screen shows the time of day, the Profile, supplies and any cards you know of. Take the road (the card is turned over, then you walk it) or make camp. The second leg since camp costs everyone 1 Exhaustion, the third 2 more, and so on; each leg moves the clock Day, Twilight, Night.
- **Profile** is the tabletop die's face, shown as pips on the HUD in place of the Tension bar: d4 for the barrow, starting at the Caravan's Profile (1, +1 for every 3 people, +1 carrying 250 of Treasure). It meets Tension at the dungeon's door: arriving at Profile *f* starts Tension at 10 + 10*f*, so the dungeon wakes as loud as the road was: there is no set starting Tension any more (`Journey.tension_for`). Leaving, the way home starts at the face for the Tension you left at.
- **Out here** there is no Bloom: Tension doesn't tick, nothing patrols, dread doesn't grow, and the lamp burns only at night. Daylight lights the road by day and twilight. Nobody is left behind: the wagon takes the fallen.
- **Waystone.** One hero reads the marks (INT Knowledge, DC 12): you see the next two cards and can swap them.
- **Fellow Travellers.** Talk to them: d6 + Profile. Friendly, they share the road (the next card's tests have advantage) and sell torches and oil at 5 coin; wary, nothing; worse, word travels ahead (Profile +1).
- **Rutted Road.** The wagon can't go on until you choose: go slow (eight hours, a leg's Exhaustion) or push on (Mobility against 12; failing breaks an axle, Armor -1, and loses the eight hours anyway). A Wainwright, or a hero who checks the axle first (INT Crafting), gives advantage. Crossed on the way out, it's passed with no test on the way home.
- **Camp (Abeyance).** At the fire: everyone eats 10 Camp Supplies (5 with a Quartermaster) (crew too; the horses graze), the Profile drops by 1 (never below the Caravan's), and each hero picks a task: keep watch, forage (INT Survival: 10 supplies for every full 10 rolled), scout ahead (INT Survival, DC 15: see the next card) or repair (INT Crafting, DC 15: Armor +1). Then the Profile Die is rolled: under the Profile less the Warden, something finds the camp. On the River Road it's four giant rats, in the Wolfswood three wolves, fought for real; without a watch they're at the fire before anyone is up. Then everyone who ate is rested: wounds and Exhaustion gone, the fallen back up.
- **The way home** is the same deck backwards, after the dungeon is banished or you walk out. The pay and the sale wait at the end of it, in town.
- **Stuck** is eight hours lost on the spot: a leg for the clock and for Exhaustion. **Lost** takes the Caravan off the road into a Lost area (below), and you forget what you knew of the cards to come. On the tangled trails the card also goes back into the deck somewhere ahead (`Journey.lose_way`).
- **Getting Lost** (`Journey.lost_dc`, `wander`, `found_way`, `window`; `Main._take_road`, `_get_lost`, `_deeper`, `_enter_lost`, `_on_way`, `_take_way`). At Twilight or Night the way to the next card is an INT (Survival) check by a hero picked from the chart (`_road_on_entries`). A failure, or a wrong path on the tangled trails (`_lose_way`), opens a `LostLevel`: `Wilds.lost` joins 5 to 8 pieces of the wild kit every which way, the way in hedged, and 2 to 4 unused openings become ways out, each with a sign (`RoadFinds.way_sign`), a `RoadMark`, a Label3D for the reading, and a true chance (10% to 80%, +15% per area in a row, `Journey.lost`). Reading a way narrows a window that holds the truth (`LostLevel.read_way`); taking it rolls the truth: `_back_on_road` and the next card, or `_deeper`. The fire there leads to an ordinary camp, and `_next_leg` sends you back into a Lost area while `lost` > 0. `Journey.strays` draws the chart's scrawl (`RoadChart._stray`).
- **Break Rank** (`Journey.roll_fate`, `scatter`, `search`, `rejoin`, `send_home`, `streak`, `answered`, `rescued`; `JourneyLevel.can_break`, `break_rank`, `_mind_the_caught`, `stow_wagon`, `away`; `LostLevel.call_in`; `Main._ask_break_rank`, `_break_rank`, `_scatter`, `_return_to_wagon`, `_overrun`, `_hire_wagon`, `_signal_morning`). Break Rank gives up the Caravan, its cargo and loot, to save the people escorting it. `Main._on_rout` turns a rout on the road into Break Rank while `can_break()` (a fight at the wagon), and the wagon's B in a fight asks the same. Each hero rolls DEX (Agility); the clear are retired, the caught keep fighting, and `retreat_point(from)` sends them to the nearest edge (`_edges`, filled by `_hedge`) where `retreat_leaves()` lets them out. When nobody caught stands, `broke_away` fires and the level is left; `_scatter` splits the companions into `Journey.missing` groups and opens a Lost area with no wagon. A missing hero is spawned and put away at once (`NodeLevel.away`, like the escaped), and `give_in` doesn't count them as having got out. A good way out with `broke_at` set goes to `_return_to_wagon`: the fate rolled at the break, salvage or overrun. Overrun sets `wrecked` (the wagon hidden, or lying on its side on `wreck_card`), with walking on, `_hire_wagon` back in town, or a signal fire (`signal_nights`: `_sleep` always finds the camp, `_next_leg` goes to `_signal_morning`). `Run.rescue_owed` is taken from the pay with the wagon's mending. `Journey.breaks` draws the chart's red crosses.
- **Side roads and footpaths** (`Wilds.plan(..., fork)`, `_spur`, `spur_way`; `Journey.forks`, `detours`, `old_road`, `take_old_road`, `side_road_open`; `JourneyLevel._side_road`, `_build_fingerpost`, `take_side_road`, `_footpaths`; `Main._at_fingerpost`). `open_leg` sets `info.fork` from `Journey.forks()` (the road has side cards), the same both ways, so the ground matches. The plan forces a fork piece (entered at RoadS, out at RoadN) in the road's last third and grows the spur off its RoadE. The wagon's way switches between `Wilds.way` and `spur_way`, which share the road up to the fork's middle. At the spur's end `wagon_through` emits `side_road_requested` instead of `road_end`. `take_side_path` records a detour; on the way home `old_road()` finds one whose cards are next, and the fingerpost offers it. Its lettering is a world-sized `Label3D` that fades out past `SIGN_SEEN` (drawn over the leaves round the post, so it's never cut), so the side paths are read at the post, not from across the map. Footpaths: branch tiles' `Track` meshes (and the host's track to the same opening) get the mud material, and a post stands on the road side of each.
- **Encounters off the road** (`RoadFinds.ENCOUNTERS`, `mound`; `JourneyLevel._wanderer`, `_encounter`, `_encounters_beaten`, `scouts_attack`, `mound_rises`; `Journey.beaten`; `Main._search_encounter`, `_hail_wayfarers`, `_search_mound`; `Pack.strikes_first`). Prowlers, wayfarers, bandit camps and grave mounds are find kinds, picked with the rest so the ground is the same both ways; the hour only changes who is there when the leg is built (one prowler by day, two at night; no wayfarers at night). The host spawns the packs CALM with `strikes_first`, so being seen turns them hostile, while hailing first still opens a parley; guests get them as puppets. `_check_secured` marks a find beaten when its pack is gone and records it in `Journey.beaten`, so the next pass spawns no one and the loot can be searched. The road wanderer comes from the leg's seed in `_lay_out`, as a find with `road: true` and side `ROAD_SIDE`, standing beside a road piece before the card's place; hostile beasts there stop the wagon through `_fight_near`.
- **Dealt decks** (`JourneyCards.deal`, `BIOME`, `LENGTH`, `biome_of`, `tile_for`). `Journey.out_to` and `between` deal the deck from the journey's rng: `round(LENGTH * ROAD_SHARE)` Road Cards and the rest from the road's biome, without repeats, then shuffled. `biome_of` gives a Road Card the road's biome, so `Wilds.look`, Forest Walker and the horses' grazing follow the country; `tile_for` picks a card's `forest_tile` in the woods. The places of the batch-1 cards, and the other look of the older Road Cards, are built by `tools/build_card_tiles.gd`.
- **Side paths** (`Journey.side_paths`). Between legs, instead of drawing, you can leave the road: the next card is set aside for good, you choose one of two side cards (the biome's cards not in the deck), and another card from the same biome follows it face down. Two legs where there was one. The way home passes the side cards instead of the one skipped. `forks()` is true on any road whose biome has more cards than the road is long, so the ground is the same both ways.
- **Batch-1 cards** (`Main._farmsteads`, `_ford`, `_battlefield`, `_market`, `_ambush`, `_seep`, `_gatestorm`, `_toll_bridge`, `_lose_cargo`, `_card_treasure`, `_run_threat`, `_leyline`). Each card's place has one mark spot that `_spawn_props` puts a RoadMark on; `JourneyLevel.BLOCKING` lists the cards the wagon waits at. The Battlefield's night dead and the Bandit Ambush go through `set_on` and `threat` like the Wolf Pack. Market Town's fire sets `_market_rest`: the camp is warded (nothing finds it) and the Profile ends 1 higher.
- **Batch-2 cards** (`Main._pride`, `_herd`, `_griffon`, `_patrol`, `_thing`, `_unicorn`, `_bitten`, `_changes`; `JourneyLevel._spawn_unicorn`, `unicorn_leaves`, `_house_banner`; `Wings`; `Run.grudges`). Lions, centaurs, the griffon (`form: "beast"` or `"horse"` with a model of its own) and the werewolf come in through `set_on` and `threat`. House Soldiers are the human rig with spear and Shield Wall, in the colours of `JourneyCards.HOUSE` for the road. The unicorn is a pacified pack at the spring that the host spawns; `Events.hit_resolved` from a hero sends it away. The Thing's place raises the Profile once when built by day.
- **Flight** (`scripts/combat/wings.gd`). Called from `EnemyBrain._combat` before anything else. Aloft, the fighter's body stays on the ground and only its rig rises; its collision layer is 0 and `Fighter.take_damage` ignores it. It circles at `CIRCLE` and dives every `DIVE_EVERY` seconds, lands within `LANDS_WITHIN` and stays down `DOWN_FOR` seconds. Losing `BROKEN_SHARE` of its health in one landing sets `grounded`, and from then on it fights like any beast.
- **Curses** (`Disease.DATA[...].curse`, `lift`, `is_curse`, `price`). `cure` (Tend, Lay on Hands) and `shake_off` leave a curse alone, and Exhaustion isn't held for one. The healer charges `CURSE_PRICE`. At a normal night's camp, `_changes` rolls a `CHANGE_DIE` for each cursed hero; those who change are left out of `rest_party`, and the Profile rises by 1.
- **Crossroads Shrine.** Offer any piece of Treasure, once: everyone heals a quarter of their health and sheds a point of Exhaustion. One hero can pray, ATT (Divinity) against 11: the god answers with the next card. (Adapted: on the tabletop only the offerer heals, and only a Voidkissed sees the card.)
- **Deadfall.** The crew saw through (Stuck), unless a hero swings the wagon's axe and passes STR (Athletics) against 13. Or drive round: Mobility against 13, failing costs Armor 1 and you're Stuck anyway.
- **Woodcutters' Camp.** d4 + Profile. Friendly, they tell you the next card and sell 50 Camp Supplies for 20; wary, nothing; worse, Profile +1.
- **Wolf Pack** (Threat, 3 wolves, 5 at night). Fight them for real on the road: once half the pack is down the rest scatter. Defend: d20 + Armor against 13, failing loses a crewman and a horse (Mobility -1 for the trip). Run: Mobility against 13, through but loud (Profile +1), or failing, they're on you at the wagon. Feed them: 10 Camp Supplies a wolf. **Killing or feeding settles them** for the whole trip, so the card is passed with no test on the way home; defending or running doesn't (`Journey.settled`).
- **Webbed Hollow** (side, Threat 4). Two giant spiders. Fight, or Defend (failing, a crewman is cocooned and dragged off). One hero can look for the webs, PER (Awareness) against 14: spotted, the wagon can go round, Stuck instead. Killed, they're settled too.
- **Tangled Trails** (side, Hazard 4). Blaze a trail (Stuck, never Lost), or pick a path: INT (Survival) against 14, with disadvantage at night. Failing, you're Lost, or only Stuck with a Guide.
- **The Grove** (side, Wonder 3). Resting at its fire is a night's camp where nothing finds you, and the Profile drops by 3, past the Caravan's floor.

**Hidden cards:** `Journey.uncovered`, `uncover`, `is_uncovered` (also true for cards known ahead, a named augury, `passed_free`) and `shown_name`, with `JourneyCards.cover` for the land's name. Show a card's name through `shown_name` wherever the player might not know it yet. `JourneyLevel.uncover_here` (near the event tile, `set_on`) renames the level and emits `card_uncovered` for the HUD banner; `main._scout_ahead` is the Outrider's roll at `_show_card`.

## Town: `scripts/dungeon/road/town_level.gd`, the town section of `scripts/main.gd`

A contract with a town (`Run.CONTRACTS[...].town`) starts there and comes back there. Harrow's Ford for the barrow, Thornwick for Fernhollow: one open-air tile each (`scenes/tiles/town`, written by `tools/build_town_tiles.gd`) where every place is something to walk up to. Every town has the Common (inn, outfitter, healer, tavern) and its own districts: Harrow's Ford the Market and Tavern Row, Thornwick the Market and the Workshops, where the wainwright fits wagon upgrades. **Room in a town.** Buildings and errands kept crowding each other, so towns are laid out generously and a test keeps them that way. Harrow's Ford is 40 × 52 m, Thornwick 40 × 60 and the Silver City 72 × 90. The rules: at least 5 m between buildings, 9 to 10 m of frontage each, a street 14 m wide between the rows, and every errand at its own tile spot (`Inn`, `Terms`, `Train`, `Board`, `Outfitter`, `Wagons`, `Market`, `Moneychanger`, `Tavern`, `Den`, `Workshops`, `Wainwright`, `Estate`, `Wagon`), never offset from someone else's door. No two prompts are closer than 3 m on the tile; `_test_town_spacing` fails at 2.5, or if a prompt sits off the navigation or can't be walked to from the wagon. The board stands on its own posts in the square, training has a fenced yard beside the inn, the wagon yard is fenced with a spare cart in it, the moneychanger has a booth by the stall, and Thornwick's wainwright an open shed past the Workshops. Every spot named `Folk...` gets a knot of townsfolk. When a town needs more, make the tile bigger rather than squeezing it. What the client and the town say about the job comes from the contract's entry in `Run.CONTRACTS` (`job_text`, `place`, `way`, `done` and the rest), and the client's pronouns with it. Its choices pause the game, like the road's. The endless dungeon has no town.

- **Starting out.** The party's purse is what the kits left of everyone's 100 gold (`CharacterSheet.wealth`, added up). Nobody has a light: lanterns are items now (one hangs under each pack, and oil goes in nothing without one), and torches and oil are bought too. A hero without a lantern carries no light of their own.
- **The inn: the client.** Steward Venn for the barrow (the Hearthroot Granges), Reeve Odile Marsh for Fernhollow (the town itself, so First Refusal takes anything). The client offers the job with one term, Supplies (50 Camp Supplies a hero on the wagon). One hero can haggle once: CHA (Oration) against 10 + the job's die face / 2 (12 for the barrow). A success adds a term of your choice, and every 5 over adds another; failing by 5 ends the talk (`Run.terms_won`). The terms in so far:

  | Term | |
  |---|---|
  | Supplies | 50 Camp Supplies a hero |
  | Advance | Half the pay now. Owed back, as far as your purse goes, if you come home without the job done |
  | Salvage | No cut |
  | First Refusal | The steward buys any piece the Granges don't reject at the Favoured Price |
  | Time | The deadline doubles, up to 30 days |

  Fame, Standing, Influence and Good Word wait for the systems they need. Coming home, you report to him first: the pay (less any Advance), then his cut, chosen piece by piece, before anything can be sold. No job done in time, no pay and no cut.
- **The outfitter.** A bundle of 5 torches for 10, a lantern for 10, 2 flasks of oil for 10, and before you set out, 50 Camp Supplies for 10. Bought light goes into the packs, the lead's first.
- **The tavern.** A round (5 coin) buys a rumour, picked by a hidden d6 from those not yet heard. Once, a hero can tell a story instead: CHA (Oration) against 12 for one, and another for every 5 over (`Rumours`). Hearing the king's name (rumour 1) counts as having learned it in the Hall of Kings. Before setting out, hands for the wagon are 10 coin each, on top of the 3 lent: more people raise the Caravan's Profile.
- **The halls and the market.** Each buyer is a counter: the Granges, the Saltway Company, the market stall (Base Price for anything) and, with First Refusal, the steward. You sell one piece at a time to whoever you're standing in front of.
- **The healer.** The dead lie in her back room and don't walk about town. Raising a hero costs 50 coin for every time they've died, and brings them back with that many points of Exhaustion (`Run.raise_dead`). Rest clears it as usual: it's there to show the count. At 10 deaths they can't be raised, and the healer's list says how many raisings each has left. The lost can't be raised at all: there's no body.
- **The calendar** (`Calendar`, `Run.day`). The clock runs in eight-hour watches, Day, Twilight and Night: each road card and each night's camp is one, and in a dungeon a real minute is six on the clock (80 real minutes is a watch). A run starts on Estrao 1st, day 1; months are three ten-day weeks. The town's HUD shows the date, and the road's shows the day with the Profile.
- **The deadline.** Taking the job sets one: 15 days for Fernhollow, before the sowing; 8 days for the barrow (the wiki's usual: twice the shortest, which is three days of road and a day for the d4), and the Time term doubles it, up to 30. Home early with the barrow awake, the job is still yours and you can set out again; the steward asks for nothing. Once the deadline has passed, reporting gets no pay and no cut, and the Advance goes back. Giving the job up and leaving town also hands the Advance back.
- **The road out.** With the job taken, the wagon and the gap in the hedge lead out to the caravan screen (or you can give the job up and leave). With it reported, they end the run.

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

**Skills in a talk** (`ParleySession._read_skills`). Each tier of the speaker's Oration starts a pack's first talk 5 friendlier and adds 4% to asking for passage; each tier of Poise adds 8% to a threat. The best Insight among the party's standing heroes decides what you see: untrained, the odds are words ("could go either way"); Trained, a percentage; Adept, the approach that fits the mood is marked.

**What they want** (`Pack.want`, `Doings.WANTS`): goblins and bandits each have one. The top of the wheel is *Work out what they want* (Insight, DC 12, one patience), and then becomes the way to give it, which always buys passage.

| Want | It takes |
|---|---|
| toll | The price of a tribute |
| food | Raw Meat or a Grain Cake from anyone's pack, or one Camp Supply |
| healing | The speaker's weakest healing potion, or nothing if they're Trained in Medicine |
| ground | A promise to take nothing from their room. Open a chest there and they attack (`NodeLevel._taken`) |
| revenge | A promise to deal with another people in the place. Kept: 10 standing. Left undone: -12 |

Promises last for one visit. AI speakers don't read or grant.

Add lines in `parley_lines.gd`; new words join the vocabulary automatically.

## Caught in the act: `scripts/control/doings.gd`, `scripts/dungeon/signs.gd`, `scripts/control/nerve.gd`

These cover the packs a stitched level is built with. Hand-made dungeons, patrols and hunters have no doings or signs, but nerve applies to them too. Doings and signs use `NodeLevel._sign_rng`, so a seed still builds the same place.

- **Doings** (`Pack.doing`): goblins, bandits, rats and wolves may be asleep, eating, squabbling or digging instead of on watch. Each sets how fast they notice you, how a talk opens and its first mood. A sleeping pack of three or more leaves a lookout; loud noise nearby, the lookout, or somebody starting a talk wakes the rest. Squabblers drop a piece of Treasure once they're beaten or give up. A gate's leader is always on watch.
- **Signs:** with a hero in the next room, each pack gives itself away once. The sign is always vague. The party's best Awareness roll (twice for anyone creeping) at 12 adds how many and what they're doing. Being Trained in the right lore names them: Survival for beasts, Occultism for the dead and the Bloom's, Dungeoneering for the rest.
- **Nerve:** tested once each for the first death (half the chance), half down, the leader's fall, and a Stern Word. The chance is 1 minus their courage, less 0.2 while a leader stands, and never over 0.8. Hobgoblins, captains, the dead, the Bloom's own and anyone under orders never break. Swarms at half keep their own rule (`Grit.fell`).
- **Giving up:** goblins and bandits who break while no more of them stand than heroes kneel (`Pack.yield_up`); otherwise they run. `Verdict` puts the choice on the talk wheel: let them go (6 standing), rob them (coin, -4 standing), or ask what's ahead (the better of Poise and Insight, DC 12: traps and hidden doors within 45 m, and the next pack). Online guests can choose too.
- **Stern Word** (`Nerve.stern_word`): the move for heroes Trained in Poise.

## Dungeons: `scripts/dungeon/`

`DungeonMap` makes the node chart from a seed. `Stitcher` chains tiles door to door inside a node: every chain tile appears in random order before any repeats, leftover doorways become dead ends with loot or get rubbled over. Same seed, same dungeon.

- The Undercroft is the first tile with height. Its west gallery stands 2 m up, reached by a ramp from the south. Its parapet hides a crouched hero, and a gap in the parapet lets you drop onto the floor below. Denizens can stand watch up there.
- Doorways stay on the ground.
- `NodeLevel._ground` snaps to whichever floor is nearest the point, ground or gallery.

## Hand-made dungeons: `scripts/dungeon/fixed_level.gd`

A contract's dungeon is a `FixedLevel`: fixed rooms laid with `Stitcher.fixed()`, room names the first time you walk in, LOUD easing back to CASING after 10 quiet seconds, a little less Tension for every resident pack cleared, and the Bloom's heart (`BloomHeart`) whose cutting banishes the lot: beasts run, everything else the Bloom held up falls down, Tension drops 40. Each dungeon fills in its rooms, titles, heart room, what's inside its ooze, and what else happens when the heart falls. `NodeLevel.open()` picks the class by the node's kind.

## The Harrow Barrow: `scripts/dungeon/barrow/`

A contract: one hand-made dungeon with its own chart (the wagon and the barrow), its own patrols and one goal. Steward Venn pays 100 to have it banished. Its starting Tension comes from the Profile you arrive with (see The Journey); runs that skip the road, such as tests and AI playthroughs, start at 40 (`Run.CONTRACTS`).

`BarrowLevel` is a `FixedLevel` of eight rooms, with its own hooks for arrival, patrols, camping and leaving.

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

**Treasure.** Steward Venn takes half the barrow's Treasure at Base Price, and you choose which pieces go. Give him what sells worst in Harrow's Ford: the Hearthroot Granges pay double for Flora and half for Coins, the Saltway Company double for Luxuries and half for Flora. See below.

## Fernhollow: `scripts/dungeon/cellar/`

The second contract. Reeve Odile Marsh of Thornwick pays 100 to have the valley's seed chest brought home from Fernhollow, a grange two days into the Wolfswood that has gone silent. 15 days. `CellarLevel` is a `FixedLevel` of six rooms (`tools/build_cellar_tiles.gd`, `scenes/tiles/cellar`).

| Room | What's in it |
|---|---|
| Fernhollow | The grange yard, open to the sky. The way in and out |
| The Root Stair | A root snare: rooted and hurt if you blunder into it, cut it to pass safely |
| The Cold Cellar | Three giant rats in the bins. While they're only wary, food thrown in the corner sends them off (`RatFeed`). The grange's copper and a cask of old cider |
| The Farmhands' Bunkroom | Off to the side. Two zombies facing the wall, still until disturbed (from Tension 50 they don't wait). Two Low Heirlooms |
| The Old Roots | A cave. Spore pods that open from Tension 50, the ooze in a black pool (a Good Stone inside it), blackcap mushrooms, and the vault's door hidden behind the roots |
| The Seed Vault | Old Wenna the seed-keeper, a ghoul, with up to two farmhands (one for three heroes, two for four), and the Bloom's heart grown through the seed chest. A silver sickle and the grange's silver |

**The hidden door** (`RootDoor`). Nobody sees it at a run: someone with a light has to spend 4 unhurried seconds near it, 1 second if the tavern told you it's "behind the old roots". Then the roots can be torn away. Hunters and fleeing beasts never come out of the vault while it's shut.

**Wenna** talks whatever the Tension, like the barrow-king (`ParleyLines.ALWAYS_TALK`). Calling her by name (the tavern's first rumour) is worth 30 disposition. Asking for passage is striking a bargain: she steps aside and her farmhands stand still. Cut the heart and she falls with the rest; her ring is yours either way.

**The heart** ends the job. The crew carry the chest out to the wagon: it's the client's, not Treasure, and isn't counted for a heavy wagon. The reeve takes half the Treasure at Base Price unless you have Salvage. Patrols: nothing, three rats, a zombie, or a giant spider, by the Tension.

## The title and saves: `scripts/core/saves.gd`, the title section of `scripts/main.gd`

The title is **New Party**, **Load Game**, **Settings** (Controls, Graphics, Sound), How to play, How it works and Quit. New Party and Load Game each ask **Offline** (who plays at this screen, `PlayersScreen`) or **Online** (host, into a lobby guests join until the party sets out, or join).

- **Slots.** Each party is a save slot: a folder under `user://saves` (`Saves.root`) holding its heroes (`Roster`), household (`Household`), learned words (the lexicon), `slot.json` (its name and what the Load Game list says) and, mid-trip, `run.json`. `Saves.slot` is the one being played; with none chosen (tests, screenshots), files go to `_loose`, which is never listed. The one save from before slots moves into a first slot of its own (`Saves.migrate`). Tests and playthroughs set `Saves.root` to a folder of their own and wipe it after.
- **The trip.** `Saves.save_run(where)` writes every script variable of `Run` (but the lexicon and the Luck and Omen settings) and `Tension`, as plain data: the game's own objects (`Backpack`, `Journey`, `DungeonMap`, `Crew` and the rest) become `{"$class", "$props"}`, dice their seed and state, and it goes through `JSON.from_native`, so ints, vectors and colours come back as they were. `load_run` puts it back, keeping typed arrays typed; only classes under `res://scripts/` are rebuilt. A test checks every part of the run comes back the same.
- **When.** At every rest and the end of every Term (its Lifestyles done): a rest on the dungeon's chart or behind the crew's Checkpoint and a Term's end save at once (`main._autosave`); a campfire in a dungeon or a night on the road sets `_save_due`, written when the party is next on the dungeon's chart or the road chart, once the level has handed its heroes back. Where it was picked up: `town` (`enter_town`), `estate`, `road` (`_next_leg`) or `dungeon` (`show_map`). The endless dungeon isn't saved, and online only the host saves. A trip's end (`_end`) clears `run.json`; Load Game then goes to the party table.
- **The party table.** One place a hero (`_places`): each local player's (chosen on their own controller: created, one of the slot's heroes, an heir, or a ready-made one), each online guest's (chosen on their own screen when the party sets out, `_ask_guests`), and the companions' (one of ours, one of the slot's own heroes, one made now, or empty). **Fill with our companions** fills every empty place the way `fill_party_with` does. The table's companions follow the players' heroes into `begin_with` (`_ai_picks`); ready-made ones keep pace with the players' level. Then the starting area: each town (its local job at the inn, a board in the square), or the endless dungeon.

## Sharing a screen: `scripts/core/seat.gd`, `scripts/ui/split_screen.gd`

Up to four play on one PC, joined under New Party or Load Game > **Offline** (or in the host's lobby, or the pause menu's **Players**; `PlayersScreen`): A or Enter takes a seat, B or Esc gives up your own (or goes back, if nobody else is seated), and the first seat is the host, whose X or Backspace takes out the last to join. The mouse has a Remove for each player and a Back. `done` takes the new seats, `cancelled` leaves them as they were. The party table's **Players at this screen** opens it too, and `_reseat_places` keeps everyone's hero by their device.

- **Seats.** A `Seat` is one player's device: the keyboard and mouse, or one controller. It reads that device directly, once a physics frame, so two players' A buttons never mix. Alone there's one seat on `Seat.ANY`, which reads the input map: any device works, as before.
- **The host decides.** Sharing a screen, the input map's controller events answer only to the host's controller (`Controls.hand_menus_to`), so menus, cards and pausing are theirs. The keyboard always works there too. While a guest chooses their own hero, the menus are handed to them for that choice.
- **Heroes.** Each player chooses their own hero on the party table, on their own controller, and companions fill the places they choose (`HeroKits.fill_party_with` for the rest). In a level, each player starts on their own hero. Swapping skips heroes another player holds. Orders go only to heroes nobody holds, and they follow the host.
- **Panes.** Two players sit side by side, three or four take a corner each. Each pane is a `SubViewport` sharing the one world, holding that player's camera and its own full HUD. The HUD's canvas is a little larger than the pane (`SplitScreen.SMALLEST`), so the HUD shrinks with it but stays readable.
- **Fading.** A companion in front of any camera turns see-through for everyone. A player's own hero fades only for their own camera, and is never hidden outright, since the others still need to see them.
- **Each player's own.** Backpacks open for whoever asked, on their controller. A parley is driven by the speaking hero's player, and the whole party waits while it lasts, as at a shrine.
- **Watching.** With nobody free to take, a player watches another hero, and swap moves on to the next.

- **Joining and leaving mid-run.** **Players** in the pause menu opens the same screen (`NodeLevel.reseat`). Whoever stays keeps their hero; those who leave hand theirs to the AI first, so a newcomer can take it. Otherwise a newcomer takes any free hero, or watches. The first seat hosts. Going from one player to several and back, the one who was playing stays the host, and the panes come and go (`SplitScreen.rebuild`, `dissolve`).
- **A controller dropping out.** Its player is away (`PlayerController.away`): the AI has their hero, and it takes orders, until the controller is back. Then the player has their own hero back, or a free one, or watches.

Not yet: online play.

## Online: `scripts/core/net.gd`

ENet by IP address, on port 24565 (`Net.PORT`); the host forwards it on their router. New Party or Load Game > **Online** hosts or joins; the host waits in a lobby while guests join. A machine can bring up to four players sharing its screen, so split screen and online mix.

- **The host runs everything.** A guest's player is a `Seat` on `Seat.REMOTE`: the guest sends its buttons held as bits, and its presses as running counts, so a lost packet loses no press, with its sticks and camera angle (`Net._buttons`). The host's copy of that player's `PlayerController` reads them like any seat and does the rest: lock-on, interacting, orders. Its camera only aims for them and draws nothing here (`CameraRig.shown`).
- **A guest's level is a mirror** (`NodeLevel.mirror`). It's built from the host's run (`Run.net_snapshot`) and the node's info, so the tiles and props match. What it spawned goes, and the host's fighters come in as **puppets** (`Fighter.puppet`), with no brains and no packs. Nothing in a mirror ticks.
- **Snapshots.** Twenty times a second the host sends each fighter's place, state, guard, swing, health and conditions, four to a packet so none outgrows one network packet. With it go Tension, the phase, the objective, light and coin, and each guest player's own prompt, hero and who they could hit. Props follow three times a second: used or not, seen or not, and anything more a prop needs (`Interactable.net_extra`).
- **Shots and piles.** Each arrow, bolt or thrown thing the host looses goes to guests with how it looks (`Projectile.look`). Their copy is a `ghost`: it flies the same way and stops at walls, hurts nobody, and goes when the host says it struck. A pile dropped on the host's floor appears on guests' floors under the same prop number (`NodeLevel.show_pile`); what's in it stays with the host, and the usual prop updates hide it once it's picked up. Piles already down travel with the level for anyone joining.
- **Passed on.** Messages, words learned, hits, class features, Tension notes, sounds and rumble.
- **Every place.** Dungeons, the road's legs and camps, and towns are all mirrored. The enter message says which (`place`: node, leg or town) with the card or town, and the journey (`Journey.to_net`); the guest builds the same one (`JourneyLevel.open_mirror`). The journey follows three times a second when it changes: supplies, the hour, what's been done on the card.
- **Coming and going.** A guest who joins mid-level gets the level as it is now, and takes a free hero. One who leaves hands theirs to the AI. Between places, guests wait or watch.
- **A guest's own screens.** The rules stay on the host; the guest gets the screen.
  - *Hero choice.* After the host's own players choose, each guest player is asked in turn (`Net.ask_hero`) and picks from their own roster, a companion, or a character they make there. Seats take heroes in order, so one who leaves it to a companion still holds their place: the host puts a companion there (`main._companion_for`). The host can go on without an answer.
  - *Parley.* When a guest's player speaks, the host keeps the `ParleySession` and sends what the wheel needs after every step (`ParleySession.to_net`): labels, chances, the line as the party hears it. The guest's window runs on a `RemoteParley`, which sends approaches back (`Net.parley_say`). The host's screen follows the talk without taking input (`ParleyWindow.watching`) and still ends it if blood is drawn or the speaker falls. A guest who drops mid-talk walks away.
  - *Backpacks.* Opening one sends the guest every pack and lends them the piles at their feet (`Net.open_case`, `CaseScreen.gather`); their hero stands still while the host's game goes on. Shutting it sends the packs back, and what was left on the ground becomes a pile again. The host replaces only the packs that changed, so anyone's pickups meanwhile survive. A guest who drops with it open leaves the lent pieces on the floor.
- **Watching the host choose.** Once a run is on, any menu or the node chart the host puts up goes to guests as a copy to watch (`Net.share_screen`). Between places it fills their screen, and Esc or B asks whether to leave the game; when it goes and nothing replaces it, they're back to waiting. In a level, a menu goes over the level (a landmark's choice, a town's outfitter, the host's pause), and goes when the host shuts it. The focus follows the host's, and the copy's buttons do nothing. The host's own hero choice isn't shared.
- **Heroes come home.** At a run's end the host settles the roster (`Run.settle_roster`) and sends the same news to every guest (`Net.roster_news`): each hero's sheet as they came out, and the ids of those dead for good. A guest's roster takes only what it already holds (`Net.apply_roster_news`), so each player keeps their own heroes' experience, gear and scars, and nobody gains someone else's. A guest who left before the end keeps their hero as they set out.

- **A guest's own pools.** Only the host spends them, so each snapshot carries every guest player's hero's shield guard, mana and class spends (`Net.pools`), and their HUD shows them as the host has them.

Not yet: a playtest on two real machines.
- **Batch 3, hybrids:** `CharacterSheet.hybrid` is the other parent lineage; `lineage()` answers it or the heritage's own, and everything that went by lineage (Dwarf health, Elf mana, LOOKS, LINEAGE_STAND) asks `lineage()`. `Heritage.names_of(heritage, hybrid)` adds `lineage_traits` (the traits shared by every heritage of a lineage); `can_cross` refuses `RECESSIVE`; `usual_size` gives the size. `tidy_heritage` drops an illegal hybrid.
- **Batch 3, checks and the road:** `Journey.hero_test` asks `Heritage.counsel` for advantage and `seize_the_day` for a reroll; the waystone, tangled trails, dice den and haggling in `main.gd` pass their own advantage (`_negotiator`). `Journey.draw` handles Forest Walker, Stone Speaker (`stone_day`) and `sunlit`; `needed(each)` counts the mouths with `Heritage.eats` and Harvest Hands. `Beasts` soothes twice for Friend to All Creatures; `ParleySession` does Borderlander and Velvet Glove.
- **Batch 3, rests:** `secured` heals Overgrowth and Huddle and mends Tinker's corrosion; `rested` feeds Glutton and makes Honey-Keeper's pot (`spent.honey`, the `eat_honey` button). `JourneyLevel.rest_party(only)` rests just the Carrion Stomachs on a hungry night.
- **Batch 3, camp choices:** `Heritage.camp_choices(i)` lists each hero's choices (mask, essence, sworn, charms) with their options, and `take_camp_choice` makes one and refits; `Main._heritage_entries` and `_choose_camp` are only a menu over them, so a camp scene can call the same two later. Mirage's essences are `_mirage`; `charmed` adds the Warding Charm's armour; `_snatch` rides `foiled`.

## Broken nights and lingering: `Journey.refund`, `Journey.linger`, `JourneyLevel.partial_rest`, `Main._after_the_night`

- `Main._sleep` marks `_night.broken` when a raid finds the camp with nobody on Keep watch. `Journey.camp` returns the night's `need` and `each`, so `refund` can give back all of it (hour up to `BROKEN_EARLY`) or all but half of each share.
- `NodeLevel.short_rest` is what a node secured runs (Channel Divinity, Exploit Dice, the subclasses' and Talents' short-rest uses, thrown weapons, Hit Dice, Lucky Break, Living Bark); a hungry night and an early break call it too. `JourneyLevel.partial_rest` heals to `PARTIAL_HEALTH`, gives back half the Hit Dice and mana dice, clears Dread, brings Followers and beasts to half, then runs `short_rest`. Neither touches Exhaustion, `Run.rests` or the camp-only traits.
- **Tend** is a `CAMP_WORK` task. In the night's work, `Main._tend` rolls INT (Medicine) on the tray (advantage with a Healer's Satchel worn or packed) and cures `_sick_hero` on `TEND_CURES`, before the rest's `Disease.shake_off`; otherwise the roll waits in `_tending` and `_tend_after`, after the rest, heals that sick hero or the worst hurt by half the roll x `HP_SCALE`. `_tend_plan` names the patient in the task picker.
- The morning menu adds "Stay another 8 hours" (`Main._linger`): `Journey.linger` eats the supplies again, lowers the Profile and passes a watch; `rest_party` follows only if the night was broken or hungry and this time everyone ate.

## Hit Dice: `scripts/combat/hit_dice.gd`

- **The pool** is `data.level` dice of `data.hit_die` (the class's, from `HeroKits.fighter_data`); what's spent is `spent.hit_dice`, so everything that clears `spent` (camp, town, a fed night) gives them back, and `Net` already sends it to guests for the HUD. A fighter without `hit_die` (a Follower, a beast) has none.
- **`HitDice.short_rest(f)`** spends them while the hero is missing at least `average` (an average roll plus CON, ×8), heals each through `Fighter.heal` (so a stable fallen hero gets up), rerolls 1s for Patchwork Frame, sets `kneeling` for `KNEEL` seconds, and emits `Events.hit_dice_rolled`. Called last in `NodeLevel._check_secured` (after the traits that heal) and on a hungry night in `Main` for everyone but the Carrion Stomachs.
- **On screen:** the HUD shares the mana tray (`_mana` with `kind` "hit", `HitDice.COLOR`), adds a line for every hero, and draws the dice left as pips right of the health bar.

## Grappling: `scripts/combat/grapple.gd`

- **The button:** `grapple` (an `Abilities.DATA` entry, run by `AbilityRunner`) is in every hero's `gear_moves`; `lay_out` keeps it in `book` (`quiet`) unless `Grapple.is_grappler` (Bear Hug, Hand-to-Hand), so it reaches the bar only when set there at a rest. `press` seizes `Heritage._foe_ahead`, or lets go.
- **The hold** is `MonsterMoves.hold` with the hero as holder and kind "grappled", so `tick_hold` ends it when the time runs out or the holder is staggered, falls or moves off; `struck` leaves a hero's grapple alone. `Grapple.grappled(f)` gates `Fighter.begin_attack`, `use_ability` and `monster_cast`; "grabbed" already stops it walking. A grappled foe's dodge is still a wriggle.
- **The one holding:** `speed` (0, or `DRAG` with `data.athletics`, the STR (Athletics) tier), `hands_full` (no Heavy weapon or bow), `tick` (dragging the foe ahead, Hand-to-Hand's Crush), and `Fighter._begin_dodge` lets go. Bear Hug's squeeze is in `press`; `seize` makes holds longer. The Raask's Jaws call `seize`, and Death Roll looks for a foe this hero holds. `AllyBrain._use_heritage` grapples for a hurt friend.

## Rituals: `scripts/data/rituals.gd`, the rituals section of `scripts/main.gd`

- **What's known:** `Rituals.known(member data)`, from the sheet's `rituals` (class, up to `known_count`, `tidy_rituals` in `tidy_spells`), `mastered` (the Ritualist's, bought at the outfitter, `_ritual_books`), `grove` (Grove Rites, a `Heritage.camp_choices` field), Moonlit Rite, and every Nemesis ritual for a Cleric or Wizard. `Nemeses.known_shapes` is what the shrine offers beside its own.
- **At the fire:** `_ritual_entries` in `_camp` (road) and `_on_camped` (dungeon); `_ritual_options` lists known rituals that fit the place (`DATA.where`) and the scrolls in packs (`Rituals.scrolls`). `_ritual_blocked` says why one can't be done; `_perform` pays, passes a dungeon's time, rolls through `_roller()` (the road's dice, or the town's), and records `_rites` (cleared each road card and each dungeon camp).
- **Where the effects land:** `_sleep` (Alarm Ward watches; Vigil and Sanctuary pass `warded` to `Journey.camp`), `_after_the_night` (the Vigil's Hit Die on a hungry night; Call Back's `_call_back` after the rest), `Journey.augury` in `_next_leg`, `member.tongues` (`Rituals.carry_in`/`carry_out` beside `spent`), `member.preserved` (checked before `_rise_in_court`), `node.told` (`NodeLevel.read_around` on entering; a line on the chart). Beast Messenger adds a day to `Run.deadline` and sets `Run.word_sent`; Skyreading sets `Journey.north_rests`, read by `knows_north` in `_trails` and `_pick_path`.
- **Leyline Passage:** `_leyline_places` (towns in `Run.visited`, filled by `_start_in_town`; with a job taken, only its town, from the road) and `_leyline_casters`; `_leyline_menu` from the camp's ritual list or `_leave_town`, then `_leyline_to`, which ends the road as `_arrive` would (home calls `_home_then`, another town `Run.travel_to`).
- **Books:** a Wizard's spellbook rituals are `sheet.ritual_book` (`_spellbook_rituals` at the outfitter, `Rituals.for_spellbook`), counted in `known`, `SPELLBOOK_EXTRA` minutes longer (`from_spellbook`). A Ritualist's purchase is a `ritual_book` item in the pack and `sheet.studying`, mastered by `Rituals.study` at the next camp (`Run.rest`, the road's morning, the campfire); `_sell_gear` takes books at `book_resale`.
- **Scrolls** are `{kind: "scroll", name, ritual}` items, one square, sold by `_scroll_shop`.

## Mounts: `scripts/combat/mounts.gd`, `scripts/control/horse_brain.gd`

- **Owning one:** `sheet.mount` (`{kind, name}`), bought in `Main._stable`. `JourneyLevel._spawn_horses` puts each owner's horse beside them and calls `Mounts.mount_up`; `_horses_out` (from `NodeLevel._pack_up`) keeps its health in `member.horse_hp`, or takes the mount off the sheet if it died. `rest_party` heals it. Dungeons and `FixedLevel` never spawn one. `Journey.needed` adds `Mounts.eats`.
- **Riding:** `mount_up` makes the horse a passenger: no collision, out of "fighters", effects "ridden" and "riding". A ridden horse's `_physics_process` only runs `Mounts.carry` (follow the rider; throw them if it falls). `Fighter._move` takes `Mounts.pace` (gallop on the horse's stamina, `track`, `trample`). `PlayerController._ride_prompt` is the hold to get up or down.
- **Blows:** `Fighter.receive_attack` passes a blow to the horse when `Mounts.takes_blow`; `knockback` and `stagger` call `Mounts.shaken`; `take_damage` calls `Mounts.hurt` (bolting). `Mounts.blow` in `begin_attack` (untrained, Raider, Lance) and `armour_lost` in `_soaked`.
- **Riderless:** `HorseBrain` follows its rider at 3 m, runs to the wagon when a foe is near or the rider is down, and gets up at 1 health once the fight is over.
- **Art:** `models/horse.glb` (`tools/models/horse.py`), coat-coloured by `CreatureRig._recolour`; `Rig` seats the rider at `Mounts.SADDLE` with legs astride. `tests/shots_horse.tscn` shows it.
- **Outrider:** `Main._ride_ahead`, from `_next_leg` on a day's first leg.

## Alchemy: `scripts/data/alchemy.gd`

- **Materials:** `{kind: "material", affinity, quality, name}` (`Alchemy.material`). `tools/import_rules.py` reads each monster's Spoils into `harvest` and `harvest_best`, and `Enemies._build` copies them onto the fighter's data. Sold in `Main._trade` at Base Price, never part of `Run.finds`.
- **Harvesting:** `PlayerController._harvest_candidate` (out of a fight, a dead body in "fighters" that `Alchemy.harvestable`), held for `HARVEST_SECONDS` through `_hold_for`; `Alchemy.harvest` rolls on the hero's `rng` with `Journey.bonus_dice` and stows into `hero.pack`. The body keeps meta "harvested".
- **Potions:** `{kind: "potion", potion}`. `drink` is in every hero's `gear_moves`, quiet in `lay_out`; `HeroKits._from_pack` puts it (and a non-Rogue's Smoke Pellet) on the first empty button while the pack holds one, so it appears on `Exploits.refit`. `AbilityRunner` calls `Alchemy.drink` at the end of its 1 s cast. Effects: "antidote" (`Alchemy.blocks` in `add_effect`), "night_eyes" (`Heritage.sees_in_dark`), "spirit_ward" (`type_share`); "poison" weakens blows in `begin_attack`. `Alchemy.pour` from `PlayerController._interact`; `AllyBrain._use_heritage` drinks.
- **Brewing:** `Main._alchemy_options` (road camps), shown in the Rituals menu: `_brew` (the poorest material that will do, `Alchemy.doses` for Moon Pestle) and `_volatile`. `_apothecary` at the outfitter.
- **Reagents:** `CaseScreen._ready_reagent` (a material placed on the waist slot) → `Alchemy.ready_reagent` sets `Fighter.reagent`. `AbilityRunner._or_refund` calls `Alchemy.cast` after anything goes off: `counts` and `damaging` (the spell's text) decide whether it lights ("reagent_lit") or Infuses now (`infuse`). `Fighter.take_damage` calls `Alchemy.empowers` for damage from a caster with one lit, unless it's a weapon blow's own (`_in_swing`). `Alchemy.affect` is the effects table both oils and reagents use. `Alchemy.readied` is the HUD line.
- **Vials and doses:** a potion item carries `doses` (missing means 1, for old saves), and maybe `mix` ([{potion, resists}]) or `spoiled`. Read it through `Alchemy.effects` ([id, resists, strength]), `heals`, `gives`, `drinkable` and `doses_in`, never `POTIONS[item.potion]` alone. `sip` takes a dose and drops the empty vial. `combine` pours one vial into another (`CaseScreen._pour_into`, when a held vial is put on one in the grid). `add_doses` tops single doses into a vial with room. `dose_cap` is the hand's room by tier; `doses` adds Moon Pestle.
- **Forms, base and coats:** `form` is "", "troche" or "syringe"; `potent` multiplies every effect's strength by `POTENT`. `effects` already counts both, so read strength there. Troches and syringes only stack with the same draught (`combine`). The Estate keeps the cauldron in `estate.base`: `base_of` is what an item gives poured in (troches half dregs, so a tin never pays back its own base), `base_for` what a brew wants. `main._lab` is the cauldron menu, `_pick_form` the Lab's form choice, and `_alchemy_term` takes the base as each is made. Brewed oils (recipes with `base`) are only on `term_potions(data, true)`. Oils and tinctures (`coat` plus `enchant`) set `Fighter.coats[slot]`, which `Enchants.has` reads like a real enchantment and `Enchants.secured` clears. Only enchantments read through `has()` belong in `OIL_FROM` and `TINCTURE_FROM`: ones folded into `numbers()` at kit time (Balanced, Guarding, Quick) wouldn't take.
- **Elixirs:** recipes with `elixir` (and `base` 20). `Alchemy.take_elixir` sets `Fighter.elixir` ({id, strength, spent}), replacing the last. `end_elixir` (from `Enchants.secured`) undoes the effects it set to `FOREVER` (quickened, night_eyes) without the end-of-haste stagger. Each one is read where its system already looks: `grants` through `Enchants.has`, and `elixir_resists` through `warded`. Conditions go through `elixir_blocks` via `blocks`. Movement, armour and spells use `speed`, `dodge`, `untouchable`, `soak`, `armour` and `potent_spells`. Knockdowns and the Phoenix use `sure_footed`, `unmoved` and `phoenix` in `Fighter.stagger`, `_fall`'s chain and knockback, and the Tide uses `tick`. `CaseScreen._drink_held` is the Head slot's drink.
- **Refresh:** `Spells.refocus` uses `refocus_die` (the ESS modifier die), `refresh_dice` (tier + 1 while Trained) as a floor, and `refocus_extra` (Innate Well; the Pendant once a long rest through `spent.bloodstone`). `Spells.steady_ally` is a gear move from `HeroKits.gear_moves` for anyone Trained; the friend's `spent.steadied` holds the once-a-round wait, and each of the two sets the other's cooldown to `SHARED_WAIT`.
- **Tricks:** `Tricks.trick` (scripts/combat/tricks.gd) picks a target near `AbilityRunner._aim_spot` within `REACH`: a `Torch` (group "torches"), a spotted `Trap`, else the floor (an `Events.noise` with no source). Greater Tricks go through `_greater`, which locks a failed target in `spent` under `LOCK` until `Spells.short_rest` calls `Tricks.rest`. `_seen` is the Subtle Trick. "trick" is a gear move for everyone, quiet in `lay_out` unless Trained.
- **The cauldron by hand:** `CraftStation` (scripts/ui) is a bench of steps, each a `_feed_<step>` and `_draw_<step>`, driven by `feed(stick, hold, press, delta)` from the player's `Seat` (tests call `feed` directly). The cauldron's steps are `CAULDRON`: put in, grind (the rod wears the material into particles toward its `grind_target`), heat (the bellows held keep a needle in a band; at 1 the brew spoils), stir (a steady turn of the stick), decant. `SCORED` steps give 0..1 each, averaged and turned into `bonus_for` (-3..+3), which `Journey.hero_test`'s `bonus` adds. Each skill tier widens the bands by `WIDEN`. Nothing is timed. `main._at_the_bench` opens it for a player's own hero only, and only while the dice can ask (`Journey.chooser`): companions, online guests and tests roll plain. `_alchemy_term` takes the bonus; the camp's `_brew`, which has no roll, takes `Alchemy.camp_doses` instead. A forge can bring its own step list.
- **The Codex:** `{kind: "codex", known: [ids, "resistant:Type"], runes}`, worked by `Enchants.absorb`, `read_into`, `runes_for` and `codex_in`. `main._absorb_rows(fee, back)` serves both the Enchanting Table and the Workshops' enchanter. `_hand_enchants` adds `[item, entry, codex]` rows, and a `runes` key on the choice makes `_craft` spend runes instead of removing a material. Loot comes through `Enchants.arcana_find` (chests, `FixedLevel` hoards, the Estate's ruin). Salts are `{kind: "salts", base}`, read by `Alchemy.base_of`.
- **Batches and Herbalist's Tools:** `{kind: "batch"}` and a second `{kind: "kit"}`, named `Alchemy.HERB_TOOLS`. `Alchemy.brew_from` takes the poorest material that suits the recipe (`suits`), or a Batch (`takes_batch`: up to Good, not `coat` or `Any` recipes) before anything better than Low. `made_from` gives the potion: a Draught of Resistance's `resists` comes from the material (`RESIST_BY`). The camp task "Cultivate" in `Main._after_the_night`, and `estate.batches`, which the Herb Garden grows (`Run` at the Term's end, `Main._herbs`).
- **Workshop potions:** recipes with `term` are left out of `brewable` (camp brewing). Their effects are "quickened" (haste) and "resist_<type>" (`warded`, carried like the other draughts).
- **Blade poison:** a `coat` recipe. `CaseScreen._coat` (placed on the main-hand slot) calls `Alchemy.coat`, which sets `Fighter.oil` with `poison` (hits left). `oiled` hands it to `_envenom`, which applies "poison" plus "venom" (ticked in `Fighter` like burn and bleed), doubled for an Assassin (`assassin`).
- **The Herbalist:** the `herb_table` upgrade and the "herbalist" post. The post is hidden from the wagon's menu until the table is fitted. `Main._herbalist_level` (the post, else a Hedge Druid Follower) and `_herbalist`, after `_tend_after` in the morning.
- **Oils:** `CaseScreen._oil` (a material placed on the main-hand slot) → `Alchemy.oil` sets `Fighter.oil`; `Alchemy.oiled` after `Heritage.landed` in `receive_attack`. `Alchemy.carry_in`/`carry_out` keep the oil and potion minutes beside `spent`. `Alchemy.neutralizes` in the spore trap.

## Elemental Savant: `Talents.savant`

- In `Fighter._soaked`, just before resistances: a party fighter's blow from a foe or a trap, of a type, worth a die (`SAVANT_BLOW` of the health, or the last of it), turns into a Savant's chosen type when that lets more of it off (`Fighter.type_share`, the silent half of `_taken_from`). The Savant is any hero of `NodeLevel.heroes` within `SAVANT_REACH` with a Ready die and the `savant` clock run down (`WarPaths.ready`, `SAVANT_EVERY`); the die goes through `Spells.spend`, named for the tray.
- `Heritage.MEMBER_MARKS` (Counsel, Seize the Day, honey) are written by checks on `Run.party[i].spent`; `NodeLevel._pack_up` keeps them when it copies the hero's `spent` back, and `JourneyLevel.rest_party` clears the member's too.

## Luck: `scripts/combat/luck.gd`

- **Where it lives:** the party member's dictionary (`Run.party[i].luck`), from and back to `CharacterSheet.luck` (`Run._begin`, `settle_roster`). The level hands each hero their member as `Fighter.luck_box` (`NodeLevel`, beside `spent`), so a fight and a check on the road change the same number. A fighter spawned alone keeps its own box. `HeroKits.fighter_data` gives `luck_die` (the WIS modifier die, 0 for a flat 1); a fighter without it (Followers, beasts) has no Luck. `Net.pools` sends the points to guests for the HUD.
- **Coming in:** `Luck.gain` (Touch of Luck doubles a failure's, the roll-over to a d4 with Touch and Bountiful Luck). `failed` once a round (`WarPaths.ready` "luck"), with Lucky Break's extra point (`luck_box.lucky_break`, cleared by `short_rest` at a node secured and `rested` at camp). `blow_result` after every `receive_attack` (in `Fighter` and `Projectile`); `save_failed` in `Fighter.add_effect`, which first spends a point on a `CONTROLS` condition to halve it; `tick` for the Fortitudes.
- **Going out on checks:** `Journey._lucky` inside `hero_test`, before the roll is shut, so the tray shows the dice: Bountiful Luck's natural 20, then, when Luck could save it, the player chooses: spend it (a point at a time until it's enough), the 3-point reroll (`_drop_last_d20`, once), or keep the roll; friends with Bountiful Luck are asked after the hero. Asked, the roll so far is shut into the tray first (`_show_so_far`) and the Luck goes on a carried roll, which isn't shown if nothing went on it. With nobody to ask, or `Run.ask_luck` off, it's spent as before: the reroll only when the dice can't close the gap. Seize the Day's failed reroll and Lucky Break give their points there too. `Luck.push` does the same for a fighter's own roll (soothing a beast).

## Growth: `scripts/rules/character_sheet.gd`, `scripts/rules/roster.gd`, the training section of `scripts/main.gd`

- **The roster.** Each saved hero has an id. A run starts from the roster as it is; when it ends, `Run.settle_roster` writes each hero back with their Experience, deaths and packed kit, and takes the dead and the Lost off it for good. Companions and other players' heroes are left alone. The hero picker offers "Delete a character" (`Main._delete_menu`, `_confirm_delete`, then `Roster.remove`), never for a hero already taken this run.
- **Experience.** `Run.earn` gives every living hero the same amount, capped at `EXP_CAP` (20) a place: entering a node gives `EXP_ENTER` (10), each deed `EXP_DEED` (2). A place is a node, a room of a hand-made dungeon, or a day on the road (`exp_key`), where the night's camp gives `EXP_DAY` (10). Towns give nothing.
- **Training,** in the yard beside the inn: 20 coin x the new level, 5 days however many train. Each level rolls the Hit Die plus CON (at least 1). Level 4 gives an Improvement (two picks: a Talent, a Skill Advance or a gear step); level 5 a Skill Advance. Skill tiers give the d4, d6 or d8 proficiency die.
- **Class features grow** with level in `HeroKits.features`: the Paladin's challenge and Lay on Hands, the Fighter's stamina, the Cleric's healing, the Rogue's sneak dice, the Ranger's quarry.
- **The dice tray** (`scripts/ui/dice_tray.gd`). Rolls outside combat go into `Journey.pending`, and the next menu opens a tray over itself: its own little world with real 3D dice, which tumble, settle on the rolled face, and show the sum against the DC. Any press skips the tumbling; the next closes it.

## Gear: `scripts/rules/catalog.gd`, `scripts/data/items.gd`

- **Catalogues.** `tools/import_rules.py` reads every class's Arsenal, Armory and Equipment into `classes.json` under `gear`. `Catalog` looks pieces up (a class's own entry first, since a name can differ by class), and `Items.info` gives each one a shape and slots: armour on the body, shields on the arm, Light weapons in either hand, foci in the off hand, symbols at the neck. `Items.GEAR` still overrides for the starting kits. A hero who shops at creation sets `sheet.shopped`, and `sheet.gear()` then gives `sheet.bought` instead of the kit; `wealth()` takes off each price, and `tidy()` drops what the hero's class can't buy. `CreatorScreen.open_shop` is the menu.
- **Masterwork.** `Materials` (scripts/data) holds the eleven. A masterwork piece is its plain gear dict with `material` added, so lookups by name still work; `Items.name_of`, `describe` and `shape`, and `Catalog.resale_item`, read the material. `Backpack.hands()` passes worn materials to `HeroKits.worn_numbers`, which adds the +1 and puts the working ones (Expert only, `Materials.working`) in `gear_tags.materials`. The fighter's hooks ask `Materials`: resistances in `_taken_from`, `soak` (Deep-Iron), `struck` (Stormglass), `steady` (Wyrmbone), `noise`, `speed`, `falls` (the pit trap) and `secured` (Living Bark). Commissions are `Run.commissions` ({who, item, ready}); `Run.collect_commissions` hands them over in town, and `settle_roster` sends unfinished ones on in the pack or `sheet.waiting`. `FixedLevel._masterwork_in` puts the rare hoard find in a `GraveGoods`.
- **Only your own.** `Catalog.usable`: from the hero's own class's catalogues, at a tier they've reached (`CharacterSheet.gear_tier`: Advanced at level 3 for Fighters, Paladins and Rangers in arms and armour, and Rogues in arms). The pack keeps the hero's `proficiency` and won't put anything else on; the pack screen says why.
- **What's worn counts.** `HeroKits.worn_numbers` works out, from what's on the figure: damage reduction from the worn armour and shield's Defense; the hand (`Catalog.hand`), which scales a blow's damage by the weapon's average damage over the kit weapon's, and its windup and block cost by Light (faster), Heavy (slower, harder) and Defensive (cheaper blocks); and the shield. `NodeLevel.dress` puts them on the fighter (`Fighter.put_on`) when a level starts and whenever a pack shuts.
- **The shield guard.** With a shield on, tapping X is the special as before and holding it raises the shield (`Intent.shield`, the `shield_up` effect). Raised, it holds its sides (`Fighter.shield_sides`): Large all four, Medium all but the one across from the guard and never Low, Small Low and the guard's direction. A covered blow chips the guard (`SHIELD_HEAVY` more for a heavy) and costs no stamina; when it's empty, the bearer staggers as if parried, and it waits `SHIELD_MENDS` before refilling. Lowered, it refills at the shield's recovery. Size sets the guard (Small 40, Medium 60, Large 85; Defensive 20% more) and recovery. Walking is slower behind it, and attacking lowers it.
- **Ranged and Thrown in hand:** `scripts/combat/thrown.gd`. `worn_numbers` gives `ranged`, `Thrown.shots` of the weapon in hand (a body weapon's shots, `TEMPLATE`, scaled by its average damage, its range at `PER_FOOT` of the catalogue's feet, Slow Loading slower); `Fighter.put_on` swaps them onto `body_weapon`, or takes shooting away (never for a Wizard, whose crossbow is the body's). `HeroKits.gear_moves` adds Ready (bow, crossbow, sling) and Throw for the weapon in hand, unless the class has its own; `HeroKits.buttons(sheet, pack)` lays them out with the class's moves, and `Exploits.refit` puts them on any hero when a pack shuts. `Thrown.throw` throws a spare from the pack, then the one in hand (`redress`), into `Fighter.thrown_items`; the projectile `drops` it as a pile; `NodeLevel._pick_up` and `Thrown.secured` give it back, into the empty hand first.
- **Companions' throws.** `AllyBrain._throw_spare` throws only while `Thrown.spares` has one in the pack (never the one in hand), at a foe in sight `THROW_REACH` away, `THROW_CHANCE` a moment, not in the stance or on Retreat; `throw_weapon` is in `FriendlyFire.THROWN`, so `_try` holds it with a friend in the line. Under Hold, `_hold` throws from the spot. `_fetch_thrown`, from `_follow` and `_go_ahead` with no foe and no threat within `FETCH_REACH`, walks to a pile holding their own `thrown_items` and takes only those (`Thrown.take_back`); a pile whose throw won't fit is skipped (`_no_room`).
- **Companions' shields.** `AllyBrain._raise_shield` holds `Intent.shield` while a foe winds up a melee blow at them within reach, or a hostile shot (the `projectiles` group) heads their way within `SHOT_SEEN`, and `SHIELD_KEEP` after. It lets go to swing, cast, dodge or sprint, and leaves it down below `SHIELD_LOW` of the guard so it mends.
- **Buying and selling.** The outfitter sells each living hero's calling's Simple and Advanced pieces into their pack; a piece they can't wear yet says what it takes. The market buys back gear from the packs (not what's worn) at 25% of its price; one CHA (Oration) haggle a piece a day, rolled in the tray, adds 5% for each point from 10 up, to 75% at most (`Catalog.resale_share`). Gear sells even while a client has a claim on the Treasure.

## A name in town: `scripts/data/towns.gd`, the town section of `scripts/main.gd`

- **The campaign.** `Run.roads()` lists the other towns' contracts. `Journey.between` is the road there (dealt as `"between"`, its `to` set); `main._arrive` then calls `Run.travel_to`, which keeps the party, purse, finds and calendar, records how the town left behind ended in `Run.settled`, and sets up the next town's job, dungeon and Factions. A carter's wagon takes them (`Run.CARTER` a head).
- **Debts.** `Run.fail_job` turns an unpaid Advance into `sheet.debts[contract]` on every hero (`Run.add_debt`, `pay_debt`, `debt`, `debts`), wipes their Influence in town, and `Run.blacklisted(faction)` shuts the client's halls. `Journey.add_collectors` shuffles the "collectors" card into every deck while anything is owed; `Run.collectors()` is who rides, `Run.collected()` what a failed Defend takes. The steward asks for payment before anything else (`main._debt_talk`). `Run.wagon_damage` is the lent wagon's lost Armor, charged at settling.
- **Lifestyles.** `scripts/data/lifestyles.gd` holds them and their numbers; `main._terms` is the inn's "terms" mark, `_spend_term` the five days and `_live` each hero's. Injuries are `CharacterSheet.injuries` (off `max_hp()`, and `Run.lasting(data)` / `Fighter.lasting()` is the Exhaustion floor every rest stops at); a craft in progress is `CharacterSheet.crafting` (with `enchant` and `resist` for an enchantment being laid by hand, or `affinity_made`). `main._pick_hand_enchant` / `_hand_enchants` and `_pick_hand_move` / `_hand_moves` set a Crafting choice holding the item and material references. `_craft` takes the material when the work starts, and `_move_by_hand` runs a move in one Term. Alchemy is `main._pick_brew` and `_alchemy_term`; `Run.party[i].brewing` carries the progress. A companion's own choice comes from `main._own_life` (`Lifestyles.own_brew`; `_is_companion` is anyone no player's controller owns). `Run.town_days` counts Terms and heaps the Bloom's call into `Run.called`, which `Run.answer_call` puts on everyone when the road reaches the dungeon; `Run.left_town` starts the count over. The Inquisitor (Dead Drops) is `main._inquisitor` and `_drop`; a caught robbery waits in `_term_crime` until the Term's summary, then goes to `_crime`. `CharacterSheet.shut_out` closes serving.
- **Towns.** `Towns.DATA` gives each town a size (Small to City: the most Influence held there and how fast Limelight drains) and its districts. A Market sells Advanced gear; the Common, Simple only.
- **Limelight.** `Run.come_home` (on the way back from the contract's dungeon) sets `limelight_due` if there's proof: the job done or Treasure. Arriving in town rolls it for each hero (`Journey.limelight_roll`, in the tray). `Run.invest_limelight`, on leaving town (setting out or for good), turns 2 into 1 Influence and drains the rest.
- **Influence** lives on the sheet (`CharacterSheet.influence`, by town), so it goes back to the roster with the hero. `Run.influence()` is the best-known present hero's. `Run.shame` takes it from everyone; `Run.spend_influence` from the best known. It stays between `Towns.LEAST` and the town's limit.
- **Faction Standing.** `CharacterSheet.standing` ({Faction id: 0 to 4}; empty means an Associate of `sheet.faction` only) and `promotions`. `Run.standing_of`, `add_standing`, `faction_standing` (the best present), `standings()` for the town's buyers; `Factions.price` takes it (an Agent's reduced type, an Officer's rejected one). `Run.word_travels` on arriving, `Run.client_standing` on a job done or failed, `Run.trusted_client` for the second opening term. The hall shows it (`main._hall_standing`) and offers `_audience` and an Officer's `_backing` (`Run.backed`, once a visit).
- **Faction Work and Devotion** are Lifestyles: `main._faction_work` and `_promotion`, `main._devotion`. Devotion's blessing is `member.blessed` until a dungeon level carries it into `Fighter.blessing`, which `add_dread_meter` spends before Dread; `member.blessing_begun` clears it on the next road or town level. `Run.answer_call` spends it first. Recovery in a Temple town adds the priest's d4s (`Lifestyles.care_dice`).
- **The Silver City** is `Towns.DATA["The Silver City"]` (`house`: Carmesi) and contract `"workings"`; its tile is `scenes/tiles/town/silver_city.tscn` from `tools/build_city_tiles.gd`, with Carmesi's banner `materials/carmesi_banner.png`. The six Faction halls face each other across Guild Row, east of the plaza; the Arena (ring 16 m across, a walkway, then the stands) is in the south-east, and a bout starts hero and champion 8 m apart with the party watching from the way in. `TownLevel.DISTRICTS` puts a mark at each district's spot, and `hall_spot` finds a Faction's hall ("Hall_<faction>", or the older towns' names). `main._library`, `_noble`, `_arena`, `_undercity`; the fence is `Factions.FENCE` through `_trade`.
- **The Mountain road** (`JourneyCards.BIOME` "Mountain" for `"workings"` and `"climb"`, which `Journey.between` uses when the Silver City is at either end). `Wilds.look` gives "mountain", so `tile_for` takes a card's `mountain_tile`, `JourneyCards.road_cards` deals only the Road Cards that have one, and the wild kit is `scenes/tiles/wild/mountain_*`. All of it, the eight cards' places and `mountain_camp` come from `tools/build_mountain_tiles.gd` (materials redrock, redearth, scree, pine, ice, hide). `RoadFinds.DATA` has a "mountain" weight on each find. The cards are `main._scree`, `_ledge`, `_razorhail`, `_ogre`, `_giants_toll`, `_wyvern`, `_aerie` (and `_hermitage_rest` on `_camp`, `_study_with_monks` in the morning); `_road_harm` hurts without killing. `JourneyLevel._spawn_pegasus` / `pegasus_leaves` are the unicorn's pattern. Ogres and giants have `"hurls"`: `EnemyBrain._hurl` throws their weapon's ranged rocks past `HURL_FROM` and clubs nearer. The wyvern and the pegasus are `models/wyvern.glb` and `pegasus.glb`. A pegasus is `Mounts.KINDS.pegasus` (`wild`: never in `Mounts.for_sale`, never recoloured); `_horses_out` leaves alone a horse its rider let go. Climbing Gear is `Run.climbing_gear` and `Journey.climbing`.
- **The Deep Workings** (`DungeonMap.mine`, picked by `Run._new_map` for `"workings"`). Its galleries have `mine` (stitched from `Stitcher.MINE_TILES` and `MINE_CAMPS` by `NodeLevel._lay_out`), `deep` (`NodeLevel._guarded`: a leader, the Earth Elemental, holds the last room) and `trapped`; the last place is kind `"breach"`, `BreachLevel` (a `FixedLevel`). `main._on_node_finished` ends a contract only at `CONTRACT_ENDS`. Set pieces come from SPOT markers by name in `NodeLevel._spawn_mine_props`: `OreVein`, `TrappedMiners` (`Run.rescued`, paid by `main._miners_brought_up`), `MineCart`, `LiftCage` (also the ladder), `RottenTimbers`, all in `scripts/dungeon/mine` and all Interactables so a return visit remembers them. Light-shy foes (`lightshy`) balk in `EnemyBrain._balks`; `silver_burns` foes take `Fighter.SILVER_BURN` from a hero whose sheet is `silvered` (`main._silver`). Tiles from `tools/build_mine_tiles.gd`; the elemental is `models/elemental.glb`.
- **Holdings** (`scripts/data/caravan.gd`, `Caravan`). `Run.holdings` is the party's pool and `Run.holding_paid` the ledger; `Run.own_wagon` is `{damage, upgrades, nest}` or empty. The upgrade table is `Caravan.UPGRADES`, with its numbers in `ARMOR_ADD`, `MOBILITY_ADD`, `PROFILE_ADD`, `CARGO_ADD` and the constants beside them; `Caravan.working(wagon, crew)` says which stations are manned. `Journey.load_wagon` copies the owned wagon (or the lent one) onto the road, `Journey.has(id)` asks whether an upgrade is fitted and manned, and `Journey.return_wagon` (from `main._off_the_road`) keeps the damage on an owned wagon or charges it on a lent one. Cargo: `Run.cargo()`, `cargo_left()`, and `give`/`to_wagon` respect it. The town marks are `main._moneychanger`, `_wagon_yard` and `_wainwright`, put beside existing spots by `TownLevel._mark`'s shift. Repossession is `Run.repossess`, from `main._debt_term` after wages. `CaravanWagon._fittings` draws the upgrades as greybox.
- **The Estate** (`scripts/data/estate.gd`, `Estate`; batch a). `Run.estate` is the land or `{}`: `Estate.found` lists its fields. `Run.found_estate`, `estate_here`, `add_retainers`, `officer_level`; `Run.run_estate` catches up every Term (`_estate_term`: rent, the Herb Garden, `bank_turns`) and month (`_estate_month`: the Granary and the Abbey) since it last ran, each month with its own seeded dice, and leaves lines in `estate.news`. `Estate.working` staffs buildings in build order; `has`, `income`, `house_share`, `home_life`, `cant_grow`, `cant_build`. The place is `EstateLevel` (a `TownLevel` on `scenes/tiles/town/estate.tscn`, from `tools/build_estate_tiles.gd`), which puts up the house by size and buildings where the blueprint puts them (see the Estate's land), with a `Label3D` name and the marks in `EstateLevel.DOORS`. In main: `_estate_gate` (the town's "estate" mark), `_found_estate`, `enter_estate`, `_estate_hall`, `_vault`, `_granary`, `_herbs`; Terms at home go through `_at_home`, `_life_open` and `_term_place`, and Estate Management is the Lifestyle `"estate"` (`_estate_acts`, `_manage`). Officers are Follower posts in `Estate.OFFICERS`: `Crew.at_home` keeps them off the wagon and out of `Crew.any`, and `Crew.post_level` adds the Atlas Guild. The Cartographer is `main._chart_ahead`, between building a `Journey` and `show_caravan`. Batch b: `Estate.UPGRADE`, `ups` and `cant_upgrade`; `Estate.PROJECTS`, `cant_start`, `free_hands`; `Run.clocks_turn` (the Bank and every project, from each Term and each hero's `main._manage`), `Run.start_project`, `Run._project_done`. `Run.run_estate` interleaves Terms and months in calendar order. `Run._estate_month` settles waiting matters (`_settle_matters`), rolls `_season_event` (its `kind` picks a face for tests), then the Granary, Abbey, Orchard and the Spy's season secret. Waiting matters, the rival and the duel are at the Steward (`main._estate_matters`, `_rival_duel`, `_duel_over`; `EstateLevel.start_bout` puts the champion on `EstateLand.ring`). The Shrine's favour is `member.favour`, made `favour_live` by `Run.answer_call` and spent in `Journey.hero_test`; the map is the `adv` of the Lost test in `main._take_road`. Great secrets carry `great` and are worth `Estate.GREAT_SECRET` times as much.
- **The Estate's land** (`scripts/data/estate_land.gd`, `EstateLand`; Phase 3). `Run.estate.land` is `{cells, features: [{kind, cells, left}], lots}`; a building has `at` (its top-left square) and `turn`, and a work is in `estate.works` (`{id, at, ready}`), with `plans` the stakes (`{id, at, turn, move}`) and `stock` the loads of timber, stone and brick. `Run.estate_land` brings an older Estate onto the grid (`carry_over`, `first_fit`). Placing: `cant_place`, `cant_work`, `plan`, `unplan`, `moving`, `plan_cost`, `pull_down`; `Run.raise_planned` builds or moves from a stake for the Term's `build` act. Land: `lots`, `lot_price`, `buys_out`, `tier_for`, and `Run.cant_buy_lot` / `buy_lot`. Works: `working_works`, `wheel_turns` (into `Estate.ups`), `stock_pays`, `work_term` (from `Run._estate_term`). Defence: `edges`, `covered`, `wall_share` (into `Estate.defense`), `wall_round`, `open_side`, `edge_squares`. The table is `BlueprintScreen` (`main._blueprint`), on the backpack's `case_*` controls; `Net.share_screen` sends guests a note while it's open. `EstateLevel` draws the land in `_before_bake` (a `NodeLevel` hook after `_overgrow`), all of it before the navigation is baked so it's walked round: the tile's own ground, yard and plots go, and the land is laid square by square (12 m, `CORNER` centring the grant across the tile with its south edge at the gate strip), with hedges or walls on the edges, features, lanes (`_paths`), then `_raise`: the house at `house_door()` and each building on its squares (`_grid_building`: `MARGIN` clear at its sides, a `DOORYARD` of 5 m in front of its door and `BACKING` behind, so a door's prompts never stand against a hedge; the Herb Garden and Training Yard are open ground from `_open_ground`, beds in rows and a fenced pen) and the works, all under the navigation region. `_spawn_props` then puts the marks at the doors `_raise` kept. Names come from `_sign`: over the roofs, fading out inside `SIGN_NEAR`. `square(c)` is the centre of a square. A Raid while home is `estate.raid` (`Run.at_estate`); `EstateLevel.raid_comes` brings the raiders and militia, and its result comes to main as `estate_raid_won` / `estate_raid_lost` (`Run.raid_over`). The delves are `main._estate_delve` (a one-place `NodeLevel` from the `estate_haunt` and `estate_ruin` marks) and `_delve_over` (`Run.ruin_emptied`). The duel's square is `EstateLand.ring`.
- **Legacy** (`scripts/data/legacy.gd`, `Legacy`; `scripts/core/household.gd`, `Household`; batch a). The household is `household.json` in the save slot (`Household.path()`, see Saves): `Run.start_party` loads it (`_load_household`, for a run from town, not a guest's) and `Run.settle_roster` saves it (`save_household`); `Run.household_on` says this run has one. It holds the Estate (its `term` and `month` set to the new run's calendar), Holdings and `holding_paid`, `own_wagon`, `crew.followers`, `Run.bloodlines` (Lines by family name: `{lp, earned, form, talents, heirlooms}`), `retired` (sheets), `heirs` and `inherited` (whose Amber Elf Inheritance is in). Sheets carry `line`, `free_to` (an heir's free training), `legacy` (once-only deeds) and `retiring`. `Run.has_line` (a hero on this roster), `earn_lp` (the first makes the Line), `earn_lp_all`, `spend_lp`; LP told elsewhere go through `Run.legacy_news`. Deeds: `main._contract_legacy` at the report, `_manage` for growing, `_do_training` for the top level, `Run.add_standing` for Officer. A Scion is a Follower with `scion_of` (`Crew.scion_of`, `Run.scion_cap`, `mentor_level`); a retired hero is a Follower with `retired`, `hero` and `job`, which `Crew.hired` leaves out of wages, Loyalty and `used`. `Run._retire` and `_succeed` (at `settle_roster`) make the heir record; the hero list offers it (`main._raise_heir`), and `Legacy.raise_heir` applies it in the creator's `created`. Menus: `main._your_line` (from `_terms` and the Steward at home), `_confirm_retire`, `_rename_line`, `_mentor` (the `"mentorship"` Lifestyle). Tests clear the household with the roster (`test_suite._ready`). Batch b: an Heirloom is a gear dict with `heirloom` (its Line) and `step`; `Backpack.hands` hands each worn one's step to `HeroKits.worn_numbers` (weapon damage, or Defense), and `Materials.title` names it. `Run.make_heirloom`, `heirloom_count`, `heirlooms_on`, `_take_heirlooms` (at `_succeed`: grown for the heir with `Legacy.grown`, else into `Run.heirlooms_waiting`), and `_join_lines` (start of a run: a hero of a Line's family name joins it and brings home what waits). `_sell_gear` skips Heirlooms. Family Talents are `line.talents`; `Talents.family` lets `Talents.refusal` skip the class list and requirements. A Sworn House is `line.sworn`: `Run.cant_swear`, `main._sworn_house` at the Steward, `Run.sworn_welcome` (in `enter_town`) and `Run.patron_cost`. Towns carry their `house`; `Legacy.house_of`.
- **Arena bouts.** `_spend_term` pays, then hands the Term's fighters to `_next_bout`; `TownLevel.start_bout` makes a one-man Pack with `bout` set and `begin_duel`. `Pack._watch_duel` ends a bout with "bout_won" or "bout_lost" (no turning hostile), `TownLevel._on_pack_resolved` retires the pit fighter, helps the hero up and emits the landmark, `main._bout_over` records `_bouts` and, after `BOUT_GAP`, the next bout or `_term_passes`, which is the old rest of `_spend_term`. `_bouts_on` keeps the counters shut meanwhile. `_prize_fight` falls back on the roll without `_bouts`.
- **Secrets** are `Run.secrets` (`secrets_here`), from `main._skulduggery`. Research is `_research` and `_study`.
- **Favours** at the Term are `{"favour": true}` on a hero's choice (`main._favour_cost`, `_term_favours`, spent in `_spend_term`).
- **What it does.** `Towns.price` for buying (outfitter, arms, healer, crew), `Catalog.resale_share` for the stall's first offer on gear, and `Towns.SHUNNED` shuts the Faction halls and the crew. Favours: a rumour at the tavern, advantage on a haggle, Advanced gear for the day where there's no Market.

## Dice, theft and the law: `Towns`, `TownLevel`, the law section of `scripts/main.gd`

- **Bones** (`Journey.bones`): the house's 2d6 then yours, both in the tray; a cheat that worked turns your lower die to a six (shown struck out). `main._den` and `_bones` keep the streak the house has seen, how often you've been caught this visit, and the day the door was barred.
- **Theft** (`main._steal`): the party's best at DEX (Stealth) against `Towns.theft_dc`. Torches and gear at the outfitter, a purse at the market.
- **Crimes** (`main._crime`) make the party wanted (`CharacterSheet.wanted`, by town) for `Towns.fine`, and bring `_the_watch`: pay, the cells (`_cells`), a favour, or resist. While wanted, every counter sends you back to the watch (`_counters_open`).
- **The watch in the street** (`TownLevel.call_the_watch`): watchmen (`Enemies.DATA.watchman`, a House Soldier) with `spares` (they never finish off the fallen) and `surrenders` (kneel at `Towns.SURRENDERS_AT` health). With them out, downed heroes are bound (stable), and everyone down is `jailed` instead of lost. A watchman's death is `killed_watch`: `Run.ban`.

## The Fighter: `scripts/combat/feats.gd`, `HeroKits.fighter_features`, `HeroKits.fighter_moves`

- **On the sheet:** `calling_choice` and `feats` (best first). `tidy_feats` keeps a Fighter's count at their level + 1, filling from `Feats.PREFERRED`, which is also what AI Fighters and new characters start with.
- **Buttons:** `fighter_moves` puts the first two strike feats on X and Y (`specials`), and Second Wind, Action Surge and the other active feats on the bar. `Fighter.special_list()` puts a Bash shield's `shield_bash` in front.
- **Feats in hand:** `HeroKits.worn_numbers` gives `tags` (damage types, Defensive, Finesse, shield, polearm, DEX); `Feats.ready` checks a feat's `needs` against them, and `Fighter.has_feat` is known-and-ready.
- **Hooks in `Fighter`:** strikes carry `Attack.feat` and `Feats.on_hit` does the rest (taunt, hobble, root, bleed, menace, armour lost); `sure` blows can't be parried; `_reaped` for Reaping Strike on any block; a parry opens `riposte`; `_longest_chain` for Multi-Attack and Rain of Blows; `temp_hp` for Unstoppable; `feature("dr")` for Ironclad; `rally` and `rally_uses` for Last Stand; `surging`, `crushing` and `rain_of_steel` effects.

## The Paladin: `scripts/combat/spells.gd`, `scripts/combat/spirit_weapon.gd`, `HeroKits.paladin_features`, `HeroKits.paladin_moves`

- **On the sheet:** the Oath in `calling_choice`, `style`, and `spells` (oath spells too, in bar order). `tidy_oath` fills cantrips and spells to the class table from `Spells.PREFERRED` and adds the Oath's; `chosen_spells` is what the Paladin picked. `casts()` is now level-aware and `class_mana_dice()` follows the Paladin table.
- **Mana on the fighter:** `mana_dice`, `mana_sides`, `mana_tapped`; Corrupt and Burned dice in `spent` (`mana_corrupt`, `mana_burned`) so camping clears them. `Spells.spend` churns, rolls and returns the Mana Roll; `Spells.settle` gives spent dice back after `CALM_AFTER`; `Spells.refocus`. The fighter's own `rng` rolls them. `take_pure` is damage past everything (Mana Burn, Warding Bond).
- **Mana on screen:** `Spells.spend` tells `Events.mana_rolled` what it rolled (spell, dice, Mana Roll, Ready left, newly Corrupt, burns), and `Net` passes it on to guests. The caster's own pane in `Hud` shows a small tray under the Tension bar for a few seconds: the dice tumble, then land, with Corrupt 1s in purple and burns in red, and a toast names what was spent. When a companion that nobody drives turns Corrupt or burns, its player gets a toast.
- **Casting:** spells are Abilities with a cast time; `AbilityRunner` sends any `Spells.known` id to `Spells.cast`, which refuses before spending. Bolts are `Projectile.loose` with `shot.spell` for `Spells.bolt_hit`; saves are `Spells.glow` then `land`, and a dodge while `glowing` sets `slipped`. `Fighter.use_ability` refuses what `Spells.affordable` says no to.
- **Concentration:** `concentrating`, `focus_effect` and `focus_on` on the caster, timed by the `concentrating` effect; `Spells.lose_focus` on going down, a broken guard (block or shield) and a heavy hit.
- **Hooks in `Fighter`:** `blessed` and `dropped` in `_start`; `style_damage` on melee blows; `Spells.on_hit` for Divine Smite (`Attack.feat == "divine_smite"`) and `searing`; `guided` spends itself on the next blow and stops a parry; `Spells.armour_bonus` (Shield of Faith, Warding Bond) in `_soaked`; harmful effects (`Spells.HARMFUL`) tick faster by `Spells.easing`; `Spells.protect` and `ClassFeatures.enmity` scale a hit; `ClassFeatures.wronged` arms Retribution; `pursuing` doubles a dodge.
- **Enemies:** `commanded_flee` makes the brain run from `commanded_by`; `sanctuary` puts a hero last in `_pick_target`.
- **AI:** `AllyBrain._fight_like_a_paladin`. **Playthrough:** `level2` to `level5` start the party at that level.

## The Cleric: `Spells` (Cleric section), `scripts/combat/hearth_wall.gd`, `HeroKits.cleric_features`, `HeroKits.cleric_moves`

- **Shared with the Paladin:** `Spells.TABLES` (mana dice, spell level, cantrips, spells known or prepared, by class), `Spells.CALLINGS` (Oaths, Domains), `Spells.granted` and `open_to`. `CharacterSheet.tidy_spells` serves both; `chosen_spells` leaves out what the calling grants, and `spell_limit` reads the table. `HeroKits.caster_moves` picks the buttons. Spells marked `camp` take no button (Hearth's Welcome); `calm` ones need `Spells.watched` to be false.
- **Preparing:** `main._caster_spells` (with a `back` for camps) and `_swap_spell` use `_set_spells`, which changes the live hero's buttons without healing. Offered in the inn's yard, at a road camp, and after a dungeon campfire (`NodeLevel.camped`, `main._on_camped`). Creation has a row for each chosen cantrip and spell.
- **Channel Divinity:** `spent.channel` against `feature("channel")`; `Spells.short_rest` on `NodeLevel._check_secured` gives it back and cleans Corrupt dice. `Spells.destroy_the_profane` (frightened: the brain runs from `commanded_by`, and any hurt ends it) and `Spells.warmth_of_home`.
- **Hooks:** `sacred_wait` in `ClassFeatures.extra_damage`; `guardian_spirits` with `spirit_roll` and `spirit_waits` (`Spells.tend_spirits`); `daylight` in `brightness`, `visibility`, `_other_light` and the lantern, and `Spells.in_daylight` softens the undead in `_start`; `HearthWall` lives while the caster has `hearthfire`; `Spells.hearthguarded` in `add_dread_meter`; `data.steady` keeps Concentration through heavy blows; `data.resists` gets Cold.
- **Road camp:** `Journey.camp(grove, keeper, welcome)`; `main._keeper()` finds the Hearth Cleric, whose second task is `_work[i + KEEPER_TASK]`; `_welcome` is who casts Hearth's Welcome.
- **AI:** `AllyBrain._fight_like_a_cleric`.

## The Rogue: `scripts/combat/exploits.gd`, `scripts/combat/caltrops.gd`, `HeroKits.rogue_features`, `HeroKits.rogue_moves`

- **Exploit Dice:** `feature("exploit_dice")` and `exploit_sides`, spent in `spent.exploits`, rolled with the fighter's `rng`. `Exploits.secured` (on `NodeLevel._check_secured`) gives them back and puts thrown daggers back in the pack; camping clears `spent` as ever.
- **The sheet:** `CharacterSheet.exploits`, `specialties`, and the Thief in `calling_choice`, all kept by `tidy_rogue`. Training: `main._rogue_growth` (the Thief, new Exploits, the third specialty), `_swap_exploits` in the yard. Creation has a row for each specialty.
- **Strikes** are `Abilities.DATA` attack blocks whose `Attack.feat` is the Exploit; `Exploits.on_hit` in `_land_attack` spends the die and leaves `cheap_shot`, `dropped`, `slowed` or `weakness` (`Fighter.weakness`, `weakness_from`, read by `Exploits.exposed` in `ClassFeatures.extra_damage`).
- **Hooks in `Fighter`:** `cheap_shot` and `blinded` halve a blow in `_start`; `blinded` stops parrying, blocking and the shield; `feinting` on the attacker stops a parry; `Exploits.slips` before a hit lands mid-dodge; `Exploits.uncanny` scales a hit (`uncanny_wait`); Evasion in `_soaked` beside the aura; `Exploits.escapes` in `add_effect` for root, rooted and held; `supreme_sneak` in `visibility`. Sneak Attack needs `gear_tags.sneaky` (from `worn_numbers`) or `ranged` from `Projectile._wound`.
- **Kit buttons:** `Exploits.kit_buttons(pack)`, and `Exploits.refit` when a level spawns or dresses a hero (`Fighter.pack`). `_use_up` takes from the grid only.
- **Out of a fight:** Specialist's d4 and Patter or Practised Hands (`Exploits.town_die`, peeked by `Journey.bonus_dice`, used by `roll_bonus`); Fast Hands in `PlayerController` (`seconds_for` times `fast_hands`); Magpie in `Catalog.usable` (`proficiency.magpie`); the Fence is `main._fence` from the den; Rogue's Cant is `ParleySession.CANT`, once a band (`cant` meta on the pack).
- **AI:** `AllyBrain._fight_like_a_rogue`.

## The Ranger: `Spells` (Primordial section), `scripts/combat/wild_patch.gd`, `HeroKits.ranger_features`, `HeroKits.ranger_moves`

- **Spells:** Primordial spells sit in `Spells.DIVINE` with `source: "Primordial"`; `open_to` keeps each class to its `SOURCES` and `COLOURS`. `Spells.styles(job)` gives the Paladin's or the Ranger's Fighting Styles; `CharacterSheet.tidy_spells` and `main._caster_growth` use it. The Monster Slayer is `calling_choice` (`Spells.HUNTS`), working from level 2.
- **Ground:** `WildPatch` is Mold Earth (timed), Grasping Roots, Spike Growth and Glowmoss Dust (while the spell is held). `Spells._spot` puts it on the target if in reach. `Spells.glow` takes a second callable for a foe that dodged: half, for Gale Burst and Ground Tremor.
- **Hooks in `Fighter`:** `guidance` stops a parry and spends itself on a hit; `glowmoss` and `resilient` in `_soaked`; `shot_mult` (Archery) on shots in `_start`; `twin_damage` on every second light blow in `begin_attack`; Slayer's Mark skips resistance in `_taken_from`; `_quarry_touch` halves harmful effects just after the quarry hurts you.
- **Quarry:** `ClassFeatures.quarry_die`, `slays`, `kind_of` (the monster's type) and `lore`.
- **Road:** `Journey.level_of` is the post holder's level, plus `EXPLORER` for a Ranger; `Journey.explorer` and `has_snares` for foraging; `main._land_reader` and `Journey.land_read` for Primeval Awareness.
- **AI:** `AllyBrain._fight_like_a_ranger`. **Playthrough:** `ranger` puts a Ranger in the Rogue's place.

## The Fighter's subclasses: `scripts/combat/war_paths.gd`, `Feats.SUBCLASSES`

- **On the sheet:** `CharacterSheet.subclass` from level 3 (the Warmonger unless chosen; `main._fighter_subclass` asks in training), and `kensei`, two names from `WarPaths.arsenal()`. `Feats.count` adds Student of War.
- **Numbers:** `HeroKits.fighter_features` by subclass; Combat Supremacy doubles `superiority` itself, while `war_die` stays one die. `worn_numbers` tags `kensei` and adds its Defense.
- **Hooks:** `WarPaths.feat_landed` from `Feats.on_hit`; `landed`, `blow_mult` (criticals, Turn the Tide), `interposer`, `through_guard` and `steadfast` in `Fighter.receive_attack`; `extra_damage` in `ClassFeatures.extra_damage`; `on_kill` in `take_damage`; `tick` in `_tick_timers` (the `war_waits` clocks, Survivor, Ascendant); `defense` in `Spells.armour_bonus`; the Herald in `Spells.hearthguarded`; Fresh Fury in `ClassFeatures.action_surge`; `secured` in `NodeLevel._check_secured`.

## The Paladin's Oaths: `scripts/combat/oaths.gd`, `Spells.OATHS`

- **On the sheet:** `calling_choice`, set at creation; the creator's row calls `tidy_spells` so the Oath's spells follow it. `Oaths.title` names it.
- **Numbers:** `HeroKits.paladin_features` by Oath; `paladin_moves` adds `aegis_bash` or `sacred_weapon` after Lay on Hands; `worn_numbers` gives the Aegis its shield Defense.
- **Hooks:** the Aegis is the Guardian's Interpose (`interpose` feature), with `bulwark` and a Challenge in `WarPaths.interpose`. `Oaths.blow_mult` (Sacred Weapon) and `riposte` in `Fighter.receive_attack`; `rebuke` and `on_kill` in `take_damage`; `alacrity` on foot speed; `sacred_edge` in `ClassFeatures.extra_damage`; Blade Saint in the smite of `Spells.on_hit`; `spared` where `EnemyBrain` flees or kneels; `advantage` in `Journey.hero_test`; `secured` in `NodeLevel._check_secured`.

## The Cleric's Domains: `scripts/combat/domains.gd`, `Spells.DOMAINS`

- **On the sheet:** `calling_choice`, set at creation; `channels()` gives Destroy the Profane and the Domain's own, and `fighter_data` passes them on as `channels`. `forge` holds a Blessing of the Forge ("weapon" or "armour"), set by `main._forge_entry` at either camp; `worn_numbers` reads it.
- **Channel Divinity:** `Spells.CHANNELS` lists them all; `AbilityRunner.channel` runs the pick, and `channel_pick` chooses for an AI hero.
- **Hooks:** `Domains.true_strike` (Guided Strike) at the top of `Fighter.receive_attack`, and `flare` (Warding Flare) on the damage; `landed` (War Priest) beside `WarPaths.landed`; `soak` (Soul of the Forge, Elemental Protection) in `_soaked`; `disciple` and `blessed_healer` in the healing spells; `sunlit` in the Radiant and Heat cantrips; `secured` in `NodeLevel._check_secured`. Rekindle Life reads `state_time` on a dead hero, and uses `rise`.

## The Rogue's subclasses: `scripts/combat/rogue_paths.gd`, `Exploits.CALLINGS`

- **On the sheet:** `calling_choice` from level 2, chosen in `main._rogue_subclass`. `Exploits.GIVEN` adds First Aid or Sabotage free; `chosen_exploits()` leaves them out of the count. `all_specialties()` adds the Scout's two skills.
- **Hooks:** `RoguePaths.untouched` and `sneak` in `ClassFeatures.extra_damage` (`Fighter.swung` marks a foe that has attacked); `skirmish` in `Fighter._begin_dodge`; `speed` on foot; `tended` on bleeding out; the Field Medic in First Aid and `_cast_time`; `sabotage` in `Exploits.on_hit`; `throw_charge` from `AbilityRunner`; `scout` and `scouts_ahead` in `Journey.level_of` and the camp's Scout Ahead; `secured` in `NodeLevel._check_secured`.

## The Ranger's subclasses: `scripts/combat/ranger_paths.gd`, `Spells.HUNTS`

- **On the sheet:** `calling_choice` from level 2 (`main._ranger_subclass`), and `prey`, `tactic`, `constellation`, `imbue` (`RangerPaths.CHOICES`, `tidy_ranger`), chosen in training and cycled at camp by `main._ranger_entries`; `fighter_data` copies them out.
- **Hooks:** `die_bonus` and `die_mult` in `ClassFeatures.quarry_die`; `horde_breaker` and the Archer in `extra_damage`; `marked` in `quarry`; `fallen` and `takes_alive` in `Fighter.take_damage`; `escapes_horde` in `_begin_dodge`; `pinned` in `_soaked`, `was_hit` after a blow lands; `imbued_hit` on the damage, `silvered` and `sought` past resistance and the dodge; Steel Will and the Lantern on Dread; `tick` (Witch Sense, Starlit, No Escape) beside `WarPaths.tick`; `breaks_omen` in `NodeLevel._spend_omen`; `Spells.heal_bonus` for the Chalice; `secured` in `_check_secured`.

## Beasts, treats and bonding: `scripts/data/beasts.gd`, `scripts/control/beast_brain.gd`

- **Treats** are pack items (`Items.GEAR`, `Beasts.TREATS`), bought by `main._treats` and foraged by `Beasts.forage` (`NodeLevel.forage_treats` at a campfire, `main._after_the_night` on the road).
- **The pause:** `Pack.notice` makes a `Beasts.wary` pack WARY for `WARY_TIME`. **Soothing:** `PlayerController._beast_prompt` (hold for a Ranger, `_soothe_candidate`), then `NodeLevel.soothe` → `Beasts.soothe` → `Pack.soothe` ("soothed" earns like a parley). `parley_spent` marks the one try.
- **Throwing:** `Beasts.toss` puts `eating` on beasts near the bait; `EnemyBrain` walks to `treat_at`, `Pack.tick` holds the wait, `_on_attacked` ends it.
- **The beast:** on the sheet as `beast` and `kennel`. `NodeLevel.spawn_beast` builds it from `Beasts.companion` on its Ranger's numbers; `Fighter.master` and `Fighter.beast` link them; `beasts` is in `party_fighters()` (foes see it) but not `heroes` (seats, orders, saving). `member.beast_hp` carries its wounds between nodes; rests erase it. `bond` swaps in a soothed one; `_beast_died` clears the sheet.
- **Hooks:** `Beasts.bite` on the damage, `pack_tactics` in `MonsterMoves.blow` (Pack Hunter now counts only its own side), `coordinated` after a blow lands, `shielded` in `take_damage`. A beast isn't carried, has no body to recover and no Dread.
- **Town:** `main._stable` (from the Market) swaps beasts; `_raise_hounds` after a Term gives a dead beast's Ranger a new hound.

## The Wizard's subclasses: `scripts/combat/arcane_paths.gd`, `Spells.SCHOOLS`

- **On the sheet:** `calling_choice` from level 3 (`main._wizard_subclass`); `blade`, a Bladesinger's weapon from `Catalog.blades()`, chosen in `main._blade`. `proficiency()` passes `blade` and `light_armour` on to `Catalog.usable`. `worn_numbers` tags the armour's weight and a Heavy weapon.
- **Hooks:** `on_cast` after a spell in `Spells.cast`; `ward` in `Fighter.take_damage` for heroes (the ward lives in `spent`, so camp clears it); `defense` in `Spells.armour_bonus`; `speed` on foot; Bladesong spares concentration from a heavy blow; `tick` ends the song in the wrong gear; `landed` and `quick_cantrip` in the hit loop, `use_ability` and `_cast_time`; `secured` in `_check_secured`.

## Talents: `scripts/combat/talents.gd`

- **On the sheet:** `talents`, each "id" or "id:choice" (a weapon, colour, damage type, class, or the attribute raised); `take_talent` applies the raises to `bonus`. `gear_steps` add to `gear_tier`. `improved` counts the level 4 picks; `tidy_talents` (from `at_level`) gives a companion `Talents.DEFAULTS`, and a save from before Talents reads as already improved. Quartermaster passes `also` in `proficiency()` to `Catalog.usable`.
- **Screens:** `main._improve`, `_pick_talent`, `_talent_chosen`, `_attribute_increase`, `_gear_step`; `_advance_skill` takes a `then`.
- **Swapping at a rest:** entries keep what they really raised ("war_caster:CON+1,WIS+1"); `talent_gains`, `drop_talent`, `swap_problem` (tried on a copy: lists, prerequisites, choices, then every other Talent's prerequisites) and `swap_talent` on the sheet. Screens: `_talents_who`, `_talent_swap`, `_talent_instead`, then `_talent_chosen` and `_attribute_increase` with `swap`, and `_swap_done`. `Run.rests` counts campfires, road nights, training and leaving town; a member's `swapped_at` allows one swap each. `_refit_hero` updates the hero without healing them and takes off gear they can't use (pack, else floor, else wagon), saying so.
- **Numbers:** `HeroKits.fighter_data` copies `talents` and sets `arsenal_pbv`, `inspiration`, `steady`, noise and traps; `worn_numbers` adds Armor Expert, Weapon Discipline and Shield Mastery, and tags the weapon's name and Light.
- **The second batch** (20). Prerequisites may be `scores_any` (Spell Sniper, Scrutinous) or `tongues` (Personality Mimic: Madaic, the hero's own language, and Skritt once the party follows half of it).
  - Body, mind and spirit (`Talents.KINDS`): Physical and Spiritual Fortitude shrug off one condition of their kind a minute (`shrugs`, in `Fighter.add_effect`, `MonsterMoves.hold` and Blight in `_drain`). Resilience shortens those of its attribute's kind by a quarter (`resilient`, also the dread meter for the mind). Physical Fortitude also halves knockback.
  - Critical Training adds 5% to the critical chance in `WarPaths.blow_mult`. With a `heavy_weapon`, Heavy Weapon Mastery makes a critical's next swing half the wind-up (`follow_through`), and once every 6 s lets a heavy blow through resistance (`mastered`, read by `pierces`).
  - `_openings` in `Talents.extra`: Vanguard Tactics (+Arsenal PB ×8, slowed 2 s) and Sentry (rooted 1 s) on a foe winding up at someone else; Opportunist ×1.15 on a staggered foe; Mage Slayer +8 on anything that `casts` (mana or a monster move), and in `landed` any blow staggers it out of a wind-up; Comrade marks a foe (`comraded`, 4 s) for a friend's next blow, ×1.15.
  - Dual Wielder ×1.5 on `twin_damage`. Hand-to-Hand: `tick_held` hurts the holder by `str_value` ×8 a second, and a wriggle counts double.
  - Drill Routine: `inventory_slots` +5, and `Talents.secured` takes a point of Exhaustion off once between camps. Horizon Walker: `strain` ignores a point of Exhaustion, and `Journey` takes a point off each leg's (`road_spared`). Aware: no daze from a spider's drop. Covert: `fight_starts`, from `Pack.turn_hostile`, vanishes the hero for 3 s, once every 30 s.
  - Spell Duelist doubles a shot spell's reach (`shot_reach` in `Spells._bolt`), and touch spells reach 4.5 m (`as_cast`); Spell Sniper adds 15 m. Scrutinous: `skill_tier` +1 on PER skills.
  - Actor ×1.5 on the first good parley answer; Personality Mimic ×1.25, ×1.5 with a people that has its own tongue, and +0.25 on reading the mood (`parley_mult`, `grasp_bonus`).
  - Chef: `eat_treat`, a button from `gear_moves`, two a camp (`spent.treats`), for temporary HP of the Crafting PB ×8.
- **Hooks:** `extra` and `landed` in the hit loop, `on_kill` with the other kill hooks, `pierces` in `_taken_from`, `behind_shield` and `shield_shove` around the shield, `keeps_focus` where a broken guard drops Concentration, `parry_window`, `speed` and `tick` on foot, `bleed` and `tending` for the fallen, `mana_bonus` in `Spells.spend`, `trap_hurt` in `Trap`, `camped` at campfires and the road's rest.

## Heritage traits: `scripts/combat/heritage.gd`

- **Who has what:** `HeroKits.fighter_data` copies the heritage's trait names into `traits` (`Heritage.names_of`), with `mutation`, `forms`, `breath` (a Kappa's from `BREATH_OF`), `con_value` and `feet`. `Heritage.has(f, name)` asks, for party fighters only. `IN_PLAY` and `WORDS` tag each trait in the creator; the rest show "not in yet".
- **On the sheet:** `mutation`, `mutation_rolled`, `mutation_owed`, `forms`, `breath` and `ambition` (the Tiriande's Talent, an entry in `talents`). `tidy_heritage` (from `tidy` and `from_dict`) keeps them legal: a mutation for a Wasteland Goblin (`FIRST_MUTATION`, Long Limbs, adds no button), one form for a Shifter (two from level 5, the second chosen at the fire), Heat breath for a Dragonborn, and an Ambitious Talent (`_ambition_default`) that goes with the heritage. `swap_talent` keeps `ambition` on the swapped entry. Thickened Skin adds a d6 Hit Die, the Equine form doubles the pack, Living Mana adds a mana die, Thick Hide +1 Armor Rating unarmoured.
- **Conditions:** `immune` (Fey Ancestry's sleep, a mutation's) and `shorter` (advantage on saves: poison for Built, Crystal Body, Dwarven Resilience and Rebreather; Command for Fey Ancestry; fear near an Ursus's Noble Presence), first thing in `Fighter.add_effect`. Mud-Born: `blight` cuts what the Bloom's blight drains by a quarter.
- **Damage:** `resists` in `_taken_from`; `armour` (the Sturdy form's CON die) and `dr` (Thickened Skin) in `_soaked`; `extra` in the hit loop: Pack Tactics and Passionate Strength ×1.15 for a round (6 s) a use, their level's uses between camps (`spent`); Horn Charge doubles the horn after a sprint (`charging`); Retractable Claws grow at level 5.
- **Senses:** `dark_fill` (Darkvision, Night Eyes, Star-Sight) halves the dread meter's fill in `feel_the_dark`, and `light_for_dread` doubles the light for Heightened Senses. `trap_light` in `Trap.sight`. `senses` (Keen Nose, Trembler) feels a lurker within 4.5 m in `EnemyBrain._wait_for_you`. `unsurprised` (Twitching Nose) at the spider's drop.
- **Moving:** `fall_share` (Glassy Wings, Avian) in `_mind_the_drop`; `speed` (Long Limbs, Equine) on the walking pace; `reach` (Long Limbs) in `_start`; `knockback` (Agile) inside `Talents.knockback`; Prehensile Tail: `Fighter.hand_on_torch` is what costs a hand, not `holds_torch`.
- **Over time:** `tick` (from `_physics_process`): Regeneration heals half the level (at least 1) ×8 a round while up, unless Heat landed that round (`hurt`, `spent.scorched`); Horn Charge's run-up. `quick_escape` lets an exhausted Rodentai dodge, once between places secured. `stabilized`: a Monyi's Snake Doctor gets whoever they stabilize up with their level ×8.
- **Buttons:** `moves` (from `HeroKits.gear_moves`): Claws, Horn and Natural Weapons are attack entries in `Abilities.DATA`; Draconic Breath (`breathe`: a 4.5 m cone, 2d6 or 3d6 ×8 through `Spells.glow`, half if dodged, once between places secured), Psychic Lance (`lance`), Spit Acid (`spit`, level uses a camp) and Shift (`shift`, `spent.form`) run in `AbilityRunner`. `has_left` answers through `ClassFeatures.has_left`. Companions use them in `AllyBrain._use_heritage`.
- **Camp:** `rested` (from the campfire, a night on the road and `Run.rest`) changes each Wasteland Goblin's mutation: rolled after a chosen one; after a rolled one `mutation_owed`, and the camp menus (`Main._heritage_entries`) offer the choice; never chosen, it counts as chosen and the next is rolled. `set_mutation` and `refit` rebuild the hero's data and buttons, here and now, as `_set_spells` does. A level 5 Shifter with one form is offered the second the same way (`forms_owed`).
- **Batch 2, tables:** `RESISTS`, `IMMUNE` and `SHORTER_FOR` (with `FEARLESS`) hold each trait's resistances, immunities and saves; `dread_share` cuts the Nemesis's Howl (`EnemyBrain._howl`) by a quarter for advantage against fear. `SHORT_REST` lists the `spent` keys `secured` clears; the rest wait for camp. `ONCE` maps each once-between-rests button to its trait. `BITES` gives the bite buttons (Bite, Tusks, Jaws, Fangs: attack entries, their feat is the id).
- **Batch 2, blows:** in `extra`, advantage (`_advantage`: Ambusher in the first 6 s of a fight against a foe that hasn't `swung`, Blood in the Water on a bleeding foe, Patient Hunter's `patient` effect, set in `swung` after 1 s standing still) is ×`ADVANTAGE`; extra dice add at `POINT` a point (Leviathan Hunter on a Nemesis, Swarm Fighter when a friend struck the foe this round, from its `struck` meta; Jaguar Pounce after a sprint at a foe not on you; Grave-Wary on the undead; Warrior Caste after a friend falls, set in `fallen`; Savage Blow's reroll gain on the weapon's dice, `gear_tags.dice`). `landed` (after `Talents.landed`) runs the riders: `knock_down` (a stagger of `KNOCKDOWN` × `control_share`) for Trample, Avalanche, Drag Down and Scrapper; Venom; Gemstone Strike (`gem_for`); Hungry Jaws, Vampiric Bite, the Jaws' hold. On the hero's side it runs Crystal Flash and Infernal Wrath (`ringed`, which burns in `swung` at the foe's next swing). `foiled` (after `extra`) softens a foe's blow by `DISADVANTAGE` once (Warning Colours' `warned`, Shield-Frill, Dazzle on a blow of 15% of their health or more), and Loyal Beyond Doubt takes it instead.
- **Batch 2, staying up and moving:** `spared` (in `take_damage`, after the last stand) for Hard to Kill, Winter Sleep and Last Vigil. `stagger_share` in `Fighter.stagger` (Moon-Leap halves knockdowns; Shell stops them). `shelled` in `_soaked`; the `shell` effect also stops walking, swinging and every button but Shell. `carry_share` (Rescuer), `wades_freely` (Rooted in Mud), `one_hands_heavy` (Giant Stock) and Mountain Guardian (`_guarded`, in `knockback`). `tick` keeps `fight_time` and `still`, sets `charging` for every run-up trait, fires Mire Grip by itself, and makes Prismatic's glow a noise each second.
- **Batch 2, buttons:** `use` runs them all (`ONCE` ones are spent on success). Foes don't save: Roar frightens, Mind Grip and Pixie Dust root, Heady Scent and Calming Presence set `calmed` (the enemy brain holds back; any hurt ends it in `hurt`), all × `control_share`. `_foe_ahead` picks the locked foe or the nearest in front. Draconic Line breathes `in_line` at a locked foe past the cone; Storm Trumpet shares `_exhale`. Darkfire spends a mana die through `Spells.spend`; Shadow Step checks `brightness` and `_bright_at`. Companions use the fight ones in `AllyBrain._use_heritage`.
- **Batch 2, elsewhere:** the sheet's Pixie Wings, Stone Body, Shell Wings, Self-Tempering and Palm Stones; `cantrips` puts Guidance or Glimmer on the bar without a Mana Pool; `Spells.spend` and `_burn` for Sour Mana, Void Conduit and Burn-Proof; Living Metal skips `MonsterMoves.corrode`.

## Buttons at a rest: `HeroKits.lay_out`, the buttons section of `scripts/main.gd`

- **On the sheet:** `layout` is {x, y, bar (eight ids, "" for an empty button), seen}; empty means the class's own. `fighter_moves`, `rogue_moves` and `caster_moves` list everything a hero knows, and `lay_out` puts it on buttons: stored places first (if still known; never Y for a caster), then anything not in `seen` into the first empty button; the rest goes in `book`.
- **Grapple** is known to everyone but held back in `book` for heroes who aren't grapplers (`lay_out`'s `quiet`).
- **Empty buttons:** `specials` and `abilities` can hold "". `use_ability("")` does nothing, the HUD skips it, `has_move("")` is false, and a shield's bash takes an empty X. The AI finds its moves by id, and draws its bow or crossbow by name, not by X.
- **Screens:** `_buttons_who`, `_buttons`, `_button_pick`, `_bind_button`, reached from the training yard, `_on_camped` and the road's `_camp`. `_moves_of` reads a Rogue's kit from their pack; `_bind_button` saves the whole layout and updates the hero in front of you (`_set_spells`, and `Exploits.refit` for a Rogue).

## Caster buttons: `HeroKits.caster_moves`, `Fighter.cantrips`

- **Y is the cantrips:** `caster_moves` puts them in `cantrips`; `Fighter.special_list()` puts the loaded one (`loaded_cantrip`, `cantrip_at`) second. `Intent.cantrip` loads one: the player's LB + Y, or `AllyBrain._try` when it wants a cantrip that isn't loaded. `Fighter.has_move` counts the cantrips, and Channel Divinity's two.
- **Channel Divinity** is one ability, `channel_divinity`; `AbilityRunner.channel_pick` reads `CharacterSheet.channel`, or for an AI hero, chooses.
- **The table:** `CharacterSheet.spell_choices` is the class table less what the Oath or Domain gives (camp spells aside).

## The Wizard: `Spells` (Arcane section), `HeroKits.wizard_features`, `HeroKits.wizard_moves`

- **Colours:** `CharacterSheet.colour` is the second colour; `spell_colours()` adds the Evoker's other one from level 3, and every `open_to` caller passes it. The Evoker is `calling_choice` (`Spells.SCHOOLS`). Wizards prepare like Clerics (`main.PREPARE`).
- **Areas:** `Spells._burst` and `caught` take in friends unless `sculpt`; friends take `FriendlyFire.share`. `_bolt` takes effects, extras (`seek` makes a dart seek its mark past every defence; `potent` makes a dodged bolt do half) and a delay.
- **Hooks in `Fighter`:** `muddled` and `quickened` scale wind-ups and recoveries in `_start`, and Quickening's end staggers; `unparrying` stops a parry; `swing.seeking` gets past a dodge; `mirrored` turns half the hits into DODGED while `mirrors` last; `warding` in `_soaked`; `festering` stops healing; `glimmer` counts as a lantern; `Spells.shrouded` hides a hero from foes further than 2 m.
- **Mana:** `Spells.cast` wraps `_cast` to switch on Overcharge for Red spells; `arcane_recovery` runs first in `short_rest`. `glow` is shorter with `source_adept`.
- **Gear:** the `light_crossbow` weapon and `draw_crossbow`; Scholar halves `disarm[2]` (glyphs) in `fighter_data`, and `Journey.scholar` gives advantage on Use Magic Device.
- **AI:** `AllyBrain._fight_like_a_wizard`: no area spell with a friend in it.

## Menus: `scripts/ui/menu_screen.gd`, `scripts/ui/creator_screen.gd`

- A menu entry is `[label, Callable, detail]`. The detail shows in a panel beside the list while that entry is highlighted, so a choice explains itself before you make it. An entry with an empty `Callable()` is a heading.
- Anything you assign picks from a list, never cycles in place. Wagon posts, camp work, treasure buyers, Ranger camp choices and Forge blessings each open a "Who…?" or "What…?" picker. Each name in it shows class, level and what the choice is worth.
- Character creation is a set of pages turned with the shoulder buttons, Q/E or Tab: People, Origin, Class, Attributes, Skills, Calling, Beliefs, Name. Each choice is a row. Step it left or right, or press to open the full list. The middle panel explains whatever is highlighted, and the right panel holds the sheet as it stands plus what's still to do.
- **How it works** (`scripts/data/how_it_works.gd`, `HowItWorks`; `Main._how_menu`): `TOPICS` names the topics, `text(id)` writes one and `order(level)` puts the topic for where you are first. Any number a balance change could move is read from its constant, never typed in. When a system changes, update its topic; a test checks that each one fits the panel.
- Online guests watching a host's menu get the headings and details too.

## Graphics: `scripts/core/graphics.gd`

- There are three looks, picked from the title or pause menu and kept in `user://graphics.json`. Plain is the original look and the default. Atmospheric adds volumetric fog, screen-space bounced light, soft shadows, an ACES grade that drains colour, and a vignette with grain. Cinematic adds SDFGI indoors.
- Tension makes the lit fog glow Bloom-purple (`Graphics.bloom_air`).
- Changing the look relights a level in place (`NodeLevel.restyle`). Fires and lanterns get soft shadows through `Graphics.dress_light`.
- The vignette sits under the HUD. With split screen, the panes cover it.
- docs/GRAPHICS.md has the plan for going further.

## Heights, hidden doors and searching: `scripts/combat/falls.gd`, `scripts/dungeon/secret_door.gd`

- **Falls.** `Fighter._mind_the_drop` tracks the top of each fall and charges `Falls.damage` on landing.
- **Plunges.** A light or heavy pressed in the air waits to see whether it's a real fall. Past `Falls.AIRBORNE` it becomes "plunging", and a plunge from `PLUNGE_DROP` or higher lands on the nearest foe within `PLUNGE_REACH`.
- **Secret blocks.** A tile marks a hidden door with a `CSGBox3D` named `Secret…` placed outside its combiner, on collision layer 1. `NodeLevel._place_secrets` runs before the navigation bake, using its own seeded RNG so other draws don't shift. It keeps about two in three of these blocks as `SecretDoor`s; it frees the rest before the bake, leaving open gaps. A `NavigationLink3D` through each kept door is switched on when the door opens, so nothing is re-baked.
- **Hidden loot.** Loot markers named `Secret…` always get loot.
- **Searching.** `PlayerController._search` runs a search when you crouch with no fight on and stay still for `SEARCH_TIME`. It calls `NodeLevel.search`.
- **The new tiles.** We've chosen to favour stealth and room to manoeuvre over corridors:
  - The Pit is an open arena with a sunken floor 4 m down, a bare bridge across, and a ramp out.
  - The Crypt is a lit hall of tombs. Beyond a dividing wall with two openings, a dark gallery runs its length, so you can loop past a fight unseen. It also has a sealed ossuary.
  - The Chapel is a nave of pews with a choir loft 2.9 m up over the south door. That's just under 10 ft, so dropping from it is free, and it's a perch to plunge from onto anyone coming in. A hidden vestry sits behind the altar.
  - The Warren is four dark chambers in a ring, so there are always two ways round a fight. It has a hidden closet.
  - The Cistern is cut in half by a channel 2.5 m deep. One bridge crosses it, and a ramp at each end leads down, making an unlit way underneath.
  - The Archive's shelves are taller than a head, so they make sight-blocking aisles. It has a hidden study.
  - The Kennels are pens either side of an aisle, split by walls low enough to crouch behind.
  - The Hall of Pillars is the deliberate exception to all this: a 20 m room with a ring of pillars, made for open fighting.
  - The Flooded Hall has a lit, dry walk down one side; the rest is dark water among pillars. The fast way is exposed, the slow way hidden.
  - The Sinkhole's floor has fallen into a chamber 3 m down, just shallow enough to drop into for free. A ramp cut into a railed trench leads down too.
  - The Guardroom is a second camp room, with bunks, a rack and three doors.
- **Shallow water** (`scripts/combat/terrain.gd`) is Difficult Terrain: you wade at half pace. A tile marks it with a `CSGBox3D` named `Water…` outside its combiner, with no collision. `Terrain.flood` puts a wading zone under each one, and the level marks everyone in a zone "wading" every tick.

### Reading a room: `scripts/dungeon/room_reading.gd`, `scripts/dungeon/chalk_mark.gd`

Every room's chalk arrows (`ChalkMark`) are laid hidden when a stitched level is built, so online guests have them too and only their showing is sent. `RoomReading.settle` takes the roll; `info.read_rooms` keeps which rooms were tried, and whether it worked, for when the party comes back. Hand-made dungeons have no arrows, but hidden doors and traps still count there. Tune `DC` and `GREAT`.

## Doors between rooms: `scripts/dungeon/room_door.gd`

- About three in five joints between rooms get a heavy door: `NodeLevel._hang_doors` picks them with its own RNG. The way in, the way out and hand-made places never get one.
- A shut door blocks sight, and that also muffles noise: beyond 60% of a noise's reach, `EnemyBrain._on_noise` only hears what it can see. So a fight mostly stays in its room.
- Anyone walking into a door pushes it open, and the creak carries 5 m. Players have to walk at it; AI just arrives. Doors are never in the navigation bake, so nobody plans around them.
- A hero can shut a door again with interact, unless someone stands in the doorway.

## Reclaimed ground: `DungeonMap.reclaim`, `NodeLevel._overgrow`, `NodeLevel._recall`

- When Tension climbs a tier, every cleared place except the start and where you stand drops back to bypassed. It remembers the highest tier it saw.
- Going back in, the effects stack by that tier:
  - 1 (Stirring): its traps are set and hidden again.
  - 2 (Bloodthirsty): roots also seal one side room's doorway. This is placed before the navigation bake.
  - 3 (In Bloom): the largest pack you put down also comes back whole.
- Clearing it again (`DungeonMap.secure`) makes it yours until the next tier.
- Contracts and guests skip all of this.

## Party size and the marching order: `Run.march`, `NodeLevel.point_man`, `PlayerController._march`

- **Party size.** Before a run, where the first player chooses their hero, "Party:" goes from the players' own number of heroes up to 4. Companions make up the rest (`HeroKits.fill_party_with(chosen, size)`).
  - A place's threat grows for parties over two. Alone, it's one less, but never below 1.
  - A lone hero who falls crawls to the door or dies: nobody comes to pick them up.
- **The marching order** (`Run.marching`, party indices, first to last) is set from the pause menu, or on the chart with "open case" (I, or LB+View). Empty means the hero you drive walks first, as before.
- **Leading.** After 2 s of quiet (`NodeLevel.calm`: no fight, no pack hunting the party, nobody struck in the last 2 s), the first player's controller drives whoever is first in line.
  - `PlayerController.own` stays your hero, and `Run.lead` doesn't change. Your hero's AI follows.
  - The camera pulls back (`CameraRig.WIDE`).
  - The leader does the searching, disarming and opening, because they're the one being driven.
- **Single file:** while someone else leads, each AI hero follows the one ahead of them in line. In a fight they all go back to following you.
- **Snapping back** to your own hero happens at once on any of these:
  - a fight starts, or a pack starts hunting;
  - anyone in the party strikes or is struck;
  - you press attack, an ability, lock-on or swap hero;
  - the leader falls.

  The button you pressed then acts for your own hero.
- **Co-op:** only the first player leads like this, and never with a hero another human drives.

## How a blow lands: `scripts/combat/feel.gd`

- Every resolved blow goes through `Feel.on_hit`, which Events connects once. It only changes how the blow feels: none of its effects alter what the blow does.
- **Hit-stop:** both fighters freeze for a few frames on contact (`Feel.HITSTOP`). A shot holds only its target, not the archer. While held, a fighter's timers, movement and pose all wait (`Fighter.hitstop`).
  - Light 0.045 s, heavy 0.085 s, blocked 0.035 s, parried 0.11 s, a broken guard 0.09 s, a blow that drops them 0.13 s.
- **Recoil:** the struck body is thrown back or aside, away from the blow, and springs back (`Rig.recoil`). Heavy blows throw it further. Creatures on their own rigs don't recoil yet.
- **Spray:** blood from the living, dust from the undead, sparks off a block, and a bright burst with a flash of light off a parry. Nothing is drawn in a headless run.
- **Camera:** on top of the shake, a kick along the blow, twice as hard for a heavy (`CameraRig.KICK`). The pads still rumble.
- **Sound:** heavy swings and heavy hits have their own deeper sounds (`swing_heavy`, `heavy`).
- All the numbers are first guesses, to be tuned in playtests.

## Tougher fights: `scripts/combat/grit.gd`

- **Health.** On top of the ×8 every body has, `Grit.health_mult` gives Standards and Brutes ×1.5 and elites (a pack's leader, a boss) ×2. Minions stay at one real blow.
- **Damage.** To keep longer fights from simply meaning more blows taken, Standards and Brutes hit at ×0.8 and elites at ×0.75 (`Grit.damage_mult`). Minions hit as before.
- **Poise.** A Standard denizen has poise worth 6% of its health, and an elite 10%. `Grit.withstands` decides on each blow that lands:
  - a light blow wears poise down, and the one that breaks it staggers;
  - a heavy wears it twice as fast, and staggers a Standard outright, but not an elite;
  - 3 s without a blow and it's whole again.
  Heroes, Minions and Nemeses have none, and stagger as before.
- **Swarms** are packs with 4 or more Minions. A budget point buys 3 Goblin Raiders now (`band` 3), up to 9 in a pack (`Grit.thin`).
  - In a den, a pack in a big room (over `ROOMY` m² of floor) gets an extra point to spend.
  - A swarm howls and bangs its blades for 1.6 s before it rushes (`Grit.howl`, the "howling" effect), which is the moment to back off or shut a door.
  - Once half its Minions are down, each one left standing may lose its nerve and run, against its courage (`Grit.fell`).
- Tension per kill is divided by the kind's `band`, so a swarm doesn't fill the meter three times as fast.
- **Balance** (playthrough, 24 runs of four): 19 won, none stuck, against 23 before. Places take about 1.2–1.3 times as long, not the 2× aimed for. Poise is what decides it: at a quarter of health it won 9–13 of 24, and with none, 21. The numbers are first guesses for playtests.

## Jaquaysed dungeons: `scripts/dungeon/crawl_tunnel.gd`, `scripts/dungeon/shortcut_bar.gd`, `scripts/dungeon/weenie.gd`

- **Each place leans one way** (`NodeLevel.leans_to_stealth`). Dens favour fights: their big rooms get swarms. Caches and crossings favour stealth: more crawlways (75% against 50%, and up to two), more hidden doors (85% of Secret blocks against 65%), and guard posts.
- **Guards face the way in.** In a stealth place, all but the first of a pack stand watch facing their room's way in (`EnemyBrain.post_facing`), glancing about now and then. Elsewhere they mill about as before.
- **Crawlways** (`CrawlTunnel`) loop round a room: a low tunnel from one room's spare doorway to another's one or two rooms on, never from the first room.
  - Planned on paper before the build (`CrawlTunnel.dig`, with its own RNG), so their doorways aren't sealed. Each is straight runs with right-angle turns, at most 44 m, and clear of every room and other crawlway.
  - Built from a walled trench on layer 1, with a roof at 1.3 m and lintels over the mouths on layer 2: the roof stops the camera, not bodies, so the navmesh runs through and hunters can follow you in. Patrols route room to room, so they rarely take one.
  - Inside, everyone has to crawl: the "crawling" zone forces a crouch and stops sprinting (`Terrain.crawl`).
  - Not the Barrow's `Crawlway`, which you use to squeeze through in one go.
- **Barred shortcuts.** Half the crawlways have a grate at the near end (`ShortcutBar`, a `SecretDoor` that's always found). From the room it won't lift; from inside, it does, and stays open, even on later visits (`info.memory.bars`). It's a quick way back to ground already taken.
- **The back way** (`Run.Approach.BACK_WAY`): a third approach on the endless chart, offered where the chosen place has a crawlway (`CrawlTunnel.has_back_way` lays it out on paper the same way the level will). The players' heroes start in the crawlway's far end, unseen; the rest wait at the front door as when casing it. Where there isn't one, it falls back to casing.
- **New tiles:**
  - The Overlook: a guard post behind a breastwork, under a ledge 2.9 m up. A side stair behind its own wall reaches the ledge out of the guards' sight, for a plunge.
  - The Collapsed Hall: the upper floor fell in. What's left of it runs along one wall, with walled stairs at each end and a hanging shelf of broken floor, so you can cross over the hall and the denizens below.
- **More tiles** (2026-12-24), one leaning each way. Tiles aren't weighted by a place's lean: like the rest, they turn up anywhere.
  - The Cells (stealth): a dark corridor between two rows of four open cells. Cell fronts are 1.1 m walls to crouch behind, each with an open cell door. The gaoler's alcove at the north end is lit. A back passage runs behind the east row, open at the north end; the south-east cell's back wall is a `Secret…` block into it.
  - The Audience Hall (fight): an 18 × 24 m lit hall. A dais 1.2 m up at the north end (a throne, braziers) has railed steps up its front. Behind column rows on each side run aisles with their own doors, a way to flank.
  - The Well (height): a square shaft. A ramp runs down each wall in turn, one full turn, 1 m a leg, to a flooded floor 4 m below. The only way to the south door is a tunnel from the bottom that climbs back up under the first leg. Jumping in from the first leg's open edge costs 1d6. Doorways can't be below ground, so the bottom's exit is that tunnel.
  - Every ramp, landing and opening in the Well is 3 m wide. At 2 m, the nav mesh, which keeps 0.5 m off every edge, split the shaft in two.
  - `tests/shots_tiles.tscn` stands a hero at set spots in a tile, by the level's own light and under a lamp, to judge new tiles.
- **Weenies** (Disney's "beckoning finger": something seen from afar that draws you on). These only light things: none of them changes what anyone can see in the stealth sense, which counts only torches.
  - Warm light round the far door, with a bright crack round its edges: the way on.
  - A glint of gold over every chest in a side room.
  - A draught of cool light past each barred grate, hinting at the way round to it.

## Art: `scripts/combat/rig.gd`, `scripts/combat/creature_rig.gd`, `materials/stone.gdshader`

Everything is built in code from low-poly shapes: tapered cylinders, faceted orbs and boxes. The style is dark fantasy: chunky, desaturated, worn with a shared grime noise (`Rig.grime`), no outlines. No faces are modelled: heads are hooded, helmed or in shadow, with glowing eyes. `Rig`'s calls (`setup`, `pose`, `flash`, `recoil`) are the seam where real models can go in later.
- **People** (`Rig`). Legs have a thigh, knee, shin and boot. The spine bends at the waist (`hunch`). The arms are two-bone IK, elbows out and down, reaching for where the hand is posed.
  - The pose code is as before. On top of it: knees bend in the stride, the body breathes, and cloaks swing behind as the spine leans.
  - **Callings** read in silhouette, from `look.calling`:
    - Fighter: pauldrons and a mail skirt;
    - Paladin: plate, tabard and cape;
    - Cleric: robe-tabard and the hearth sash;
    - Rogue: hood, mask and short cloak;
    - Ranger: long cloak and quiver;
    - Wizard: tall hat and robe.
  - **Peoples** (`Rig.PEOPLES`, `look.people`) set arm reach, hunch, ears and tusks:
    - goblins are small and long-armed;
    - hobgoblins upright and armoured;
    - orcs broad and hunched;
    - the dead thin and stooped.
  - Lineages add ears (Elf, Fey, Goblin) or tusks (Orc). Elites wear a crest on the helm.
  - Other look keys: `helm`, `hood`, `mask`, `robe`, `tabard`, `pauldrons`, `cloak` (its length), `crown`, `bones`, `quiver`, `stone`.
- **Creatures** (`CreatureRig`): rat, wolf, hound, spider, ooze. Legs are jointed. Hind legs stand thigh-forward and hock-back, and lift their paws as they swing. Muzzles, ears and tails are tapered. The spider's legs splay fore and aft.
- **Nemeses**:
  - the Hound Below: roots along its spine and a jaw;
  - the Hollow King: a Blender upper body (crowned helm, cracked breastplate, burial mantle), and a cloak;
  - the Stone Warden: made of the walls' own masonry (`look.stone`, the stone shader with its blocks fixed to the body);
  - the Fallen Saint: a Blender upper body (blackened plate, vestment, cowl, broken halo, censer), and a cloak;
  - the Lantern-Eater: a hooded, robed, stooped shadow with long arms, its Blender upper body showing swallowed lanterns through open ribs.
- **Walls and floors** (`materials/stone.gdshader`): triplanar, in world space, so the hand-edited tiles needed no new UVs.
  - Walls are running-bond blocks; floors are flagstones.
  - Each block gets its own shade. Grime streaks down walls and lies in patches on floors. Edges are worn, and broad soot and damp patches stop any two stretches from looking alike.
  - The normals bend along the joints, so torchlight catches the block edges.
  - Found hidden doors glow through the shader's `glow`.
- **Props** (`Interactable.post`, `Interactable.piece`):
  - chests are banded, with an arched lid and a lock;
  - torches sit in iron brackets, with a flame and a hot core;
  - crawlway grates are iron with slots cut through.
- **Cost.** About 40–60 small meshes a body, on shared materials. The art doesn't change with the graphics preset: Plain draws the same bodies and stone, and still goes without the fog, bounced light and soft shadows the other looks add. Not yet measured on a slow machine.
- `tests/shots_beasts.tscn` lines up every denizen, creature, Nemesis and Follower template side-on under a lamp, to judge the bodies.
- **Models from Blender** (`tools/models`, built by `bash tools/models.sh` into `models/*.glb`). Each is a Python script on `kit.py`:
  - bevelled shapes, so edges catch the light;
  - each part's colour baked into the vertex colours with the grime, since glTF can't carry "colour times grime" through Blender's nodes;
  - pieces that move together joined into one mesh, and named empties for joints.
  - In: the chest (its lid on `Hinge`), the wall torch's sconce (the flame stays code-built), the room door's leaf, the shrine (its flame and light stay code-built, to go out once it's used), the Hound Below, and the upper bodies of the Stone Warden, the Hollow King (crowned helm, cracked breastplate, burial mantle), the Fallen Saint (blackened plate, vestment, cowl, weeping eyes, a broken halo behind the head, a censer) and the Lantern-Eater (hood, tatters, open ribs with swallowed lanterns glowing through).
  - A model's glow is emission only, never a light: the Saint's halo and the Eater's lanterns change nothing for stealth or Dread.
  - `CreatureRig._build_model` drives a model's `HipLF`/`HipLB`/`HipRF`/`HipRB`, their `Knee..`, `Tail` and `Jaw` (it gapes on a lunge). `Rig._wear_model` hangs a model's `Spine` on the people rig's spine, over the code-built body, whose arms and legs still pose.
  - A look's `model` names the file. The .glb files are committed, so the game builds without Blender.
- **Hero glow** (`Fighter.glow`): a faint, cold, shadowless light round every hero (5 m, energy 0.9), so the ground at their feet shows with no light at all. It's for the players' eyes only: `brightness()` and stealth don't count it.

## Sound: `scripts/core/sfx.gd`, `tools/sounds.py`

- **Files.** Every sound is a WAV in `sounds/`, synthesised by `python tools/sounds.py [name ...]`: plain Python, no libraries, no recordings, the same bytes every run. Mono, 16-bit, 22050 Hz, about 4 MB in all. The files are committed, so the game builds without running it. `Sfx.NAMES` lists them; a test checks each one loads.
- **Sound is for the players.** Denizens hear `Events.noise`, which is unchanged.
- **Channels** (`Sfx.BUSES`): Effects, Voices, Ambience and Interface, each with a volume in `user://sound.json`. The Sound menu, on the title and pause screens, turns one down a fifth at a press, and back to full below silent.
- **What plays what:**
  - Swings (`swing`, `swing_heavy`), a dodge, falls (`fall`), going down (`knockdown`) and dying (`death`), all in `Fighter`.
  - Blows by damage type (`Sfx.hit_for`): Slash, Pierce and Crush have their own; any other type is `hit_magic`. A heavy blow is louder. A blocked blow rings on steel (`block_steel`) or thuds on a shield (`block_shield`).
  - Shots (`Projectile.shot_sound`): `bow`, `crossbow`, a whoosh for anything thrown, and the Followers' thorns, sparks and hexes by colour.
  - Spells by colour on casting (`Sfx.cast_for`): white chimes, red roar, blue glass, green rustle, black drone.
  - **Cries** (`Sfx.cry`): a pack's leader cries out when the pack challenges or turns on you (`Pack._cry`), and a denizen when hurt, at most every 1.2 s. Seven voices by race or body (`Sfx.VOICE_OF`): goblin, hobgoblin, orc, bandit (and the watch), the dead, beasts, vermin (rats, spiders, oozes). Heroes, Followers and Nemeses don't cry out.
  - A Nemesis finding you plays its own sting (`nemesis_<shape>`): a howl, a toll, a grinding, a choir, a swell out of nothing.
  - **Footsteps** (`Sfx.step`) from the stride in `Rig` and `CreatureRig`: on stone, or splashing while wading; 8 dB quieter crouched. Each screen makes its own, so they're never sent online. Creatures step once a stride, oozes not at all.
- **Ambience** (`Sfx.ambience`, by `NodeLevel.air()`): a 12 s loop for the dungeon (rumble, air, drips), the road (wind, birds) and towns (murmur, clinks). The map and the title are quiet. In a dungeon a low drone plays too, from -34 dB at no Tension to -14 dB and a little sharper at full: it's the score until there's music.
- Nobody has listened to these yet. They're short and fairly quiet; to change one, change its recipe in `tools/sounds.py` and run it again.

## Support crew: `scripts/core/crew.gd`, `scripts/data/followers.gd`

- **Who.** `Run.crew` has Soldiers (a number) and Followers (named, each with a template, Archetype, level, Loyalty and post). The endless dungeon starts with 4 Soldiers and no Followers. Contracts hire both at the tavern: a Soldier costs 10 coin, a Follower 30.
- **Checkpoints.** Resting with a crew makes the place a Checkpoint. On the chart that's camping at a cleared place, but not the surface. In a level it's camping at a fire (`NodeLevel.hold_checkpoint`).
  - Qualities come from the place's kind (`Followers.KIND_QUALITIES`). A camp room is always a Chokepoint. The Engineer fortifies each new Checkpoint.
  - Reinforcement is the Soldiers at hand, plus the Captain, plus or minus the qualities.
- **Patrols.** A patrol is drawn from the place's roster, capped by the Tension tier as in a level. Its Danger is its monsters' levels, with a Minion counting a quarter.
  - Lower than Reinforcement: driven off, Tension +1.
  - Equal: driven off, and 1 Soldier dies.
  - Higher: it breaks through, 1d4 Soldiers die, and the party fights it (`send_patrol(which, true)`) before the rest counts. On the chart that means going back into the place (`info.assault`), and everyone goes in together. In the Barrow, the patrol batters the barred door first.
- **The supply line.** Moving to a new Checkpoint leaves 1 Soldier at the last one. If one is left with nobody, the line is cut (`Crew.cut`). With the line cut, nobody fetches the fallen from a cleared place, and the Packmaster can't make runs. The chart flies a banner on each Checkpoint, showing who holds it.
- **Posts** (`Crew.works_at`): a Follower works at their level, +1 if their template suits the post, +1 if Devoted, −1 if Restless, and not at all if Breaking.
  - Captain: adds their level to Reinforcement.
  - Chirurgeon: mends 1 Injury a rest, or 2 at level 3.
  - Engineer: fortifies each new Checkpoint, twice at level 3.
  - Packmaster: sends 2 × level pieces of Treasure out to the wagon each rest, while the line is open.
  - Seer: marks traps within 12 m, +12 m every 2 levels.
  - Scholar: finds hidden doors within the same reach, and adds their level at Enchanted places.
  - The Seer and Scholar read around the fire, or around the next place's entrance after a rest on the chart (`Crew.foresight`).
- **Loyalty** runs 0–10 and starts at 5. Each trigger moves it at most once a scene (`Crew.moved`).
  - Every Follower: missed wages −2, a bonus +1, a job done +1, each rest after a delve's first −1.
  - Each Archetype has its own trigger to like and to hate, from things the game can see (`Followers.ARCHETYPES`).
  - At 0 a Follower leaves at the next town, and a Ruthless Scoundrel takes a quarter of the purse.
- **Wages** are paid at the end of each Term, from the purse while it lasts.
- **Capacity:** the party can lead its heroes' CHA/2 (rounded up) in Follower levels, +1 for each Follower.
- **On the road,** Soldiers and Followers ride with the wagon: they add to its crew, so they count toward the Profile and eat its supplies.

### Followers who fight: `Followers.FIGHT`, `scripts/control/follower_brain.gd`

- **Who comes.** A Follower's post can be `Followers.SIDE` ("At my side"), up to 2 at once (`Crew.side_room`). They walk into each dungeon place behind the party, but not on the road or in town. A Breaking one refuses (`Crew.coming`). When a patrol breaks through a Checkpoint, the Officers there (`Crew.on_post`) come and fight it too (`NodeLevel.call_the_officers`, or with the party when it goes back in to fight an assault).
- **In the level.** `NodeLevel.followers`, made by `spawn_follower`. They are `Faction.PARTY` and `Fighter.follower` holds their crew entry, so they appear in `party_fighters()`: foes see and strike them, and heroes stabilize and carry them. They aren't in `heroes`, so they have no seat, no pack, no torch, no Dread and no Exhaustion. They don't count toward `anyone_up()`, and their bodies are never carried (`body_left()` is false).
- **Numbers** (`Followers.fighter_data`): the wiki's Followers by Level, plus the template's adjustments, built the way a denizen is. That means HP ×8, armour from DEF and damage from ATK, with no Grit health. Blows land at `HOLD_BACK` (60%).
- **Fighting** (`FollowerBrain`, on `AllyBrain`):
  - They're slower to swing and guard worse than a hero.
  - They only fight a foe who comes at them or is within `HANG_BACK` (4 m).
  - Shooters keep to their ranged mode, and come to blows only with someone within 2.4 m.
  - A Rune-Scribe below level 2 shoots even then.
  - They walk single file behind the last hero in the marching order (`_lead_followers`).
  - They take orders given to everyone. Move Forward becomes Follow, because they never go first.
- **Templates** (looks: none shows a face, per the art rulings):
  - Sellsword: sword and shield, plus Shield Wall (`Followers.shield_wall`): an ally within 1.8 m takes ×0.9.
  - Wanderer: open hands, with a free second light blow after one lands (at most once a second); silent (noise 0) and quick.
  - Hedge Druid: thorn staff, 9 m thorns. Mend, once a rest: kneels 1.2 s by the worst-hurt friend under half health, or a fallen one, for (1d6 + level) ×8.
  - Rune-Scribe: rune rod, an 18 m Spark (Disruption).
  - Hedge-Blood: a 9 m Hex (Eldritch) that can't be blocked or parried, only dodged, in place of a save.
- **Loyalty:**
  - Stabilizing one is +2 (`Crew.saved`).
  - A death takes them off the books, and −1 to the rest (`Crew.died`).
  - Leaving one lying when the party goes is −3 (`Crew.left_behind`); they crawl out after you. The porters fetch a stable one from a cleared place, as they do a hero.
  - Wounds carry to the next place (`health`) until a rest.
  - Devoted, once a delve (`Followers.devoted`): one within 4 m takes a blow that would drop a hero.
- **Companions who can't reach the fallen** (`AllyBrain._stalled`): stuck in one spot for 8 s on the way to someone fallen, or carrying them out, a companion puts them down or leaves them for 30 s, so a place can't stall on them.
- **Balance** (`playthrough -- 24 four followers`), 2026-12-24:
  - A full party with a level 1 Sellsword and Hedge Druid at its side wins 18 to 23 runs of 24, about 20 on average. Without them it's 16 to 18. The spread between samples is about ±3.
  - Harrow Barrow: 11 in 12. Cellar: 7 in 8.
  - Weaker blows changed little. Followers help mostly by being extra bodies.

## Asking on a failed check

- **Who answers.** `Journey.chooser` is a Callable `(who, heading, lines, choices) -> index`; `Journey.choose` awaits it. Main sets it to `_choose_dice` only when it's the scene's root, so tests, screenshots and playthroughs (main under a test node) are never asked and their checks finish at once. `_choose_dice` hides and stops the menus on screen, pauses the game, hands the menus to the hero's own controller when sharing a screen (a guest's hero or a companion's: the host), and puts them back after. Backing out picks the last choice: keep the roll, or take the failure.
- **It waits.** `hero_test` is a coroutine: every caller `await`s it, and the functions that call those were made to wait in turn (`_live`, `_tend`, `_bitten`, the Lifestyles). Those still called without `await` are each the last line of their function. `hero_test_now` is the version that can't stop (a disease save at rest or at camp: `Disease.shake_off`); it decides as with nobody to ask. Fights have no dice and still spend Luck by themselves (`Luck.save_failed`).
- **The wagon's prompt.** `JourneyLevel.orders_prompt` says what a tap of B would do beside the wagon (its orders, or Break Rank in a fight), by the same rules as `ask_orders`, and `PlayerController` shows it when nothing else has the prompt and you're not locked on. None in a town or while Lost. The first road says so once (`Main.FIRST_ROAD`, `user://seen_road`), and How to play does too.

## The contract board: `scripts/data/board.gd`, `Run` (board), `DungeonMap.job`, `HeartLevel`

- **A job laid over the town's.** `Run.job_info()` is the town's contract (`Run.CONTRACTS`) with `Run.board_job` merged over it, and everything about the job in hand reads it: pay, client, place, way, the cut, the deadline, the steward's words. Everything about the town (its buyers, roads, Estate, the Tension it starts at between jobs) still reads `CONTRACTS`. Taking a board job (`take_board`) puts the town's own job, terms and deadline aside in `board_stash`; `drop_board` puts them back if you walk away before shaking on it, and `settle_board` once it's paid or failed, taking the job off the board and putting a new one up. Settling is lazy: main tidies it (`_board_tidy`) at the board, the inn, coming into town and leaving it; `travel_to` settles before it records the town's own job as `settled`.
- **What's on it.** `Run.board_here()` makes a town's three offers the first time anyone looks, from the run's seed, and keeps them in `Run.boards` for the run. `Board.offers` gives one die below the party's rank, one at it, one above; `Board.job` makes one: client, pronouns, opening term, pay, Limelight, deadline, Journey cards, Tension and a seed for its dungeon. Each Term (`board_term`) the oldest comes down, never the one in hand.
- **Terms.** `Run.terms_open()` is what can be talked over: the old five on the town's own job, `Board.terms_for` on a board job (Standing only for a Faction client, Good Word only for a town or House). Fame is in `job_limelight`, Influence in `pay_owed` and `board_rewards`, Standing in the report's `_client_standing(2)`, Good Word in `board_rewards`.
- **Its dungeon.** `Run._new_map` makes `DungeonMap.job(seed, die, region)` for a board job: the way in, then as many places as the die in layers that widen with the die, the last one `heart`. Each node carries `look` (`Stitcher.LOOKS`: crypt, wildwood or deep tiles and camps) and `race` (`Board.RACE`, with rosters in `Enemies.BY_RACE`), so `NodeLevel` stitches it from the region's tiles and fills it with the region's people. `HeartLevel` (on `FixedLevel`) is the heart: a passage and the chamber, each region's own pair of tiles, the Bloom's best (`Enemies.LEADER`) over the flower. Cutting it ends the job (`Main.CONTRACT_ENDS`).
- **Tiles.** `tools/build_board_tiles.gd` built `scenes/tiles/crypt` and `scenes/tiles/ruin` (and their tinted materials); like the other builders, it isn't re-run once the tiles are hand-edited. The layouts borrow only general ideas from hand-drawn geomorph maps; no tile art.
- **The road there.** `Journey.out_to` deals `job_info().cards` Journey cards for a board job (`JourneyCards.deal`'s length).
- **Hunt, Retrieve and Survey.** `Board.job(..., kind)` adds what's wanted (`quarry`, `relic` or `captive`, `marks`) and the words for it. `DungeonMap.job` marks the place: `job` "lair" or "hold" (and `captive_here`), or "depth" on the layer above the heart, with `survey_mark` on every place. `NodeLevel._spawn_job_props` makes the job's things last of all, from the run's state, so a guest's copy registers the same props in the same order: a `JobPrize` (a Hunt's trophy is made hidden and shown by `quarry_fell`), a `Captive`, a `SurveyMark`. `_spawn_quarry` puts the named quarry in the lair's last room. A captive walks as a Follower with `captive` set (`free_captive`, `_captive_out`; `_follower_died` ends the job). `Run.job_progress` holds the item, the captive and whether the heart was cut; `Run.job_ready()` says if coming out ends the job (`Main._on_extract`); a heart cut on another kind sets `heart` (more Limelight in `come_home`, the Banish Legacy Points in `_contract_legacy`).
- **The Tension Die.** `Tension.ceiling()` asks `Run.tension_cap()`: `Board.CAP` by the job's die, or 100 with no board job. `add` and `reset` never go past it. `Tension.tick` is the clock: a fight feeds it, the passive climb runs only for `SETTLE` seconds after anything raised it (`quiet` counts up from the last rise), and `QUIET_AFTER` quiet seconds lower it by `QUIET_STEP`. `Run.rest_tension()` is what a camp does (`Run.rest`, `Campfire.use`): `REST` alone, a step down with Followers at the side or on post. `Run.come_home` writes `job_progress.left` for an unfinished board job; `Run.serenity_left()` is what's left of it by `Board.SERENITY` and the days away, and `Main._arrive` starts at the higher of that and the Profile Die.
- **Two levels.** From `DungeonMap.LOWER_FROM` (d10) `DungeonMap.job` inserts a one-node layer halfway, kind `gate` (`JOB_STAIR` names it); every node past it has `lower` and a chain a step longer, and there's a camp on each side. `DungeonMap.held(from, to)` keeps the chart (`MapScreen._confirm`) from going down past a gate that isn't secured; the endless dungeon's last-layer gate has no `look`, so it never holds. `NodeLevel._deeper()` darkens a `lower` place's air. Every job node carries `die`; `Enemies.pool(race, die)` drops anyone whose `Enemies.LEAST_DIE` is above it, for packs, hunters, the quarry's escort and the heart.
- **Nemesis and loot.** `Run.take_board` sets `Run.nemesis` from `Run.job_nemesis(job)` (`Board.NEMESIS_CHANCE`, `NEMESIS_CHARGE`, `NEMESIS_SHAPE`), seeded by the job; `drop_board` clears it. `Run.loot_step()` (`Board.LOOT_STEP`) makes chests (`Treasure.roll`'s `finer`), ore and the heart's hoard finer with `Treasure.better`.
- **The warning.** `Board.beyond(job, level)` is any die above `rank_for(level)`; `Board.level_for(die)` the level it wants.
- **Difficulty words.** Players never see the die: `Board.difficulty(die)` (`DIFFICULTY`) names it, `Board.tension_line(die)` gives its cap and tier, and `Board.TENSION_TEXT` closes the board. The chart's header and Tension line show the same.
- **Playthroughs.** `bash tools/test.sh playthrough -- 6 four board <kind> [d8] [level5]` takes one job a run in each town in turn and goes the shortest way to its place (a Banish to the heart), doing the job's things on the way.

## Magic items: `scripts/data/enchants.gd`

**Data shape**
- An enchanted piece is its gear dict with `enchant` added (and `resist` for Resistant). An Affinity-made piece (`affinity_made`) takes a second, `enchant2`. Use `Enchants.ids`, `room`, `can_take`, `lay` and `take`, never the keys directly, so the second slot is counted. `working`, `title`, `text`, `price`, `aether` and `plain` read both.
- A worn item is `{kind: "gear", name, worn: true}`. `Enchants.WORN` gives its slot, and `Items.info` reads that slot from there.

**How a hero's magic is worked out**
- `Backpack.hands()` passes `magic`: worn enchanted pieces and worn items by slot, plus enchanted foci carried in the pack.
- `Enchants.working` keeps the ones that work:
  - enchantments by tier (`works_for`);
  - worn items by level, one a slot and two rings, skipping the words-only ones.
- `HeroKits.worn_numbers` then adds `Enchants.numbers` (Defense, blow damage, windup, `shot_bonus`) and Far-Flying's range. It puts `enchants`, `resist` and `worn_items` in `gear_tags`.

**The fighter's hooks**
- `Enchants.struck`, called after every landed blow, applies the weapon's riders and the defender's Thorned and Ring of the Ram.
- `felled`: Vampiric.
- `bracer`: the Shield-Bracer, before the damage.
- `soak`: Bulwark.
- `resists`: Resistant.
- `shorter`: Warded and the Circlet, in `add_effect`.
- `bloodied`: Mending and the Torc, when HP crosses half.
- `last_breath`: before `_fall`.
- `watchful`: the Helm, against being caught unaware.
- `noise`, `speed`, `shade` and `glow`: visibility, brightness and light for others.
- `magical`: Spirit-Cutting.
- `falls`: the pit trap.

**Spells**
- `Enchants.potent` in `_bolt` and `_burst`.
- `reach` in `_bolt`.
- `blessed` in `heal_bonus`.
- `mana_spent` after a cast.

**Item Powers**
- They live in `Fighter.spent` (`powers`, `rallied`), so a camp resets them.
- `Enchants.power(f, id, word)` wakes one if `ready`.
- `Enchants.secured` gives the Rally, and runs the Hearth and the Belt of Endurance.

**Finding and making them**
- Finds: `Enchants.hoard_find` in `FixedLevel._masterwork_in`, and `chest_find` in `Chest.use`.
- The enchanter's bench, `_enchanter` in main.gd, adds to `Run.commissions`.
- Disenchant: `_magic_items` and `_disenchanting`. Its crystals are `Run.aether`, sent with the run's net snapshot.
- The glow is `_rune` in `rig.gd`.
