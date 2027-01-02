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

## Goals to build toward (2026-12-25)

- **As diegetic as possible.** The menus are stopgaps. Pause is to be the only meta button. A hero manages their gear by opening their backpack in the world. Camp shows the heroes around the fire at camp work (setting up cauldrons, chopping food, polishing swords and armour), and the choices made at camp move into that scene. New menus keep their rules apart from the screen so they can move.
- **Every skill has a purpose.** A skill that nothing tests is a gap to fill.
- **Everything is easy to read.** A later pass will go over all the text on screen so people can take it in.
- **Appearances matter.** Proper character customization, with the hero shown as they're being made, so each choice can be seen before creation is over.
- **Every piece of gear has a model.** Every armour and weapon that makes sense to see gets one. Bows clip through the arms now; that needs a look.

## Rulings (2026-12-21)

**We are adapting, not recreating one to one.** Dice, turns and rounds are tabletop abstractions. The game has real clocks, so it uses timers, conditions and animation states instead.

- **No dice in combat.** A blow that connects always lands. Its damage varies a little (between 75% and 125% of its usual weight), but nothing rolls on screen and no dice notation is shown: an item card gives each direction's range in plain numbers, and your own hits show small numbers by your reticle. Different attacks and combos deal different amounts, and a catalogue weapon sets each direction's weight and type (a mace chops hard and thrusts weakly, a spear the other way round).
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

- Fernhollow is its own choice on the title screen, starting in Thornwick. The towns are now linked: see the campaign rulings.
- The reeve lends the town's wagon, unless the party owns one (Holdings, Quarters phase 3).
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
- Hit points and the class features heroes already have grow with level. Level 4 brings an Improvement: two picks from a Talent, a Skill Advance and a step in gear proficiency. Level 5 brings a Skill Advance. New class features come one class at a time, each brought for an OK; subclasses and Talents after that.
- **Gear catalogues.** Every class's Arsenal, Armory and Equipment is imported. The outfitter sells Simple and Advanced pieces from the party's own classes; Masterwork armour and shields are made at the Workshops or found (below). At creation a hero takes the class kit or buys their own (below).
- **Weapons in duels.** The moveset stays the body's. The weapon in hand sets the blow next to the kit's: its average damage scales damage, its damage types set how hard each direction lands and with which type, Light swings faster, Heavy slower and harder, and Defensive makes blocks cheaper. A Ranged weapon in hand gives a Ready move and shots, and a Thrown one a Throw (see the gear follow-ups).
- **Shields** have a guard of their own: hold the special to raise it. Blows on a covered side chip the guard instead of stamina, it refills while lowered, and when it breaks the bearer is jarred as if parried. Large shields cover all four directions, medium shields three with Low always among them, and small shields Low and the guard's direction.
- **Only your own gear.** A hero can't wear gear from another class's catalogues, or a tier they haven't trained for.
- **Selling gear** back starts at 25% of its price; a good CHA (Oration) haggle raises it, to 75% at most, never 100%.

## Rulings (2026-12-22, a name in town)

- Built on the wiki's **Limelight** and **Influence**. Each hero holds their own Influence in each town, kept on their sheet between runs; the party counts as its best-known hero there.
- Coming home with proof (the job done, or Treasure) gives each hero Limelight: 2, plus 1 per 20 Tension, plus or minus their CHA modifier die, rolled in the tray. Leaving town turns every 2 Limelight into 1 Influence there; the rest fades by the town's drain.
- **Ill repute** goes down to -5. A job failed or given up costs each hero 2 Influence in that town.
- Selling gear: each point of Influence adds 2.5% to the stall's first offer (ill repute takes it off, never below 10%); the haggle comes on top, and 75% is still the most.
- Each point of Influence takes 2% off what you pay at the outfitter, the healer and for crew; ill repute adds it. At -3 or worse, Faction halls shut their doors and nobody signs on as crew.
- Favours, from the best-known hero's Influence: a rumour (1), advantage on a haggle (1), and Advanced gear in a town with no Market (2, for the day). Bigger ones (an audience, making a crime go away) come with the law.
- The Common sells only Simple gear; a Market district sells Advanced. Harrow's Ford and Thornwick are both Medium towns with a Market.
- Your name in town shows at the steward, the market, the outfitter and the tavern; each hero's Limelight shows on their backpack.

## Rulings (2026-12-22, dice, theft and the law)

- **Bones,** in the back room of any town with a Tavern district: you and the house each roll 2d6, higher wins, the house takes ties. Stakes 5, 10 or 25; a shady town plays for 25, 50 or 100.
- **Cheating:** DEX (Sleight of Hand) against 12, plus 2 for every win in a row, sets one of your dice to a six. Caught once, you lose the stake and 1 Influence and the door's barred for the day; caught again in the same visit, they call the watch.
- **Theft,** at the counters: torches or gear from the outfitter, a purse from the market's till. DEX (Stealth) against the town's eyes (10 in a Small town up to 16 in a City). Caught, it's a crime.
- **The watch** wants a fine of twice what it was worth, at least 10 (half that in a shady town). Pay it; spend a night in the cells (a day and 1 Influence each); call in 5 Influence to make it go away; or resist.
- **Resisting** costs 3 Influence each and brings the watch into the street, 2 to 5 of them by the town's size. Until the fine's paid you're wanted there, and it's saved on the heroes: no counter will serve you. The watch doesn't kill: downed heroes are bound, and if everyone's down the fine comes out of your purse and you wake in the cells. Beaten down, a watchman kneels.
- **Killing a watchman** costs everything: Influence -5, and that town's counters are shut to those heroes for good.

## Rulings (2026-12-22, the Fighter)

- Every class's old Black Bloom powers are being replaced by its own features, one class at a time. A hero may have only one or two powers; the bar holds 8 at most, and needn't be full.
- **Fighter Calling,** chosen at creation. Professional Soldier: in Fighter arms and armour, the Superiority Die on blows and armour (about 12% harder and 4% more turned; 18% and 5% at level 5). Ironclad Protector: Advanced armour from level 1, and 8 less from every hit (24 at level 5), never below a quarter of it.
- **The Superiority Die** is a flat 20 health of damage, 28 at level 5.
- **Last Stand:** when you'd go down, you stay up with your Hit Die's average and CON back, once between camps; at level 5, once for every Hit Die.
- **Second Wind** stays, quicker and stronger with Battle Stamina. **Action Surge** (level 2): once between camps, stamina back and swings a third quicker for 6 seconds. **Multi-Attack** (level 5): light chains go one swing longer.
- **Feats:** 2 at level 1 and one more a level (6 at level 5), chosen at creation and in training, swapped in the inn's yard. Passive feats take no button; the first two strikes go on X and Y, the rest on the bar. Shield Bash leaves the Fighter, except on a shield with Bash.
- The feats, as duel moves: Reaping Strike, Riposte, Sure Strike, Tide of Iron, Covering Attack; Brute Strike, Steel Serpent Strike, Unstoppable, Villain's Menace; Get Over Here, Rain of Blows (No Openings is cut); Armor-Piercing Thrust, Crushing Blow, Dance of Steel, Sweeping Blow; Crack the Shell, Dizzying Blow, Rain of Steel.
- Dropped for good: War Cry, Brace, Hand Axe, To My Side, Earthshaker, Loom and Smash Trap. Subclasses and the level 4 Talent wait for the subclasses stage.

## Rulings (2026-12-22, the Paladin)

- **The Warrior's old powers leave the Paladin.** Level 1 is Divine Challenge, Lay on Hands and the shield.
- **Mana in a fight** (every caster will use this): the pool shows as pips. Casting spends dice and rolls them; the total is the Mana Roll. A 1 turns a die Corrupt. Casting while holding Corrupt dice rolls each again, and a 1 is Mana Burn: 2d10 + 10 - ESS, past armour, and the die is gone until camp. Spent dice come back about 10 seconds after the last foe stops being aware of you; Corrupt and Burned at camp, which is a Long Rest.
- **Refocus** is a bar ability for casters: held 1.5 seconds, an ESS die's worth of spent dice back, or with none spent, one Corrupt die cleaned (a 1 burns it). 8 seconds to recharge. Empowering and Augments wait.
- **Spell attacks** are bolts: dodged, blocked or parried as arrows are. **Saves** glow on the target for half a second, and a foe that dodges in that time slips it. Elite foes and bosses shake off control in half the time.
- **Time:** a minute is 30 seconds; "until your next turn" is 4. **Concentration:** one at a time, and a new one ends the old. Going down, a broken guard or a heavy blow ends it.
- **Divine Smite** (level 2) is a strike on X: if it lands, it spends dice up to your highest spell level for 1d8 a die and the Mana Roll in Radiant, and 1d8 more on the undead. A miss spends nothing.
- **Spells:** White, and the Oath's colour; only those that work in a fight. Cantrips: Holy Flame, Hearthflame, Word of Radiance. Level 1: Bless (+15% damage, harm wears off a quarter faster), Command (the word from the stick: forward Approach, back Grovel, left Drop, right Flee, none Halt; half as long on the speechless), Guiding Bolt (the next blow can't be parried), Mend Wounds, Sanctuary, Shield of Faith. Level 2: Spirit Weapon, Warding Bond. Lesser Wonder, Prayer of Mending and Hearth's Welcome come with the Cleric. Known: cantrips 1/1/2/2 and spells 2/3/3/4 at levels 2 to 5, learned in training and swapped in the inn's yard.
- **The bar:** Challenge, Lay on Hands and Refocus, then the spells in the order the Paladin keeps them; the yard chooses which sit on it when there are more than 8. Searing Smite goes on Y (now on the bar: see the caster buttons rulings).
- **Fighting Style** (level 2, in training, for good): Defence +1 Defense in armour; Duelling +16 a blow one-handed with no other weapon; Great Weapon Fighting, Heavy weapons' dice as if 1s and 2s were rerolled; Protection, shield up, a blow on a friend beside you does half and your shield's guard pays, every 3 seconds.
- **Divine Health** (level 3) waits for diseases. **Lay on Hands** also cures poison, bleeding and burning, for 5 points.
- **Level 5:** Multi-Attack as the Fighter's. **Aura of Protection:** you and friends within 3 m shake off harm faster, and take less from bursts and traps, 10% a point of ATT Mod Value, at least 10%.
- **Oath of the Avenger,** the one written on the class page, now; the other seven wait for the subclasses stage. Oath of Enmity: +20% on the challenged foe while no other foe is within 2 m. Pursuing Step: a dodge toward it goes twice as far. Retribution (level 4): when it hurts a friend, your next hit on it within 4 seconds adds 1d8 Radiant. Searing Smite at level 2 (the next melee hit adds 1d6 and the Mana Roll in Heat, and sets it alight), Hold Fast at level 5 (a root it may break every 3 seconds).
- **Advantage, from now on:** on one blow, it can't be parried; lasting, +20%.

## Rulings (2026-12-22, the Cleric)

- **The old powers leave the Cleric:** Shield Bash, Force Wave, Dispel Wards, Mend, Brace, War Cry, Tongues, To My Side, Hush and Second Wind. Divine Healer and Warpriest stay.
- **Prepared spells are the buttons:** the first levelled spell on X, the cantrips on Y, then the bar: Refocus, Channel Divinity from level 2, the rest (as the caster buttons rulings changed it). Domain spells are always prepared, and count toward the table. A Cleric prepares at a camp (a dungeon campfire or a road camp) and in the inn's yard, from the whole White and Red list; chosen at creation too.
- **Cantrips run short:** besides the Domain's Hearthflame, White and Red have Holy Flame, Word of Radiance and Lesser Wonder (a slam, shudder or boom up to 9 m away that foes go to look at). The fourth cantrip at level 4 waits for more.
- **A short rest is a node secured:** Channel Divinity comes back, and Corrupt dice are clean, for the Paladin too. Burned dice wait for camp. Channel Divinity: once from level 2, twice at 5, and camping restores it too.
- **Destroy the Profane:** undead within 9 m glow for the save; those that fail run from you for 30 seconds, until something hurts them. Level 5: ordinary undead are destroyed instead; elite ones are only frightened.
- **Warmth of Home** (the Hearth's Channel Divinity): friends within 9 m heal 7 + level, and the cold's slow ends.
- **Sacred Strike** (level 3): 1d6 Radiant on a weapon hit, once every 4 seconds. **Divine Healer** adds the Divine Source bonus to every spell that heals; more at level 5.
- **The Hearth Domain** now, the rest later. Keeper of the Hearth: a road camp lowers the Profile 1 more, past the Caravan's floor, and the Cleric takes a second camp task (for Tend); the home part waits for the campaign. Hearthguard (level 4): Cold resistance, and friends within 3 m fill with dread 20% slower.
- **New spells:** Prayer of Mending (only with no foe aware of you, up to six friends within 9 m); Hearth's Welcome (a road camp choice: 5 Camp Supplies each, nothing that finds you gets in, the Profile 1 lower); Guardian Spirits (4.5 m around you, slowed and burned on coming in and every 4 seconds, half if dodging; Concentration, 5 minutes); Searing Daylight (daylight from you for the rest of the level: light for dread and sight, and the undead in it hit 20% softer); Wall of Hearthfire (10 m across your way, 30 seconds: foes in it burn, friends heal; Concentration). Return the Kissed and the Black spells are out.
- **Rituals Known:** Divine rituals, chosen at creation and in training (see the rituals rulings). **Trained in CON (Concentration),** only going down or a broken guard ends Concentration.

## Rulings (2026-12-22, the Rogue)

- **The old powers leave the Rogue:** Mark, Deft Hands, Vanish, Pebble, Sleep Dart, Snare, Smoke, Throwing Knife, Viper Lunge and Cutthroat. In their place, the kit gives buttons while the pack holds it: Smoke Pellet and Caltrops are used up; Throw Dagger throws a spare dagger, found again when the node is secured.
- **Sneak Attack:** only with a Finesse, Precision or ranged weapon, on a foe that hasn't noticed you, is guided or blinded, or has a friend of yours beside it. Once every 4 seconds; 1/1/2/2/3 d6 at levels 1 to 5.
- **Specialist:** two trained skills at creation, a third at level 5. A d4 on them in the dice tray, and a Stealth or Sleight of Hand specialty goes 10% further (quieter steps, quicker disarming).
- **Cunning Action** (level 2): a 4.5 m dash that sheds whoever has you; in the dark, foes lose you for 3 seconds.
- **Exploits** (level 2): Exploit Dice 2d4, 3d4, 3d4, 4d6 at levels 2 to 5, rolled, back when a node is secured or at camp. Known 2/3/3/4, learned in training and swapped in the inn's yard. Strikes go on X and Y and spend a die only if they land, adding it: Cheap Shot (the foe's next blow lands for half), Disarm (its blows halved for 4 s), Hamstring (slowed 4 s, level 3), Expose Weakness (the next friend to hit it adds the same, level 5). On the bar: Feint (the next blow within 4 s can't be parried, and adds the die), First Aid (the die and INT, on you or a friend beside you), Throw Grit (blinded 4 s unless it dodges: no parrying or blocking, and its blows are halved, level 3). On their own: Slip Away (a blow that catches you mid-dodge misses, for a die), Sudden Escape (when you'd be rooted or held, a die frees you on a 3 or more, level 5). In the dice tray: Patter (CHA Oration and Poise) and Practised Hands (Sleight of Hand), a die on the check as many times a day as you have Exploit Dice.
- **Uncanny Dodge** (level 3): the first blow that lands on you every 4 seconds does half. **Evasion** (level 5): bursts and traps do half, nothing mid-dodge.
- **Rogue's Cant:** with a Rogue in the party, a bandit band's mood starts 15 better, once.
- **The Thief** from level 2, the other subclasses later. Fast Hands: held interactions (locks, traps, searching) take two thirds the time. Fence: the back room of a town with a tavern buys Treasure at Base Price, whoever has a claim on it. Magpie (level 4): Simple gear from any class's catalogues. Supreme Sneak (level 4): crouched, 20% harder to see. Second-Story Work is only shown: there's no climbing yet.

## Rulings (2026-12-22, the Ranger)

- **The old powers leave the Ranger:** Piercing Shot, Read Tracks, Field Dressing, Go to Ground, Volley, Whistling Arrow, Snare, Barbed Arrow and Pinning Shot. Ready Bow stays on X (it's how you shoot), Favoured Quarry goes on Y until the cantrips take it at level 2, then leads the bar; Refocus, Primeval Awareness and the spells on the bar.
- **Favoured Quarry:** one foe you can see, seen through walls; the Quarry Die (d4, d6 at level 5) on weapon hits, in full from heavies and shots, half from light blows. Until it dies, you mark another, or you camp.
- **Wilderness Explorer:** wagon posts work at the hero's own level now, and a Ranger counts 2 higher as Guide, Quartermaster or Warden; a Quartermaster forages a d6 a level. Forage and Scout Ahead roll with advantage. The Outrider waits for that post.
- **Snare Kit:** at camp only, the forager's roll gives +5 Camp Supplies for each 5.
- **Fighting Style** (level 2): Archery (+10% with ranged weapons), Duelling (the Paladin's), Two-Weapon Fighting (a Light weapon in each hand: every second light blow adds the DEX die). Thrown Weapons waits for thrown weapons.
- **Spellcasting** (level 2): Primordial, from WIS, Green only, on the Paladin's mana. Class mana 1/1/1/2, cantrips 1/1/2/2 and spells 2/3/3/4 at levels 2 to 5; learned in training, swapped in the yard. Cantrips: Guidance (a friend's next blow within 4 s can't be parried) and Mold Earth (3 m of churned ground, foes slowed, 30 s). Level 1: Gale Burst, Glowmoss Dust, Grasping Roots, Ground Tremor, Natural Healing. Level 2: Spike Growth and Nature's Resilience (16 less from weapon blows), each held for the rest of the level. Out for now: Ironbark Cudgel, Wildcraft, Beast Affinity, Beast Tongue, and Conjure Wild Ally (it comes with the companion subclasses).
- **Primeval Awareness** (level 3): a mana die names which of Beasts, Bloomspawn, Demons, Dragons, Spirits and Undead are anywhere in the dungeon. On the road, once a day instead, the next card's suit.
- **Multi-Attack** at level 5, as the Fighter's.
- **The Monster Slayer** from level 2, the other subclasses later. Monster Lore: marking a quarry names what it resists and fears (harvesting waits). Slayer's Mark: against a Bloomspawn, Demon, Dragon, Spirit or Undead quarry the Quarry Die is a size larger, and your hits ignore its resistances; kinds come from the monster data, so orcs, oozes and spiders count. Supernatural Defense (level 4): what your quarry puts on you wears off twice as fast.

## Rulings (2026-12-22, the Wizard)

- **The old powers leave the Wizard:** Channel, Force Wave, Dispel Wards, Mend, Blink, Fireball, Tongues, Glyph, Hush and Frost Ring, and the staff's ranged stance. A Light Crossbow takes its place: Ready Crossbow on X, the cantrips on Y, Refocus and the spells on the bar, up to eight.
- **Colours:** Blue, and Red or Black chosen at creation. The spellbook is every spell in the game of the Wizard's colours they can cast; they prepare from it at camp or in the yard, like the Cleric. Arcane, from WIS, on the Cleric's mana table.
- **Cantrips:** Spark Lance (28 Heat), Frost Needle (20 Cold, slowed), Charged Edge (the next melee hit adds 20 Shock, and no parrying for 4 s), Void Lash (28 Eldritch and no healing, if it doesn't dodge) and Glimmer (a light for the level). Unseen Hand is out.
- **Level 1:** Arcane Darts (three, seeking, past every defence), Burning Fan, Grip of Shadow (rooted), Lull (the weakest foes where you aim fall asleep), Thunder Clap (pushed back) and Ward (5% less a point of the Mana Roll for 4 s, 60% at most). Feather Step is out.
- **Level 2:** Blink Step (9 m), Hushing Word (muddled: half as long again to swing; held), Mirror Self (three copies, each blow half a chance to take one), Scorching Rays, Shatter Note and Starless Shroud (darkness around you; held). **Level 3:** Dispelling Touch (ends harm on a friend and unmakes wards near you), Fireburst and Quickening (a quarter quicker for 30 s, held, then a stagger).
- **Red area spells hurt friends**, with the usual friendly-fire share.
- **Arcane Recovery:** when a node is secured, a Burned die comes back, two at level 5, once between camps. **Scholar** (level 2): glyphs are disarmed in half the time, and Use Magic Device rolls with advantage. **Source Adept** (level 5): a fifth less time to dodge your spells. **Ritual Caster** (level 2): Arcane rituals, as many as the table says; performing any in the spellbook waits for ritual books.
- **The Evoker** at level 3, the other schools later: gain Red, or Black if you had Red. Sculpt Spells: your area spells spare friends. Potent Cantrip: a dodged Spark Lance still does half. Overcharge (level 5): a Red spell's die that rolls its highest rolls again, once. Evocation Savant waits for spell copying.

## Rulings (2026-12-22, caster buttons)

- **Ten buttons, no more:** X, Y and the eight on the bar. No second modifier and no spell wheel.
- **One cantrip button:** every caster's cantrips share Y. Y casts the one loaded; LB + Y loads the next, and the HUD names it. The yard and the camp choose which is loaded first. Ally AI loads what it wants. X stays the class's own: Divine Smite, Ready Bow, Ready Crossbow, or a Cleric's first spell. The Ranger's Quarry, and the Paladin's Searing Smite, move to the bar.
- **One Channel Divinity button:** it calls on Destroy the Profane, or for the Hearth, Warmth of Home, whichever the Cleric chose in the yard or at camp. An AI Cleric picks Warmth of Home when two friends near are hurt.
- **What the Oath or Domain gives counts toward the class table** of cantrips, spells known or prepared, so a level 1 Hearth Cleric chooses two cantrips and no spells beside the Domain's. Camp spells take no button and don't count. With all three, every caster fits at level 5 with a slot or two to spare.

## Rulings (2026-12-22, subclasses and Talents)

- **One class at a time,** Fighter, Paladin, Cleric, Rogue, Ranger, Wizard, then Talents in their own batch, each with its own rulings first.
- **About five subclasses a class for now,** counting the one each already had: Fighter: Warmonger, Champion, Guardian, Exalted, Kensei. Paladin: Avenger, Glory, Aegis, Virtue, Blade. Cleric: Hearth, Life, War, Solar, Forge. Rogue: Thief, Assassin, Scout, Chirurgeon, Saboteur. Ranger: Monster Slayer, Hunter, Stargazer, Witch Hunter, Bounty Hunter. Wizard: Evoker, Abjurer, Bladesinger (the rest need summons, illusions, Portent, Empowering or Wyrd spells). More later.
- **Chosen when reached,** in training, for good; Paladins and Clerics at creation. AI companions take the class page's own.
- **A subclass's spell that isn't in the game** comes in with it, adapted. **Features that lean on missing systems** (Luck, ships, the Help action, opportunity attacks, Initiative) get a natural real-time version, or are shown only.
- **Level 4 Improvement** becomes the book's "choose two" (a Talent, a class skill, a gear proficiency step, a save step) when Talents arrive; the Attribute Score Increase Talent raises attributes then.
- **Buttons:** passive features take none; an active one takes a spare bar slot. Rebinding at a rest makes the layout the player's own choice.

## Rulings (2026-12-22, the Fighter's subclasses)

- **At level 3,** in training, for good, a step of its own (`CharacterSheet.subclass`, apart from the level 1 Calling). AI Fighters are Warmongers.
- **Warmonger:** Student of War, three more Feats. War Dice: 3 (4 at level 5), each the Superiority Die, back when a node is secured, shown as pips. A feat strike that lands spends one: the Superiority Die again, and the foe Frightened 2 s (Press the Attack and Break Their Will together). Fresh Fury: with Action Surge spent, pressing it spends 2 to use it again, once a node. Grim Endurance: Second Wind spends one to heal its value more. Combat Supremacy (level 5): feats add the Superiority Die twice. Turn the Tide (level 5): a kill gives a die back, and friends within 9 m hit 10% harder with their next blow within 4 s.
- **Champion:** Improved Critical: 1 in 10 of their blows that land is a critical, double (only the Champion has criticals). Remarkable Athlete: a d4 on untrained STR, DEX and CON tests on the road and in town; the jump and Initiative are shown only. Survivor (level 5): at half health or less, 1d6 + CON every 4 s.
- **Guardian,** with a shield in hand: Shield Wall, +1 Defense for friends within 2 m. Interpose: shield raised, a blow at a friend within 2 m strikes the Guardian instead, the Superiority Die less. Hold the Line: a foe hit while moving away is rooted 1 s. Unbroken (level 5): the Guardian and friends within 2 m can't be pushed; once a node, an interposed blow does half.
- **Exalted:** Exalted Strike, once every 4 s, the Superiority Die more, twice on Undead and Demons. Herald's Presence: friends within 3 m fill with dread slower; Trained in ATT (Divinity). Ascendant (level 5): Action Surge makes them blaze for 30 s, a light like a lantern, every hit exalted, and friends within 3 m heal 1d4 every 4 s.
- **Kensei:** two Kensei weapons from the Fighter Arsenal, chosen at level 3, changed in the yard. With one in hand, +1 Defense, and once every 4 s a hit adds the Superiority Die. Agile Parry: a parry gives +2 Defense for 4 s. One with the Blade (level 5): once every 4 s, a blocked blow lands for half.

## Rulings (2026-12-22, the Paladin's Oaths)

- **Chosen at creation,** for good: the creator's Oath row offers all five, and the spells follow. AI Paladins keep the Avenger. Spells an Oath gives from another list count as Divine.
- **Glory:** Peerless Athlete, advantage on Athletics and Agility tests on the road and in town. Glorious Deeds: a kill shares 2d4 + level temporary health among friends within 9 m. Aura of Alacrity (level 4): the Paladin and friends within 2 m move 15% faster.
- **Aegis:** Shield Bearer, with a shield: +1 Defense and a Shield Bash that drives foes further. Aegis: the Guardian's Interpose, and the attacker answers the Paladin's Divine Challenge. Unbreakable Bulwark (level 4): an interposed blow does 1d8 + level less.
- **Virtue:** Sacred Weapon, a bar ability, once a node: 30 s of light like a lantern and blows 5% harder per ATT Mod Value (at least 5%). Rebuke the Violent: automatic, once a node, the first foe within 9 m to hurt a friend glows, then burns for as much Radiant (half if it slips it). Emissary of Peace: advantage on Oration tests. Aura of Devotion (level 4): a foe within 3 m that runs or kneels gives back 5 points of Lay on Hands.
- **Blade:** Blade Techniques, a Superiority Die (d4, d6 at level 5), ATT Mod Value + 1 uses a node, shown as pips. A parry spends one to open the Fighter's Riposte; a heavy blow that lands spends one to add the die (Sacred Edge). Blade Saint (level 4): Divine Smite adds the die, and a kill with it gives a use back.

## Rulings (2026-12-22, the Cleric's Domains)

- **Chosen at creation,** for good, like the Oaths; the spells and Channel Divinity follow. AI Clerics keep the Hearth. Each Domain's Channel shares the one Channel Divinity button with Destroy the Profane, chosen in the spell screen.
- **Life:** Disciple of Life, healing spells heal (2 + spell level) × 8 more. Preserve Life (Channel): 5 × level × 8 shared among hurt friends within 9 m, none past half their health, and it doesn't lift the fallen. Blessed Healer (level 4): healing someone else heals you the Disciple's amount. Rekindle Life comes in: a friend dead within 30 s, beside you, gets back up.
- **War:** War Priest, the Cleric Arsenal one tier higher, and ATT Mod Value uses a node (at least 1): a blow that lands strikes again at once, at most every 4 s, shown as pips. Guided Strike (Channel): the next blow within 4 s can't be blocked, parried or dodged. War God's Blessing (level 4): the Channel guides friends within 9 m too.
- **Solar:** learns Holy Flame (it counts toward the cantrips). Kindle comes in. Warding Flare: automatic, ATT Mod Value uses a node, a heavy blow at the Cleric or a friend within 9 m lands for half. Radiance of the Dawn (Channel): ends magical darkness, and foes within 9 m glow, then take (2d10 + level) × 8 Radiant, half if they slip it. Sunlit Soul (level 4): Radiant and Heat cantrips add ATT Mod Value × 8.
- **Forge:** Blessing of the Forge, a camp choice: one hero's weapon (+8 a blow) or armour (+1 Defense) until the next camp. Smith's Faith: Trained in INT (Knowledge); the crafting part is shown only. Artisan's Blessing is shown only. Soul of the Forge (level 4): Heat does 16 less, +1 Defense in Heavy armour. Overheat and Elemental Protection come in; Elemental Protection picks the element the foes deal most, or Heat.

## Rulings (2026-12-23, the Rogue's subclasses)

- **At level 2,** in training, for good, a step of its own (`calling_choice`, the Thief unless chosen). AI Rogues stay Thieves.
- **Assassin:** Assassinate, Sneak Attack open against a foe that hasn't swung at anyone yet, and a hit on an unaware foe adds a Sneak Attack die. Tools of the Trade: Trained in INT (Alchemy); poison and disguise shown only. Killing Blow (level 4): once a node, a Sneak Attack on a foe that hasn't swung yet, or is unaware, doubles its dice.
- **Scout:** Skirmisher, once every 4 s a dodge away from a foe within 2 m costs no stamina and goes half again as far. Survivalist: Trained in INT (Survival) and PER (Awareness), both specialties besides those chosen; Guide at 2 levels higher (Outrider shown only). Superior Mobility (level 4): 15% quicker on foot, advantage on Scout Ahead; Keep Watch already stops an ambush.
- **Chirurgeon:** Field Medic, Trained in INT (Medicine), First Aid known free and cast in half the time, once a node adding the Sneak Attack dice. Anatomy: 1 Sneak Attack in 10 does double, not on oozes. Vivisection (level 4): a Sneak Attack glows; unless slipped, the foe bleeds 4 s, or staggers if already bleeding; a fallen friend within 2 m bleeds out half as fast.
- **Saboteur:** Sabotage, a free Exploit strike: armour −1 Defense, or with none, blows 5% weaker, for the node. Demolitionist: Trained in INT (Alchemy); INT Mod Value charges (at least 1), back when a node is secured, thrown up to 9 m: foes within 3 m glow, then 2d6 × 8 Heat, half if slipped; fuses shown only. Wrecker (level 4): once every 4 s, a charge adds the Sneak Attack dice to one foe; objects shown only.

## Rulings (2026-12-23, the Ranger's subclasses)

- **At level 2,** in training, for good, a step of its own; AI Rangers stay Monster Slayers. The Hunter's Prey and Defensive Tactics, the Stargazer's Constellation and the Witch Hunter's imbuement are chosen there (Tactics at 4), and changed at any camp.
- **Hunter:** Giant Killer (Quarry Die a size larger on a Large quarry or bigger), Horde Breaker (once every 4 s, the die to another foe within 1.5 m of the quarry) or Wounding Shot (the die twice below half). Hunter's Eye: when the quarry falls, the nearest foe is marked. Defensive Tactics (level 4): Escape the Horde (with two foes within 2 m, the whole dodge can't be hit), Steel Will (Dread fills half as fast) or Hard to Pin (+2 Defense for 4 s against a foe that just hit you).
- **Stargazer:** Starlit Mark, the quarry can't lurk, and the Quarry Die is Radiant (twice on a foe weak to it); the long-range part is dropped. Constellation: the Archer (+8 on ranged blows), the Chalice (healing spells add the Quarry Die) or the Lantern (darkness doesn't fill Dread; not getting lost shown only). Starfall (level 4): once a node, 36 m, 3 m: 3d8 × 8 Radiant, half if slipped.
- **Witch Hunter:** Imbued Arrows, a button loads the next arrow and its hit spends a mana die: Silvered (past resistances, +28 on Bloomspawn), Grasping (rooted 4 s) or Seeking (the next shot within 4 s can't be dodged); Hushing shown only. Witch Sense: wards within 9 m spotted. Spellbreaking Shot (level 4): once a node, a foe's Omen move within 36 m fails (the Omen point is spent).
- **Bounty Hunter:** Wanted shown only. Bring Them In: a Person quarry the Bounty Hunter drops kneels instead, counts as spared, and its purse pays double; nets and bolas shown only. No Escape (level 4): a quarry running away is slowed, and dodges toward it go twice as far (the Avenger's Pursuing Step).

## Rulings (2026-12-23, the Wizard's subclasses)

- **At level 3,** in training, for good, a step of its own; AI Wizards stay Evokers.
- **Abjurer:** gains White (no White Arcane spells yet, so it opens nothing). Arcane Ward: the first spell of level 1 or more each camp weaves (2 × level + WIS Mod Value) × 8, taking damage first; later such spells mend it by (2 × spell level) × 8; it lasts until camp, shown over the health. Alteration shown only. Projected Ward (level 5): automatic, once every 4 s, the ward takes a friend's damage within 9 m.
- **Bladesinger:** Light armour of any class, and one Simple or Advanced one-handed weapon (not Heavy, ranged or a shield) from the six classes' Arsenals, chosen at the step and bought at the outfitter. Bladesong, a bar button, WIS Mod Value uses a node (at least 1), 30 s: Defense + the WIS die's average, 15% quicker, heavy blows don't break concentration; not in Medium or Heavy armour, with a shield or a Heavy weapon, and it ends if one is taken up; Agility shown only. Extra Attack (level 5): mid-song, a melee blow that lands makes the next cantrip within 2 s instant and free of its cooldown.

## Rulings (2026-12-23, Talents)

- **Level 4 Improvement:** choose two, the same one twice if wanted: a Talent, a Skill Advance, or a step up in Arsenal, Armory or Equipment proficiency (to Elite at most). No save step: the game has no save proficiencies. The old "+1 to two attributes" is now the Attribute Score Increase Talent.
- **A first batch of 23** that work in real time. General: Attribute Score Increase, Toughness, Quartermaster, Durable. Magic: Arcanist, Combat Casting, War Caster, Mana Specialization, Elemental Adept. Martial: Armor Expert, Shield Mastery, Weapon Discipline, Defensive Duelist, Slasher, Impaler, Bludgeoner, Furious Charge. Technical: Field Medic, Inspiring Leader, Dungeon Dweller, Quick, Speedy, Skulker.
- **Adapted:** Durable bleeds out a third slower. Combat Casting: heavy blows don't break Concentration; War Caster also keeps it through a broken guard. Mana Specialization: +1 on the Mana Roll for that colour. Elemental Adept: spells of the type go through resistance. Armor Expert: +1 Defense in Medium or Heavy armour, half the knockback. Shield Mastery: the raised shield holds half as much again, shoves an attacker it stops (every 2 s), and halves bursts and traps behind it. Weapon Discipline: +2 damage (× 8) with the weapon, temporary HP of the Arsenal PB Value (× 8) on a kill. Defensive Duelist: a parry window half as long again with a Finesse weapon. Slasher: Slash hits slow for 2 s. Impaler: Pierce hits +10%. Bludgeoner: Crush hits knock back, every 3 s. Furious Charge: a sprint into a blow with a weapon that isn't Light adds the Arsenal PB Value (× 8) and drives the foe back. Field Medic: stabilizing twice as fast, First Aid in half the time. Inspiring Leader: temporary HP of level + the raised attribute's Mod Value (× 8) for the party at every camp. Dungeon Dweller: trap sight × 1.5, disarming × 0.75, half trap damage. Quick: 10% faster out of Medium and Heavy armour; Speedy: 10% faster in anything. Skulker: quieter, and in the dark sees traps as by torchlight.
- **Waiting:** those that need Luck, psionics, Hybrid Class, reactions and opportunity attacks, criticals, talk, crafting, travel Exhaustion, saves, Initiative or grappling.
- **Chosen in training,** from the class's lists (Martial for Fighter and Rogue, Magic for Cleric and Wizard, both for Paladin and Ranger, General and Technical for all), with prerequisites checked. Swapped at a rest (below).
- **AI companions:** Fighter Weapon Discipline (their weapon) and Toughness; Paladin Armor Expert and Toughness; Cleric Combat Casting and Toughness; Rogue Skulker and Field Medic; Ranger Weapon Discipline and Quick; Wizard Arcanist and War Caster. One that isn't open gives way to Toughness, then Durable.

## Rulings (2026-12-23, buttons at a rest)

- **Anything that takes a button** can go on X, Y or any of the bar's eight (D-Pad, and LB + D-Pad), swapping with what's there; a button can be left empty. A caster's Y stays their cantrips, in an order they choose. What has no button waits in the book, and can't be used until it has one.
- **At a rest:** in the training yard in town, at every campfire, and at the road's night camp. Never mid-fight.
- **Kept on the sheet.** A move learned later takes the first empty button, or the book if none is; one forgotten leaves its button empty, and gets it back if it's known again. The classes' own layouts are where everyone starts.
- **The menu screens,** no new art: the buttons by the player's own names for them, then what could go on the one chosen. A drawn controller can come later.
- **Every hero,** AI companions too. The AI uses what has a button, wherever it is. Each hero's layout is their own in split screen and online.
- **"Put this spell on the bar"** is gone; preparing and swapping spells stay where they were.

## Rulings (2026-12-23, gear follow-ups)

- **Ranged weapons in hand:** a Ranged weapon in the main hand gives any hero a Ready move to shoot, shots scaled from its damage and range from the catalogue. A melee weapon in hand takes shooting away, from a Ranger too. The Wizard's crossbow stays. Ammunition isn't counted.
- **Thrown weapons:** a Thrown weapon in the main hand gives a Throw move, a quick shot scaled from its damage. Spares in the pack go first, then the one in hand (bare-handed until it's picked up). They land as a pile to pick up, and come back when the node is secured.
- **Companions raise shields** when a blow is wound up at them or a shot is coming, and lower them to swing, cast or dodge, or when the guard is nearly spent.
- **Elite is Masterwork armour and shields,** from the wiki's materials: +1 AR (a shield +1 Defense) and the material's property, mapped to resistances, noise, speed, DR, knockback, rest and slots. Worn without Expert Armory, it's the plain base piece. Elite weapons wait to be written.
- **Getting Masterwork:** commissioned at the Workshops (a piece you own and a material, the material's price, ready after 3 days), or rarely found in each contract dungeon's last hoard.
- **Masterwork, as built:** Thornwick has the only Workshops. The piece has to be in a pack, not worn (as when selling). It comes back into the hero's pack (the wagon if full) when the party is next in town on or after the day; a hero who leaves for good first has it sent on, in their pack next run. A last hoard (the barrow's alcove, the cellar's vault silver) holds one a time in five: a Simple or Advanced piece one of the party's classes wears, in a material that fits. Expert means Expert in the piece's own catalogue: Armory for armour, Arsenal for a shield. By level 5 that's an Ironclad Protector, a Fighter, Paladin or Ranger who spent a level 4 pick on an Armory step, or anyone who spent both. The properties in play: resistances; Shadowsilk is 30% quieter; Windweave is 5% faster and pit falls don't hurt; Stormglass jolts a melee attacker for 1d4 Shock; Wyrmbone can't be knocked back; Deep-Iron takes 1 off each Crush, Pierce, Slash and Rend blow; Bloom-Forged Bulky armour packs into four squares, not six; Living Bark gives back HP equal to your level when a node is secured (the short rest). Not in play: cold weather, incorporeal foes, Stealth disadvantage and sundering, which the game doesn't have yet.
- **Buying gear at creation:** take the class kit as now, or shop Simple pieces from your own class's catalogues with the 100 gp, the rest kept as coin. Companions keep their kits. (Done: a "Gear" row on the creator; Finish opens the shop when "Buy your own" is picked. Nothing is given for free: a Rogue who buys no tools has none.)
- **One at a time:** shields, then ranged and thrown, then creation, then Masterwork, each committed on its own.

## Rulings (2026-12-23, swapping a Talent)

- **One Talent for another** the hero could take without it, or the same Talent with another choice (weapon, colour, damage type, class, attribute). Skill Advances and gear steps stay as chosen.
- **One swap a hero, each rest:** a campfire, a night on the road, a stay in town (the training yard). Free.
- **Attributes come off exactly:** each Talent keeps what it really gave (none past 20); Talents from before that are taken to have given it all. Toughness, Arcanist and the rest follow at once; health and mana are capped at the new maximum, never refilled.
- **Gear they can't use any more** (Quartermaster gone or changed) comes off: into their pack, or onto the floor if the pack is full (into the wagon if there's no floor to put it on), and the player is told which.
- **Refused** if putting it aside would leave another Talent's prerequisite unmet, naming that Talent.
- **Anyone in the party,** AI companions too.

## Rulings (2026-12-23, the campaign)

- **One campaign:** after a contract is settled, leaving town offers the road to the other town as well as ending the run. Coin, the calendar, finds and heroes carry on.
- **Second visits:** a town whose contract is done has no new one until more are written. Its shops, healer, training, Workshops and Lifestyles still work; Influence and Limelight carry.
- **Lifestyles** in 5-day Terms, a menu choice that moves the calendar: Work, Peaceful Rest and Recovery (the Common), Carousing (Tavern), Trade (Market), Crafting (Workshops, a cheaper make-it-yourself beside commissions).
- **Injuries** are lost max HP and Exhaustion that only Recovery clears. No lost skill points.
- **The Bloom calls:** past 6 Terms in town, each further day adds Dread the heroes start the next dungeon with.
- **Debts:** a failed job's Advance that can't be paid back is a debt on each hero's sheet; that town takes Influence until it's paid, and it lasts between runs.
- **The lent wagon** goes back when the contract is settled. The next client lends one again, unless the party has bought its own with a Holding.
- **Order:** the road between towns and second visits, then debts and the wagon, then Lifestyles, each committed on its own.
## Rulings (2026-12-23, debts and the wagon)

- **A debt** is the unpaid part of the Advance, not doubled (doubling is for hidden Treasure). While it's unpaid you're **blacklisted**: all Influence in that town goes, and the client's Faction won't buy from you or hire you anywhere. Pay it at the client on any visit, some or all.
- **One shared debt** on every hero who was in the party. Paying clears it for all; a hero carries it into later runs until it's paid.
- **Collectors:** while a debt is unpaid, a Collectors Threat card is shuffled into every Journey deck: Bandits with a Captain, one a hero plus one per 100 owed, on the Waystone's ground. No running. A failed Defend takes coin, then Treasure from the wagon, worth the debt, and that pays it. Paying in full sends them off.
- **Giving up a job** fails it: the Advance back, what can't be paid a debt, then the road or the end of the run.
- **The road between towns** is a carter's wagon: 5 coin a head, the same stats, no client supplies.
- **The lent wagon goes back** at settling: 10 gp for each point of Armor it lost, 50 at most, out of the pay. Waived if there's no pay.
- **Treasure in the wagon** rides on in the carter's wagon, or waits in town (in a hero's pack next run) if the run ends. Nothing is lost to the wagon's return.

## Rulings (2026-12-23, Lifestyles)

- **Where:** "Spend a Term" at the inn. Each hero picks a Lifestyle (the player picks for AI companions), 5 days pass, and the rolls go to the dice tray with a summary. Costs scale with the town's size step (Small 1 to City 4; both towns are Medium, 2).
- **Work** (the Common): the hero's best trained skill; earn the result, +5 coin a step past Small. No Promotion until there are Assignments.
- **Peaceful Rest:** 10 coin in a Medium town. Wounds and ordinary Exhaustion go.
- **Recovery:** a rest that also wins back 1d4 points of Injury. No Caretaker until there's a Temple. (Priced like Peaceful Rest: a ruling of the build.)
- **Carousing** (Tavern, 20 coin): CHA (Performance) gives 1 Influence at 15, 2 at 20. Then a d6: 1 a brawl (an Injury, 1d4-1 points), 2 lose 1d6x5 coin, 3 a rumour not yet heard, 4 a contact (+1 Influence), 5 a job offered (counts as a 4 while neither town has a second job), 6 Limelight doesn't drain when you next leave.
- **Trade** (Market): a venture of 25, 50 or 100 coin, and CHA (Oration): under 10 half back, 10-14 the stake back, 15-19 back plus half, 20+ double.
- **Crafting** (Workshops): a piece from the hero's own class catalogues, Simple when Trained in INT (Crafting), Advanced when Adept. Materials are half the price, up front. Each Term adds the result x5 coin of progress, kept on the sheet between Terms and runs; under 10, no progress and another quarter of the price in materials. Untrained heroes can't take it.
- **Injuries:** each point is -1 max HP and 1 Exhaustion that rest won't clear, kept on the sheet between runs. Only Recovery clears them. For now only Carousing's brawl gives them.
- **The Bloom calls:** counted in Terms since the party last took the road. From the 7th Term on, each day in town (Terms, training, a night in the cells) is 1 Dread on every hero, carried into the next dungeon.
- **The deadline:** Terms are allowed with a job taken; they eat into it, and the Term menu says how many days are left.

## Rulings (2026-12-23, Nemeses, monster traits and Omen moves)

- **Saves in real time:** a wiki save becomes a move you can see coming. Dodging out of it avoids it; the matching attribute weakens it if it lands.
- **Which shape:** each ritual shrine offers one shape by the level's seed. With a Cleric or Wizard in the party, you choose among all five. Scrolls wait for a scroll item. The hero who used the shrine performs the ritual.
- **Contract dungeons** get one shrine each, placed in code, for the ritual alone.
- **Outrunning it:** seconds spent sprinting don't count toward the hunt timer.
- **The Hollow King:** a zombie a point of Charge (at most 6), falling when he's put down; undead within 9 m won't talk and conditions on them last half as long; whatever dies within 9 m rises in his court, a hero's body too, which can still be raised once he's put down.
- **The Stone Warden:** comes straight through the nearest wall, and doors don't stop it; 1 off the hunt; resists Slash and Pierce; Slam pushes 3 m; Quake, a stomp you can see coming, 4.5 m, Crush and knocked down.
- **The Fallen Saint:** always goes for its sworn hero, winding up faster against them; the Vow passes to whoever hurt it most; a Halo of 9 m where nobody can sneak or Vanish; Radiant; Penance, chains out to 18 m holding 2 s, less with a high ATT.
- **The Lantern-Eater:** light within 9 m reaches half as far; heroes do half damage to it out of the light; once a fight it snuffs the burning light (a lantern's flask spent); Whisper fills dread meters like the Howl; Eldritch.
- **Omen moves:** Scatter (goblins), Form Up (hobgoblins), Ambush 1d4 (bandits), Blood Frenzy (orcs: an instant heavy on seeing an ally fall; the dungeon's own purchase is renamed Bloodlust), Howl 1d4 wolves about 6 s later, Drop (spiders, spent as the fight starts). Still once a pack, after 6 s. Counts are rolled on the level's dice, the rats' too (1d6).
- **Traits:** Zombie Grab, Ooze Engulf, Spider Web, Wolf Pack Hunter, Hobgoblin Shield Wall (up to two), Goblin Slippery, and leaders raising their followers' ATK by 1 (the goblin Boss and orc Warchief; the Warlord when there is one).
- **Held:** at most 3 s; dodge presses wriggle out sooner, more with STR; a friend's hit on the holder frees you; anyone can cut a web.
- **Later:** skeleton archers, the ooze's corrosion, and players spending Omen dice.
- **The Stone Warden is a higher-level boss** (after AI playthroughs won 3 of 6 against it, and never put it down): its numbers stay, but no shrine offers it until the party's best hero is level 3.

## Rulings (2026-12-23, beasts, treats and bonding)

- **The wiki has no beast-bonding rules;** the white sheet's Ranger idea and the Master of Hounds page are the sources.
- **Soothing is every Ranger's,** not a subclass's; AI Rangers don't soothe. **Keeping a beast is the Master of Hounds',** a sixth Ranger subclass at level 2: a hound to start, or a soothed beast bonded in its place.
- **Which:** beasts and Bloomspawn (wolves, giant rats, giant spiders, the Bloom ooze). Not bosses, Nemeses, undead, people or beasts led by people; a pack's elite leader can be soothed with it, not kept.
- **Treats:** Raw Meat (wolves, hounds), Grain Cake (rats), Live Grubs (spiders), Bloom-Sap (the ooze). One a try; 2 coin at the Market; a Ranger forages one a night at camp, INT (Survival) DC 12 (their own beast's treat, else meat).
- **The pause:** beast packs that make you out stop and watch about 6 s, as people challenge; the Bloom-mad skip it.
- **The try:** hold 2 s kneeling; WIS (Ancient Customs) against 10 + 2 × level, +2 for Bloomspawn; one try a pack. Won: the pack settles (Tension −9, a won parley's Experience) and a Master of Hounds may bond one. Lost: it attacks; failing by 5 adds an alarm's Tension.
- **Anyone can throw one:** the beasts near where it lands stop to eat 6 s; a blow ends it.
- **The beast:** the AI drives it; it bites the Ranger's quarry (the Quarry Die, and a Medium one knocked down), else follows and defends itself. The Master of Hounds' numbers (health 5 × level + 5, Defense 11 + WIS, bite 1d6 + WIS, ATK 13 + level) on its own kind's body, moves and traits. Pack Tactics. Coordinated Hunt (level 4): the free bite when the Ranger hits the quarry, and once every 4 s a blow on the beast halved while the Ranger is within 9 m.
- **Falling:** it bleeds out as a hero does unless stabilised (being "hit again" doesn't apply: nothing in the game strikes the fallen); stabilised, it gets up on 1 once the fighting stops. A rest heals it. No Dread, no Exhaustion, no seat, no pack.
- **For good:** on the sheet across nodes, towns and runs until it dies. Others wait at the stable behind the Market, swapped in town. Dead, a Term in town raises a new hound. No upkeep.
- **Later:** Companion Gear, the Drakewarden, Swarmkeeper, Pack Master and Wrangler, the Primordial beast spells, and bears, dire wolves and hounds as foes.

- **As built (the road):** with the job done, the wagon in town offers "Take the road to" the other town, or ending the run. The road is three cards (Fellow Travellers, Waystone, Rutted Road, the other way back), with the Camp Supplies bought at the outfitter and nothing from a client. Arriving is a first visit if that town's job hasn't been taken; going back finds the job as it was left.

## Rulings (2026-12-23, heights, hidden doors and changed ground)

- **Hidden doors and traps are found two ways.**
  - **In passing:** PER (Awareness) against the Hidden rating, using the same eyesight as trap spotting. A hidden door has to be nearer than a trap to be noticed.
  - **By searching:** crouch (R3) with no fight on and keep still for 1.5 s. This is PER (Awareness): it finds traps and hidden doors further off than a glance would.
  - A found door shows. Anyone can push it open, and once open, denizens path through it too.
- **Falling:** 1d6 Crush for every whole 10 ft, so 19 ft is still 1d6. The 2 m gallery is a free drop; a 4 m pit costs 1d6.
- **High ground gives no bonus.** Being up high already makes shots easier in 3D.
- **The plunge:** swing as you drop at least 1.2 m. You land on whoever is under you with 2.5 times a heavy blow, more from higher, and knock them down. You still take any falling damage.
- **Shoves and knockbacks** can drive a fighter off an edge, and the fall rule applies.
- **Tension reshapes cleared ground:** a cleared place you come back to changes once per Tension tier (traps reset, Bloom seals a side door, at high tiers a pack moves back in). It keeps its layout but is no longer counted as cleared.
- **Lineage fall traits** (Branch Runner, Cat's Grace, Daredevil) and the Monk's Slow Fall aren't in yet.
- **As built:** shallow water is [[Difficult Terrain]], adapted as half pace while you wade. Traits that ignore difficult terrain aren't in yet.

## Rulings (2026-12-23, solo play and the marching order)

- Pick 1 to 4 heroes before a run. Alone, places send one less threat. A lone hero who falls must crawl out or die.
- The marching order is set on the chart and in the pause menu.
- Out of a fight, your stick walks whoever is first, and your own hero follows in their place. A fight, a blow, or reaching for a weapon or a move gives you back your own hero at once.
- The one in front searches, disarms and opens doors. The camera sits a little further back.
- The AI heroes walk single file in that order.
- In co-op, a human always drives their own hero, and only the first player sets the order.

## Rulings (2026-12-23, the support crew)

- **Where:** contracts hire the crew at the tavern. The endless dungeon has no town, so it starts with 4 Soldiers.
- **Soldiers** are a number, 10 coin each. They ride with the wagon and eat its Camp Supplies.
- **A Checkpoint is wherever the party rests in a dungeon with a crew:** a cleared place on the chart, or a fire in a level. With no crew, a rest is just a rest.
- **Reinforcement and Danger** are as written. Qualities come from the kind of place: camp is a Chokepoint, gate is Vantage, crossing is Exposed, the Barrow is Enchanted.
- **Patrols:** a patrol that breaks through is fought for real, in that place, before the rest counts.
- **The supply line:** 1 Soldier stays at each earlier Checkpoint by itself. Porters are the Soldiers on the line; cut it and nobody fetches the fallen.
- **Officers are Followers;** heroes are the vanguard.
- **Followers:**
  - Recruiting costs 30 coin, as there are no Milestones; training a level costs 30 × the level they're at (30 at level 0).
  - The five templates are as written, and the game rolls the Archetype.
  - Wages are paid each Term.
  - Followers don't fight yet. (Since 2026-12-24 they do: see "Followers who fight" below.)
- **Loyalty** uses the wiki's table, with each Archetype's triggers where the game can see them. Each rest in the dungeon after the first in a delve costs every Follower 1.
- **The Chirurgeon:** a rest already heals fully, so instead it mends 1 Injury a rest (2 at level 3).
- **As built:**
  - The chart already shows every place's kind, so the Seer marks traps nearby instead.
  - Treasure has no hidden quality, so the Scholar finds hidden doors nearby instead ("spots magic runes").
  - The Breach, Warded and Locked paths are left out: the chart has no gated paths.
  - In Loyalty's table, "ends a journey Exhausted" has nothing to fire it. "Saves their life" and "another Follower dies" fire now that Followers fight (see below).
  - Devoted's once-a-delve deed isn't in. Breaking just means they refuse their post.

## Rulings (2026-12-24, tougher fights and Jaquaysed dungeons)

- **Health:** Standards ×1.5, elites and leaders ×2, on top of the ×8. Minions stay one real blow.
- **Poise** for Standard and elite denizens: light blows wear it down. A heavy staggers a Standard outright, but not an elite. Minions always stagger; heroes are unchanged.
- **Swarms:** a budget point buys 3 Minions. Swarms sit in the big rooms and howl a warning before they rush. Once half a swarm is down, the rest may run.
- **Crawlways:** a low, dark tunnel linking two rooms' spare doorways, going round the room between them. 1.3 m high, so crouch only. Denizens use one only when hunting. 50% of places have one, never from the first room.
- **New tiles:** the Overlook, a ledge above a guard post reached by a side stair, for a plunge; and the Collapsed Hall, a broken upper floor that skips the room below.
- **Guards** face the expected way in.
- **The back way** is a third approach on the endless chart. You start at a crawlway's far end, alone and unseen.
- **Each place leans one way:** dens favour fights (big rooms, swarms); caches and crossings favour stealth (more crawlways, hidden doors, guard posts).
- **Weenies:** a light glowing round the far door; treasure glinting in side rooms; barred crawlways that open from the far side into shortcuts back.
- **Balance:** places should take about twice as long, and a full party should win about 16–20 runs of 24.
- **As built:**
  - "Denizens use it only when hunting" works out as: crawlways are on the navmesh, but patrols walk room to room, so in practice only hunters follow you in.
  - With more than one player, every player's hero comes in the back way together; the AI companions wait at the front.
  - Balance: to keep the full party at 16–20 wins in 24, poise is light (6% of health, 10% for elites), Standards and elites hit a little softer (×0.8 and ×0.75), a swarm stops at 9 Minions, and only dens get the extra crowd in big rooms. Places take about 1.3 times as long, not twice.

## Rulings (2026-12-24, art)

1. Built in code, as low-poly shapes on the existing rig, so real models can replace it later. No outside asset packs.
2. Dark fantasy: chunky low poly, desaturated, worn with noise grime, no outlines.
3. Order: heroes and denizens; walls and floors (tiles untouched); props; creatures last.
4. No modelled faces: hooded, helmed or in shadow.
5. Silhouettes:
   - by class: Fighter pauldrons; Paladin tabard and plate; Cleric robe and sash; Rogue hood and short cloak; Ranger long cloak and quiver; Wizard tall hat and robe;
   - by people: Goblins small and long-armed; Hobgoblins upright and armoured; Orcs broad and hunched; Bandits rag and leather;
   - elites wear a crest.
6. Animation stays code poses, plus IK elbows and knees, a stride, breathing and swinging cloaks. Skeletal animation waits for models.
7. Plain stays fast; the detail is for Atmospheric and Cinematic.
8. Screenshots after each step.
- **As built:**
  - The Nemeses got their own looks too: the Warden in the walls' own stone, the Hollow King crowned, the Lantern-Eater a stooped, hooded shadow.
  - Plain draws the same bodies as the other presets; they cost little.

## Rulings (2026-12-24, Blender models and the hero glow)

1. Blender models replace code-built pieces where they look better: props and Nemeses first. People stay on the code-built body until a skinned, animated one is worth the work.
2. Model files are committed, so the game builds without Blender.
3. Next after the chest: torches, doors and grates, then the Hound Below and the Stone Warden.
4. Every hero has a very faint glow, so the ground round them can be seen with no light at all.
- **As built:**
  - The grate stays code-built: its bars are its collision, and it already reads as iron.
  - The Warden's model is its upper body only, so its arms and legs keep their poses.
  - The glow isn't light in the rules: stealth and Dread ignore it.

## Rulings (2026-12-24, the last Nemesis models and the shrine)

1. The Hollow King: a Blender upper body in barrow-plate, with a cracked breastplate, a tall jagged crown over a closed helm, a burial mantle and pale eyes.
2. The Fallen Saint: blackened plate under a pale vestment, a high collar and a cowl, no face, eyes weeping light, a broken halo behind the head and a censer at the hip.
3. The Lantern-Eater: a stooped, hooded shadow whose swallowed lanterns glow through its open ribs. The glow isn't light for stealth or Dread.
4. The shrine is a Blender model too: a weathered altar with a niche and candle stubs. Barrels, crates and the rest wait.
5. Checked in the Nemesis screenshots and the creature lineup, which now includes the five Follower templates.
6. Roadmap item 7 is done; more tiles stay under item 6.
- **As built:**
  - The models replace the code-built crown, tabards and pauldrons; arms, legs and cloaks stay code-built, for the poses.
  - The lineup showed three Followers bare-headed, against the art rulings: the Sellsword now wears a helm, the Wanderer and the Rune-Scribe hoods.

## Rulings (2026-12-24, more tiles)

1. Three new room tiles, one leaning each way: stealth, fight and height.
2. The Cells: a dark gaol corridor between rows of open cells with low barred fronts to crouch behind, a lit gaoler's alcove, and a hidden door from one cell into a back passage.
3. The Audience Hall: a wide, lit hall, a dais 1.2 m up with steps, and aisles behind the columns for flanking.
4. The Well: a ramp spiralling down one full turn to a flooded floor 4 m below. Jumping in costs 1d6, and you can plunge from the ramp.
5. No new rules; a balance check after.
6. A screenshot of each from inside.
- **As built:**
  - Tiles aren't weighted by a place's lean, so "leaning" describes the tile, not where it turns up.
  - A doorway can't be below ground, so the Well's bottom exit is a tunnel that climbs back up to the south door. The only way on from the top is down.
  - The Well's spiral is square: a straight ramp down each wall, with 3 m landings in the corners.
  - Balance: a full party won 20 of 24 endless runs, none stuck.

## Rulings (2026-12-24, sound)

1. No outside packs: every sound is synthesised by `tools/sounds.py` into committed WAV files.
2. Combat first: swings, blows by damage type, blocks on shield or steel, the parry, dodges, falls and deaths, shots, and a cast sound for each spell colour.
3. Footsteps on stone and in water, quieter crouched. A cry on spotting you and one when hurt for each people and creature, and a sting for each Nemesis.
4. Ambience for each kind of place, and in the dungeon a drone that grows with Tension, in place of music for now.
5. Sound is for the players only: the game's own noise is unchanged.
6. Four volume channels, kept between sessions.
7. Tests check that sounds load and that the right events play them. Listening waits for the playtest.
- **As built:**
  - The volume "sliders" are menu entries that step down a fifth at a press, as the menus have no sliders.
  - Seven voices cover every denizen: the watch shares the bandits', rats, spiders and oozes share one, the barrow's keeper the dead's.

## Rulings (2026-12-24, Followers who fight)

1. A Follower with no post may walk with the party: up to 2 at a time, and never first in the marching order (the Bloom kills mortals who lead the way). A Follower holding a post stays at the Checkpoint.
2. When a patrol breaks through, the Officers at the Checkpoint fight it with you. Soldiers stay a number.
3. Their numbers are built the way monsters' are, from the wiki's Followers by Level and the template's adjustments: HP ×8, with no extra denizen health.
4. Attacks:
   - Sellsword: sword and shield.
   - Wanderer: quick strikes, with a free second strike once the first lands.
   - Hedge Druid: thorns, 9 m.
   - Rune-Scribe: a Spark, 18 m, and through a weapon in melee from level 2.
   - Hedge-Blood: a slow Hex, 9 m, that can be dodged but not blocked or parried (it stands in for the save).
5. Knacks in a fight:
   - Shield Wall: an ally right beside the Sellsword takes 10% less.
   - Mend: once a rest, (1d6 + level) ×8 to a friend beside the Hedge Druid.
   - Unseen: the Wanderer makes no noise.
   - Ward-Reader and Bad Feeling stay out of fights.
6. AI only, through Intent. They obey the party's orders and walk at the back. Online, the host runs them.
7. They fall like heroes, and can be stabilized and carried. Denizens finish them off, and a death is for good. Loyalty:
   - stabilizing one is "you save their life", +2;
   - a death is "another Follower dies", −1 to the others;
   - leaving one lying when the party goes is "you leave them behind in danger", −3.
8. Devoted's deed, once a delve: they throw themself in front of a blow that would drop a hero.
9. A Breaking Follower refuses to come along.
10. Places don't send more for Followers. Check with the playthrough that they don't make a full party's runs too easy, and tune them down if they do.
11. "At my side" is a choice beside the posts.
12. Looks: the code-built body, dressed by template, with no modelled face and no crest.
- **As built:**
  - "At my side" is chosen at the tavern's Followers menu, beside the posts. The chart has no crew screen of its own yet.
  - Balance: two level 1 Followers took a full party from about 17 of 24 endless runs to about 20 (18 to 23 across samples). To hold them back:
    - their blows land at 60% of the table's damage;
    - they swing more slowly and guard less well than heroes;
    - they only fight whoever comes at them, or comes within 4 m.
  - Followers don't feel Dread or Exhaustion, carry no torch or pack, and their bodies aren't carried home (no rule raises them).
  - Left lying when the party goes, a Follower crawls out after it rather than dying: −3 Loyalty, not a death.
  - They walk into dungeon places only. On the road and in town they ride with the wagon.
  - Companion heroes now give up for 30 s on reaching someone fallen when stuck in one spot for 8 s, so a place can't stall on a body nobody can get to.

## Rulings (2026-12-24, monster Elites, archers and Volleys)

1. Tension Elites: a monster's "Elite (Tension N+)" applies to any of its kind that appears while Tension is at least 10 × N. It's checked as they appear, never mid-fight, and a faint Bloom-purple tint marks them. Skeleton (5+) Reassembles; Bloom Ooze (6+) +7 health and corrosion; Giant Spider (6+) +6 health and a bite that Blights; Zombie (6+) +5 health and a Slam that Blights; Skeleton Archer (5+) a Pinning Shot twice as often.
2. Corrosion: a weapon that hits an Elite ooze does 5% less a hit, down to 15% less. It shows on the hero; an outfitter, or a rest in the endless dungeon, mends it.
3. Skeleton Archers: a long bow, backing off from anyone within about 2.5 m, a Pinning Shot that slows, and a rusted knife up close. Two of the barrow's skeletons become archers, at the far end of a room, for the same threat.
4. Hobgoblins: Shield Wall as before; Drilled, they don't break and run; a Volley every 15 s or so after a shout, from every hobgoblin within 9 m not in melee, at one hero; and from Tension 70 a Hobgoblin Warlord leads a warband with hobgoblins in it (level 4, 40 HP, DEF 16, ATK 17, +1 ATK to the hobgoblins).
5. Later: resistances that magic gets round (no denizen in the game has them yet), and players spending Omen dice.
6. Balance checked with the playthrough; Elites toned down if they make it too hard.
- **As built:**
  - Reassemble is 1 time in 3, after 3 s, with a quarter of its health, and not after a Crush or Radiant blow.
  - The archer's Pinning Shot is weighted three to one against each other shot, which takes it from one shot in four to one in two.
  - The archers stand in the Ossuary's two far corners, the swordsman by the way in. Like the rest, they wait until disturbed.
  - Drilled needed nothing new: hobgoblins aren't Minions, so a swarm's break never touches them, and they don't yield.
  - The Volley's caller is the first hobgoblin in the pack able to shoot, and its mark is the hero nearest it. Hobgoblins have no bow model: they shoot from the sword hand.
  - Corrosion only comes from melee blows, and the outfitter charges 5 coin a point. Rests in town don't mend it.
  - Balance: 17 of 24 endless runs won (18 of 24 on the same seeds without this), none stuck; the barrow 10 of 12.

## Rulings (2026-12-24, the second batch of Talents)

1. Fortitudes and Resilience: conditions sort into body, mind and spirit. Physical and Spiritual Fortitude shrug off one condition of their kind a minute; Physical also halves knockback. Resilience gives +1 to an attribute, and conditions of its kind last a quarter less. Their Luck halves wait.
2. Criticals for everyone: Critical Training, 5% of melee blows double. Heavy Weapon Mastery: after a critical with a two-handed weapon the next swing comes twice as fast, and every 6 s a heavy blow ignores resistance.
3. Opportunity attacks become openings: Vanguard Tactics (+Arsenal PB ×8 and slowed 2 s on a foe winding up at someone else), Sentry (+1 STR, DEX or PER; that foe rooted 1 s), Opportunist (15% more on a staggered foe).
4. Martial: Dual Wielder (+1 STR or DEX, the off hand's blow half as strong again), Hand-to-Hand (the holder takes STR Mod ×8 Crush a second, struggles count double), Mage Slayer (+1 STR, any blow spoils a monster's wind-up, +8 on casters), Drill Routine (pack as if STR were 5 higher, a point of Exhaustion off once a camp at a secured place).
5. Magic: Spell Duelist (shot spells reach twice as far, touch spells 4.5 m), Spell Sniper (+1 WIS or ATT, +15 m). Elemental Savant and Ritualist wait.
6. **Psychic Talents wait** for a possible Psychic class: Keen Mind, Mental Fortitude, Mind Tendrils, Psycanist, Telekinetic, Telepathic and Ventriloquist.
7. Talk and the road: Actor, Personality Mimic, Scrutinous, Horizon Walker, Aware, Covert, Comrade, Chef.
8. Luck Talents and Hybrid Class wait.
9. AI companions keep their picks.
10. Tests and a playthrough.
- **As built:**
  - Body: slowed, rooted, held, poisoned, bleeding, hobbled, slashed, webbed. Mind: frightened, muddled, blinded, Dread. Spirit: chains, festering, Blight, curses. Physical Fortitude also shrugs off a grab, Spiritual Fortitude chains of light and Blight.
  - Keen Mind and Mental Fortitude are on the wiki's Psychic list, so they wait with the rest.
  - "Casts" for Mage Slayer: a spellcaster, or any monster with a move it winds up (grab, engulf, web, quake, Penance, Snuff).
  - Personality Mimic's three languages: Madaic, the hero's own if it isn't Madaic, and Skritt once the party follows half of it.
  - Chef's treats are a button, "Eat a Treat", with two uses a camp: the game has no food to carry in the pack.
  - Aware's only surprise to answer in the game is a spider dropping on you: no daze.
  - Balance: companions don't take these, so the playthrough only shows nothing broke: 19 of 24, none stuck.

## Rulings (2026-12-25, heritage traits, batch 1)

1. Three batches: the traits each lineage shares and the creation choices, then each heritage's own fight traits, then camp, road, town and parley traits with hybrids. Traits with no place in the game are words only.
2. Resistance halves a damage type, as a monster's does; immunity to a condition means it never lands.
3. Advantage on saves against a condition: it lasts a quarter less. Against fear, fear effects; against Dread from Tension, the meter fills a quarter slower.
4. +1 Armor Rating counts as +1 Defence; 1 DR takes 1 ×8 off each blow of its kind.
5. Darkvision: the dread meter fills at half speed in the dark. Heightened Senses: dim light is as good as bright. Keensense and Tremorsense show a lurker. "Can't be Surprised" is the Aware Talent's answer.
6. "Once per Short Rest" comes back at each place secured and at camp; "once per Long Rest" at camp.
7. Active traits are buttons, rebindable at a rest; companions use them.
8. Reactions happen by themselves; a round is 6 s.
9. Natural weapons are a quick strike, whatever is in your hands; "move 10 ft straight, then hit" is a hit soon after a sprint.
10. Fall traits work on falls; Small crawls; mud-born walkers ignore wading; Climb, Swim, Fly and Burrow are words for now.
11. Mana traits as written; a cantrip without a Mana Pool is a button if the game has it.
12. Beneficial Mutation: chosen at creation, then a new one each camp, rolled after a chosen one, chosen at the fire after a rolled one. Psychic Lance is in: a goblin trait, not a Psychic class's.
13. Natural Adaptation: one form at creation, a second at level 5, and Shift between them. Aquatic is words.
14. Tiriande Ambitious: a Talent at creation. Dragonborn choose their breath; a Kappa's is Cold. Size choices are words for now.
15. Luck traits wait for Luck.
- **As built (batch 1):**
  - In play: Built, Crystal Body, Deep-Adapted, Thick Coat, Scales (Pierce), Scaled Hide, Dwarven Resilience, Rebreather, Fey Ancestry (no magic sleep; Command a quarter shorter), Mud-Born (Blight drains a quarter less), Noble Presence (30 ft), Darkvision, Night Eyes, Star-Sight, Heightened Senses, Keen Nose, Twitching Nose, Glassy Wings, Compound Eyes (traps spotted half as far again), Pack Tactics, Passionate Strength, Snake Doctor, Quick Escape, Regeneration, Draconic Breath, Claws, Horn Charge, Thick Hide, Living Mana and Prehensile Tail, with Relentless, Dwarven Toughness and Magic Ancestry from before.
  - Darkvision also sees traps in the dark as by a lantern, and Heightened Senses by a lantern as by a torch.
  - Pack Tactics and Passionate Strength: a use is a round (6 s) of blows 15% harder, the hero's level in uses between camps. Pack Tactics wants a friend within 1.5 m of the foe; Passionate Strength works on heavy blows.
  - Quick Escape: once between places secured, a dodge with no stamina left. Snake Doctor: whoever the Monyi stabilizes gets up with their level ×8 health.
  - Regeneration: half the level (at least 1) ×8 health a round while standing, none in a round Heat landed.
  - Natural weapons hit like a light blow of their die: Claws 1d4, Horn 1d6 (twice after a sprint), the Shifter's Natural Weapons 1d6, Retractable Claws 1d4 then 1d6.
  - Prehensile Tail: the torch takes no hand, so a bow, a shield and two-handed moves still work with it lit.
  - Mutations: Alien Mind (Psychic resisted, Command can't take; Psychic Lance 1d6, 2d6 at level 5, 30 ft), Retractable Claws, Long Limbs (+5 ft, blows reach 0.5 m further), Trembler, Radiation Eater (no poison, Toxic resisted; acid 2d4 at 10 ft, level uses a camp), Thickened Skin (Cold, Heat and Shock resisted, 1 DR, a d6 Hit Die). Madness and Infravision are words. A Wasteland Goblin who hasn't chosen has Long Limbs. A mutation owed is chosen in the camp menu; if it isn't, the one they have counts as chosen.
  - Forms: Avian (no fall damage), Agile (knockback halved), Aquatic (words), Equine (Large, 30 ft, the pack doubled while it's one of their forms), Sturdy (the CON die unarmoured, the default). A level 5 Shifter chooses the second form in the camp menu.
  - The Ambitious Talent leaves out the Attribute Score Increase; it stays the Ambitious one through a swap at a rest, and goes if the heritage changes. Tiriande heroes saved before get one.
  - Balance: the companions' traits are all small gains (Long Limbs, Passionate Strength, Darkvision, Heightened Senses); two batches of 24 won 16 and 23 (19 before), and one run in 48 stalled with no foes left and a path to the exit; it didn't repeat.

## Rulings (2026-12-25, heritage traits, batch 2)

1. Advantage on an attack is a blow 15% harder: Ambusher (the first 6 s of a fight, at a foe that hasn't swung), Blood in the Water (a bleeding foe), Patient Hunter (the first blow after standing still 1 s, once every 6 s).
2. A foe's disadvantage makes that blow land a quarter softer: Dazzle, Shield-Frill, Warning Colours.
3. Extra dice on a hit come at a light blow's rate: Gemstone Strike 1d8, Leviathan Hunter 1d6, Swarm Fighter 1d4, Jaguar Pounce 1d8, Grave-Wary 1d4, Warrior Caste 1d6. Once-per-rest riders fire by themselves on the first melee hit that qualifies: Gemstone Strike (an element the foe doesn't resist), Savage Blow (roll twice, keep the better), Venom, Hungry Jaws, Vampiric Bite.
4. Foes make no saves. Elites, bosses and Nemeses take controls for less, as with spells.
5. Roar frightens for 6 s; Mind Grip and Mire Grip hold for 6 s; Crystal Flash blinds for 6 s; Heady Scent and Calming Presence keep foes from attacking for 6 s unless they're hurt; Pixie Dust floats a foe helpless for 6 s; Warning Colours turns foes on you for 6 s; Darkfire Exposes for 6 s for a mana die; Infernal Wrath burns the attacker for 1d10 + level ×8 Heat when it next swings within 6 s.
6. Drag Down, Trample, Avalanche and Scrapper knock a foe down for 1.4 s. Drag Down is once every 6 s, on a heavy hit; Scrapper rides the claws.
7. Monsters have no sizes: "Large or larger" means a Nemesis, "no larger than you" everything else.
8. Shadow Step and Mirage blink you where you aim (Shadow Step 30 ft, dark to dark; Mirage twice your speed, foes lose you, level uses a camp). Raptor Pounce is a 10-ft leap, a bite and a blow.
9. Hard to Kill and Winter Sleep (slowed for 6 s) drop you to 1 health instead of 0, once between camps; Last Vigil does it for a friend within 30 ft. Relentless keeps its last stand.
10. Shell is a button: half damage, nothing knocks you about, no moving or swinging; press again to come out.
11. Loyal Beyond Doubt takes a blow for a friend within 5 ft who has less health, by itself, once every 6 s.
12. Firebox's steam is the Smoke Bomb's cloud. Cloud of Darkness: foes in it can't see out. Prismatic is on and off: your glow is dim light for Dread, and foes can see it.
13. War Howl: health over your own of level ×8 within 15 ft. Chant of the Dunes: conditions a quarter shorter for 6 s within 15 ft. Field Surgeon: 1d6 + level ×8 and the bleeding stops. Alarm Call: friends within 30 ft wake and steady, and can't be surprised for 6 s. Echo Voice: a noise where you aim.
14. Fey-Touched Bloom gives Guidance, Lightbender and Palm Stones (with no Mana Pool) Glimmer. Palm Stones with a pool: dice a size larger.
15. Draconic Line goes out as a 30-ft line at a locked foe beyond the cone, otherwise a cone.
16. Advantage against fear makes the Howl's Dread a quarter smaller: Sacred Plumage, Grave-Wary, Warrior Caste, Unbothered, Noble Presence.
17. Drawbacks count: Pixie Wings halves the pack, Sunlit takes away Darkvision, Sour Mana corrupts on 1 or 2.
18. Checks, parley, camp supplies, journeys, mounts, disguise and theft wait for batch 3; senses the game lacks are words.
- **As built (batch 2):**
  - Resistances: Sacred Plumage, Sunlit, Sun Roller and Refraction (Radiant); Firebox (Heat); Evergreen, Ice-Hardened, Winter-Born, Frostblood, Snow Coat, Wool Coat and Big Frame (Cold); Air-Born, Grounded and Living Metal (Shock); Frozen Grace (Cold, Radiant); Refined Void (Eldritch); Deathless Nature (Curse); Sting-Proof (Toxic).
  - Can't take: Ironclad Constitution (Exposed, Charmed), Air-Born (bleeding), Gas-Breather (poison). A quarter shorter: Plague-Proof (poison), Small Folk and Second Self (Charmed, muddled), Branch Runner (held).
  - DR: Iron Hide (physical), Rough Shell (physical, unarmoured), Stone Body (Crush, and the CON die unarmoured). +1 Armor Rating: Shell Wings (no Medium or Heavy armour), Self-Tempering.
  - Senses: Seismic Sense and Sinkhole Senses 15 ft, Echolocation 10 ft; Superior Darkvision (the dark adds no Dread), Deathless Nature and Silvery Sight see in the dark; Great Ears can't be surprised.
  - Falls: Branch Runner none from 20 ft or less, Daredevil half (and half the knockback), One with the Winds none. Mountain Guardian halves the knockback on a friend beside them; Moon-Leap halves knockdowns; Rescuer carries at full pace and stabilizes with 1 more health; Rooted in Mud wades freely; Giant Stock swings a Heavy weapon one-handed beside a torch.
  - Bites: Bite 1d6 (Bone Crusher, Hungry Jaws), Tusks 1d8, Jaws 1d8 (Death Roll's, which holds the foe for 3 s so the Death Roll button can follow: 2d6 Rend and a knockdown), Fangs 1d4 (Vampiric Bite). Gore: a Horn Charge leaves the foe bleeding.
  - Mana: Void Conduit rerolls a 1 once a camp; Burn-Proof halves Mana Burn; Sour Mana adds 2 to the roll for each Corrupt die that churns without burning.
  - Words for now: Refraction's halved spell, Bone Crusher's Broken on a critical, Refined Void's Black mana, Pixie Wings' flight, and the moves and senses the game has no place for (Small and Swift, Squeeze, Levitation, Infravision, swimming and so on).
  - Balance: the companions' heritages gain little here (Ironclad Constitution, Silvery Sight); 24 runs of four won 20, none stuck.

## Rulings (2026-12-25, heritage traits, batch 3)

1. Hybrids: a hero of a lineage that isn't recessive may take a second parent lineage at creation. They keep their heritage's traits and gain only the traits every heritage of the other lineage shares. Size goes with the lineage most of whose heritages are Small. Recessive lineages (Cragmaw, Painted Elf, Axial, Kudzu, Avis Natare, Jotunn, Magnis, Scrofa, Stark, Gnomish, Hob Goblin) can't cross.
2. Advantage on a check outside a fight is a second roll, keep the better: Old World Memory at waystones, Light Fingers cheating at dice, Diplomat and Polished Finish haggling, Friend to All Creatures soothing a beast, Star Navigator on a night's tangled trail (and a failure only holds you up, rather than losing the way).
3. Parley: Borderlander warms a pack by 10 once; Velvet Glove makes a broken pack more afraid.
4. Camp supplies: Slow Metabolism eats half (5), Glutton eats double and wakes with level ×8 temporary health, Photosynthesis eats 2 less after a sunlit day, Harvest Hands saves 1 for a party of two or more. A Ferix's Carrion Stomach rests even on a hungry night.
5. Short rests heal at a place secured: Overgrowth and Huddle (with two or more up) level ×8, Tinker mends a point of corrosion.
6. Choices made at camp: Many Masks (the mask's skill +1), Lingering Essence (Mirage's element), Sworn (who the Sworn is fearless beside), Warding Charm (5 coin of materials, +1 Armor Rating for the wearer, 1 charm plus 1 every 5 levels, the oldest drops).
7. The road: Forest Walker takes no exhaustion from a Forest card; Stone Speaker reads one more card ahead once a day; Survivor can't be surprised in a forest, and half the time elsewhere.
8. Made at a rest: Honey-Keeper turns a supply into a pot of honey, eaten as a button for 1d6 + level ×8 health.
9. Snatch takes 1d6 coin from a foe that dodges or blocks you, once between places secured; not beasts, the undead or Nemeses.
10. Counsel gives a friend advantage on a CHA or WIS check, once between camps; Seize the Day rerolls a failed check once between camps.
- **Waiting:** none now. Patchwork Frame came in with Hit Dice, Lucky Break with Luck, Bear Hug with grappling, Grove Rites and Moonlit Rite with rituals, Born in the Saddle and Mounted Raider with mounts, Moon Pestle with alchemy, Dead Drops with the Inquisitor lifestyle.
- **Calls made in building:** Survivor's forest is a Forest card on the road; Seize the Day rerolls by itself on a failure; Counsel is spent from the party, on the road and in town.
- **Also built:** heroes can be deleted from the roster, from the hero picker, with a confirmation.

## Rulings (2026-12-25, Hit Dice)

1. Hit Dice are spent at a short rest: a node secured, or a hungry night on the road. Camp and town are long rests and heal fully. Partial Rests stay out.
2. One Hit Die a level, of the class's die. Endurance, Dwarf blood and Toughness add to the maximum health, not to the pool.
3. Each hero spends them by themselves, one at a time, while missing at least an average die's worth of health; the rest keep for the next node.
4. A die heals its roll plus the CON modifier, at least 1, ×8.
5. Camp, town and a fed night give them all back.
6. The roll shows at the top of the screen as mana dice do, the hero kneels a moment to bind their wounds, and the HUD shows the dice left.
7. Patchwork Frame rerolls 1s by itself, and the tray says so.
8. A stabilised hero lying in a node secured spends theirs too, and gets up if it heals them. One still dying can't.
9. Followers, beasts and crew have no Hit Dice.
10. The Fighter's rally is left alone: it only shares the Hit Die's number.
11. Balance is checked with a playthrough; if it's too easy, each die heals half.
12. Guests see their own hero's roll and dice left.

## Rulings (2026-12-25, Luck)

1. Every hero has Luck, kept on the sheet between runs: 0 to start, 5 at most, and over 5 it rolls over to a d4. Followers, beasts and crew have none.
2. In a fight, a blow of yours blocked, parried or dodged (a failed combat roll) or a condition landing on you (a failed save) gives 1 Luck, at most once a round (6 s).
3. Failed checks give none, but for the traits and Talents below.
4. On a check (the road, town, the dice den, haggling, soothing a beast), Luck is spent by itself, one point at a time (the WIS modifier die, or a flat 1), only when it could save the check, and never on a natural 1. If the dice can't close the gap, 3 Luck buy a reroll when a reroll could. The dice tray shows the Luck dice.
5. In a fight, Luck stands in for a save: a condition that stops you acting (held, rooted, frightened, blinded, muddled, webbed, grabbed) lasts half as long for 1 Luck, spent by itself. The failed save still gives its point.
6. Five gold marks by the health bar, and a line in the messages when Luck comes, goes or rolls over. Guests see their own.
7. Lucky Break (the Blackjack): once between short rests, a failed check or a blow turned aside gives 1 more.
8. Seize the Day: a reroll that still fails gives 1 Luck.
9. Touch of Luck: 2 Luck from a failure, not 1; over 5, a d4 + 1.
10. Bountiful Luck: a natural 20 on a check gives the friend with least Luck 1; the reset and the reroll roll twice and keep the better; their Luck saves a friend's check once the friend's runs out.
11. Physical Fortitude gives 1 Luck every round under any condition, Spiritual Fortitude under a spirit condition. Mental Fortitude waits with the Psychic Talents.
12. Out: the Invoker's Covenant of Luck, the Speaker's Tradition of Chance, the Reaver's Blood Up (classes and origins the game lacks), and the GM's awards.
- **Soothing a beast** rolls on the hero's own dice, not the tray, so a natural 1 isn't known there: Luck can save any failed soothing.

## Rulings (2026-12-25, Elemental Savant)

1. The types are Elemental Adept's: Cold, Curse, Disruption, Eldritch, Heat, Psychic, Radiant, Shock, Soul, Toxic, one a pick, again for another.
2. It fires by itself, only when it helps (the hurt one resists or is immune to the chosen type and not the blow's own), and only on a blow worth a die: a fifth of their health, or the last of it.
3. It costs 1 mana die through the Mana Roll, so it can turn Corrupt or burn, and the tray shows "Elemental Savant".
4. Once every 6 s a Savant.
5. Any damage from foes and typed traps, physical too; not falls or friendly fire.
6. The Savant and everyone on the party's side within 18 m: heroes, Followers and beasts. With two types, the one that helps more.
7. "ELEMENTAL SAVANT: COLD" over the one it spared, and the dice in the tray. Companions use it alike.
8. Hybrid Class waits for levels past 5: at a cap of 5 it would trade the class's level 5 for another's level 1.
9. Ritualist waits for rituals.
10. Fixed with it: Counsel, Seize the Day and Honey-Keeper marked on the party member while in a place are kept when the place hands the hero's own marks back, and a camp on the road clears them.

## Rulings (2026-12-25, Partial Rests and lingering)

1. A raid nobody was watching for breaks the night; one the watch saw coming is a short fight and doesn't.
2. The hour is the d8 the camp already rolls.
3. Broken in hours 1 to 4: every mouth's supplies come back, crew too, and the party takes a short rest (Hit Dice, and what a node secured gives back, Lucky Break with it).
4. Broken in hours 5 to 8: each mouth eats half its share; heroes come back up to half their health (nobody loses any), get half their Hit Dice back (at least 1), and take a short rest.
5. Mana: a late break gives back half the pool's dice (at least 1), like Hit Dice; an early one only cleans Corrupt dice. Burned dice wait for a proper camp.
6. No Exhaustion comes off either way; Dread clears. Followers and beasts come back to half on a late break.
7. Lingering: in the morning, "Stay another 8 hours" costs the night's supplies again and the Profile 1 more. After a night that wasn't a proper rest (broken or hungry) it gives the one the party missed; otherwise it only shakes off pursuit. Once a night.
8. The morning says what happened, the hour and the supplies saved.
9. Camping on the chart and resting in town stay full rests.
10. A hungry night is already a short rest; a raid on one changes nothing more. It now gives back what a node secured does too, not only Hit Dice.
- **Not in:** raids while lingering (the Profile Die isn't rolled again for the extra hours).

## Rulings (2026-12-25, grappling)

1. Every hero knows Grapple, a button laid out at a rest; it starts on the bar only for Bear Hug or Hand-to-Hand. A quick lunge at the locked foe, or the nearest in front.
2. Foes make no saves: it lands on any foe in reach that can be held, for 3 s × the control share (elites and bosses less).
3. Not a Nemesis (the game's "Large or larger"), nor an ooze. Ghosts, wraiths and elementals aren't in the game yet.
4. A grappled foe only struggles: no moving, swinging, moves or casting. It's free when the time runs out or the hero is staggered; a light blow on the hero doesn't do it. Once every 6 s a hero.
5. The one holding swings a one-handed or natural weapon, not a Heavy one or a bow. Grapple again or a dodge lets go. Without Trained Athletics they stand still; with it they drag the foe at half pace.
6. Bear Hug: the grapple comes with a squeeze (a d4 of Crush) and holds half as long again.
7. Hand-to-Hand: holds half as long again, and the foe takes the hero's STR in Crush each second.
8. The Raask's Jaws grapple; Death Roll follows from it.
9. Companions grapple only with Bear Hug or Hand-to-Hand, a foe going for a hurt or fallen friend.
10. Escaping a foe's hold is unchanged.
11. "GRAPPLED" over the foe, and a line when it breaks free.
12. Out: the Shifter forms the game lacks and shield shoves. Won't Let Go isn't in the imported heritages, so it has nothing to attach to yet.

## Rulings (2026-12-25, rituals)

1. In now, adapted: Alarm Ward (a road camp counts as watched), Moonlit Vigil (no beast finds a road camp; a hungry night gives everyone a Hit Die back), Lunar Augury (the next road card read as weal or woe, named at 20), Tongues of Ink (every tongue in parleys for an hour of the clock, carried node to node), Preserve the Fallen (for 10 days nobody in the party rises in the Hollow King's court), Grove Sanctuary (nothing finds a road camp), Speak with the Departed (a dungeon camp: the check ÷ 5 rooms on the chart told of, whose traps and hidden doors show when you go in), Call Back the Fallen (a road camp's night task: 500 coin, 5 Hit Dice from the living, DC 15 Medicine with Luck; back with 1 health and 3 Exhaustion). Every hero counts as Voidkissed.
2. The five Nemesis rituals take the wiki's names and stay the shrine's. The shrine offers its own shape and every one someone living knows; Clerics and Wizards know all five without counting them.
3. Out for now: Beast Messenger, Skyreading, Disenchant Magic Item, Leyline Passage. Brew Potion waits for alchemy; Stone Speaker stays the Dwarf's trait.
4. Clerics choose Divine rituals (1, 1, 2, 2, 3), Wizards Arcane ones from level 2 (1, 2, 2, 3), at creation and in training, no higher than they cast.
5. The Ritualist buys a ritual of their Source, no higher than they cast, at a town's outfitter for its Market Price, and knows it at once. No book items.
6. Grove Rites: a Noble Elf chooses Primordial or Divine at their first fire, for good, and knows every level 1 ritual of it. Moonlit Rite: a Moonlit Ursus knows Moonlit Vigil and Lunar Augury, casting or not.
7. Performed from "Rituals" at the fire, road camp or dungeon camp, out of a fight. Components are coin at the wiki's prices; there are no kinds. Ten minutes is a dungeon turn of light; an hour or more is a road camp's alone. The Key Skill is the hero's best, with advantage if another living hero is trained in it. Each once a camp.
8. Scrolls: the outfitter sells one of every ritual that's in for its Market Price. One square in the pack; anyone reads it once, in half the time, components still paid. A Nemesis scroll works at any dungeon camp.
9. AI companions don't perform rituals; the player picks for any hero.
10. In play: the Ritualist talent, Grove Rites and Moonlit Rite.
- **Builds:** Moonlit Vigil's extra Hit Die was for a broken night's Partial Rest, but the vigil keeps every raid away, so it's on a hungry night instead. Preserve the Fallen is made ready beforehand, for the party, since bodies rise the moment they fall. Call Back the Fallen is settled after the night's rest, so the 1 health, 3 Exhaustion and the spent Hit Dice carry into the day.

## Rulings (2026-12-25, mounts)

1. Horses are only in the road's 3D areas: road cards, Threat fights and camp raids. None in dungeons; in a town they wait at the stable.
2. One horse a hero, bought at the stable behind either town's market, which now always opens: a Riding Horse for 50 coin, or a Warhorse for 200 (more health, never panics, Trample). It's kept on the sheet; if it dies it's gone. Each horse eats 20 Camp Supplies a camp, except in Forest, Grasslands or Tropic.
3. Heroes start each road area mounted. Holding interact (1 s) beside your own horse gets you up or down.
4. A rider moves at the horse's pace. Sprinting is a gallop, half again as fast, on the horse's stamina. Dodge is a sidestep. Riders swing, shoot and cast.
5. Untrained in Ancient Customs, rider and horse deal 15% less damage and have 3 less Defence.
6. A blow lands on whichever of rider and horse it meets first. A knockdown or a hard push asks DEX against DC 10 to stay up. A thrown rider lands beside the horse; a riderless horse runs to the wagon.
7. A Riding Horse bolts for 2 s the first time it's hurt.
8. A ridden horse doesn't fight, except the Warhorse's Trample, galloping through a foe. A riderless horse keeps out of fights, and gets back up when the fight is over.
9. Lance: +d12 (×8) after 6 m in a straight line; weaker on foot against a close foe.
10. Born in the Saddle: a sixth faster, never thrown by a blow that doesn't drop them, and the horse never panics. Mounted Raider: a sixth faster, and +d4 (×8) melee within a second of the horse moving 3 m.
11. Outrider: a Caravan post for a hero with a horse. Before each day's travel they see the suits and ranks of the next three cards, but not which is which, and may set one aside.
12. AI companions ride horses the player buys them.
13. Left out: other saddles and gear, mounted bandits, flying mounts, and Equine Shifter or centaur riders.
- **Builds:** The horse's health carries from area to area until a night's rest heals it. The Outrider's look happens once a day, on the day's first leg.

## Rulings (2026-12-25, alchemy and Affinity Materials)

1. Affinity Materials come in: pack items, one square, with the wiki's affinity and quality. Every counter buys them at Base Price. Each monster's Spoils Harvest line is imported (what it can be cut for, and the best quality).
2. Harvesting: after a fight, hold interact over a slain foe for 3 s. PER (Harvesting): under 10 Junk, 10 Low, 15 Good, 20 High, 25 Amazing, never past the monster's best. Once a body; one affinity at random when it lists two. Anyone can try; companions don't.
3. Recipes are ours, one material each, its Base Price half the potion's price: Minor Healing Potion (level 1, Body Junk, 10 coin, heals d8 ×8), Antidote (level 1, Toxic Junk, 15 coin, clears poison and keeps it off a minute), Draught of Night Eyes (level 2, Umbra Low, 50 coin, Darkvision for ten minutes), Healing Potion (level 3, Body Low, 50 coin, 2d8 + 2 ×8), Spirit Ward (level 3, Spirit Good, 100 coin, resist Soul and Curse a minute).
4. The Alchemy Kit: 25 coin at the outfitter, one square, never used up. Brewing and oils need one in the pack.
5. Brew Potion is at the fire's Rituals for anyone Trained in Alchemy, no Ritualist or Source needed. An hour, so a road camp's alone. No roll; no higher than your level; as many as you have materials for.
6. Moon Pestle: two doses from one material.
7. The outfitter sells only Minor Healing Potions and Antidotes; the rest are brewed. Materials can't be bought.
8. Weapon Oils (Trained in Alchemy, a kit): out of a fight, lay a Low or better material on the weapon in hand in the backpack. The next hit adds its Empower dice (×8) of its type and the affinity's effect, adapted: Air shoves, Arcane leaves the foe open, Body heals you, Cold slows, Earth gives extra health, Electric stops parrying, Fire burns, Holy steadies friends near the foe, Metal's damage counts twice, Mind muddles, Radiant stops hiding, Realm steps you back, Sonic staggers, Spirit deals Soul, Toxic poisons, Umbra stops healing, Void drags, Water knocks down.
9. Reagents for casters come next.
10. Drink: a button laid out at a rest, on the bar by itself while there's a potion in the pack. A second's work, no swinging or dodging. An Antidote when poisoned, else the smallest healing potion that will do; out of a fight, a Draught of Night Eyes or Spirit Ward too.
11. Companions drink a healing potion below a third of their health, and an Antidote when poisoned.
12. Holding interact beside a fallen friend with a healing potion pours it in: they get up with its healing.
13. Start a Volatile Reaction: a free Smoke Pellet a road camp (anyone can throw one). Neutralize Toxins: the first spore trap of a node is harmless to an alchemist with a kit. Purify Water and Identify Poisons stay words.
14. Out: Crafting and Enchantments, what monsters Carry, the Alchemy lifestyle, Cultivate Ingredients, the Herbalist, syringes and mutagens.
15. In play: Moon Pestle, and the Assassin's Tools of the Trade.
- **Builds:** Poisoned now means something: blows a fifth weaker (the wiki's disadvantage on every d20), and spore traps poison. "Night Eyes" is already a heritage trait, so the potion is the Draught of Night Eyes, giving the trait's sight. The Antidote's 15 coin is three times its Junk material, not twice. An oil carries from node to node until it's used, as do a potion's minutes. A guest online can't oil a weapon from their own backpack yet.

## Rulings (2026-12-25, Reagents)

1. A caster readies one material at the belt (the backpack's waist slot), out of a fight; another readied in its place comes back to hand. It carries from place to place until it's burned.
2. The spell decides: one that deals damage Empowers the first foe its damage reaches (the reagent stays lit up to 10 s for it); one that deals none Infuses. High makes the Infusion last half again; Amazing Empowers and Infuses both.
3. A spell that deals no damage is Infused only by Body (the most hurt friend within 9 m heals the die), Earth (the die as extra health), Holy (friends within 3 m stand firm) or Realm (a step forward). Any other reagent is kept.
4. What counts: levelled spells, Channel Divinity, Sacred Weapon and the Demolitionist's charges. Not cantrips, nor weapon features (they have Weapon Oils).
5. Anyone who casts or has those features, no Alchemy needed.
6. One every 6 s.
7. An area spell Empowers one foe: the first it hurts.
8. The effects are the Weapon Oils' table.
9. Companions burn a reagent readied on them with their next spell that counts; they never ready one.
10. The HUD shows the readied reagent and the weapon oil, under the stamina.
11. Out: psionic powers, Junk, monsters burning reagents.
- **Builds:** Whether a spell deals damage is read from its text. A weapon blow never burns a lit reagent; only a spell's own damage does. An online guest readies one on the host's screen for now.

## Rulings (2026-12-25, the Inquisitor lifestyle)

The wiki names an Inquisitor lifestyle only in the Dead Drops trait, so this one is ours, in the shape of the others.

1. A Special Lifestyle at the inn's Term, only for heroes with Dead Drops. No district (the network is hidden), either town, no cost.
2. Each Term the hero chooses to serve the Amber Inquisition or rob it, and which drop they're after.
3. Serve: the better of PER (Insight) and DEX (Stealth). Half the result in coin; at 15 a drop (50 Camp Supplies for the wagon, a bundle of torches and 2 flasks of oil, or 2 Minor Healing Potions); at 20 a contact's rumour not yet heard.
4. Rob: the better of DEX (Sleight of Hand) and DEX (Stealth). Under 10, caught: the town's law, a fine of 20. 10 to 14 a drop; 15 to 19 a drop and the result in coin; 20 or more a drop, double the result in coin, and a Good Affinity Material of a random affinity.
5. Caught robbing, the hero can never serve again (kept on the sheet).
6. No Promotion, until there are Assignments.
7. The player picks for AI companions.
8. In play: Dead Drops. Every heritage trait is now in play or words.
9. The words are the wiki's own line about the network.
- **Builds:** The watch comes once the Term is told, not in the middle of it.

## Rulings (2026-12-25, Omen dice for players)

1. Only on the tray's checks, a hero's own. Fights have no dice, so no Omen there.
2. A standing party choice in the pause menu, "Call on Omen": never, or up to 1, 2 or 3 dice (up to 1 to start). A die is rolled only when the check has failed and the dice left could still save it.
3. After Luck and Seize the Day. Not on a natural 1.
4. Every Omen die rolled goes to the dungeon's Omen; spent on the road or in town, it waits for the next dungeon.
5. A 1 on any Omen die is a Reckoning: the check fails whatever the total, the dungeon takes 3 more, and its next spend on a new node isn't held to 3. The chart says so until it's spent.
6. The die is a d6.
7. The tray shows the Omen dice, with a gold line when they're called on and a red one for a Reckoning.
8. AI companions follow the party's choice.
9. Out: the GM's own Omen on rolls, and starting Omen equal to the players.
- **Changed (2026-12-27, playtest):** rulings 2 and 8 are replaced. On every failed check that Luck could save, the player is asked whether to spend it (or reroll for 3); then, if Omen dice could save it, how many to call on (from the fewest that could do it up to 3) or none. The hero's own player answers; a companion's check, the host. The pause menu's "Luck and Omen" turns either question off: Luck is then spent for you, Omen never called.
- **Builds:** Omen now carries from one town's dungeon to the next instead of being cleared on the road between, so Omen spent on the way waits for the next dungeon. "Everything it holds" still buys each of the dungeon's four purchases at most once a node, 5 Omen in all.

## Rulings (2026-12-25, resistances that magic gets round)

1. The rule is wired now and tested on a stand-in. No new monster comes with it.
2. Magical: spells and cantrips, Spirit Weapon, a weapon under Sacred Weapon or Searing Smite, a hit with a Weapon Oil, reagent damage, the Silvered arrow, and heritage magic. Not magical: plain weapon blows and natural weapons.
3. The importer records "or silvered" on its own, so silver gets through the Werewolf and the Vampire.
4. The grey RESISTS word shows over the monster, and Monster Lore says it "shrugs off ordinary weapons".
5. Companions are unchanged.
- **Builds:** an ordinary blow of a type the monster resists this way does half. Slayer's Mark on its quarry and anything that already pierces resistance (Heavy Weapon Mastery) still get through.

## Rulings (2026-12-25, ammunition)

1. Shots are counted, not rolled: the Ammo Die only stood in for counting at the table. An Arrow quiver holds 20 (three squares of the pack), a Bolt case 15 (two; the Quarrel case is one), a Bullet pouch 30 (one). Each is worn at the waist or carried. The Powder Pouch waits for firearms.
2. Every arrow, bolt or bullet loosed uses one. Spells, wands and thrown weapons don't.
3. The worn case empties first, then spares in the pack. The count is in the case's name. An empty case is kept, to fill again.
4. The last shot drops the hero out of the shooting stance; Ready Bow then refuses ("NO ARROWS"), and the bow swings as a club. AI companions fight in melee.
5. The Ranger's quiver thins as it empties; a word at 5 left and at none.
6. Half the shots loosed in a place come back when it's secured, rounded down.
7. At every camp, a hero with a blade (a Slash or Pierce weapon that isn't shot from) makes 10 shots for their emptiest case. A bullet pouch fills: stones are everywhere.
8. The outfitter sells each case full (5, 5 and 1 coin) to anyone, and tops up every case the party carries for the shots missing.
9. Monsters and Followers shoot without counting.

## Rulings (2026-12-25, companions throwing their weapons)

1. An AI companion throws at a foe in sight 4 to 14 m away, 2 times in 5 when it thinks to, on Throw's cooldown. Not with a bow ready and shots in it.
2. Spares only: never the weapon in hand, so they're never bare-handed. A player can still throw their last.
3. Not with another hero or a Follower in the line.
4. With no foe in the fight, a companion walks to a pile within 12 m and picks up their own throws, nothing else. Whatever's left still comes back when the place is secured.
5. Under every order but Retreat; under Hold, only from where they stand. Picking up waits while the order is Hold or Retreat.
6. Followers and beasts are unchanged.
7. No change to the starting kits: the player buys javelins or spears for a companion.

## Rulings (2026-12-25, diseases)

1. The Rat King's bite gives Rat Fever: like the wiki's Fever, rests don't take Exhaustion off until it's gone. Mummy Rot, Lycanthropy, Blood Rain and Fever Swamp wait for their monsters and biomes.
2. One save a hero for each Rat King: on its first bite that hurts them.
3. A quiet roll in the fight: d20 and CON (Endurance) against DC 12, with a word over the hero. Advantage from Grave-Wary, Carrion Stomach, Deathless Nature and Plague-Proof; Divine Health (Paladin 3) is immune. A failed save gives Luck.
4. It stays with the hero for the run, across levels; a new run starts clean. It shows beside the hero's Exhaustion on the screen, and in each rest's report.
5. At each long rest, a CON (Endurance) check against DC 12 (on the tray on the road) shakes it off; that rest then works as normal.
6. Cures: Lay on Hands (5 points, and AI Paladins use it), the town healer (25 coin), and Tend at 20 or more when Tend comes.
7. Out: Mummy Rot, Lycanthropy, Blood Rain, Fever Swamp, the Witch's Hut, the Unicorn, Healing Waters, Diagnosis and Rot Eater.

## Rulings (2026-12-25, Tend)

1. The tender picks the patient: a hero with a disease first, else whoever is worst hurt after the night. The task says who.
2. Half the INT (Medicine) result, times 8, in health, after the night: nothing to do on a full night, a help on a hungry or broken one. The morning says how much.
3. On 20 or more, a sick patient's disease ends (and any poison) before the night's own shake-off, so the rest takes Exhaustion off; it cures instead of healing.
4. With nobody ill, Tend always heals.
5. Road camps only, like the other tasks.
6. Keeper of the Hearth's second task can be Tend, or anything else.
7. A Healer's Satchel gives advantage on the Tend test (a ruling: the wiki doesn't say).
8. AI companions keep watch by default; the player picks Tend for them.

## Rulings (2026-12-25, more rituals)

1. Beast Messenger: at a road camp, word to the client that you're coming; the job's deadline gains a day, once a job.
2. Skyreading: north, so you can't get Lost until the next proper rest. 15 or more: how many cards of road are left. 20 or more: whether a Threat waits in the next three.
3. Disenchant Magic Item waits for magic items.
4. Leyline Passage: from a road camp or from town, to a town the party has been in. Home ends the trip home; another town is travelled to. No dungeon has a circle. With a job still to do, only back to its town.
5. The circle takes the whole Caravan: wagon, crew, horses and Followers.
6. No limits beyond the coin (135) and the scroll (750).
7. A Wizard copies an Arcane ritual of a level they cast into the spellbook, in town, for its Market Price, and performs it at camp outside Rituals Known, ten minutes longer. From level 2 (Ritual Caster).
8. The Ritualist's book costs the ritual's price and 50, takes two squares in the pack, sells for half, and is mastered at the next camp.
9. Their scrolls are on the outfitter's shelf.
- **Builds:** the dungeon campfire now runs the same rest hooks as the road: Rat Fever's check, fletching, and a Ritualist's study.

## Rulings (2026-12-25, the Journey as country to cross, phase a)

The Journey becomes a big part of play instead of a short stop between town and dungeon. It is built in phases: (a) stitched cards, the moving wagon, the card's event on the road and the same way home; (b) the road chart; (c) getting Lost; (d) footpaths, small finds and encounters; (e) the missing cards and biomes.

- **A card is a stretch of country.** Each 8-hour card is 5 to 10 open-air pieces, stitched from the card's seed: the road runs through them, with 1 to 3 pieces of side ground off it. Each piece is about the size of a big dungeon room.
- **The tile kit** is new, and comes in Forest and Field looks. Road pieces: straight, bend, fork, ford, rise and narrow. Off-road pieces: clearing, thicket, gully and ruin. Forest cards are woods, and every other card is open fields.
- **The card's event sits on the road.** Its old area is one piece along the way, never the first two or the last two. Hazards and Threats block the wagon there until they're dealt with. Wayfarers and Wonders don't stop it. The choices are the same as before, and they open at the same spot.
- **The wagon rolls at walking pace** while a hero is within 15 m of it. It waits a little way into a blocked place, and it stops while anything hostile is within 25 m. The card is done when the wagon reaches the far end with every standing hero within 15 m of it, or when a hero holds the way on at the far end once the wagon is there (before then, it tells you how far back the wagon is). Then the next card or the camp follows.
- **The way home is the same country.** Each card's seed is kept on the journey, so the way back is the same pieces walked from the far end. Hazards cleared and Threats settled stay that way, as before.

## Rulings (2026-12-26, the road chart, Journey phase b)

- **The road chart** is the screen between cards. Point A (where you set out) and Point B (the dungeon, or the next town) are at either end, and each card is a step on the road between them. All the old between-legs choices sit beside the chart, with the hour, the Profile, Camp Supplies, the next leg's Exhaustion and the wagon's state. The trip so far is underneath, a line for each card.
- **Steps.** A card you've walked shows its name and what became of it (crossed, settled, fought off, passed). A card ahead shows its name if you know it, only its suit if the land was read, the moon's omen after Augury, and otherwise it's face down. On the way home every card is known.
- **The wagon** is drawn on the chart: on the card underway, as far through it as it has rolled.
- **Side paths** show as a fork off the next card, with the two side cards on offer (face down until offered). You choose them from the chart's buttons. The fork you can walk to in the country comes in phase (d).
- **Opening it.** It opens on its own between cards and at the end of each card, and anywhere on the road with M (LB+Menu on a controller), the pause menu or the wagon's orders. On a card it's the same chart everywhere, with every road choice on it (see the 2027-01-01 rulings).
- **The end of a card.** When the wagon reaches the far end with everyone, the chart opens: take the road on (the next card is turned over at once), or make camp here. Backing out leaves you on the road.
- **Camping at a card's end.** Every card's ground has a camp clearing just past the road's far end. Camping there stays in the same place: the wagon pulls into the clearing, the fire is laid, and the night, its tasks and any raid all happen there. The next card loads in the morning. The old separate camp is still there for a leg that ends some other way.
- **Beasts at the wagon.** A Threat's beasts, or a night raid's, go for the wagon when no hero is within 4 m of it and it's nearer than any hero. A blow every 2 seconds: d20 + Armor against the card's DC (12 for a raid). Every blow takes 1 Hold, and one the Armor doesn't turn tears the sacks (5 Camp Supplies). The wagon has Hold equal to Armor × 4. Out of Hold, it's torn up: a crewman and a horse are lost (Mobility −1), as on a failed Defend. **Ruling change:** it limps on at half pace rather than standing still, so a card can always be finished, and any night's camp mends it.
- **The wagon's ring.** A gold band on the ground 15 m round the wagon shows how near a hero has to be to keep it rolling: bright while it rolls, faint while it waits.
- **Softer air.** The road's and the town's ambience were rebuilt to sit under a headset: low wind, leaves and a distant bird on the road, a wordless murmur and a far-off hammer in town, both a little quieter than the dungeon's.

## Rulings (2026-12-26, things off the road and the Caravan's orders)

- **Lures.** Every piece of side ground has something tall on it to see over the hedges from the road, the way a weenie draws you through a park: a lone white tree, crows circling, a standing stone, a dead tree, a curl of smoke, a tall rock, a torn flag on a pole, a broken tower. Each says roughly what's there.
- **Finds** (`RoadFinds`), one on each piece of side ground, picked from the card's seed and weighted by its country (more herbs and dens in Forest, more shrines and vantage rocks in Fields). Found is found for good, on the way home too.
  - *Herb patch:* INT (Survival), DC 10: two Low Affinity Materials (Body, Toxic, Earth or Air), or one Junk on a fail.
  - *Dead traveller:* 2 to 12 coin and a piece of low Treasure.
  - *Wayside shrine:* everyone heals a quarter of their health, and their dread lifts.
  - *Beast den:* a lone beast comes out fighting: a wolf in the woods, a giant rat in the fields.
  - *Hermit:* buy 10 Camp Supplies for 5 coin, or ask what's down the road (the next card, named).
  - *Vantage rock:* STR (Athletics), DC 10: the next card's suit, as reading the land; a fall hurts.
  - *Abandoned camp:* 10 to 20 Camp Supplies, and a 35% chance of a snare (PER (Awareness), DC 12).
  - *Ruin cache:* PER (Awareness), DC 13: two pieces of low Treasure, or a falling stone and one.
- **The Caravan's orders.** A tap of B within about 3.5 m of the wagon, with nothing hostile near, opens them. Elsewhere B is as before.
  - *Keep moving*, then *Who guides us?*: a companion the AI holds walks beside the wagon, keeps it rolling and fights whatever comes within 7 m of it, so the rest of you can go off the road. A player guides by walking with it. *Nobody* puts it back to rolling with whoever walks beside it.
  - *Hold the wagon here* / *Roll on.*
  - *Double time* is gone (2027-01-01): to hurry, take the road on from the chart.
  - *Climb aboard* / *Climb down*, and *Everyone aboard* / *Everyone down* for the companions. Riders count as walking with it. They can't fight from up there, and they jump down when anything hostile comes near (or, for a player, as soon as they move off).
  - *The road chart* (its hold-to-look mark on the wagon is gone: it lives here now).
- **Retreat on the road** goes back to the wagon, inside its ring, and never leaves the area.
- **Still to come:** Break Rank and the survival afterwards, built on Lost (phase c).

## Rulings (2027-01-01, a shorter skill list)

- **33 skills become 26.** Seven fold into others: Conditioning into Athletics, Investigation into Awareness, Recall, Language and Lore into Knowledge, Synchronize into Use Magic Device, and Animal Handling into Ancient Customs (so calming beasts and riding are Wisdom now). Only the game changes; the wiki keeps its 33.
- **How:** `Rulebook.FOLDS`. The rules data keeps the wiki's names and is folded as it's read, so a fresh import needs nothing done by hand. Use the game's names in code.
- **Every attribute has a passive and an active skill** is the aim. The new uses come in batches after this.
- **Enchanting a focus** is WIS (Arcana). Research in a library is INT (Knowledge) alone.
- **The Honest Scriveners** wanted two skills that became one; their second is DEX (Sleight of Hand), for a fine hand with a pen.
- **Awareness** now counts for spotting traps and hidden doors, in passing and when searching: Trained is worth 2 points of Perception, Adept 3, Expert 5.
- **An origin that gives both halves of a fold** (the Scholar) gives one skill and a free pick.
- **Heroes saved before this** keep the higher tier of the two halves. A pick or Skill Advance left over is chosen again from The Party in the pause menu: any skill. One is filled in until then, and companions keep that one (`CharacterSheet._fold_skills`, `Main._owed_skill`).

## Rulings (2027-01-02, how monsters behave)

- **Packs are doing something** when you find them, and the room before gives a sign of them. Everyone gets a vague sign; Awareness, Survival, Occultism and Dungeoneering add to it.
- **Most things break.** First death, half losses, a fallen leader or a stern word may make them run or surrender. The dead and the Bloom-taken never do.
- **You choose what happens to those who surrender:** let them go, rob them, or question them. Mercy raises your standing with their people.
- **Goblins and bandits want something,** and giving it avoids the fight.
- **Insight** shows the odds in a talk, what fits the mood and what they want. **Oration** makes talks start friendlier. **Poise** makes threats land, and gives the move Stern Word. Other checks still show their odds to everyone.
- Next: beasts that warn in stages, two groups in one room, captives, and visible variants. With the updated bestiary: fights with a second problem, and known weaknesses.

## Rulings (2027-01-02, the first new skill uses)

- **Athletics, more to carry:** each tier adds 2 to pack room (STR still sets the rest). Worn armour never took pack room here, so there was nothing to change for "weightless". The pack's squares shrink a little on screen for a very wide pack, so it stays clear of the torches and the ground.
- **Agility, traps:** what a trap does is cut to 75% Trained, 60% Adept and 50% Expert: its damage, and how long it staggers, roots, slows or poisons.
- **Dungeoneering, Read the Room:** a move for heroes Trained in it. One try a room for the whole party, out of a fight. DC 12 chalks arrows to the way on and to any crawlway; 17 or more also shows the room's hidden doors and names the kinds of trap here and in the next room, not where they are. When you search a room, a companion in it who has the skill reads it for you.
- **Knowledge, Flashback:** at an outfitter, a hero Trained in it can leave room in their pack, once for each tier: two squares, free, and they can take it back. Out of a fight, the pause menu fills it with a Simple piece of their class's gear, a treat for beasts, a torch or a flask of oil, at full listed price. A piece too big for the pack isn't bought. Online, only the host's pause menu has it for now.

## Rulings (2027-01-01, How it works)

- **A page of the rules in plain words,** in the pause menu under The Party and on the title. Ten topics: Fighting, Getting hurt, Checks and dice, Luck and Omen, Tension, Light and stealth, Resting, The Journey, Towns, The party. Highlight one and its text shows beside the list, like the party sheet.
- The topic for where you are is listed first: Towns in a town or at the Estate, The Journey on the road, Fighting anywhere else.
- **No spoilers.** The Nemeses aren't named, and hidden cards and doors are only hinted at.
- How to play stays on the title as the one-page introduction.
- Later: links from a check's panel to its topic, and the bestiary.

## Rulings (2027-01-01, gear against what's worn)

- **The backpack's card compares.** When the item under the cursor, or in hand, would go where something is already worn, a second card, "Worn now", comes up beside it (no picture), and the item's numbers are marked against the worn piece's: green +2 or red -1 on Armour, Defense, Guard and Range, "was Light" for a weight or damage type that changes, and a weapon's damage table gets each way's change, light and heavy, from the middle of each range. Price and Quality aren't compared.
- **Which piece.** The piece's own place: a weapon's main hand (not the holster it also fits), armour's body. If that's free the card says "Nothing is worn on the Off hand now". Of two alike (rings) a free one first, else the first filled. Held over a place on the figure, that one. A piece already worn, or just taken off, isn't compared until it's over a place.
- **No numbers to compare** (worn magic, rings and cloaks): the two cards side by side. An enchanted or Masterwork weapon or armour still compares its numbers.
- **The outfitter**'s buttons are the piece and its price; the panel has its line from the catalogue and then "Against the Leather Jack on the Body: Armour 2 → 4 (+2), weight Light → Medium", and for a weapon the heavy Top swing, new against old.
- Always on: no button. Treasure, potions, ammunition and supplies aren't compared, nor is one hero's gear with another's (later, with the party sheet).
- A big weapon doesn't take a shield off: the game has no two-handed rule yet (Bulky is room in the pack; only the firearms say Two-Handed), so the card doesn't claim one.

## Rulings (2027-01-01, odds before a check)

- **A check with one DC** (a card's choice, the waystone, finding the way, the axle, haggling, asking around) shows each hero's chance on their button: "65%", or "65% with advantage". The dice and the DC are in the breakdown beside it. It counts advantage and disadvantage the check will have, and not Luck, Omen or second chances (Seize the Day, a god's favour), which only help.
- **A check with graded results** (the night's camp work, reading a Lost way, every Lifestyle) shows where most rolls land, the middle 80%: "most rolls 9 to 20".
- Chances read in whole percents, never 0% or 100% unless it truly can't fail or can't pass ("certain", "no chance").
- **Where the dice come from.** Highlighting a check's button shows a breakdown beside the menu: the d20, the attribute's die with its score ("+d8  Strength 16"), the skill's die with its tier ("+d4  Athletics, Trained", or "untrained"), and any gift that adds one (Specialist, Survivalist, Remarkable Athlete, a Rogue's town Exploit). Then advantage or disadvantage and what gives it (the tinkers, the lamps, an Oath, a Sagax's Counsel, the dark, a born negotiator), then the chance, or for graded work where most rolls land and the average.
- Looking at the odds never spends anything: a Sagax's Counsel is only spent on the roll.

## Rulings (2027-01-01, the road chart anywhere)

- **One chart, one key.** M (LB+Menu) opens the road chart anywhere on a card or at camp. It holds every road choice: take the road on, make camp, the side road's ways, reading the land, and the Outrider's word. The end of a card, the pause menu and the wagon's orders open the same chart. In a Lost area it's still only to look at.
- **Rushing on.** *Take the road on* goes from wherever you are: everyone, wagon and all, rushes to the card's end and on to the next card, with no walk. It's refused, with the reason, while the card's trouble is in the way (a deadfall, an ambush, a toll, a Threat's beasts), while a fight is on (a hostile foe within 20 m of a hero or the wagon), or while some of you are caught out after Break Rank. Rushing into a card's hidden trouble uncovers it. The wagon still rolls at a walk for anyone who'd rather walk it.
- **Double Time** is gone. Rushing on replaces it, at no cost.
- **Making camp from the chart** pulls off past the card's end (with the same refusals) and starts the camp at once: everyone round the fire and the night's choices open. In the morning, *Break camp: take the road on* goes straight to the next card, or to the chart first when the Outrider has word, the land can be read, or it's dark enough to get Lost.
- **No card screen.** A card turned over puts you straight onto it. Its name and the hour are the banner, and what's known of it (the Outrider's word, its land, or its text once known) is said over the road.
- **The Outrider's ride ahead** is on the chart: the three cards' suits and ranks as lines, and one to set aside as buttons, once a day.
- **The card's trouble opens when you reach it.** Walking up to what blocks the road (within 4 m of its mark), its choice opens with no hold, once a card; after that it's a mark to hold like any other.
- **The side road's ways** (a side path, the old road home) are on the chart too, rushed to like the road on. The fingerpost is still there for those who walk to it.

## Rulings (2026-12-26, getting Lost, Journey phase c)

- **When.** Taking the road on to a new card at Twilight or Night: someone finds the way, INT (Survival) against DC 10 at Twilight or 15 at Night. You pick who from the chart, the best listed first (a Ranger rolls with advantage). By day there's no check. A Guide or knowing north (Skyreading) skips it. A Star Navigator makes Night count as Twilight. The way home is a road you've walked, so the DC is 5 lower. The chart says when it's dark enough to matter.
- **Lost.** Failing, the whole Caravan goes off the road together, wagon and all. The card ahead stays next, but nobody knows what's next any more. The tangled trails' wrong path ends in a Lost area too, and that card still goes back into the deck, as on the table.
- **A Lost area** is 5 to 8 pieces of the wild kit joined every which way, with no road (the road pieces' road is only a deer track here), and the way you came in grown over. It has 2 to 4 ways out, each with a sign at its edge, tall enough to see across the trees: a cairn, a blazed tree, a stream with willows, smoke, birds wheeling, an antlered post. At night each has a faint light. It also has 1 or 2 finds, weighted towards vantage rocks, dead travellers, abandoned camps and dens.
- **Time.** Each Lost area is a leg: eight hours on the clock and the leg's Exhaustion. You can camp in one (at its fire), and the night is a night as ever, but you're still lost in the morning.
- **The odds.** Each way out has a true chance of reaching the road, 10% to 80%, from the area's seed. Every Lost area in a row after the first adds +15% to all of them, never past 95%.
- **Reading a way.** Hold at its sign, and a hero reads it: INT (Survival), no DC. The roll gives a window that holds the true chance but isn't centred on it: exact at 25 or more, 30 points wide at 20, 60 at 15, 80 at 10, and anything (0 to 100%) at 5 or less. Each hero reads each way once, and the narrowest window anyone has had is kept, shown over the sign.
- **Finds that help.** Climbing a vantage rock while Lost reads every way out at once, at the climb's total +5. A hermit tells you the best way out, exactly.
- **Taking a way.** Anyone at a way out can take it, and everyone goes. The true chance decides: the road, at the start of the next card (which is turned over), or another Lost area.
- **On the chart** a dotted scrawl leaves the road where you got lost, a loop for each Lost area, with the wagon at its end while you're still out there. The trip's log says when you got lost and how many areas it took to get back. Lost areas aren't kept for the way home.

## Rulings (2026-12-26, Break Rank and the survival afterwards, Journey section C)

The wiki has no rules for breaking rank, scattering or a wagon being overrun: everything here is a new ruling.

- **What it is.** A last resort: the escort gives up the Caravan, its cargo and loot, to save their own lives. The wagon is left to whatever attacked it, and the people scatter.
- **When.** Only in a fight on the road, with something hostile near the wagon. Ordering Retreat twice becomes Break Rank (not the dungeon's "every man for himself"), and a tap at the wagon in a fight offers it as the only order. A confirmation comes first, with "hold together" as the safe answer.
- **Running.** Each hero rolls DEX (Agility) against the card's DC (12 for a camp raid), with advantage on a horse or riding the wagon. Everyone takes 1 Exhaustion. A hero already down is caught where they lie.
- **The caught fight.** Those who got clear are gone into the trees at once. The caught stay in the fight, and get out by reaching any edge of the area (any grown-over opening, the way in, or the way on), or when nothing hostile is left. Players play their own caught heroes; the AI runs the companions for the nearest edge. A player whose hero got clear watches one still in it. A caught companion who goes down is left for dead: missing, at 1 HP. A players' hero who goes down is dragged along by the others and comes round at 1 HP.
- **Scattering.** The players' heroes always stay together. The companions scatter in groups of 1 or 2, and are missing. The players' group goes into Lost areas without the wagon, and the streak starts one in (the first area's ways are already +15%).
- **Finding them.** In each Lost area, each missing group is there 40% of the time, +20% for each Lost area since they scattered. Found, they wait by a fire of their own under a column of smoke (the same sign as a way out's smoke, so it shows over the trees), and a hold there calls them over.
- **The wagon's fate** is rolled once, when it breaks, out of sight: d20 + Armor + a quarter of its Hold left, against the card's DC. You learn it on getting back. Salvageable: it's where you left it, half the Camp Supplies gone, each piece of Treasure riding in it gone half the time, limping at half pace until a camp mends it. Overrun: on its side, every piece of Treasure riding in it lost (what's in the heroes' own packs stays with them), the cargo scattered, a crewman and a horse dead (Mobility -1); you gather 10 Camp Supplies a hero at most, and the lost cart comes out of the pay at settling (the 50 coin cap for a lost cart).
- **Getting back.** A good way out returns you to the card where it broke, with whatever was there gone. Anyone still missing makes their own way, and is waiting at the road's end (or in town).
- **Overrun: three choices.** Walk on without a wagon (nothing rolls with you; the card ends at its far end). Walk back to the town you set out from and hire another wagon: 30 coin and 10 a hero, the clock running a day for every two cards walked, and the job still yours (outbound to a contract only). Or light a signal fire by the wreck and hold out a night at a time: something always comes for the camp at night, and each morning someone may answer, a third of the time the first morning, two thirds the second, and for certain the third. They lend you a sound wagon with 20 Camp Supplies a hero, paid for at settling (40 coin). You can give up any morning and walk on.
- **On the chart** a red cross marks where the Caravan broke, the Lost scrawl leaves from there, and the log says when it broke, who was found, and what became of the wagon. With no wagon, the chart shows you on foot.
- **Left for later (Break Rank):** the crew's own survival (they're counted, not followed), breaking rank in a dungeon, and companions finding their own way being anything more than waiting at the road's end.

## Rulings (2026-12-26, footpaths and side roads, Journey phase d)

- **Footpaths** are the side ground off a card's road, each with a find. Their tracks are trodden mud, a short post stands on the road where each leaves it, and the wagon waits on the road while you go.
- **Side roads.** On a road with side paths (the Wolfswood), every card's road forks in its last third, past the card's own place, at a fork piece. A side road of one or two road pieces leads off it to a fingerpost, whose arms name the two side cards on offer (the wiki's "draw two and show both"). When no side path can be taken (the road's last card), the side road is grown over.
- **Turning the wagon.** An order at the wagon: "Take the side road", or "Keep to the road" to turn back. It only turns before it has passed the fork's middle. Nothing is decided until the fingerpost.
- **At the fingerpost**, with the wagon there: choose a side card, and it works as the wiki's side path: the next card is set aside for good, the chosen card is next, and a face-down biome card follows it. At Twilight or Night someone has to find the way, as with any card. Or go back to the road.
- **On a card with a fork**, the chart's "Take a side path" at the card's end goes: the side road is the way. Before the day's first card (no card to fork from), the morning menu keeps it.
- **The way home.** A side path taken is remembered. Walking home, at the fork of the card before it, the fingerpost also offers the old road through the card you went round: one leg instead of the side path's two.
- **On the chart**, a side path taken shows the card it went round, greyed, below the route, with the old road dashed to it.

## Rulings (2026-12-26, encounters off the road, Journey phase d)

- **Encounters** are about three in ten of the finds off the road, dealt from the card's seed like any find, so the same ones are there both ways. Beaten, they stay beaten; a fight there counts towards the day's road Experience.
- **Prowlers.** One wolf (forest) or giant rat (field) at a half-eaten mule by an overturned cart, two at night. They keep to their kill until they see a hero, then come; wolves scatter once half are down. Afterwards the cart's load has coin and a low Treasure.
- **Wayfarers.** Pilgrims, a pedlar or a family under a banner, by Day or Twilight only (at night they won't answer). Hailed, their mood is d6 plus the Profile. Friendly: they say what the next card is and sell Camp Supplies; Lost, they read one way out with +5. Wary: nothing. Shady or hostile: they were bandits' scouts, and two bandits attack.
- **Bandit camps.** Two or three bandits at a lookout platform. If they see you first they attack; hail them first and it's a parley. Beaten, their camp has coin and a Treasure. Let past, robbing them is still a choice, and the fight with it.
- **Grave mounds**, in open country only: PER (Awareness) against 13 finds coin and an Heirloom. Dug at night, two to five skeletons get up out of it.
- **On the road.** One card in four has someone on the road ahead of the wagon: prowlers or wayfarers (beasts only at night). Beasts on the road stop the wagon.
- **Lost areas** have prowlers, wayfarers and bandit camps among their finds, never mounds.

## Rulings (2026-12-26, the Grasslands and the Road Cards, Journey phase e, batch 1)

- **Dealt decks.** A road's deck is dealt from the trip's seed: a third Road Cards, the rest its biome's (the River Road and the road between the towns cross the Grasslands, the Wolfswood the Forest), no card twice. The lengths stay 3 for the River Road and 4 for the Wolfswood. The Collectors are still added only for a debt. The Crossroads Shrine is a Road Card, as on the wiki. A Road Card's place looks like the country it's in.
- **Side paths everywhere.** The two side cards on offer are the biome's cards that aren't in the deck, so every road has side paths and a side road at each card's fork.
- **Burned Farmsteads** (Hazard 2). Pass by, or search: PER (Awareness) finds 30 Camp Supplies and an Heirloom. Searching raises the Profile by 1 either way.
- **Swollen Ford** (Hazard 4). Wait (Stuck), or ford it: Mobility. Failing costs Damage 1, two pieces of the load (Treasure riding in the wagon first, then 10 Camp Supplies a piece), and Stuck.
- **Battlefield** (Wonder 4). PER (Awareness) finds an Heirloom and Coins, and a Memento Mori on 20 or more. Searched at night, 1d4+1 skeletons get up to defend it, and the wagon waits until they're down.
- **Market Town** (Wayfarer 1). A market on the card, not a town to walk: Camp Supplies (50 for 20 coin), torches and lamp oil (5), a hand for the wagon (10), and Treasure sold at market prices. Resting at its fire is a night's camp that nothing finds, but the Profile rises by 1 instead of dropping.
- **Bandit Ambush** (Threat 3). They roll their mood first (d6 + Profile). Friendly, they let you by; wary, they take 50 coin or 30 Camp Supplies to let you pass; worse, it's 4 bandits: fight, defend (failing loses one of the crew and two pieces of the load) or run.
- **Bloom Seep** (Hazard 5). Go round: Stuck, Profile +1. Rush through: Mobility; failing, each hero makes a CON save against 15 or is Blighted (a fifth of their health held back until camp), and one of the crew is lost. Banish it: any hero, WIS (Arcana) against 15, a leg's work; done, the Profile drops by 2; failed, the leg is gone and the seep is still there.
- **Gatestorm** (Hazard 6). Shelter: Stuck. Race it: Mobility; failing, everyone takes 2d10 Shock (never to death) and the Caravan takes Damage 2. Chase it: as racing, then a d6, and on 5 or 6 it leaves a Treasure behind.
- **Toll Bridge** (Wayfarer 2). 10 coin for the wagon, or ford below: Mobility; failing, Stuck and 20 Camp Supplies lost.
- **The Grove's Leyline**: anyone with Primordial spells gets all their mana back on resting there.

## Rulings (2026-12-26, the cards with new monsters, Journey phase e, batch 2)

- **Where it all is.** Harrow's Ford and the River Road are in the Riverbanks, Grasslands with a river south-west of the Wolfswood, held by House Oakenhart. Thornwick is at the Wolfswood's southern edge, held by House Umber. A House Patrol wears the colours of the road's House.
- **Lion Pride** (Threat). Two lions in long grass. By day the pride is asleep: one hero can lead the wagon past, DEX (Stealth) against the card's DC; failing wakes them. Fight, Defend (failing loses a horse, Mobility -1, one of the crew and 20 Camp Supplies) or Run. Lions hunt in pairs and pounce.
- **Centaur Herd** (Wayfarer). Pay a toll of 30 Camp Supplies, or talk (d6 + Profile). Friendly or wary, they let you by. Worse, they drive you off: fight 3 centaurs, or lose the toll anyway and get Lost (only Stuck with a Guide).
- **Griffon Hunt** (Threat). Adapted, as the game has no flying: it circles high out of reach and dives, stays on the ground about 4 seconds where it can be hit, then climbs again. A quarter of its health lost in one landing breaks a wing and grounds it for good. Defend, failing: it carries off a horse, Mobility -1 for the trip.
- **House Patrol** (Road Card). Their mood is d8 + Profile. Friendly, waved through. Wary, a 25-coin toll or a search of the wagon (nothing is marked stolen yet, so the search only takes the time). Shady or hostile, an arrest: pay a 50-coin fine or fight 4 House Soldiers and 2 hounds. Fighting them gives that House a grudge, kept for the run (`Run.grudges`); what a grudge does comes later.
- **The Thing in the Wolfswood** (Forest Threat). By day it only watches: the card is passed, Profile +1. By night, a werewolf and 2 wolves. Ordinary weapons hardly bite it; silver and magic do. Defend, failing: two of the crew are taken, and one hero is bitten (CON save against 14, or Lycanthropy).
- **Lycanthropy** is a curse, not a disease: rests don't shake it off, and Tend and Lay on Hands can't cure it. The town healer can, for 100 coin, and so can a unicorn. One night in four at camp the hero changes: they get no rest that night, and the Profile rises by 1.
- **Unicorn Sighting** (Forest Wonder). Its mood is d4 + Profile (on the road the Profile stands for Tension). Friendly, it heals one hero to full and lifts every disease and curse: a curse first, then a disease, then whoever is worst hurt, but never anyone carrying Void or Umbra materials. Otherwise it goes. Strike it and it vanishes: no healing, Profile +1.

## Rulings (2026-12-27, the Estate, Quarters phase 4, batch a)

1. **The land.** One Estate a party, held by the whole party like the Holdings pool, by Harrow's Ford, Thornwick or the Silver City. Its town has a mark by the road out: ask about land there, and once it's yours, ride out to it. No road between: it's a short ride. The Estate is a place of its own to walk about: the house at the top of the lane, and a building on each plot that's been built, with its name over the door.
2. **The grant.** 3 Influence in the town (from the best known hero, spent) and 2 Holdings: a Homestead with 1d4 Retainers who came with the land. No contract pays in land yet.
3. **Sizes.** Homestead, Manor, Hall, Keep and Demesne, with the wiki's plots, most Retainers and Holdings to grow. A Demesne's 5 Influence with the ruling House is the best hero's Influence in the Estate's town, until House Influence is kept.
4. **Retainers.** A number. 1d4 with the land; more for 10 coin each at any tavern; they cost nothing to keep. Buildings are staffed in the order they were built, and one with too few hands does nothing.
5. **Officers.** Steward, Sage, Cartographer and Spy are Follower posts. A Follower on one stays on the land: they don't ride with the wagon or hold a Checkpoint, but their wages still come due each Term. Appointing and promoting are Estate Management. (Adapted: a promotion costs no coin, as the Term is the training; it still counts against the levels you can lead.) A retired hero can hold one too, at their own level (Legacy, batch a). The Sage's and the Spy's work came with batch b.
6. **The Cartographer.** Before a road, shows the top cards of its deck, one for each of their levels, and puts the one you choose first. (Adapted: you choose the first, not the whole order.)
7. **Time.** The Estate runs every 5 days of the calendar, wherever the party is, and catches up when you're next there; what happened is told as "While you were away".
8. **Income.** (tier + the Steward's level) x 10 coin a Term, and 10 more with a Market Hall, into the Estate's Treasury. The House takes a quarter, an eighth with a Steward of level 3 or more. No Steward, no rent. Take the Treasury from the Steward at the house.
9. **Buildings** (each one plot, its Holdings, and an Estate Management Term):
   - Granary: 100 Camp Supplies put by each month, loaded onto the wagon at its door, and in spring and autumn 1d4 Retainers.
   - Herb Garden: one a Term, taken at its door as a Minor Healing Potion or a Good Flora.
   - Watchtower and Barracks: Estate Defense +2 each (Defense matters from batch b). Soldiers already stay with you between delves.
   - Vault: Treasure from the wagon kept there between contracts, loaded back when you want it.
   - Stables & Yard: your own wainwright and wagon yard at home. (Horses resting at home need no Camp Supplies: nothing to do yet, as horses ride with you.)
   - Training Yard and Library: train at home; the Library also gives Research.
   - Forge: Crafting at home, and your callings' gear 10% cheaper at every outfitter.
   - Abbey: Devotion and Recovery at home, Recovery with a free Caretaker, and in summer and winter 1d4 Retainers.
   - Bank: a clock of 8 Terms that pays 100 coin to the Treasury and starts again.
   - Market Hall: +10 coin a Term of rent.
   - Atlas Guild: the Packmaster, the Cartographer and the wagon's Guide count 2 levels higher (and the Outrider, whose work has no level yet).
   - Prize Fighting at home waits: a bout needs a ring.
10. **Seasons.** Three months each, the year starting in spring (Estrao is the world's March). The Granary and Abbey give in their seasons' months. (Adapted: a season's turn comes every month, as a campaign covers months, not years.)
11. **Estate Management** is a Lifestyle only at home: one action for each hero who takes it (grow, build, appoint or promote an Officer), and every clock runs a segment more. Peaceful Rest at home is free; Work and the town's Lifestyles aren't there.
12. **Saving.** The Estate is kept with the run and in the online snapshot.

## Rulings (2026-12-27, the Estate, Quarters phase 4, batch b)

1. **Clocks.** Each running project fills a segment every Term, and one more for every hero on Estate Management that Term; so does the Bank. Several projects can run at once, one of each kind. Starting one is an Estate Management action, and its price is paid then.
2. **Retainers on projects.** Clear New Land uses its 5 Retainers up: they settle the new plot. The Orchard keeps 3 busy until it's grown, then gives them back. Busy Retainers don't staff buildings.
3. **Projects:**
   - Clear New Land (8 Terms, 5 Retainers): one more plot.
   - Commission a Map (4, a Cartographer): pick a contract's road; advantage against getting Lost on it from then on.
   - Build a Shrine (6, 1 Holding): name one of the old gods the months are named for. Devotion is open at home, and a hero who takes it there carries the god's favour into the next dungeon: their first failed test from then on is rolled again. (Adapted: the game has no Omen-free d6.)
   - Host a Feast (2, 100 coin): Influence +2 each in the Estate's town.
   - Host a Tournament (4, the Training Yard, 200 coin): Limelight of the Estate's tier + 2 each.
   - Plant an Orchard (12, 3 Retainers for a while): a High quality Flora every month after, kept in the Vault's store.
   - Send a Spy Abroad (6, a Spy): a great secret about a House or Faction of the Estate's town. It's worth three ordinary ones in the Noble Quarter or to the fence, or it ends a rival's claim.
   - Raise the Walls (10, 2 Holdings): Estate Defense +4.
4. **Building upgrades.** Up to twice a building, a Holding and an Estate Management Term each, and one fixed upgrade each (Adapted: not the holder's choice): the Granary 1 more Retainer and 50 more Camp Supplies, the Abbey 1 more Retainer, the Bank's clock 2 Terms shorter, the Market Hall 10 more rent (Adapted: +50 would swamp the rent), the Herb Garden 1 more a Term, the Watchtower and the Barracks Defense +1. The rest have none.
5. **Season Events.** A d8 at each month's turn (Adapted, as before: a season every month). The Estate catches up in calendar order, so a month's event lands on that month's rent.
   - 1, Raid: d20 + Estate Defense against 15. On a failure, 1d4 Retainers and half the Treasury, unless there's a Vault. (A Raid while you're home is fought on the land: see the Estate grid.)
   - 2, Blight: no rent that month, and nothing from the Granary, unless the Sage turns it aside.
   - 3, the Tax Collector: 50 coin x the tier, or 2 Influence, waiting at the Steward. Unpaid at the next month's turn, the House takes it from the Treasury and keeps what's still owed out of the rent. (Adapted: not a debt like an Advance, which would set Collectors on the roads.)
   - 4, Restless Spirits: one working building shuts until someone goes down after them (see the Estate grid), unless the Sage turns it aside.
   - 5, Refugees: 1d6, taken in or turned away at the Steward; with nobody home by the next month's turn, the Steward takes in as many as the land holds.
   - 6, a Rival: unless the Spy finds leverage, the rent is halved until it's settled: 3 Influence, a great secret, or a duel with the lord's champion in the lane below the house (who yields at half their health, as in the Arena). (Adapted: the wiki gives no cost for leaving it.)
   - 7, Good Harvest: double rent that month.
   - 8, Festival: 1d4 Retainers, and Limelight +1 each when you're next home.
6. **The Sage and the Spy.** A d6 equal to or under their level: the Sage turns aside Blight and Restless Spirits, the Spy a Rival, and at each season's turn (every 3 months) the Spy sends an ordinary secret, to use in the Estate's town.
7. **Legacy Points** for growing the Estate came with Legacy: 1, to the hero whose Term did it. Projects earn none.

## Rulings (2026-12-27, Legacy, Quarters phase 5, batch a)

1. **The household.** What the party keeps between runs is saved beside the heroes: the Estate, unspent Holdings and the ledger of who put them in, the party's own wagon, its Followers (not Soldiers), and the Lines. Every run from a town starts with it and saves it back at the end. Coin still starts again from the heroes' starting gold. Online, it's the host's household; a guest's heroes earn no Legacy yet. The endless dungeon and runs sent straight out don't touch it. (Adapted: time stands still at home between runs. Each run's calendar starts again, and the Estate's clocks with it.)
2. **The Line.** Each hero's first Legacy Points begin their Line, named for their family (the last word of their name): "the Holt line". At the inn or the Estate's house it can be called House Holt, Clan Holt or the Holt kin instead. LP belong to the Line, and heroes of the same family name share one.
3. **Earning LP.** Banishing a dungeon 1 (2 for a d10 dungeon or deeper; every contract is a d4 for now), and seeing the contract through 1, both at the report to the client, to everyone there with a Line. Growing the Estate 1, to the hero whose Term did it. Reaching level 5 (the top for now) 1, once. Officer (Standing 4) of a Faction 2, once a Faction. Leaving a Mark waits.
4. **Spending LP** at "Your Line", any time in town (it isn't a Term): a choice on the Term menu at the inn or at home, and at the Estate's Steward. (Adapted: no mark of its own; the inn's front is crowded.)
5. **Scions.** Name a Follower as a hero's Scion from the Follower's own menu: one a hero, Voidkissed. A Scion can be raised no higher than a level under their hero (so a level 1 hero's Scion stays at 0), or a retired mentor's level. They're raised with 1 LP a level, with coin as any Follower, or with the new Mentorship Lifestyle at home (a Barracks or a Library there): 100 of the hero's own Experience a level, one level a Term, and never below what the hero's level needs. A Scion still counts against the levels you lead.
6. **Succession.** When a hero falls for good or retires, their Scion becomes their heir: offered first on the hero list, as "Take up X's place". The heir is made in the creator, already named, in the Line, with the Experience for the Scion's level (at least 1) and the first training to it free. (Adapted: the creator only builds level 1.) With no Scion, the Line and its LP wait for the next hero of that family name.
7. **Inheritance.** The heir gets half the fallen hero's Influence in each town (rounded down) and their share of the Holdings in the ledger. Wealth doesn't carry. Heirlooms come with batch b.
8. **Falling for good** is as before: the dead can be raised during the run, and when the run ends they're gone and their heir takes up their place.
9. **Retiring** is chosen at "Your Line", any time in town, and happens when the run ends. (Adapted: so the party doesn't change shape mid-run.) The hero leaves the playable list and stays home: no wages, no room taken among the levels you lead, and they can be made an Officer of the Estate at their own level. While one is home, any Scion can be raised to the best retired hero's level.
10. **An Amber Elf's Inheritance** is one Holding once, the first run they're in the household's, not every run.
11. **Heirlooms, Family Talents and Sworn Houses** came with batch b.

## Rulings (2026-12-27, Legacy, Quarters phase 5, batch b)

1. **Heirlooms.** 2 LP at "Your Line" makes a weapon, armour or shield a hero carries an Heirloom of their Line: "the Holt Arming Sword". At most 3 a Line.
2. **Growing.** A new Heirloom is no stronger. Each time it passes to an heir it grows a step, as far as +3: a weapon's blows +1 damage, armour +1 AR, a shield +1 Defense, the same steps as Masterwork, and it stacks with Masterwork. (Adapted: always +1, never a new quality, as there's no GM to choose.)
3. **Passing down.** When a hero falls for good or retires, every Heirloom they carried goes to their heir a step stronger, into the heir's pack on their first run. With no Scion, the Heirlooms go home and wait for the next hero of the Line, who brings them along without a step, as there was no heir.
4. **It always comes home.** An Heirloom can't be sold, and one on a hero who falls in a dungeon comes home with the rest of the party.
5. **Family Talents.** 3 LP at "Your Line" makes any Talent a Family Talent: every hero of the Line can take it at their usual Talent picks (the Improvement and so on), whatever their class and without its requirements. It shows as "Family" on the list. One a Line for every 10 LP it has earned.
6. **Who's of the Line.** A hero belongs to a Line when they earn its first LP, are its heir, or are made with its family name: a hero whose last name is an existing Line's joins it on their first run, and can take its Family Talents at once.
7. **Every town has its Great House:** Harrow's Ford is Oakenhart's, Thornwick is Umber's, and the Silver City Carmesi's, as the roads already showed.
8. **A Sworn House.** A Line with 15 LP earned, an Estate of Hall size or bigger, and a hero of the Line with 5 Influence in a town a Great House rules can swear to that House for 5 LP, at the Estate's Steward. (Adapted: Influence is kept by town, so a town of the House stands for the House.) One House a Line.
9. **What it gives.** Each hero of the Line gains 1 Influence the first time they come to each town of their House. They count as nobility there: Patronage in those towns costs 1 less Limelight. (Adapted: what nobility means for the House's checkpoints on the road waits for House standing on the Journey.)
10. **Still waiting:** Leaving a Mark (it needs a GM and the shared calendar), half the fallen hero's Wealth (coin starts again every run), a Scion's Loyalty as goodwill, and the 30 days and six Terms to raise the dead (the run's end is the cut-off).

## Stages

1. **Characters.** Rules import, sheets, creation screen, party of four. *Done, with the gaps below.*
2. **Combat on SM&GS numbers.** Monster stats, shrines, Omen, falling and carrying, Exhaustion, Dread, light, patrols, bandits: *done*, see [DESIGN.md](DESIGN.md). The level 1 class features that act in a fight are in too. Left at level 1: Oath, Domain and Fighter Calling, Fighter Feats, Wilderness Explorer, and choosing spells.
3. **The Harrow Barrow.** Eight rooms, damage types, six new denizens, Omen moves and the duel with the king: *built and playtested*. See [DESIGN.md](DESIGN.md).
4. **Nemesis.** A shrine ritual pours Tension into one hunter that stalks the party between nodes: *all five shapes are in*. See [DESIGN.md](DESIGN.md).
5. **Treasure and Factions.** Ten types and five qualities replace relics, Factions buy them at the end of a run, and heroes carry them in backpack grids sized by STR: *in*. See [DESIGN.md](DESIGN.md).
6. **Journey.** Deck, Caravan and a 3D area per landmark: *the barrow's River Road is in*, there and back. See [DESIGN.md](DESIGN.md).
7. **Town and Quarters.** Walkable: contracts, Factions, supplies (torches and lanterns among them), crew, and a healer who raises the dead: *Harrow's Ford is in*, for the first visit. See [DESIGN.md](DESIGN.md).
8. **Fernhollow.** Thornwick, the Wolfswood (four cards, three side paths, Threat cards) and the root cellar with Wenna and the seed chest: *built and playtested*. See [DESIGN.md](DESIGN.md).
9. **Co-op.** *Split screen is in*, for up to four on one PC: a seat per controller or the keyboard, a pane each, everyone choosing their own hero, joining or leaving mid-run from the pause menu, the AI covering for a controller that drops out, and watching another hero once yours is gone. *Online play is in*: by IP address, the host running the game and guests mirroring every place, dungeons, road and towns, with each guest choosing their hero, speaking in parleys and packing their backpack on their own screen, and watching the host's menus and chart. Next: playing it on two real machines. See [DESIGN.md](DESIGN.md).
10. **Levelling and gear.** Heroes carry over and die for good, Experience capped per node, training at the inn up to level 5, a dice tray for rolls outside combat, every class catalogue at the outfitter, worn gear setting a hero's defence and blows, the shield guard, and gear sold back at the market: *in, tested headless, not yet played by a person*. See [DESIGN.md](DESIGN.md).
11. **A name in town.** Limelight and Influence per hero and town, ill repute, prices and the stall's offers that follow your name, favours, and shut doors: *in, tested headless*. Then dice in the back room, theft and the watch: *in, tested headless*.
12. **Class features, one class at a time.** *The Fighter is in*: Calling, Last Stand, Feats, Superiority Die, Battle Stamina, Action Surge and Multi-Attack, replacing the Warrior's old powers. *The Paladin is in*: mana, Refocus, Divine Smite, Divine spells, Fighting Style, the Aura of Protection and the Oath of the Avenger. *The Cleric is in*: prepared spells, Channel Divinity (Destroy the Profane, Warmth of Home), Sacred Strike, the Hearth Domain, and a short rest at every node secured. *The Rogue is in*: Sneak Attack, Specialist, Cunning Action, Exploits and Exploit Dice, Uncanny Dodge, Evasion, Rogue's Cant, the kit's buttons and the Thief. *The Ranger is in*: Favoured Quarry, Wilderness Explorer, Fighting Style, Primordial spells, Primeval Awareness, Multi-Attack and the Monster Slayer. *The Wizard is in*: colours, a spellbook and prepared Arcane spells, the Light Crossbow, Arcane Recovery, Scholar, Source Adept and the Evoker. Next: subclasses and Talents.
13. **Subclasses and Talents, one class at a time.** *The Fighter's are in*: Warmonger, Champion, Guardian, Exalted and Kensei. *The Paladin's are in*: the Avenger, Glory, the Aegis, Virtue and the Blade. *The Cleric's are in*: the Hearth, Life, War, Solar and the Forge. *The Rogue's are in*: the Thief, Assassin, Scout, Chirurgeon and Saboteur. *The Ranger's are in*: the Monster Slayer, Hunter, Stargazer, Witch Hunter and Bounty Hunter. *The Wizard's are in*: the Evoker, Abjurer and Bladesinger. *Talents are in*: 43, chosen at the level 4 Improvement. *Buttons at a rest are in,* and swapping a Talent at a rest.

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

In the dungeon so far: Goblin Raider, Goblin Boss, Hobgoblin and its Warlord, Bandit, Bandit Captain, Orc, Orc Warchief. In the Harrow Barrow: Giant Rat, Skeleton, Skeleton Archer, Zombie, Ghoul, Bloom Ooze and Wight. A kind's wiki Elite section is its `upgrade`, for any of them met at high enough Tension. **To add another**, give it an entry in `Enemies.DATA`.

## Rulings (2026-12-26, Faction Standing and the Temple, Quarters phase 1)

- **Standing is each hero's own**, 0 (Stranger) to 4 (Officer), and counts in any town with the Faction's hall. Dealing with a hall, the party goes by the best Standing among those present.
- **Starting Standing.** The Faction a hero "has worked for" at creation makes them its Associate. Arriving in a town where a hero has no Standing with any Faction present, word travels ahead: they become an Associate of one there, the one sharing their colours if there is one.
- **What it gives.** An Associate is offered contracts (every town's contract is still offered to anyone). An Agent sells its reduced type at the Base Price. Trusted: free Peaceful Rest in its halls, and its contracts open with two terms. Officer: it buys even what it rejects at the Reduced Price, and once a visit backs you as the town would for 5 Influence.
- **Faction Work** needs a Guildhall; a town's Faction halls stand in for one, so it can be taken in both towns. Each Faction's work wants one of two skills (a ruling for every Faction), and the hero uses the better. Half the result in coin. Each Promotion won in it is a Bonus Yield: the test again, keeping the best.
- **Promotion** is as written: 1d4 against 5, +5 for each Promotion already won in that Faction's work, +1 for every 5 the result beat 10 and +1 for sharing its colour. Each raises Standing by 1. Past the first it's very hard, so contracts carry most of the climb: the client Faction's job done raises everyone's Standing with it by 1, and a job failed or given up lowers it by 1.
- **The Temple** is Harrow's Ford's third District, over the Medium town's two: the healer's house with the spire is its hospice. It's a plain local shrine with no named god yet, so Devotion has no Promotion.
- **Devotion** costs a 10-coin donation. ATT (Divinity): from 10 the hero goes into the next dungeon blessed and the first 2 Dread there passes them by (4 from 20), the Bloom's call included. The blessing ends when that dungeon is left. From 15 the priests lift a curse (Lycanthropy); there are no Banes in the game yet.
- **Recovery at a Temple** has a free Caretaker: a priest's INT (Medicine) of d20+4, a d4 more for every 5. The hospice sells a healing draught for 10 coin, and cures diseases and curses as the healer did.
- **The Influence menu** lives where each favour is used, not on one screen: a rumour and an easier haggle (as before); at the Term, a free Peaceful Rest (1) or a Lifestyle whose District the town hasn't got (2, for Carousing, Trade or Devotion); at the steward's table, one more term (2) or the town's backing (5); at the hall, an audience with its master (3), which is a Promotion roll at +2, once a visit; at the tavern, a Follower who comes to you (3); and a crime made to go away (5). The town's backing is 2 Soldiers for the wagon and 50 Camp Supplies.

## Rulings (2026-12-26, the Silver City, Quarters phase 2, batch a)

- **The Silver City** is House Carmesi's seat, near the middle of the Goathorns: a City (six Districts, six Factions, Influence up to 20, Limelight draining 4). Red stone walls, Carmesi's banner (red, a gold chevron, the silver eagle) on the gates, the manor and the Arena, and a silver statue of Edric Carmesi in the plaza.
- **Districts:** Market, Tavern Row, Arena, Library, Noble Quarter and Undercity. No Barracks: the Library trains, and training stays at every inn too.
- **Factions:** the Quarrymasters' Compact, the Red Vigil, the Vendetta, the Scarlet Salon, the Counting House and the Honest Scriveners.
- **Its job, the Deep Workings:** Forewoman Idra Stane of the Quarrymasters pays 150 to clear the Bloom out of the silver mine above the city. Its road is the Mountain road (batch b) and the mine is its own chart of galleries with the Breach at the bottom (batch c). Roads from Harrow's Ford and Thornwick reach the city by carter for now.
- **Prize Fighting** (Arena) is fought for real. Chosen for a Term, it costs 5 coin; when the Term is spent each fighter steps into the ring in turn against a pit fighter, one on one, before the Term's summary. He yields at half his health: a purse of 10 coin a level and Limelight +1, and a Promotion roll (1d4, +1 if they won with more than half their health), each Promotion adding 2 coin a level to the purse. Beaten or walking out of the ring, the hero is helped up and takes an Injury. Where there's no ring to fight in, the wiki's roll stands in: STR (Athletics) or DEX (Agility), 15 a win, under 10 a loss, between a draw.
- **Patronage** (Noble Quarter) is the wiki's roll for now: 3 of the hero's own Limelight, CHA (Poise): 15 for 2 Influence, 20 for 3, under 10 an offence and Influence -1. The dinner as a parley comes later.
- **Smuggling** (Undercity): as Trade with DEX (Sleight of Hand) or CHA (Performance), the better; 20 triples the load; under 5 caught, the load lost and Influence -2 (no watch, no choice to buy it off yet).
- **Skulduggery** (Undercity): DEX (Stealth) or PER (Insight). From 15 a secret about a Faction in town or the House; from 20 Influence +1 too; under 10, noticed: Influence -1. A secret is let slip in the Noble Quarter for 2 Influence, or sold to the fence for 10 coin a size step (40 in a City), in its own town.
- **Research** (Library): 10 coin, INT (Knowledge). For every 5 over 10: a rumour about the job the party hasn't heard, and once they've heard them all, the least of the Enigmas and Vestiges carried studied up a quality (never past High). Asking about monsters, Houses and items, and learning written rituals, come later.
- **The fence** in the Undercity buys any Treasure at the Reduced Price, even what every hall refuses. It still waits for the client's claim to be settled.
- A City takes ventures and loads up to 200.

## Rulings (2026-12-26, the Mountain road, Quarters phase 2, batch b)

- **The Mountain road.** The road out to the Deep Workings, and any road between the towns with the Silver City at one end ("the climb", 4 cards), cross the Goathorns: red rock, crags, boulders and the odd pine. House Carmesi holds them, so its colours are on a House Patrol up there. Only the Road Cards with a mountain place turn up (Fellow Travellers, Rutted Road, Bandit Ambush, House Patrol); the river and the shrine stay in the lowlands. Horses can't graze. Orcs raid a mountain camp.
- **Loose Scree** (Hazard 5): creep under (Stuck), or rush past (Mobility). Failing: each hero DEX (Acrobatics) DC 15 or 3d10 Crush, the Caravan Damage 2 and a crewman. Road harm hurts but never kills (it leaves a hero at 1).
- **The Narrow Pass** (Hazard 4): the long way (Stuck), or the ledge (Mobility, advantage with Climbing Gear). Failing: 2 pieces of the load and a horse (Mobility -1), and Stuck anyway. **Climbing Gear** is new: 25 coin at an outfitter, once a run, and every wagon after carries it.
- **Razorhail** (Hazard 6): wait (Stuck), or cross (Mobility). Failing: each hero 2d8 Slash and Bleeding (6 seconds of it, on the road), the Caravan Damage 1.
- **Ogre Raiders** (Threat 4): its mood first (d6 + Profile): friendly it lets you by, wary it takes 40 Camp Supplies to go. Then fight, defend (failing: 40 Camp Supplies gone, no crew), or run. At Profile 8 or more it's a troll. Ogres and giants throw rocks at anyone further off than 7 m and club anyone nearer.
- **Giant's Toll** (Wayfarer 6): 100 coin or a Luxury, or its mood (d8 + Profile). Only hostile throws rocks: fight, or defend (failing: Damage 3). No running past a giant on its own pass.
- **Wyvern's Ledge** (Threat 6): a wyvern that circles and dives like the griffon. Defend failing: a crewman carried off. At twilight it's out hunting: one hero leads the wagon past with DEX (Stealth); failing, it's back and you fight.
- **Mountain Hermitage** (Wonder 2): the night's camp, free (no Camp Supplies), safe, and the Profile 2 lower, past the Caravan's floor. In the morning anyone can retrain a Talent with the monks, even one who swapped that night.
- **Pegasus Aerie** (Wonder 5): one hero tries WIS (Ancient Customs) at disadvantage against 15, Stuck either way. Won, the pegasus is their mount in place of any horse (it's white, faster, never panics; no stable sells one). Failing: a kick, 2d8 Crush, and the herd is gone.

## Rulings (2026-12-26, the Deep Workings, Quarters phase 2, batch c)

- **The chart.** The Workings are their own chart: the Pithead (the wagon), five or six mine galleries going down in layers with names the miners gave them (Number Three Shaft, the Silver Drift...), the miners' old camp among the deeper ones, and the Breach at the bottom. Clearing a gallery goes back to the chart; only cutting the flower at the Breach ends the job.
- **Who's down there.** The night shift, taken by the Bloom (Zombies with picks), Ghouls, giant spiders and Bloom oozes. The deepest galleries woke an Earth Elemental, which leads the last room. At the Breach the foreman stands guard over the black flower with what's left of his shift. None of them talk.
- **Lamplight.** The Bloom-taken won't step into the bright ring round a lit lantern (4.5 m) or a held torch (7 m) for a few seconds, unless they're hurt or already swinging. Most of the mine's lamps are out.
- **Silver.** A silversmith at the Silver City's outfitter silvers one hero's weapons for 30 coin. Their weapon blows do half again to the Workings' Bloom-taken.
- **Trapped miners.** One to three of the night shift are alive behind rubble in a gallery, tapping. Digging them out takes a while (less with STR (Athletics) Trained) and can't be done mid-fight. They know the way up and go on their own; at the report Idra Stane pays 20 for each, and the Quarrymasters' Standing goes up 1. (Adapted: they don't walk with you.)
- **Set pieces.** Silver veins to hack out for silver ore (Stones), which takes a while and rings down the galleries (noise, Tension +3). Ore carts on rails: shove one and it runs down whoever's on the line (Crush, knocked down). The lift cage at a shaft head drops whoever's in it to the sump below, once and loudly; a ladder climbs back. Rotten pit props: a heavy blow beside them, or a big noise, brings the roof down on whoever's under (36 Crush, knocked down).
- **The Breach.** Two rooms: the last drift, and the cave with the flower. Cut it and every Bloom-taken thing lies down; then climb back up to the pithead.

## Rulings (2026-12-27, Holdings, Quarters phase 3)

1. **One pool.** Holdings belong to the party, with a ledger of which hero paid for each (for Legacy later).
2. **The moneychanger** stands in every Market (Harrow's Ford, Thornwick, the Silver City): a Holding costs 250 coin, and an unspent one sells back for 125. No haggling.
3. **Your own wagon** costs 1 Holding at any town's wagon yard, beside the outfitter: Armor 5, Mobility 5, Profile never below 1, Frame 3, two horses. It goes from job to job, and clients stop lending theirs. Its damage stays until mended, by the Wainwright on the road or at the Workshops for 5 coin a point, and nothing comes off the pay for it. Wrecked and left on the road, it's gone.
4. **Crew.** The client still sends 3 crew to work it either way. (Adapted: the book has the owners find their own.)
5. **Cargo.** 20 slots; each piece of Treasure or gear is one, and Camp Supplies don't count. The lent cart has the same 20. What doesn't fit stays in the packs.
6. **Upgrades** are fitted only at Thornwick's Workshops, by the wainwright. Each takes Frame (the wagon has 3), costs a Holding, and a few need crew to work: past the first 3 crew, spare hands go to the stations in the order they were fitted, and an unmanned station does nothing.
   - Profile: Carriage Lamps (+5 Profile, advantage on PER to spot what comes at the camp), Ornate Torch (+3; night counts as twilight), Pennant of Renown (+4; each hero gains 1d6 Limelight when a road ends), Obfuscating Tarps (the camp is 10 harder to find), Signal Flares (fire on their own when the party gets Lost: +10 Profile and no getting Lost for 3 cards), Camouflage Canvas (-5 Profile in its own country), False Flag Set (-3 Profile for the first and last 2 cards of a road).
   - Armor: Iron Banded Wheels (+2 Armor, -1 Mobility), Reinforced Axles (+1 Armor; a failed test never leaves the wagon Stuck, though waiting by choice still does), Spiked Ram (+3 to beat off an attack), Steel Plating (+1), Crow's Nest (the Warden counts 2 levels higher; raised twice more for 2 each, needs 1 crew), Mounted Ballistae (+3 Armor, +2 Profile, 2 crew).
   - Mobility: Suspension (+1), Enchanted Sail (+2 Mobility in open country, 1 crew), Double Hitch (+4 Mobility, +2 Profile).
   - Cargo: trunks and strongboxes (+2 to +7 slots; the smuggler's trunk is hidden, which only matters once searches come in).
   - Comfort: Restoration Cabinet (+3 slots, and Treasure carried in it sells for a tenth more; 1 crew), Medical Supplies (a short rest on the road heals with the best dice), Stew Pot (2 fewer hands needed at camp; 1 crew), Tea Service (once a card, a hostile Wayfarer's mood is rolled again), Waffle Iron (breakfast; only words for now).
7. **Climbing Gear** stays a 25-coin kit for the lent cart; an owned wagon can have it fitted for good at the Workshops.
8. **One wagon** a party. No convoys yet.
9. **The Warhorse** now costs 1 Holding instead of 200 coin. The Workshop Wagon waits.
10. **An Amber Elf's Inheritance** is one Holding at the start.
11. **Unpaid Advances.** After two Terms with an Advance unpaid, the lender repossesses: an unspent Holding first, then the newest upgrade (a Crow's Nest step before the nest itself), then the wagon. Each one taken pays 250 toward the debt.
12. **Marks.** The moneychanger, wagon yard and wainwright stand a few steps from the Market, outfitter and Workshops marks. (Adapted: placed in code rather than drawn into the town tiles.) The wagon on the road shows its upgrades as plain shapes for now.

## Rulings (2026-12-27, the contract board, Phase 2, batch a)

1. A contract board by the inn in every town, three Banish jobs on it. A job done or failed comes down and a new one goes up; each Term in town, the oldest goes and a new one comes.
2. The rank die follows the party's average level (d4 at levels 1 and 2, up to d12 from 9): one job below the party's die, one at it, one above. Pay and Limelight from the wiki's Quest Contracts table; the deadline is the town's usual (the trip there and back and a day a rank step, doubled) and never over 30 days.
3. The client is one of the town's Factions most often, else the town itself, else its Great House, with a name and pronouns of their own. Each opens with one term of their choosing (Supplies, Advance, Time or Salvage) instead of always Supplies.
4. Four terms only the board's jobs offer: Fame (the Limelight bonus doubles), Standing (a Faction client only: one more Standing each), Influence (2 Influence here each, for 100 less pay) and Good Word (a town or House client only: each hero rises one with the town Faction they stand lowest with).
5. Each town's region sets the dungeon's look and people: crypts along the river below Harrow's Ford, ruins in the Wolfswood beyond Thornwick, old workings in the Goathorns above the Silver City. The die sets its size (as many places as the die, the heart last), its Tension, its threat and its camps.
6. The road there is two Journey cards a day of travel the job names: 2 for a d4 or d6, 4 for a d8 or d10, 6 for a d12.
7. New tiles for the crypts and the ruins, laid out after classic hand-drawn dungeon geomorphs (statue halls, tomb rows, an ossuary pit, a shroud chapel, a tower's spiral drum, a trapdoor cellar), built in our own style. Only the layout ideas were borrowed.
- **Builds:** one board job at a time, and only with the town's own job not in hand (or settled): the town's job waits, as it was, until the board's is paid or failed. The board's client is reported to at the board. A Nemesis on the bigger dice comes later (batch c), as do Hunt, Retrieve and Survey (batch b). Starting a run from the title's "Work from the board" picks a town and opens its board.

## Rulings (2026-12-27, Hunt, Retrieve and Survey, Phase 2, batch b)

1. Every board keeps one Banish; its other two jobs are any of Hunt, Retrieve and Survey. A job put up later is a Banish about two times in five.
2. Pay, Limelight, deadlines and terms are the same for every kind: only the die matters.
3. Escort and Deliver wait for the road work in Phase 5.
4. Every job dungeon keeps its heart. On a Hunt, Retrieve or Survey, cutting it is the party's choice: no more pay, but the Banish Legacy Points and one more Limelight.
5. The job's place is marked on the chart from the start: two-thirds of the way down for a Hunt or a Retrieve, never the heart.
6. A Hunt's quarry is a named one of the region's worst, harder than its kind and harder with the die, with a few of the place's own about it. The werewolf and the earth elemental are quarries only from d8. It stays in its lair.
7. Its trophy lies where it falls, and taken it's the job item.
8. A Retrieve is a thing half the time and a person the rest. Cut loose, the person walks with the party as an unarmed Follower; downed, they can be carried; left lying, they stay where they fell to be found again; dead, the job can't be done.
9. A Survey wants one mark a step of the die (d4 one, d12 five), at least one of them at the depth the client named (the layer above the heart). A mark is a cairn at a place's far end: six seconds (three and a half Trained in INT (Survival)), loud, and 2 Tension.
10. The job item rides home with the party: no backpack slot, never sold, dropped or left for loot, and on the road home it counts toward a heavy wagon at the job's pay. A lost party loses it.
11. Reporting is as for a Banish, at the board. The job is done when you come out with it.
12. Every kind earns the contract Legacy Points; the Banish ones only with a heart cut.
- **Builds:** for the d4 and d6 jobs to be survivable, board jobs start calmer (Tension 25 at d4, up to 55 at d12, from 40 to 60), each place has one less threat, the guarded deepest layer and the region's leader over the flower come only from d8, and the crypt and wildwood peoples have more of their small fry. Balance at each die is still batch c's.

## Rulings (2026-12-27, deep jobs and balance by the die, Phase 2, batch c)

1. A board job's die caps its Tension (the wiki's Tension Die): a d4 never gets past Stirring (45), a d6 tops out at 55, a d8 at 70, a d10 at 85, a d12 at 100. The town contracts and the endless dungeon keep the whole scale.
2. A quiet hour, adapted: three real minutes with nothing raising Tension lower it a step (8). The passive climb runs only for a minute after the last noise. This holds everywhere, not only on the board.
3. Camping with Followers at the party's side, or posted at a Checkpoint, lowers Tension a step instead of raising it by 8.
4. Going home from an unfinished job keeps its chart and progress. Coming back, Tension starts at the road's Profile Die or what's still awake, whichever is higher: the wiki's Serenity, where a crypt's mindless dead forget you overnight and the wood's and the deep's cunning things calm a step a day.
5. A d10 or d12 goes down two levels: a guarded stair halfway (the only way on, and it must be cleared), then older, darker places, a step longer, with a camp on each level.
6. Ghouls, oozes, giant spiders and deep ghouls turn up only from a d6; a region's leaders from a d8, as before.
7. A Nemesis already hunts a d10 one time in three, and a d12 always: the Hollow King in a crypt, the Hound in the wood, the Eater in the deep, at Charge 4 (d10) or 6 (d12).
8. Chests, ore and the heart's hoard are a step finer from a d8, two at a d12.
9. A job above the party's rank says "(beyond you)" on the board, and the level it wants.
10. The deadlines stand: every die's leaves room to go home and back once (a d12's 22 days against about 12 on the road).
11. Balance is measured with the four companions at the die's own level. Heroes stop at level 5 for now, so d10 and d12 are measured at level 5.
12. See "Balance by the die" below for where each die ended up: each a little easier than aimed at, in the right order, and left there for playtests.
13. The board and the chart name each die's difficulty instead of the die: Easy (d4), Challenging (d6), Difficult (d8), Dangerous (d10), Extreme (d12). Each job shows its most Tension and that tier's name, the chart shows Tension against that cap, and the board ends with a short explainer: higher Tension is more hostile, and pays in better treasure.
- **Builds:** the stuck runs in the Workings weren't the lift cage after all: the junction tile's buffer stop stood in front of its south door, too close for anyone to find a way past, so whatever lay beyond that door couldn't be reached. The buffer and the cart's stopping place moved in toward the middle. Wolves cost 2 of a place's budget, not 1, so a wood's dens hold fewer of them. The playthrough's AI also rides a lift cage, or climbs its ladder, when what it wants is down a shaft or back up.

### Balance by the die

Measured with `playthrough -- 6 four board <kind> d<die> level<n>`, six runs of each of the four job kinds (24 a die), the four companions at the die's level (5 for d10 and d12). Foes' health and damage are scaled by the die in `Board.FOE_HP` and `FOE_DAMAGE` (×1.4 and ×1.3 at d8, ×1.15 and ×1.1 at d10, ×1.1 and ×1.05 at d12; none below d8).

| Difficulty | Aimed at | Jobs done | Lost | Stuck |
|---|---|---|---|---|
| Easy (d4) | nearly all | 24 of 24 | 0 | 0 |
| Difficult (d8) | about 75% | 22 of 24 (92%) | 1 | 0 |
| Dangerous (d10) | about 65% | 20 of 24 (83%) | 2 | 1 |
| Extreme (d12) | about 55% | 18 of 24 (75%) | 6 | 0 |

- Every die is a little easier than aimed at, but they're in the right order, and the losses climb with the die. Banishing is the hardest job at a d12 (3 of 6), a Survey the easiest (6 of 6 at every die).
- Left as it is for playtests: the d10 and d12 are measured at level 5, the cap for now, and real players won't fight as steadily as the AI. An earlier, stronger boost (×1.2 to 1.5 at d10 and d12) brought them down to 13 and 8 of 24, too far the other way.
- The one stuck run (a d10 Retrieve in the Workings) was the test AI freezing beside a lift shaft with a way on open; it didn't repeat in 48 runs.
- Challenging (d6) was checked earlier in the batch and came through without trouble; its numbers weren't kept, so it isn't in the table.

## Rulings (2026-12-27, magic items, Phase 3, batch a)

1. Enchantments from the wiki's tables: the 14 weapon and 7 armour enchantments, and four of the seven for a focus (Potent, Far-Reaching, Blessed, Mana-Bound). Elemental, Resonant and Realm-Touched wait: the game has no spell damage types to change, no Cooldown and no higher spell levels to reach.
2. One enchantment a piece. A masterwork piece can carry one too.
3. An enchantment works only for a hero who has reached both its tier and the piece's tier in that catalogue. Otherwise the piece works as the plain one, as masterwork does.
4. Adapted to real time:
   - +1 to ATK is a little more on every blow (or shot).
   - +1 to Defense is armour.
   - A Critical is a heavy blow that lands.
   - "Once per turn" is once in a few seconds.
   - A Short Rest is a place made safe; a Long Rest is a camp.
5. Weapon riders:
   - Flaming, Frostbitten and Storm-Struck deal 1d4 of their type on every hit. A heavy blow that lands sets the foe alight, slows it, or leaves it unable to parry.
   - Thundering shoves.
   - Wounding bleeds.
   - Venomous poisons, as a Power.
   - Sunlit sheds real light, which a crouch hoods.
   - Spirit-Cutting's blows count as magic.
   - Quick swings faster with a Light weapon.
   - Vampiric gives back level + CON HP for a kill in melee, plus half the blow on a heavy kill.
6. Armour riders:
   - Warded makes harmful conditions wear off a quarter sooner, rather than +1 to one save.
   - Shadow-Woven makes the wearer harder to spot in dim light.
   - Resistant names its type.
7. Focuses: the catalogue has no focus types, so they're read off the names. Only one focus works at a time: the first one worn, or else the first carried, since many foci have no place on the figure.
8. Worn Items: all 23 from the wiki, each with its level and price, and no proficiency needed. Cloaks get a new Shoulders place on the pack's figure. Seven are words only for now, because what they touch isn't in the game: weather (the Traveller's Hat, Oilskin Cloak, Ring of Warmth), climbing, quick draw, carrying (the Gauntlets, the Belt of Many Pouches), and languages (Ring of Many Tongues). They show, and do nothing yet.
9. Changed to fit:
   - The Amulet of the Hearth gives HP back when a place is made safe.
   - The Belt of Endurance lifts a step of Exhaustion then, as a Power.
   - The Cloak of the Bat, as a Power, lets you glide unhurt and unseen through a fall in the floor, since nobody flies.
   - The Shield-Bracer takes 1d6 off a heavy blow.
   - The Ring of the Ram throws back whoever lands a heavy blow, with 2d6 Disruption.
10. Item Powers follow the wiki:
    - 2, 3 or 4 activations between camps, by level.
    - Each activation from a different item.
    - A Rally: once between camps, a place made safe gives one back. It can wake an item already used only if that item's power comes back on a Short Rest (Venomous, the Shield-Bracer, the Ring of the Ram).
    - Every Power fires by itself when its moment comes: Bloodied, a blow that would drop you, a heavy blow, the last mana die.
    - The HUD shows the activations left as violet marks above the Luck.
11. Where they're found:
    - A heart's hoard holds one always from Difficult jobs, half the time at Challenging, never at Easy. That is about a third worn items (of the party's level or under), the rest enchanted pieces their classes use. Elite enchantments appear from Dangerous.
    - The Harrow Barrow and Fernhollow's cellar count as Difficult.
    - Chests hold one now and then (1 in 25).
12. The Workshops' enchanter:
    - Lays Simple enchantments, and Advanced ones in a town that also has a Market. It's a commission, ready in three days, like masterwork.
    - Moves an enchantment from one piece into another for half its price, while you wait. The old piece is left plain.
13. Disenchant Magic Item, a level-2 Arcane or Wyrd ritual (no check):
    - The piece goes plain; a worn item is used up.
    - It gives Aether Crystals worth a fifth of the price.
    - The crystals pay ritual components before coin, and last the run.
14. Magic items sell for their full price, the piece plus the enchantment, at the usual share.
15. An enchanted weapon shows a thread of its colour along the blade, with a little light.

## Rulings (2026-12-27, the Estate grid, Phase 3)

1. **The land is a grid.** (Adapted: the book's Estate has plots, not a map.) Squares are 12 m a side (8 at first: raised so buildings stand clear of each other, about 6 m apart, with room to walk and fight between). The grant is 4 x 4 with the house on 2 x 2 of it, and the road comes in on the south. The Estate's size follows its ground: Homestead 16 squares, Manor 28, Hall 44, Keep 64, Demesne 88 (a Demesne still wants the House's Influence). Growing a size earns the Legacy Point that growing it always did.
2. **Buying land.** More comes in 2 x 2 lots touching what's owned, never south of the gate: 100 coin, 50 more each lot. Past a Hall each lot buys out a neighbour: 1 Influence in the town, or without it a sore neighbour, and a quiet month (an 8 on the Season Event) becomes a Rival's claim (a 6). Clear New Land is gone; an Estate part-way through it keeps it.
3. **The blueprint table** at the Steward is one of the menus that stays (see the diegetic plan): a chalk grid where buildings and works are staked out, turned, lifted, pulled down for half their Holdings, or moved. A stake is built by a hero's Term of Estate Management, which pays for it; it works from the next Term. Online, the host lays out the land and guests are told so.
4. **Footprints.** Herb Garden, Watchtower and Vault 1 x 1; Granary, Stables and Training Yard 2 x 1; Barracks, Bank, Market Hall, Forge and Library 2 x 2; Abbey and Atlas Guild 3 x 2. Plots are gone: the land's room is the limit.
5. **Features** are dealt onto the grant and each lot by the town's region: a stream, a stand of trees, a rocky outcrop, a marshy spring, a clay pit or an old ruin. Nothing stands on a feature but a work.
6. **Works** go on a feature's square for 1 Holding: a Waterwheel on a stream (the building beside it counts one upgrade higher), a Fish Weir (50 Camp Supplies a month), a Woodcutter's Hut on trees and a Quarry on an outcrop (a load of timber or stone each Term, felling or quarrying the feature flat in 4 Terms; the Quarry sometimes finds a Good Stone), a Hunting Lodge (50 Camp Supplies a month, the trees left standing), Herb Beds on a marsh (a Good Flora each Term), and a Brickworks on clay (a load of bricks each Term, 6 Terms to dig it out). Works are staffed after the buildings. Three loads pay a Holding of the next building.
7. **Defence by where things stand.** A Watchtower sees the squares within 2 of it. Raise the Walls runs walls round the outline: Estate Defense +4 at the full round, less for land bought after until that's walled too. A Raid comes by the most open side: the one with the most edge unwatched and unwalled (a tie goes north).
8. **A Raid while you're home** is fought on the land (the book's d20 roll is kept for a Raid while you're away). 3 raiders and the Estate's tier come over the hedge on open ground on the most open side, with a captain from a Hall up, and a Retainer in three takes up arms beside you (four at most). Beat them off and someone comes to work for you; fall, and they carry off what they came for as before.
9. **Restless Spirits** are laid by going down after them: the haunted building's door leads to a short delve among the dead, sized by the Estate. Secured, the building works again. (Adapted: this replaces the Term of Estate Management.)
10. **An old ruin** on the land can be delved once: what's found is kept at the house, a magic item maybe with it, and the ground is clear to build on.
11. **The Rival's champion** is met on an open square of the land, by the Training Yard if one stands.
12. **Moving a building** costs half its Holdings and a Term of Estate Management. It keeps its improvements and stands idle the Term it moves.

## Rulings (2026-12-29, Alchemy and crafting)

1. **The Alchemy Lifestyle** (the wiki names it but doesn't write it) works like Crafting, in a town with Workshops or at home with a Herb Garden. It needs Trained INT (Alchemy) and an Alchemy Kit. Each Term adds the INT (Alchemy) result ×5 as progress, and each potion's price of progress makes one potion, 3 a Term at most. Each potion takes a material (or a Batch) from the pack, or half its price in coin. Under 10, nothing is made and a quarter of the price is wasted. On 20 or more you get one dose more. A Term reaches two levels past the hero's own.
2. **Potions only a Term makes:** the Draught of Resistance (Low; resist one type for ten minutes, set by the material: Fire for Heat, Cold, Electric for Shock, Toxic, Spirit for Soul, Umbra for Curse), the Quicksilver Draught (Good Air; quicker swings and spells for a minute) and the Greater Healing Potion (High Body, level 4; 4d8 + 4). As before, each recipe's material is worth half the potion's price.
3. **Cultivate Ingredients.** A Batch of herbs stands in for any material a recipe wants up to Good. It doesn't work as an oil, a reagent or blade poison, and nobody buys it. Herbalist's Tools (25 at the outfitter) add a "Cultivate" camp task that gives a Batch by morning. The Herb Garden grows a Batch each Term as well.
4. **The Herbalist post.** The Herbalist's Table is a Comfort upgrade (1 Holding, 1 crew). Once it's on the wagon, the Herbalist post can be held. Each night it rolls a d4 per level: the points heal whoever is worst hurt (Followers at your side too), and every 8 left over makes a Minor Healing Potion. It breaks fevers. A Hedge Druid Follower tends the beds when no hero holds the post.
5. **Blade poison.** A Low Toxic recipe, brewed at camp. Anyone can lay it on the weapon in hand from the backpack. Its next three hits Poison the foe (weaker blows) and deal Toxic damage over time. An Assassin's poison lasts twice as long. Venomous stays the permanent version.
6. **Enchanting by hand** is a Crafting Term. It uses INT (Crafting), or WIS (Arcana) for a focus, and that skill's tier caps the enchantment's tier. The enchantment's Affinity Material goes in (Simple wants Good, Advanced High, Elite Amazing), and the work is half its price in progress. No coin is needed.
7. **Moving an enchantment by hand** is a Crafting Term costing a quarter of the enchantment's price. On 15+ it moves; on 10–14 it moves but the old piece breaks; under 10 the materials are lost. The Workshops' enchanter still does it safely for half the price.
8. **Affinity-made.** A piece crafted round a High or Amazing material, of an affinity one of its enchantments wants, takes a second enchantment. The material counts toward the piece's materials at its Base Price, and the work is never less than that Base Price (100 progress for High, 250 for Amazing), so a cheap piece takes a few Terms. The bench says when the material is worth more than the piece's materials.
9. **Looting sentient foes** (a way like harvesting, for people and others you wouldn't carve up) will be planned later.
10. **Found potions will be unidentified.** That, together with Identify Poisons, Purify Water, Volatile Reaction's other uses, syringes and mutagens, gets its own rulings later.
11. **Companions brew on their own.** In town, an AI companion who is Trained in Alchemy, carries a kit and has the makings of something in the pack takes the Alchemy Lifestyle without being told, until a player chooses otherwise. This is a first step toward companions living their own lives in Quarters.

## Rulings (2026-12-29, brews, cauldrons and runes)

Nobody buys brews: potions, troches, syringes, oils and tinctures have no sell option. The stall says so: "Nobody in their right mind will buy those. Adventurers find all kinds of tonics in all kinds of ancient dungeons. You can never tell if they're cursed, rotten, or what. You're better off dumping your unwanted potions into a cauldron, making a brew of it." A shop's work on gear sells back for at most 90% of what was paid. Raw Affinity Materials still sell.

1. **Doses.** A vial holds 3 doses, each the effect a whole potion used to be. One brew fills one vial; the outfitter's vials cost three times a dose. Things the wiki gives as one potion (the Herbalist, the Herb Garden, a temple's draught, a dead drop) give single doses, topped into a vial of the same with room.
2. **Doses a brew makes:** Trained 3, Adept 4, Expert 5 (the vial's room when pouring too). Moon Pestle adds 1, and 2 on troches.
3. **Use time:** a potion 2 s, a troche 1 s, a syringe 0.3 s. No swinging or dodging meanwhile.
4. **Pouring vials together** in the backpack (hold one over another): the same draught just tops up. A second draught needs INT (Alchemy) against 10; a third (diluted) needs an Expert and 15, and below Expert it always spoils. Doses add up to the hand's room, and each dose gives every draught in it an equal share (half each for two, a third for three).
5. **Spoiled vials** do nothing, and are only good for a cauldron.
6. **The Alchemist's Lab** at the Estate (2 Holdings, 1 staff) holds the cauldron. Alchemy at home works with the Lab or the Herb Garden.
7. **Base points** in the Lab: a poured dose adds its potion's level (Minor Healing 1, Greater Healing 4); a spoiled dose or a Batch adds 1; base enhancers from loot add more.
8. **What base does:** plain potions and tinctures need none; brewed oils 3; troches 10; syringes 15. Spending 5 more makes a brew Potent: half again as strong or as long.
9. **Elixirs:** one per affinity, from a High or better material and 20 base over a Term at the Lab, each a strong effect. Drafted for review before building.
10. **Troches:** any potion as a tin of 10 doses at half strength, one square of the pack. Extra doses count double for troches.
11. **Syringes:** one dose at full strength, three to a square. Companions use them as they drink.
12. **Oils and tinctures:** a raw material rubbed on a weapon stays the one-hit field oil. Brewed oils give a weapon enchantment's effect for one place (until it's made safe), from that enchantment's material at Good and 3 base; tinctures do the same for armour. Blade Poison becomes a brewed oil.
13. **The auto-injector** waits for the Gunslinger's Chemist (Vialmaster, as the wiki has it).
14. **The Enchanter's Codex:** a scroll in the pack, one per enchanter, listing every enchantment absorbed into it and holding rune points.
15. **Absorbing** at the Estate's Enchanting Table, or the Workshops' enchanter for a fee: the enchantment comes out of the piece (left plain) onto the Codex's list, with runes: Simple 2, Advanced 5, Elite 12. Disenchanting for Aether Crystals stays the other choice.
16. **Laying from the Codex:** a known enchantment costs its runes in place of its Affinity Material, still a Crafting Term and still capped by skill tier.
17. **New loot:** base enhancers (alchemical salts, 10 to 25 base) and Rune Scrolls (runes, or an enchantment for the Codex), about as often as ritual scrolls. Neither sells.
18. **Order:** doses and pouring; the Lab, base, troches, syringes, oils and tinctures; the Codex, runes and loot; then the Elixirs once reviewed.

As built so far:
- **Brewed oils:** Flaming, Frostbitten, Storm-Struck, Thundering, Wounding, Venomous, Sunlit and Spirit-Cutting, level 3.
- **Tinctures:** Featherlight, Warded, Shadow-Woven, Thorned and Mending.
- **Left out:** enchantments that only change a weapon's numbers (Balanced, Guarding, Quick, Returning, Far-Flying), Vampiric (Elite), Resistant (the Draught of Resistance does it), and Bulwark (Elite).
- **Where they're made:** tinctures need no base, so a camp's fire makes them too. Blade Poison is laid on like an oil, but keeps its old recipe without base, so an Assassin can still brew it on the road.
- **Base from troches:** a troche poured back gives half a dose's dregs, so a tin never pays back the base it took.

**The Elixirs (approved 2026-12-30, as drafted):**
- **Making one:** a High or better material of the affinity and 20 base, over a Term at the Lab. An Amazing material makes it Potent.
- **Doses:** one a vial, two from an Expert's hand. Elixirs are never mixed, nor made as troches or syringes.
- **How long:** the place, until it's made safe.
- **One at a time:** a new Elixir ends the one working.
- **Level:** recipe level 5, so a hero brews them from level 3.
- **How to drink one:** put it on the figure's Head in the backpack, out of a fight. That works for any vial, as a way to pick which one. The Drink button never picks an Elixir.
- Air, the Gale: a fifth quicker, dodges farther.
- Arcane, the Wellspring: mana dice back, spells as a Potent focus.
- Body, Life: heals fully and stops bleeding. Poured into a fallen friend, they're up on half their HP.
- Cold, Winter's Blood: resist Cold, hits as Frostbitten.
- Earth, Stoneskin: 2 off every physical blow.
- Electric, Quicksilver Nerves: quickened, and can't be caught unaware.
- Fire, the Phoenix: once, a blow that would drop you leaves you on a quarter of your HP, and sets close foes alight.
- Holy, Sanctity: resist Soul and Curse, no fear, undead that strike you in melee are burned.
- Metal, the Anvil: +2 Defense.
- Mind, Clarity: no charm, muddle, fear, domination or sleep; watchful.
- Radiant, Daylight: light and Sunlit hits.
- Realm, the Threshold: dodges half as far again, untouchable the whole way.
- Sonic, the Roar: a roar that staggers and frightens foes within 6 m; Thundering blows.
- Spirit, the Veil: Spirit-Cutting, and resist Soul.
- Toxic, Mithridate: no poison, resist Toxic, Venomous blows without a Power.
- Umbra, Shadow: see in the dark, and much harder to spot in dim light.
- Void, the Hollow: never shoved, grabbed or knocked down; heavy blows drag the foe in.
- Water, the Tide: slow mending through the place, never knocked down.

**The Codex, runes and loot (batch 4), as built:**
- **Getting a Codex:** the Workshops' enchanter sells an Enchanter's Codex for 50 coin. The Estate's Enchanting Table binds one for 25.
- **The Enchanting Table:** a new Estate building (1 Holding, 1 staff). Absorbing there has no fee; at the Workshops it costs a tenth of the enchantment's price.
- **Absorbing:** a piece's enchantment comes out (the piece goes plain, or keeps its second) and goes into the carrier's Codex, or the party's if they have none, with its runes. A Resistant one keeps its type. Worn Items can't be absorbed. Disenchanting for Aether Crystals stays the other choice.
- **Laying from the Codex:** enchanting by hand lists what the hero's own Codex knows. It costs runes in place of the material, still a Crafting Term, still capped by tier.
- **Rune Scrolls:** 2 to 6 runes, or (two in five) one Simple or Advanced enchantment to know; runes instead if it's known already. You read one in by putting it on a Codex in the backpack.
- **Alchemical salts:** 10 to 25 base, poured in at the cauldron.
- **Where they're found:** chests have the same chance as a magic piece (1 in 25), and the contract dungeons' hoards and the Estate's ruin half the time. Neither sells.

**The cauldron, played by hand (approved 2026-12-30):**
- **Where:** the Lab's and the Workshops' Terms, and a camp's fire. Only a player's own hero plays it; companions and online guests roll as before.
- **The steps:** put the material in; grind it with the rod until the pile reaches its fill line (each material always wants the same: a gentle mash, a coarse grind or a fine powder); hold the bellows to keep the fire's needle in its band until the brew takes (into the red and it boils over and spoils); stir round steadily; decant. No step is timed.
- **What it's worth:** the three scored steps are averaged into -3 to +3 on the INT (Alchemy) roll. Each skill tier widens every band by a fifth. "Leave it to the dice" at any point makes a plain roll.
- **At camp,** which has no roll: fine work fills a dose more, rough work one fewer.
- **Drawn flat** over the dimmed world, the grind as a cutaway bowl. A 3D close-up at the bench can come later.

**ESS (Refresh), approved 2026-12-30:**
- **Refocus** rolls your ESS modifier die (a d4 with no bonus). Trained in Refresh, it never returns fewer than your Refresh dice: 2 Trained, 3 Adept, 4 Expert. A Sorcerer's Innate Well adds one, a Bloodstone Pendant one more once a long rest. It no longer cleans a Corrupt die.
- **Steady Ally:** a move for anyone Trained in Refresh, mana or not. A second's hand on the friend beside you with the most spent dice, and a DC 15 ESS (Refresh) roll gives them your Refresh dice back. The same friend can't be steadied again for 6 seconds, and Refocus and Steady wait 2 seconds after each other. Companions steady a friend who's running dry.

**ESS (Manipulation), approved 2026-12-30, as built so far:**
- **One Trick button** acts on what you're looking at, 9 m off. Everyone has it; it's only on the bar by itself for heroes Trained in Manipulation.
- **Prestidigitation:** anyone snuffs a lit wall torch, no roll.
- **Greater Tricks (Trained):** light a torch (DC 15), work loose a trap you've spotted (DC 25), or knock something over to draw foes to that spot (DC 10). A failure locks that trick on that thing until a short rest.
- **Subtle Trick:** foes who can see you notice unless a Manipulation check beats 12.
- **Still to come:** levers and bolts (the levels have none yet), muffling a sound, a thrown shout, and a wall mark for the chart. Companions don't use tricks.

**Hidden Journey cards (approved 2027-01-01):**
- **A card not yet met** goes by its land's plain name: "The open road", "A forest path", "Grassland track" or "A mountain pass". Its screen shows only the hour and the land; the suit, rank, DC and trouble stay hidden, and so does the HUD's objective.
- **It's uncovered** when a hero comes within 16 m of the card's own ground, when its foes are set on you, or at the card's end at the latest. Then its real name and what to do about it show, and it keeps its name on the chart, in the log and on the way home.
- **The Outrider** (mounted, on the post) rides ahead onto each new card: PER (Awareness) against its DC uncovers it before you set foot on it. The morning ride-ahead still gives the next three cards' suits and ranks, and a look at DC + 5 also names the next card.
- **Other ways of knowing count:** cards known ahead, the moon's augury when it names one, cards dealt with on the way out, and a side road chosen by name. A Ranger's reading of the land gives the suit only.
- **Later:** an Outrider played by hand, riding ahead in the area to find the event.

## Not in yet

- Elite sections that need a monster not in the game yet.
- Levelling past 5 (the wiki stops at 5 for now), new class features at each level. The subclasses past the first five a class. Talents still to come: the Psychic list (held for a possible Psychic class) and Hybrid Class (with levels past 5). Elite weapons (none written yet). Enchanted ammunition.
- Playable classes: Cleric, Fighter, Paladin, Ranger, Rogue and Wizard. A fourth White or Red cantrip. Diseases other than Rat Fever.
- Alchemy: unidentified potions found in the world, Identify Poisons, Purify Water, syringes and mutagens (to be ruled on). Looting sentient foes. Two enchantments on Elite or Amazing-material pieces (only Affinity-made ones take two).
- Mounts: saddles and other gear, mounted foes, flying on a pegasus (it's a fast horse for now), Equine Shifter or centaur riders, and horses in dungeons (left out on purpose).
- Rituals: finding ritual books as treasure, and copying rituals into books or onto scrolls. The Stone Warden doesn't leave holes in the walls it comes through.
- Treasure: the Treasure Limit (150 a level per Term: left out on purpose). The pack is a grid of shapes rather than counted slots (STR still sets its size), and Bulky and Lightweight are in the shapes. Coin takes no room. Rummaging and pack order are left out.
- Town: Quarters between Terms, Promotions at Work, Injuries from anything but a brawl, the contract terms Fame, Standing, Influence and Good Word, Standing lost for working against a Faction other than its own job, a named faith for the Temple, Crafting on a favour. The Quarters roadmap: a city in the Goathorns with its Districts (phase 2), Holdings (3, in), the Estate (4, in), Legacy (5, in; Leaving a Mark waits). Rumours that teach nothing (the barrow's 2 to 6, Fernhollow's 2, 4, 5 and 6) are only words for now. Raising the dead has no wiki rule: the price is a ruling. Holdings still to come: the Skiff Mod, Steam Engine, Scrying Table, Food Barrels, Passenger Car and Weather Gear, the Workshop Wagon, convoys, and haggling over a Holding.
- The Journey (being rebuilt in phases, see its Rulings): the seven biomes no road crosses yet, House standing beyond the grudge, and things marked stolen for a patrol's search. Also the Profile 6+ and 8+ variants (a d4 never reaches them), the Dire Wolf and the Treant, a Gatestorm's monster from another Rive, a Negotiator recruiting travellers as crew, Officers who are Followers, upgrades and Convoys.
- Balance (2026-12-21): an AI party of four wins 10 runs of the endless dungeon in 12. The barrow (2026-12-22, starting at Tension 40) is easier: 12 in 12, and 11 in 12 if they arrive late (Tension 60, a patrol due). Fernhollow's cellar too: 8 in 8, and 4 in 4 late. Every loss in the endless dungeon is in the last node. Small samples, the same seed can end differently, and an AI party isn't a player.
