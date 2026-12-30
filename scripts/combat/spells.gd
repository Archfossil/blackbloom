class_name Spells
## Divine, Primordial and Arcane spells and the mana pool, as duel moves, for the Paladin, the
## Cleric, the Ranger and the Wizard. Every spell is in DIVINE; the others say their `source`.
##
## Mana: a hero's pool is dice (CharacterSheet.mana_pool). Casting rolls the dice it costs, and the
## total, the Mana Roll, adds to what the spell does. A die that rolls a 1 turns Corrupt. Casting
## while holding Corrupt dice rolls each of them again, and a 1 there is Mana Burn: hurt past armour,
## and the die is gone until camp. Spent dice come back once a fight is over; Corrupt and Burned at camp.
## Spent and Corrupt live on the fighter, Burned in `spent` so it lasts until camp.
##
## A spell attack is a bolt: dodged, blocked or parried as an arrow is. A spell with a save glows on
## its target for GLOW seconds first, and a foe that dodges in that time slips it.
## Concentration: one spell at a time. Going down, a broken guard or a heavy blow ends it.

const MINUTE := 30.0               ## seconds a "1 minute" spell lasts
const TURN := 4.0                  ## "until your next turn"
const GLOW := 0.5
const CALM_AFTER := 10.0           ## seconds with no foe aware of you before spent dice come back
const AWARE_REACH := 25.0
const SHRUG := 0.5                 ## share of a control effect elite foes and bosses suffer
const BLESS_DAMAGE := 1.15
const BLESS_EASE := 0.25           ## harmful effects wear off this much faster on the blessed
const FAITH_ARMOUR := 2.0          ## Shield of Faith: Defense
const BOND_ARMOUR := 1.0           ## Warding Bond: Defense
const BOND_REACH := 18.0
const DROPPED := 0.5               ## Command, Drop: what its blows keep
const PULL := 3.0                  ## Command, Approach: metres
const HOLD_EVERY := 3.0            ## Hold Fast: how often the held foe can try to break it
const HOLD_BREAKS := 0.5
const BLADE_EVERY := 1.5           ## Spirit Weapon: seconds between strikes
const SOURCE_PB := 2.0             ## the Divine Source's proficiency bonus: Trained
const SMITE_DIE := 4.5             ## a d8's average
const SEAR_DIE := 3.5              ## a d6's average
const ABLAZE := 4.0                ## seconds of burning from Ablaze 1

## Effects that count as harmful: Bless and the Aura of Protection make them wear off faster.
const HARMFUL := ["burn", "bleed", "slowed", "root", "rooted", "hobbled", "exposed", "dropped", "poison", "blinded", "cheap_shot", "muddled", "festering", "unparrying"]
## Who Hold Fast can bind without its augment.
const HUMANOID := ["goblin", "bandit", "orc", "keeper", "watch", "wight"]
## Who Divine Smite hurts more: the undead. There are no demons yet.
const UNHOLY := ["undead", "wight"]

## Every Channel Divinity: Destroy the Profane, then each Domain's own.
const CHANNELS: Array[String] = ["destroy_the_profane", "warmth_of_home", "preserve_life", "guided_strike", "radiance_of_the_dawn"]

const WHITE := Color("fff2c2")
const RED := Color("ff8a3d")
const GREEN := Color("9fdc6a")
const BLUE := Color("7fb0ff")
const BLACK := Color("9a6bd0")
const MANA := Color("9fb4ff")

## level 0 is a cantrip. range in metres. focus: Concentration. calm: only with no foe aware of you.
## camp: cast at a road camp, never in a fight, so it takes no button.
const DIVINE := {
	"lesser_wonder": {"name": "Lesser Wonder", "level": 0, "colour": "White", "range": 9.0,
		"text": "A door slams, the ground shudders or a voice booms, up to 9m away. Foes go to look."},
	"holy_flame": {"name": "Holy Flame", "level": 0, "colour": "White", "range": 18.0,
		"text": "Light falls on a foe you can see: 36 Radiant unless it dodges in time."},
	"hearthflame": {"name": "Hearthflame", "level": 0, "colour": "Red", "range": 18.0,
		"text": "A bolt of fire. A friend beside the foe it hits gets a little health over their own."},
	"word_of_radiance": {"name": "Word of Radiance", "level": 0, "colour": "White", "range": 2.5,
		"text": "Light bursts around you: 28 Radiant to every foe close by that doesn't dodge."},
	"bless": {"name": "Bless", "level": 1, "colour": "White", "range": 9.0, "focus": true,
		"text": "You and two friends near you hit 15% harder, and shake off harm faster, for 30s."},
	"command": {"name": "Command", "level": 1, "colour": "White", "range": 18.0,
		"text": "One word, from the stick: forward Approach, back Grovel, left Drop, right Flee, none Halt."},
	"guiding_bolt": {"name": "Guiding Bolt", "level": 1, "colour": "White", "range": 36.0,
		"text": "A bolt of light: 56 Radiant and the Mana Roll. The next blow on it within 4s can't be parried."},
	"mend_wounds": {"name": "Mend Wounds", "level": 1, "colour": "White", "range": 2.2,
		"text": "Heal a friend beside you, or yourself: the Mana Roll and 2, eight times over."},
	"sanctuary": {"name": "Sanctuary", "level": 1, "colour": "White", "range": 9.0,
		"text": "Foes won't start on the friend most hurt near you for 30s, or until that friend attacks."},
	"shield_of_faith": {"name": "Shield of Faith", "level": 1, "colour": "White", "range": 18.0, "focus": true,
		"text": "+2 Defense for the friend most hurt near you, or you, for 30s."},
	"searing_smite": {"name": "Searing Smite", "level": 1, "colour": "Red", "range": 0.0, "focus": true,
		"text": "Your next melee hit within 30s burns: 28 Heat and the Mana Roll, and the foe catches fire."},
	"hold_fast": {"name": "Hold Fast", "level": 2, "colour": "White", "range": 18.0, "focus": true,
		"text": "Bands of light pin a foe of the peoples where it stands. Every 3s it may break free."},
	"spirit_weapon": {"name": "Spirit Weapon", "level": 2, "colour": "White", "range": 18.0,
		"text": "A blade of light fights your foe for 30s: 36 and the Mana Roll, then 52 a strike."},
	"warding_bond": {"name": "Warding Bond", "level": 2, "colour": "White", "range": 2.2,
		"text": "A friend beside you takes half of every blow and gains +1 Defense; you take what they take."},
	"prayer_of_mending": {"name": "Prayer of Mending", "level": 2, "colour": "White", "range": 9.0, "calm": true,
		"text": "With no foe aware of you: up to six friends near you heal the Mana Roll, eight times over."},
	"hearths_welcome": {"name": "Hearth's Welcome", "level": 2, "colour": "White or Red", "range": 0.0, "camp": true,
		"text": "At a road camp: everyone eats 5 Camp Supplies, nothing that finds you gets in, and the Profile drops 1 more."},
	"guardian_spirits": {"name": "Guardian Spirits", "level": 3, "colour": "White", "range": 4.5, "focus": true, "lasts": 300.0,
		"text": "Spirits circle you: foes close by are slowed, and burn for 108 and the Mana Roll as they come in and every 4s. Half if they dodge."},
	"searing_daylight": {"name": "Searing Daylight", "level": 3, "colour": "White", "range": 18.0,
		"text": "Daylight shines from you for the rest of the level: it lights the way and holds off dread, and the undead in it hit softer."},
	"wall_of_hearthfire": {"name": "Wall of Hearthfire", "level": 3, "colour": "Red", "range": 10.0, "focus": true,
		"text": "A wall of fire across your way for 30s: foes in it burn for 108 and the Mana Roll, friends passing through heal."},
	# --- Primordial, for the Ranger ---
	"mold_earth": {"name": "Mold Earth", "level": 0, "colour": "Green", "source": "Primordial", "range": 18.0,
		"text": "Churn up the ground where you aim, 3m across: foes in it are slowed, for 30s."},
	"guidance": {"name": "Guidance", "level": 0, "colour": "Green", "source": "Primordial", "range": 2.2,
		"text": "A friend beside you, or you: the next blow within 4s can't be parried."},
	"gale_burst": {"name": "Gale Burst", "level": 1, "colour": "Green", "source": "Primordial", "range": 4.5,
		"text": "A blast of wind ahead of you: 56 and the Mana Roll, and pushed back. Half, and no push, if they dodge."},
	"glowmoss_dust": {"name": "Glowmoss Dust", "level": 1, "colour": "Green", "source": "Primordial", "range": 18.0, "focus": true,
		"text": "Glowing spores over a patch 6m across: foes in it that don't dodge can't hide, and every blow on them does 20% more, for 30s."},
	"grasping_roots": {"name": "Grasping Roots", "level": 1, "colour": "Green", "source": "Primordial", "range": 27.0, "focus": true,
		"text": "Roots burst up over a patch 6m across for 30s: foes in it that don't dodge are rooted, and may break free every 2s. The rest are slowed."},
	"ground_tremor": {"name": "Ground Tremor", "level": 1, "colour": "Green", "source": "Primordial", "range": 3.0,
		"text": "The ground heaves around you: 28 and the Mana Roll, and foes are thrown off their feet. Half if they dodge."},
	"natural_healing": {"name": "Natural Healing", "level": 1, "colour": "White or Green", "source": "Primordial", "range": 2.2,
		"text": "Heal a friend beside you, or yourself: 9 and the Mana Roll, eight times over."},
	"spike_growth": {"name": "Spike Growth", "level": 2, "colour": "Green", "source": "Primordial", "range": 27.0, "focus": true, "lasts": INF,
		"text": "Hidden spikes over a patch 6m across, while you hold it: foes moving through it are slowed, and take 40 every 1.5m."},
	"kindle": {"name": "Kindle", "level": 1, "colour": "Red", "source": "Primordial", "range": 18.0,
		"text": "A foe catches fire: 56 Heat and the Mana Roll, and it burns a while. Half, and no burning, if it dodges."},
	"overheat": {"name": "Overheat", "level": 2, "colour": "Red", "source": "Primordial", "range": 18.0, "focus": true,
		"text": "An armed foe's metal glows red-hot: 72 Heat and the Mana Roll, then 72 every 4s for 30s while you hold it."},
	"elemental_protection": {"name": "Elemental Protection", "level": 3, "colour": "White", "source": "Primordial", "range": 3.0, "focus": true, "lasts": 300.0,
		"text": "You and two friends beside you take half from the element the foes here deal most (Cold, Heat, Shock or Toxic; Heat if none) for 5 minutes, while you hold it."},
	"rekindle_life": {"name": "Rekindle Life", "level": 3, "colour": "Green", "source": "Primordial", "range": 2.2,
		"text": "A friend beside you who died in the last 30 seconds breathes again, with a little health."},
	"natures_resilience": {"name": "Nature's Resilience", "level": 2, "colour": "Green", "source": "Primordial", "range": 2.2, "focus": true, "lasts": INF,
		"text": "A friend beside you, or you: Crush, Pierce and Slash blows do 16 less, while you hold it."},
	# --- Arcane, for the Wizard ---
	"spark_lance": {"name": "Spark Lance", "level": 0, "colour": "Red", "source": "Arcane", "range": 18.0,
		"text": "A lance of fire at a foe: 28 Heat."},
	"frost_needle": {"name": "Frost Needle", "level": 0, "colour": "Blue", "source": "Arcane", "range": 18.0,
		"text": "A needle of ice: 20 Cold, and slowed for 4s."},
	"charged_edge": {"name": "Charged Edge", "level": 0, "colour": "Red", "source": "Arcane", "range": 0.0,
		"text": "Your next melee hit within 4s adds 20 Shock, and the foe can't parry for 4s."},
	"void_lash": {"name": "Void Lash", "level": 0, "colour": "Black", "source": "Arcane", "range": 9.0,
		"text": "A foe that doesn't dodge takes 28 Eldritch, and can't heal for 4s."},
	"glimmer": {"name": "Glimmer", "level": 0, "colour": "Blue", "source": "Arcane", "range": 0.0,
		"text": "A light on you that needs no oil and no hand, for the rest of the level. It holds off dread like a lantern."},
	"arcane_darts": {"name": "Arcane Darts", "level": 1, "colour": "Blue", "source": "Arcane", "range": 27.0,
		"text": "Three darts of force that seek their mark and can't be dodged, blocked or parried: 28 each, the first with the Mana Roll."},
	"burning_fan": {"name": "Burning Fan", "level": 1, "colour": "Red", "source": "Arcane", "range": 4.5,
		"text": "Fire fans out ahead of you: 56 Heat and the Mana Roll, half if they dodge. Friends in it burn too."},
	"grip_of_shadow": {"name": "Grip of Shadow", "level": 1, "colour": "Black", "source": "Arcane", "range": 18.0,
		"text": "Shadows clutch a foe: the Mana Roll in Eldritch, and rooted for 4s unless it dodges."},
	"lull": {"name": "Lull", "level": 1, "colour": "Blue", "source": "Arcane", "range": 18.0,
		"text": "Foes within 3m of where you aim fall asleep, the weakest first, up to 108 and the Mana Roll of health between them. Hurting them wakes them."},
	"thunder_clap": {"name": "Thunder Clap", "level": 1, "colour": "Red", "source": "Arcane", "range": 3.0,
		"text": "Thunder ahead of you: 56 Disruption and the Mana Roll, and pushed back. Half, and no push, if they dodge. Friends in it too."},
	"ward": {"name": "Ward", "level": 1, "colour": "Blue", "source": "Arcane", "range": 0.0,
		"text": "For 4s, blows on you do 5% less for every point of the Mana Roll."},
	"blink_step": {"name": "Blink Step", "level": 2, "colour": "Blue", "source": "Arcane", "range": 9.0,
		"text": "Step through the air, up to 9m the way you lean."},
	"hushing_word": {"name": "Hushing Word", "level": 2, "colour": "Black", "source": "Arcane", "range": 18.0, "focus": true,
		"text": "A foe that doesn't dodge is muddled: its wind-ups and recoveries take half as long again. Every 4s it may shake it off."},
	"mirror_self": {"name": "Mirror Self", "level": 2, "colour": "Blue", "source": "Arcane", "range": 0.0,
		"text": "Three copies of you for 30s: a blow that lands has half a chance to strike a copy instead, and the copy is gone."},
	"scorching_rays": {"name": "Scorching Rays", "level": 2, "colour": "Red", "source": "Arcane", "range": 36.0,
		"text": "Three rays of fire, 40 Heat each, the first with the Mana Roll."},
	"shatter_note": {"name": "Shatter Note", "level": 2, "colour": "Red", "source": "Arcane", "range": 18.0,
		"text": "A note that cracks stone, within 3m of where you aim: 84 Disruption and the Mana Roll, half if they dodge. Friends in it too."},
	"starless_shroud": {"name": "Starless Shroud", "level": 2, "colour": "Black", "source": "Arcane", "range": 4.5, "focus": true,
		"text": "Darkness 4.5m around you for 30s, moving with you: foes further than 2m can't see you, or friends in it."},
	"dispelling_touch": {"name": "Dispelling Touch", "level": 3, "colour": "Blue", "source": "Arcane", "range": 2.2,
		"text": "End the spells and harm on a friend beside you, or you, and unmake any ward within reach."},
	"fireburst": {"name": "Fireburst", "level": 3, "colour": "Red", "source": "Arcane", "range": 36.0,
		"text": "Fire bursts within 6m of where you aim: 168 Heat and the Mana Roll, half if they dodge. Friends in it too."},
	"quickening": {"name": "Quickening", "level": 3, "colour": "Blue", "source": "Arcane", "range": 9.0, "focus": true,
		"text": "A friend near you, or you: blows and steps a quarter quicker for 30s, then staggered a moment."},
}
## The order a new or AI Paladin learns them.
const PREFERRED: Array[String] = ["holy_flame", "bless", "guiding_bolt", "mend_wounds", "word_of_radiance",
	"shield_of_faith", "spirit_weapon", "guardian_spirits", "command", "hearthflame", "sanctuary", "warding_bond",
	"prayer_of_mending", "searing_daylight", "searing_smite", "hold_fast", "lesser_wonder", "wall_of_hearthfire", "hearths_welcome",
	"mold_earth", "guidance", "grasping_roots", "natural_healing", "ground_tremor", "gale_burst", "glowmoss_dust", "spike_growth", "natures_resilience",
	"spark_lance", "frost_needle", "glimmer", "void_lash", "charged_edge", "arcane_darts", "burning_fan", "lull", "thunder_clap", "ward",
	"grip_of_shadow", "scorching_rays", "blink_step", "mirror_self", "shatter_note", "hushing_word", "starless_shroud", "fireburst", "quickening",
	"dispelling_touch", "kindle", "overheat", "elemental_protection", "rekindle_life"]

## Oaths: colour, text, and their spells by Paladin level. Only the Avenger so far.
const OATHS := {
	"Avenger": {"colour": "Red", "spells": {2: ["searing_smite"], 5: ["hold_fast"]},
		"text": "Oath of Enmity: 20% more to your challenged foe while no other foe is close. Pursuing Step: a dodge toward it goes twice as far. Retribution (level 4): when it hurts a friend, your next hit on it burns for 36 more."},
	"Glory": {"colour": "Red", "spells": {2: ["guiding_bolt"], 5: ["blink_step"]},
		"text": "Peerless Athlete: Athletics and Agility tests on the road and in town roll twice. Glorious Deeds: a kill shares 2d4 + your level of temporary health among friends near you. Aura of Alacrity (level 4): you, and friends beside you, move 15% faster."},
	"Aegis": {"colour": "Blue", "spells": {2: ["ward"], 5: ["warding_bond"]},
		"text": "Shield Bearer: with a shield, +1 Defense, and a Shield Bash that drives the foe back. Aegis: shield raised, a blow at a friend beside you strikes you instead, and the attacker answers your Divine Challenge. Unbreakable Bulwark (level 4): a blow taken that way does 1d8 + your level less."},
	"Virtue": {"colour": "Green", "spells": {2: ["shield_of_faith"], 5: ["prayer_of_mending"]},
		"text": "Sacred Weapon: once a node, for 30 seconds your weapon lights the way and your blows land harder. Rebuke the Violent: once a node, the first foe near you to hurt a friend is burned for as much. Emissary of Peace: Oration tests roll twice. Aura of Devotion (level 4): a foe near you that gives up gives back 5 points of Lay on Hands."},
	"Blade": {"colour": "Red", "spells": {2: ["charged_edge"], 5: ["spirit_weapon"]},
		"text": "Blade Techniques: a Superiority Die (d4, d6 at level 5), ATT + 1 uses a node. A parry opens a quick counter that adds it; a heavy blow that lands adds it in holy light. Blade Saint (level 4): Divine Smite adds it too, and a kill with Divine Smite gives a use back."},
}
## Domains: colour, text, and their spells by Cleric level. They count toward the Cleric's own,
## as an Oath's do (CharacterSheet.spell_choices).
const DOMAINS := {
	"Hearth": {"colour": "Red", "spells": {1: ["hearthflame", "sanctuary", "mend_wounds"], 3: ["hearths_welcome"], 5: ["wall_of_hearthfire"]},
		"text": "Keeper of the Hearth: your road camps lower the Profile 1 more, past the Caravan's floor, and you take a second camp task. Warmth of Home: Channel Divinity heals every friend near you. Hearthguard (level 4): Cold hurts you half, and friends near you fill with dread slower."},
	"Life": {"colour": "Green", "spells": {1: ["bless", "natural_healing"], 3: ["prayer_of_mending"], 5: ["rekindle_life"]},
		"text": "Disciple of Life: your healing spells heal 2 + the spell's level more, eight times over. Preserve Life: Channel Divinity shares 40 per level of health among hurt friends near you, none past half their own. Blessed Healer (level 4): healing someone else heals you as much as Disciple adds."},
	"War": {"colour": "Red", "spells": {1: ["searing_smite", "shield_of_faith"], 3: ["spirit_weapon"], 5: ["guardian_spirits"]},
		"text": "War Priest: your Cleric Arsenal tier counts one higher, and ATT times a node a blow that lands strikes again at once. Guided Strike: Channel Divinity makes your next blow within 4s impossible to block, parry or dodge. War God's Blessing (level 4): friends near you are guided too."},
	"Solar": {"colour": "Red", "spells": {1: ["holy_flame", "guiding_bolt", "kindle"], 3: ["scorching_rays"], 5: ["searing_daylight"]},
		"text": "Warding Flare: ATT times a node, a heavy blow at you or a friend near you is dazzled and lands for half. Radiance of the Dawn: Channel Divinity ends magical darkness near you, and every foe near you burns for 2d10 + your level Radiant, eight times over; half if it dodges. Sunlit Soul (level 4): your Radiant and Heat cantrips add your ATT, eight times over."},
	"Forge": {"colour": "Blue", "spells": {1: ["searing_smite", "shield_of_faith"], 3: ["overheat"], 5: ["elemental_protection"]},
		"text": "Blessing of the Forge: at each camp, bless one hero's weapon (8 more a blow) or armour (+1 Defense) until the next. Smith's Faith: Trained in Knowledge. Soul of the Forge (level 4): Heat does 16 less to you, and Heavy armour gives you 1 more Defense. Artisan's Blessing isn't in the game yet."},
}
## The Ranger's subclasses, from level 2, chosen in training. No spells of their own.
const HUNTS := {
	"Monster Slayer": {"colour": "", "spells": {},
		"text": "From level 2. Monster Lore: marking a quarry tells you what it resists and what it fears. Slayer's Mark: against a Bloomspawn, Demon, Dragon, Spirit or Undead quarry, your Quarry Die is a size larger and your hits ignore its resistances. Supernatural Defense (level 4): what your quarry puts on you wears off twice as fast."},
	"Hunter": {"colour": "", "spells": {},
		"text": "Hunter's Prey, one of: Giant Killer, the Quarry Die a size larger on a Large quarry; Horde Breaker, once every 4s hitting the quarry hurts a foe beside it by the die too; Wounding Shot, the die twice on a quarry below half. Hunter's Eye: when the quarry falls, the nearest foe is marked. Defensive Tactics (level 4), one of: Escape the Horde, hemmed in by two, a dodge can't be caught; Steel Will, Dread fills half as fast; Hard to Pin, +2 Defense for 4s against a foe that just hit you. Changed at camp."},
	"Stargazer": {"colour": "", "spells": {},
		"text": "Starlit Mark: your quarry can't lurk or hide, and the Quarry Die is Radiant, twice on a foe weak to it. Constellation, one of: the Archer, ranged blows 8 harder; the Chalice, your healing spells add the Quarry Die; the Lantern, darkness doesn't fill your Dread. Changed at camp. Starfall (level 4): once a node, a star falls where you aim: 108 Radiant within 3m, half if they dodge."},
	"Witch Hunter": {"colour": "", "spells": {},
		"text": "Imbued Arrows: a button loads the next arrow, and when it lands it spends a mana die: Silvered, past resistances and 28 more on Bloomspawn; Grasping, rooted 4s; or Seeking, your next shot within 4s can't be dodged. Chosen at camp. Witch Sense: wards within 9m are spotted. Spellbreaking Shot (level 4): once a node, a foe's Omen move near you is shot down."},
	"Bounty Hunter": {"colour": "", "spells": {},
		"text": "Bring Them In: a person you hunt, dropped by you, kneels instead of dying, and its purse pays double. No Escape (level 4): a quarry running from you is slowed, and a dodge toward it goes twice as far. Bounties in town aren't in the game yet."},
	"Master of Hounds": {"colour": "", "spells": {},
		"text": "Hound: a hound walks with you, with 5 x your level + 5 health (eight times over), Defense 11 + WIS and a bite of 1d6 + WIS. It bites your quarry, adding your Quarry Die and knocking a Medium one down; with no quarry it follows you and defends itself. Bond with a beast you've soothed and it takes the hound's place, the one before waiting at the stable in town. If yours dies, a Term in town raises a new hound. Pack Tactics: you and your beast hit harder beside the same foe. Coordinated Hunt (level 4): hitting your quarry, your beast beside it bites at once; and once every 4s a blow on your beast lands for half while you're near."},
}
## The Wizard's subclasses: only the Evoker so far, from level 3. Its colour depends on the Wizard's
## own (CharacterSheet.spell_colours).
const SCHOOLS := {
	"Evoker": {"colour": "", "spells": {},
		"text": "From level 3. You gain Red, or Black if you had Red. Sculpt Spells: your area spells never hurt friends. Potent Cantrip: a dodged Red cantrip still does half. Overcharge (level 5): a die in a Red spell's Mana Roll that rolls its highest rolls again, once. Evocation Savant: copying Red spells comes cheaper, once there are spells to copy."},
	"Abjurer": {"colour": "", "spells": {},
		"text": "From level 3. You gain White (no White Arcane spells yet). Arcane Ward: your first spell of level 1 or more each camp weaves a ward of 2 x your level + WIS, eight times over, that takes damage before you; each later spell mends it by twice its level, eight times over. Projected Ward (level 5): once every 4s, it takes a blow meant for a friend near you. Alteration isn't in the game yet."},
	"Bladesinger": {"colour": "", "spells": {},
		"text": "From level 3. Light armour of any class, and one one-handed weapon you choose. Bladesong: WIS times a node, for 30s, more Defense, 15% quicker, and heavy blows don't break your concentration; not in heavier armour, with a shield or a heavy weapon. Extra Attack (level 5): mid-song, a blow that lands makes your next cantrip within 2s instant."},
}
const CALLINGS := {"Paladin": OATHS, "Cleric": DOMAINS, "Ranger": HUNTS, "Wizard": SCHOOLS}
## Which spells each class draws on, and the colours it always has.
const SOURCES := {"Paladin": "Divine", "Cleric": "Divine", "Ranger": "Primordial", "Wizard": "Arcane"}
const COLOURS := {"Paladin": ["White"], "Cleric": ["White"], "Ranger": ["Green"], "Wizard": ["Blue"]}
## The Wizard's second colour, chosen at creation.
const WIZARD_COLOURS: Array[String] = ["Red", "Black"]
const RANGER_STYLES := {
	"Archery": "Your arrows and bolts do 10% more.",
	"Duelling": "+16 damage a blow with a one-handed weapon and no weapon in the other hand. A shield is fine.",
	"Two-Weapon Fighting": "With a Light weapon in each hand, every second light blow is your off hand's, and adds your DEX die.",
}
const ARCHERY := 1.1
const STYLES := {
	"Defence": "+1 Defense while you wear armour.",
	"Duelling": "+16 damage a blow with a one-handed weapon and no weapon in the other hand. A shield is fine.",
	"Great Weapon Fighting": "Heavy weapons hit harder, as if 1s and 2s on their dice were rolled again.",
	"Protection": "Shield up, when a foe within 2m swings at a friend within 2m of you, the blow does half, and your shield's guard pays for it. Every 3s.",
}
const PROTECT_REACH := 2.0
const PROTECT_EVERY := 3.0
const ENMITY := 1.2
const ENMITY_ALONE := 2.0           ## no other foe this close, or the Oath of Enmity doesn't help
const AURA_REACH := 3.0
const AURA_PER := 0.1               ## per ATT Mod Value, at least 1

## The class tables, by level from 1: class mana dice, highest spell level, cantrips, and spells
## known (Paladin) or prepared (Cleric).
const TABLES := {
	"Paladin": {"mana": [0, 1, 1, 1, 2], "level": [0, 1, 1, 1, 2], "cantrips": [0, 1, 1, 2, 2], "spells": [0, 2, 3, 3, 4]},
	"Cleric": {"mana": [2, 2, 3, 3, 4], "level": [1, 1, 2, 2, 3], "cantrips": [3, 3, 3, 4, 4], "spells": [2, 3, 4, 5, 6]},
	"Ranger": {"mana": [0, 1, 1, 1, 2], "level": [0, 1, 1, 1, 2], "cantrips": [0, 1, 1, 2, 2], "spells": [0, 2, 3, 3, 4]},
	"Wizard": {"mana": [2, 2, 3, 3, 4], "level": [1, 1, 2, 2, 3], "cantrips": [3, 3, 3, 4, 4], "spells": [2, 3, 4, 5, 6]},
}
const WARD_PER := 0.05                   ## Ward: per point of the Mana Roll
const WARD_MOST := 0.6
const MIRRORS := 3
const MUDDLED := 1.5                     ## Hushing Word: how much longer its wind-ups and recoveries
const QUICK := 0.75                      ## Quickening: what its wind-ups and recoveries take
const QUICK_STEPS := 1.25
const SHROUD_SEES := 2.0                 ## Starless Shroud: foes nearer than this still see you
const BLINK := 9.0
const ADEPT_GLOW := 0.8                  ## Source Adept: a shorter glow to dodge
const GLOWMOSS := 1.2                    ## Glowmoss Dust: what blows on a lit foe do
const RESILIENT := 2.0                   ## Nature's Resilience: DR
const GALE_PUSH := 7.0
const SLAYS: Array[String] = ["Bloomspawn", "Demon", "Dragon", "Spirit", "Undead"]
## What Primeval Awareness tells of.
const PRIMEVAL: Array[String] = ["Beast", "Bloomspawn", "Demon", "Dragon", "Spirit", "Undead"]
const CHANNEL_USES := [0, 1, 1, 1, 2]   ## the Cleric's Channel Divinity, by level
const SACRED_EVERY := TURN               ## Sacred Strike: once a turn
const FRIGHTENED := MINUTE               ## Destroy the Profane
const HEARTH_DREAD := 0.8                ## Hearthguard: what of the dread a friend nearby takes in
const HEARTH_REACH := 3.0
const SOFTER := 0.8                      ## Searing Daylight: what the undead's blows keep in it
const SPIRIT_EVERY := TURN
const SPIRIT_DIE := 13.5                 ## 3d8


static func known(id: String) -> bool:
	return DIVINE.has(id)


static func spell_name(id: String) -> String:
	return DIVINE[id].name


static func cost(id: String) -> int:
	return int(DIVINE[id].level)


static func table(job: String, column: String, level: int) -> int:
	return int(TABLES[job][column][level - 1]) if TABLES.has(job) else 0


static func casts_spells(job: String) -> bool:
	return TABLES.has(job)


## A class's Fighting Styles: the Paladin's or the Ranger's. Empty for anyone else.
static func styles(job: String) -> Dictionary:
	return {"Paladin": STYLES, "Ranger": RANGER_STYLES}.get(job, {})


## The spells a caster of this class, Oath or Domain and level could choose, best first: cantrips or
## levelled spells. What the Oath or Domain gives isn't chosen.
## extra: colours the sheet adds, the Wizard's second and the Evoker's (CharacterSheet.spell_colours).
static func open_to(job: String, calling: String, level: int, cantrips: bool, extra: Array = []) -> Array[String]:
	var colours: Array = COLOURS.get(job, ["White"]) + [String(CALLINGS[job].get(calling, {}).get("colour", ""))] + extra
	var gifts := granted(job, calling, 5)
	var out: Array[String] = []
	for id in PREFERRED:
		var spell: Dictionary = DIVINE[id]
		if String(spell.get("source", "Divine")) != SOURCES.get(job, "Divine"):
			continue
		if id in gifts or not Array(String(spell.colour).split(" or ")).any(func(c: String) -> bool: return c in colours):
			continue
		if (int(spell.level) == 0) == cantrips and int(spell.level) <= table(job, "level", level):
			out.append(id)
	return out


## What the Oath or Domain gives by this level.
static func granted(job: String, calling: String, level: int) -> Array[String]:
	var out: Array[String] = []
	if not CALLINGS.has(job):
		return out
	var given: Dictionary = CALLINGS[job].get(calling, {}).get("spells", {})
	for at: int in given:
		if level >= at:
			out.append_array(given[at])
	return out


# --- The pool ---

static func ready_dice(f: Fighter) -> int:
	return maxi(f.mana_dice - f.mana_tapped - corrupt(f) - burned(f), 0)


static func corrupt(f: Fighter) -> int:
	return int(f.spent.get("mana_corrupt", 0))


static func burned(f: Fighter) -> int:
	return int(f.spent.get("mana_burned", 0))


static func affordable(f: Fighter, id: String) -> bool:
	return not known(id) or ready_dice(f) >= cost(id)


## Spend this many Ready dice: churn the Corrupt ones first, then roll. Returns the Mana Roll.
static func spend(f: Fighter, dice: int) -> int:
	if dice <= 0:
		return 0
	var burns: Array[int] = []
	var total := _specialised
	var sour := Heritage.has(f, "Sour Mana")
	for i in corrupt(f):
		if f.rng.randi_range(1, f.mana_sides) == 1:
			burns.append(_burn(f))
		elif sour:
			total += Heritage.SOUR  # Sour Mana: a Corrupt die that churns adds to the roll
	var soured := 0
	var rolls: Array[int] = []
	for i in mini(dice, ready_dice(f)):
		var roll := f.rng.randi_range(1, f.mana_sides)
		if roll == 1 and Heritage.has(f, "Void Conduit") and not f.spent.has("void_conduit"):
			f.spent["void_conduit"] = 1  # once between camps, before it corrupts
			roll = f.rng.randi_range(1, f.mana_sides)
			Events.feature_used.emit(f, f, "VOID CONDUIT", MANA)
		rolls.append(roll)
		total += roll
		if _overcharge and roll == f.mana_sides:
			total += f.rng.randi_range(1, f.mana_sides)  # the Evoker's Overcharge: once, and it can't sour
		if roll <= (Heritage.SOUR if sour else 1):
			soured += 1
			f.spent["mana_corrupt"] = corrupt(f) + 1
		else:
			f.mana_tapped += 1
	Enchants.mana_spent(f)  # Mana-Bound
	f.calm = 0.0
	Events.feature_used.emit(f, f, "MANA %d%s" % [total, " (CORRUPT)" if soured else ""], Color("b98ad9") if soured else MANA)
	_tell(f, _spell if not _spell.is_empty() else "Mana", rolls, total, soured, burns)
	return total


## The spell being cast, for the dice on screen. Set by `cast`.
static var _spell := ""


## Mana dice on screen: the caster's HUD shows the roll, and everyone hears of Corrupt dice and burns.
static func _tell(f: Fighter, what: String, rolls: Array[int], total: int, soured: int, burns: Array[int]) -> void:
	Events.mana_rolled.emit(f, {"what": what, "rolls": rolls, "sides": f.mana_sides, "total": total, "soured": soured,
		"corrupt": corrupt(f), "ready": ready_dice(f), "burns": burns})


## A Corrupt die burns: 2d10 + 10 - ESS, past armour and resistance, and it's gone until camp.
## Returns what it did, in tabletop points.
static func _burn(f: Fighter) -> int:
	f.spent["mana_corrupt"] = maxi(corrupt(f) - 1, 0)
	f.spent["mana_burned"] = burned(f) + 1
	var hurt := maxi(f.rng.randi_range(1, 10) + f.rng.randi_range(1, 10) + 10 - int(f.data.get("ess", 10)), 0)
	if Heritage.has(f, "Burn-Proof"):
		hurt = floori(hurt / 2.0)
	Events.feature_used.emit(f, f, "MANA BURN", Color("e0402c"))
	if hurt > 0:
		f.take_pure(hurt * HeroKits.HP_SCALE)
	return hurt


## Refocus: the ESS modifier die's worth of Tapped dice back (a d4 with no bonus). Trained in Refresh, never
## fewer than the skill's dice (2 Trained, 3 Adept, 4 Expert). A Sorcerer's Innate Well returns one more, and a
## Bloodstone Pendant one more again, once a long rest. Corrupt and Burned dice don't come back this way.
static func refocus(f: Fighter) -> String:
	if f.mana_tapped <= 0:
		return "Refocus can't clean a Corrupt die" if corrupt(f) > 0 else "Your mana is all there"
	var back := maxi(f.rng.randi_range(1, refocus_die(f)), refresh_dice(f)) + refocus_extra(f)
	back = mini(back, f.mana_tapped)
	f.mana_tapped -= back
	f.cooldowns["steady_ally"] = maxf(f.cooldown_left("steady_ally"), SHARED_WAIT)
	Events.feature_used.emit(f, f, "+%d MANA" % back, MANA)
	return ""


const REFRESH := "ESS (Refresh)"
const STEADY_DC := 15
const STEADY_REACH := 2.5
const SHARED_WAIT := 2.0      ## Refocus and Steady Ally wait this long after each other
const STEADY_AGAIN := 6.0     ## seconds before the same friend can be steadied again (once a round)


## Steady Ally: a hand on the friend beside you with the most Tapped dice; a DC 15 ESS (Refresh) roll gives
## them back the steadier's Refresh dice. Corrupt and Burned dice stay. Refocus waits a moment after.
static func steady_ally(f: Fighter) -> String:
	if refresh_dice(f) <= 0:
		return "You aren't Trained in Refresh"
	var friend: Fighter = null
	for other in AbilityRunner.to_heal(f, STEADY_REACH):
		if other != f and other.is_up() and other.mana_tapped > 0 and float(other.spent.get("steadied", 0.0)) <= Time.get_ticks_msec() / 1000.0 \
				and (friend == null or other.mana_tapped > friend.mana_tapped):
			friend = other
	if friend == null:
		return "Nobody beside you has mana to steady"
	friend.spent["steadied"] = Time.get_ticks_msec() / 1000.0 + STEADY_AGAIN
	f.cooldowns["refocus"] = maxf(f.cooldown_left("refocus"), SHARED_WAIT)  # not both in one turn
	var sheet := _sheet(f)
	var mod := Rulebook.mod_value(sheet.score("ESS"))
	var total := f.rng.randi_range(1, 20) + (signi(mod) * f.rng.randi_range(1, absi(mod) * 2) if mod != 0 else 0) \
		+ f.rng.randi_range(1, [4, 6, 8, 10][mini(sheet.skill_tier(REFRESH), 4) - 1])
	if total < STEADY_DC:
		Events.feature_used.emit(f, friend, "STEADY FAILS", MANA)
		return ""
	var back := mini(refresh_dice(f), friend.mana_tapped)
	friend.mana_tapped -= back
	Events.feature_used.emit(f, friend, "+%d MANA" % back, MANA)
	return ""


static func _sheet(f: Fighter) -> CharacterSheet:
	return CharacterSheet.from_dict(f.data.sheet) if f.data.has("sheet") else null


## The ESS modifier die's sides, or 4 when ESS gives no bonus.
static func refocus_die(f: Fighter) -> int:
	var sheet := _sheet(f)
	var value := Rulebook.mod_value(sheet.score("ESS")) if sheet else 0
	return value * 2 if value > 0 else 4


## The Refresh skill's dice: tier + 1 while Trained, else 0.
static func refresh_dice(f: Fighter) -> int:
	var sheet := _sheet(f)
	var tier := sheet.skill_tier(REFRESH) if sheet else 0
	return tier + 1 if tier > 0 else 0


static func refocus_extra(f: Fighter) -> int:
	var sheet := _sheet(f)
	var more := 1 if sheet and sheet.job == "Sorcerer" else 0  # Innate Well
	if f.pack and "Bloodstone Pendant" in f.pack.worn_names() and not f.spent.has("bloodstone"):
		f.spent["bloodstone"] = 1  # once a long rest: camping gives it back
		more += 1
	return more


## Out of the fight for a while, spent dice come back.
static func settle(f: Fighter, delta: float) -> void:
	if f.mana_tapped <= 0 or not f.is_up():
		return
	f.calm_check -= delta
	if f.calm_check > 0.0:
		return
	f.calm_check = 0.5
	f.calm = 0.0 if watched(f) else f.calm + 0.5
	if f.calm >= CALM_AFTER:
		f.mana_tapped = 0
		Events.feature_used.emit(f, f, "MANA BACK", MANA)


# --- Concentration ---

## Hold `id`, ending whatever was held: `effect` on each of `on`.
static func focus(f: Fighter, id: String, on: Array[Fighter], effect: String) -> void:
	lose_focus(f)
	f.concentrating = id
	f.focus_effect = effect
	f.focus_on = on
	f.add_effect("concentrating", float(DIVINE[id].get("lasts", MINUTE)))


static func lose_focus(f: Fighter) -> void:
	if f.concentrating.is_empty():
		return
	for other in f.focus_on:
		if is_instance_valid(other):
			other.effects.erase(f.focus_effect)
	f.concentrating = ""
	f.focus_effect = ""
	f.focus_on = []
	f.effects.erase("concentrating")


static func holding(f: Fighter, id: String) -> bool:
	return f.concentrating == id and f.has_effect("concentrating")


# --- Casting ---

## Overcharge: the spell being cast is an Evoker's Red one.
static var _overcharge := false
## Mana Specialization: what the spell being cast adds to its Mana Roll.
static var _specialised := 0


## "" when it worked, or why it didn't. Mana is spent only once there's someone to cast it on.
static func cast(f: Fighter, id: String) -> String:
	_overcharge = f.feature("overcharge") > 0.0 and String(DIVINE[id].colour).contains("Red")
	_specialised = Talents.mana_bonus(f, String(DIVINE[id].get("colour", "")))
	_spell = spell_name(id)
	var problem := _cast(f, id)
	_overcharge = false
	_specialised = 0
	_spell = ""
	if problem.is_empty():
		Sfx.play(Sfx.cast_for(String(DIVINE[id].get("colour", ""))), f, -8.0)
		ArcanePaths.on_cast(f, id)  # Arcane Ward
	return problem


static func _cast(f: Fighter, id: String) -> String:
	if not affordable(f, id):
		return "Not enough mana for %s" % spell_name(id)
	var spell: Dictionary = Talents.as_cast(f, DIVINE[id])  # Spell Duelist
	if spell.get("calm", false) and watched(f):
		return "%s needs a quiet moment" % spell_name(id)
	if spell.get("camp", false):
		return "%s is cast at camp" % spell_name(id)
	match id:
		"lesser_wonder":
			var spot := AbilityRunner._aim_spot(f, spell.range)
			Events.noise.emit(spot, 12.0, null)
			Events.feature_used.emit(f, f, "A WONDER", WHITE)
		"prayer_of_mending":
			var roll := spend(f, 2)
			var healed := AbilityRunner.to_heal(f, spell.range)
			healed.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.max_hp - a.hp > b.max_hp - b.hp)
			for friend in healed.slice(0, 6):
				friend.heal(roll * HeroKits.HP_SCALE + f.feature("divine_healer") + heal_bonus(f, id))
				Domains.blessed_healer(f, friend, id)
			Events.say("%s prays over %d" % [f.display_name, mini(healed.size(), 6)], WHITE)
		"guardian_spirits":
			f.spirit_roll = spend(f, 3)
			f.spirit_waits = {}
			f.add_effect("guardian_spirits", float(spell.lasts))
			focus(f, id, [f] as Array[Fighter], "guardian_spirits")
			Events.feature_used.emit(f, f, "GUARDIAN SPIRITS", WHITE)
		"searing_daylight":
			spend(f, 3)
			f.add_effect("daylight", INF)
			Events.say("Daylight pours from %s" % f.display_name, WHITE)
		"wall_of_hearthfire":
			HearthWall.raise(f, spend(f, 3))
			focus(f, id, [f] as Array[Fighter], "hearthfire")
			f.add_effect("hearthfire", MINUTE)
		"holy_flame":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to burn"
			glow(f, foe, func(victim: Fighter) -> void:
				victim.take_damage((SMITE_DIE * HeroKits.HP_SCALE + Domains.sunlit(f)) * f.vigour(), f, "Radiant"))
		"word_of_radiance":
			var foes := AbilityRunner.foes_within(f, spell.range)
			if foes.is_empty():
				return "Nobody close enough"
			for foe in foes:
				glow(f, foe, func(victim: Fighter) -> void:
					victim.take_damage((3.5 * HeroKits.HP_SCALE + Domains.sunlit(f)) * f.vigour(), f, "Radiant"))
		"hearthflame":
			_bolt(f, id, 4.5 + Domains.sunlit(f) / HeroKits.HP_SCALE, "Heat", RED, 0)
		"guiding_bolt":
			_bolt(f, id, 7.0, "Radiant", WHITE, spend(f, 1))
		"bless":
			var blessed: Array[Fighter] = [f]
			var near := AbilityRunner.friends_within(f, spell.range).filter(func(o: Fighter) -> bool: return o != f)
			near.sort_custom(func(a: Fighter, b: Fighter) -> bool: return f.flat_distance(a) < f.flat_distance(b))
			blessed.append_array(near.slice(0, 2))
			spend(f, 1)
			for friend in blessed:
				friend.add_effect("blessed", MINUTE)
			focus(f, id, blessed, "blessed")
			Events.say("%s blesses %d" % [f.display_name, blessed.size()], WHITE)
		"command":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to command"
			var word := command_word(f)
			spend(f, 1)
			Events.feature_used.emit(f, foe, word.to_upper() + "!", WHITE)
			glow(f, foe, func(victim: Fighter) -> void: _obey(f, victim, word))
		"mend_wounds":
			var patient := _patient(f, spell.range, false)
			if patient == null:
				return "Nobody beside you is hurt"
			var amount := (spend(f, 1) + SOURCE_PB) * HeroKits.HP_SCALE + f.feature("divine_healer") + heal_bonus(f, id)
			patient.heal(amount)
			Domains.blessed_healer(f, patient, id)
			Events.feature_used.emit(f, patient, "+%d" % roundi(amount), WHITE)
		"sanctuary":
			var ward := _patient(f, spell.range, true)
			spend(f, 1)
			ward.add_effect("sanctuary", MINUTE)
			Events.feature_used.emit(f, ward, "SANCTUARY", WHITE)
		"shield_of_faith":
			var ward := _patient(f, spell.range, true)
			spend(f, 1)
			ward.add_effect("shield_of_faith", MINUTE)
			focus(f, id, [ward] as Array[Fighter], "shield_of_faith")
			Events.feature_used.emit(f, ward, "SHIELD OF FAITH", WHITE)
		"searing_smite":
			f.seared = spend(f, 1)
			f.add_effect("searing", MINUTE)
			focus(f, id, [f] as Array[Fighter], "searing")
		"hold_fast":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to hold"
			if not String(foe.data.get("race", "")) in HUMANOID:
				return "Hold Fast binds only the peoples"
			spend(f, 2)
			glow(f, foe, func(victim: Fighter) -> void:
				victim.add_effect("held", MINUTE)
				focus(f, id, [victim] as Array[Fighter], "held")
				_keep_holding(f, victim))
		"spirit_weapon":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to fight"
			SpiritWeapon.summon(f, foe, spend(f, 2))
			Events.feature_used.emit(f, foe, "SPIRIT WEAPON", WHITE)
		"mold_earth":
			WildPatch.lay(f, "mold", _spot(f, spell.range), "")
			Events.feature_used.emit(f, f, "MOLD EARTH", GREEN)
		"guidance":
			var friend := f
			for other in AbilityRunner.friends_within(f, spell.range):
				if other != f and (friend == f or f.flat_distance(other) < f.flat_distance(friend)):
					friend = other
			friend.add_effect("guidance", TURN)
			Events.feature_used.emit(f, friend, "GUIDANCE", GREEN)
		"gale_burst":
			var foes := AbilityRunner.foes_within(f, spell.range).filter(func(foe: Fighter) -> bool:
				return f.forward().dot(f.global_position.direction_to(foe.global_position) * Vector3(1, 0, 1)) > 0.5)
			if foes.is_empty():
				return "Nobody in front of you"
			var roll := spend(f, 1)
			var hurt := (7.0 + roll) * HeroKits.HP_SCALE * f.vigour()
			for foe: Fighter in foes:
				glow(f, foe, func(victim: Fighter) -> void:
					victim.take_magic(hurt, f, "Crush")
					victim.velocity += f.global_position.direction_to(victim.global_position) * Vector3(1, 0, 1) * GALE_PUSH * control_share(victim)
					victim.stagger(0.6 * control_share(victim)),
					func(victim: Fighter) -> void: victim.take_magic(hurt * 0.5, f, "Crush"))
		"ground_tremor":
			var foes := AbilityRunner.foes_within(f, spell.range)
			if foes.is_empty():
				return "Nobody close enough"
			var roll := spend(f, 1)
			var hurt := (3.5 + roll) * HeroKits.HP_SCALE * f.vigour()
			for foe: Fighter in foes:
				glow(f, foe, func(victim: Fighter) -> void:
					victim.take_magic(hurt, f, "Crush")
					if victim.is_up():
						victim.stagger(1.5 * control_share(victim)),
					func(victim: Fighter) -> void: victim.take_magic(hurt * 0.5, f, "Crush"))
			Events.feature_used.emit(f, f, "GROUND TREMOR", GREEN)
		"glowmoss_dust":
			var spot := _spot(f, spell.range)
			var foes := AbilityRunner.foes_within(f, spell.range + WildPatch.RADIUS).filter(func(foe: Fighter) -> bool:
				return foe.global_position.distance_to(spot) <= WildPatch.RADIUS + 0.5)
			spend(f, 1)
			focus(f, id, [] as Array[Fighter], "glowmoss")
			WildPatch.lay(f, "glowmoss", spot, id)
			for foe: Fighter in foes:
				glow(f, foe, func(victim: Fighter) -> void:
					if holding(f, id):
						victim.add_effect("glowmoss", MINUTE)
						victim.lurking = false
						f.focus_on.append(victim))
		"grasping_roots":
			var spot := _spot(f, spell.range)
			spend(f, 1)
			focus(f, id, [] as Array[Fighter], "")
			var patch := WildPatch.lay(f, "roots", spot, id)
			for foe: Fighter in AbilityRunner.foes_within(f, spell.range + WildPatch.RADIUS):
				if foe.global_position.distance_to(spot) <= WildPatch.RADIUS + 0.5:
					glow(f, foe, func(victim: Fighter) -> void: patch.hold(victim))
		"spike_growth":
			spend(f, 2)
			focus(f, id, [] as Array[Fighter], "")
			WildPatch.lay(f, "spikes", _spot(f, spell.range), id)
		"natural_healing":
			var patient := _patient(f, spell.range, false)
			if patient == null:
				return "Nobody beside you is hurt"
			var amount := (9.0 + spend(f, 1)) * HeroKits.HP_SCALE + heal_bonus(f, id)
			patient.heal(amount)
			Domains.blessed_healer(f, patient, id)
			Events.feature_used.emit(f, patient, "+%d" % roundi(amount), GREEN)
		"natures_resilience":
			var ward := _patient(f, spell.range, true)
			spend(f, 2)
			ward.add_effect("resilient", INF)
			focus(f, id, [ward] as Array[Fighter], "resilient")
			Events.feature_used.emit(f, ward, "NATURE'S RESILIENCE", GREEN)
		"kindle":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to kindle"
			var hurt := (7.0 + spend(f, 1)) * HeroKits.HP_SCALE * f.vigour()
			glow(f, foe, func(victim: Fighter) -> void:
				victim.take_damage(hurt, f, "Heat")
				victim.add_effect("burn", ABLAZE * 2.0)
				Events.feature_used.emit(f, victim, "ABLAZE", RED),
				func(victim: Fighter) -> void: victim.take_damage(hurt * 0.5, f, "Heat"))
		"overheat":
			var foe := Domains.overheat_target(f, spell.range)
			if foe == null:
				return "Nobody there with metal to heat"
			Domains.overheat(f, foe, spend(f, 2))
		"elemental_protection":
			spend(f, 3)
			Domains.protect(f, id)
		"rekindle_life":
			var friend := Domains.rekindle_target(f, spell.range)
			if friend == null:
				return "Nobody beside you died in the last 30 seconds"
			spend(f, 3)
			Domains.rekindle(f, friend)
		"spark_lance":
			_bolt(f, id, 3.5, "Heat", RED, 0, {}, {"potent": f.feature("potent") > 0.0})
		"frost_needle":
			_bolt(f, id, 2.5, "Cold", BLUE, 0, {"slowed": TURN})
		"charged_edge":
			f.add_effect("charged", TURN)
			Events.feature_used.emit(f, f, "CHARGED EDGE", RED)
		"void_lash":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to lash"
			glow(f, foe, func(victim: Fighter) -> void:
				victim.take_damage(3.5 * HeroKits.HP_SCALE * f.vigour(), f, "Eldritch")
				victim.add_effect("festering", TURN))
		"glimmer":
			f.add_effect("glimmer", INF)
			Events.feature_used.emit(f, f, "GLIMMER", BLUE)
		"arcane_darts":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to strike"
			var roll := spend(f, 1)
			for k in 3:
				_bolt(f, id, 3.5, "Disruption", BLUE, roll if k == 0 else 0, {}, {"seek": foe}, k * 0.12)
		"burning_fan":
			_burst(f, id, f.global_position, spell.range, true, 7.0 + spend(f, 1), "Heat", 0.0)
		"thunder_clap":
			_burst(f, id, f.global_position, spell.range, true, 7.0 + spend(f, 1), "Disruption", GALE_PUSH)
		"shatter_note":
			_burst(f, id, _spot(f, spell.range), 3.0, false, 10.5 + spend(f, 2), "Disruption", 0.0)
		"fireburst":
			_burst(f, id, _spot(f, spell.range), 6.0, false, 21.0 + spend(f, 3), "Heat", 0.0)
		"grip_of_shadow":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to clutch"
			var roll := spend(f, 1)
			foe.take_damage(roll * HeroKits.HP_SCALE * f.vigour(), f, "Eldritch")
			glow(f, foe, func(victim: Fighter) -> void:
				victim.add_effect("rooted", TURN * control_share(victim))
				Events.feature_used.emit(f, victim, "GRIPPED", BLACK))
		"lull":
			var spot := _spot(f, spell.range)
			var pool := (13.5 + spend(f, 1)) * HeroKits.HP_SCALE
			var near := AbilityRunner.foes_within(f, spell.range + 3.0).filter(func(foe: Fighter) -> bool:
				return foe.global_position.distance_to(spot) <= 3.0 and not foe.has_effect("sleep"))
			near.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.hp < b.hp)
			var slept := 0
			for foe: Fighter in near:
				if foe.hp > pool:
					break
				pool -= foe.hp
				foe.add_effect("sleep", MINUTE)
				slept += 1
			Events.say("%s falls asleep" % ("Nobody" if slept == 0 else "%d foe%s" % [slept, "" if slept == 1 else "s"]), BLUE)
		"ward":
			f.ward_roll = spend(f, 1)
			f.add_effect("warding", TURN)
			Events.feature_used.emit(f, f, "WARD %d" % f.ward_roll, BLUE)
		"blink_step":
			spend(f, 2)
			var dir := f.intent.move.normalized() if f.intent.move.length() > 0.2 else f.forward()
			dir.y = 0.0
			var from := f.global_position + Vector3.UP * 0.8
			var hit := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * (BLINK + 0.6), 1))
			var reach := maxf(from.distance_to(hit.position) - 0.6, 0.0) if hit else BLINK
			f.global_position += dir * minf(reach, BLINK)
			f.target = null
		"hushing_word":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to hush"
			spend(f, 2)
			glow(f, foe, func(victim: Fighter) -> void:
				victim.add_effect("muddled", MINUTE)
				focus(f, id, [victim] as Array[Fighter], "muddled")
				_keep_muddled(f, victim))
		"mirror_self":
			spend(f, 2)
			f.mirrors = MIRRORS
			f.add_effect("mirrored", MINUTE)
			Events.feature_used.emit(f, f, "MIRROR SELF", BLUE)
		"scorching_rays":
			var roll := spend(f, 2)
			for k in 3:
				_bolt(f, id, 5.0, "Heat", RED, roll if k == 0 else 0, {}, {}, k * 0.15)
		"starless_shroud":
			spend(f, 2)
			f.add_effect("shroud", MINUTE)
			focus(f, id, [f] as Array[Fighter], "shroud")
			Events.feature_used.emit(f, f, "STARLESS SHROUD", BLACK)
		"dispelling_touch":
			var friend := _patient(f, spell.range, true)
			for other in AbilityRunner.friends_within(f, spell.range):
				if other != f and other.effects.keys().any(func(e: String) -> bool: return e in DISPELLED):
					friend = other
			spend(f, 3)
			for effect: String in DISPELLED:
				friend.effects.erase(effect)
			var unmade := 0
			for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
				if trap.armed and trap.is_ward() and trap.global_position.distance_to(f.global_position) < spell.range + 1.0:
					trap.disable()
					unmade += 1
			Events.feature_used.emit(f, friend, "DISPELLED" if unmade == 0 else "%d WARD%s UNMADE" % [unmade, "" if unmade == 1 else "S"], BLUE)
		"quickening":
			var friend := f
			for other in AbilityRunner.friends_within(f, spell.range):
				if other != f and (friend == f or f.flat_distance(other) < f.flat_distance(friend)):
					friend = other
			spend(f, 3)
			friend.add_effect("quickened", MINUTE)
			focus(f, id, [friend] as Array[Fighter], "quickened")
			Events.feature_used.emit(f, friend, "QUICKENING", BLUE)
		"warding_bond":
			var friend: Fighter = null
			for other in AbilityRunner.friends_within(f, spell.range):
				if other != f and (friend == null or other.hp / other.max_hp < friend.hp / friend.max_hp):
					friend = other
			if friend == null:
				return "Nobody beside you to bind"
			spend(f, 2)
			friend.bonded_to = f
			friend.add_effect("warded", INF)
			Events.feature_used.emit(f, friend, "WARDING BOND", WHITE)
	if id in ["holy_flame", "word_of_radiance", "hearthflame", "guiding_bolt", "command", "hold_fast", "spirit_weapon",
			"gale_burst", "ground_tremor", "glowmoss_dust", "grasping_roots", "spike_growth", "mold_earth", "spark_lance", "frost_needle",
			"void_lash", "arcane_darts", "burning_fan", "thunder_clap", "shatter_note", "fireburst", "grip_of_shadow", "lull", "hushing_word", "scorching_rays", "kindle", "overheat"]:
		f.effects.erase("sanctuary")  # a harmful spell ends your own
	return ""


## What a healing spell adds: Disciple of Life, and the Stargazer's Chalice.
static func heal_bonus(f: Fighter, id: String) -> float:
	return Domains.disciple(f, id) + (f.feature("quarry") if f.feature("chalice") > 0.0 else 0.0) + Enchants.blessed(f)  # Blessed


## Where a patch of ground goes: on the target, if it's in reach, else where the caster aims.
static func _spot(f: Fighter, reach: float) -> Vector3:
	if is_instance_valid(f.target) and f.flat_distance(f.target) <= reach:
		return f.target.global_position
	return AbilityRunner._aim_spot(f, reach)


## Is any foe near enough aware of this hero? Some spells want a quiet moment.
static func watched(f: Fighter) -> bool:
	return AbilityRunner.foes_within(f, AWARE_REACH).any(func(foe: Fighter) -> bool: return not foe.is_unaware())


## The word Command speaks, from the way the caster's stick leans.
static func command_word(f: Fighter) -> String:
	var lean := f.intent.move
	lean.y = 0.0
	if lean.length() < 0.3:
		return "Halt"
	lean = lean.normalized()
	var ahead := lean.dot(f.forward())
	var right := lean.dot(f.global_basis.x)
	if absf(ahead) >= absf(right):
		return "Approach" if ahead > 0.0 else "Grovel"
	return "Flee" if right > 0.0 else "Drop"


static func _obey(f: Fighter, foe: Fighter, word: String) -> void:
	var share := control_share(foe) * (SHRUG if String(foe.data.get("race", "")) in Enemies.SPEECHLESS else 1.0)
	match word:
		"Halt":
			foe.add_effect("rooted", 2.0 * share)
		"Grovel":
			foe.stagger(1.5 * share)
		"Drop":
			foe.add_effect("dropped", TURN * share)
		"Flee":
			foe.commanded_by = f
			foe.add_effect("commanded_flee", TURN * share)
		"Approach":
			var spot := foe.global_position + foe.global_position.direction_to(f.global_position) * minf(PULL, maxf(foe.flat_distance(f) - 1.2, 0.0))
			foe.create_tween().tween_property(foe, "global_position", spot, 0.3)


## Elite foes and bosses shake off control in half the time.
static func control_share(foe: Fighter) -> float:
	return SHRUG if foe.data.get("elite", false) or foe.data.has("nemesis") or foe.data.get("boss", false) else 1.0


## The fallen first, then whoever has lost most. With `anyone`, yourself if nobody's hurt.
static func _patient(f: Fighter, reach: float, anyone: bool) -> Fighter:
	var patient: Fighter = null
	for hero in AbilityRunner.to_heal(f, reach):
		if patient == null or hero.needs_help() and not patient.needs_help() or hero.max_hp - hero.hp > patient.max_hp - patient.hp:
			patient = hero
	if patient and (anyone or patient.needs_help() or patient.max_hp - patient.hp >= 1.0):
		return patient
	return f if anyone else null


## A save: the foe glows, and lands it unless it dodges first. `slipped`, if given, is what
## happens to one that dodged: half, for most.
static func glow(f: Fighter, foe: Fighter, then: Callable, slipped := Callable()) -> void:
	var lasts := GLOW * (ADEPT_GLOW if f.feature("source_adept") > 0.0 else 1.0)  # Source Adept
	foe.add_effect("glowing", lasts + 0.1)
	foe.effects.erase("slipped")
	foe.rig.flash()
	foe.get_tree().create_timer(lasts, false, true).timeout.connect(func() -> void: land(f, foe, then, slipped))


static func land(f: Fighter, foe: Fighter, then: Callable, slipped := Callable()) -> void:
	if not is_instance_valid(foe) or not foe.is_up() or not is_instance_valid(f):
		return
	foe.effects.erase("glowing")
	if foe.has_effect("slipped"):
		Events.feature_used.emit(f, foe, "SLIPS IT", Color("8d8a80"))
		if slipped.is_valid():
			slipped.call(foe)
		return
	then.call(foe)


## effects: on a clean hit. extra: more for the shot (seek, potent). after: seconds to wait first.
static func _bolt(f: Fighter, id: String, dice: float, type: String, color: Color, roll: int, effects := {}, extra := {}, after := 0.0) -> void:
	if after > 0.0:
		f.get_tree().create_timer(after, false, true).timeout.connect(func() -> void:
			if is_instance_valid(f) and f.is_up():
				_bolt(f, id, dice, type, color, roll, effects, extra))
		return
	var a := Attack.new()
	a.ranged = true
	a.dir = Dir.TOP
	a.damage = (dice + roll) * HeroKits.HP_SCALE * f.vigour() + Enchants.potent(f)  # Potent
	a.type = type
	a.stagger = 0.4
	a.reach = Enchants.reach(f, Talents.shot_reach(f, float(DIVINE[id].range)))  # Spell Duelist, Spell Sniper; Far-Reaching
	a.special_name = spell_name(id)
	a.shot = {"speed": 24.0, "range": a.reach, "noise": 6.0, "color": color, "effects": effects, "magic": true, "spell": id}
	a.shot.merge(extra)
	if extra.has("seek"):
		a.unblockable = true  # Arcane Darts: never miss
		a.sure = true
		a.seeking = true
	Projectile.loose(f, a)


## A bolt found its mark.
static func bolt_hit(f: Fighter, victim: Fighter, id: String) -> void:
	match id:
		"guiding_bolt":
			victim.add_effect("guided", TURN)
		"hearthflame":
			for friend in AbilityRunner.friends_within(victim, 1.6):
				if friend.faction == f.faction:
					friend.temp_hp = maxf(friend.temp_hp, (2.0 if int(f.data.get("level", 1)) >= 5 else 1.0) * HeroKits.HP_SCALE)
					break


## Hold Fast: every few seconds the held foe may break it.
static func _keep_holding(f: Fighter, foe: Fighter) -> void:
	if not holding(f, "hold_fast") or not is_instance_valid(foe) or not foe.has_effect("held") or not foe.is_up():
		return
	foe.add_effect("rooted", HOLD_EVERY + 0.1)
	foe.get_tree().create_timer(HOLD_EVERY * control_share(foe), false, true).timeout.connect(func() -> void:
		if f.rng.randf() < HOLD_BREAKS:
			foe.effects.erase("rooted")
			lose_focus(f)
			Events.feature_used.emit(foe, foe, "BREAKS FREE", Color("8d8a80"))
		else:
			_keep_holding(f, foe))


## A melee blow landed: Divine Smite, and a held Searing Smite.
static func on_hit(f: Fighter, victim: Fighter, swing: Attack) -> void:
	if swing.ranged or not victim.is_up() and victim.state != Fighter.State.DOWNED:
		return
	if swing.feat == "divine_smite":
		var dice := mini(ready_dice(f), int(f.feature("smite_dice")))
		if dice > 0:
			var roll := spend(f, dice)
			var extra := SMITE_DIE * dice + roll + (SMITE_DIE if String(victim.data.get("race", "")) in UNHOLY else 0.0) \
				+ (f.feature("superiority") / HeroKits.HP_SCALE if f.feature("blade_saint") > 0.0 else 0.0)  # Blade Saint
			Events.feature_used.emit(f, victim, "SMITE", WHITE)
			victim.take_damage(extra * HeroKits.HP_SCALE * f.vigour(), f, "Radiant")
	if f.has_effect("charged") and victim.is_up():
		f.effects.erase("charged")  # Charged Edge
		Events.feature_used.emit(f, victim, "CHARGED EDGE", RED)
		victim.take_damage(2.5 * HeroKits.HP_SCALE * f.vigour(), f, "Shock")
		victim.add_effect("unparrying", TURN)
	if f.has_effect("searing") and victim.is_up():
		Events.feature_used.emit(f, victim, "SEARING SMITE", RED)
		victim.take_damage((SEAR_DIE + f.seared) * HeroKits.HP_SCALE * f.vigour(), f, "Heat")
		victim.add_effect("burn", ABLAZE)
		lose_focus(f)


# --- What a hero's state changes about blows ---

## Armour from spells on this fighter: Shield of Faith, Warding Bond.
static func armour_bonus(f: Fighter) -> float:
	var defense := (FAITH_ARMOUR if f.has_effect("shield_of_faith") else 0.0) + (BOND_ARMOUR if f.has_effect("warded") else 0.0) + WarPaths.defense(f) \
		+ ArcanePaths.defense(f)
	return defense * HeroKits.ARMOUR_PER_DEFENSE


## How much faster harmful effects wear off on this hero: Bless, and a Paladin's Aura of Protection.
static func easing(f: Fighter) -> float:
	var ease := BLESS_EASE if f.has_effect("blessed") else 0.0
	if f.faction == Fighter.Faction.PARTY:
		ease += aura(f)
	return 1.0 + ease


## The best Aura of Protection over this hero, as a share.
static func aura(f: Fighter) -> float:
	var best := 0.0
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.feature("aura") > 0.0 and other.is_up() and not other.has_effect("sleep") \
				and other.flat_distance(f) <= AURA_REACH:
			best = maxf(best, other.feature("aura"))
	return best


## Protection: a Paladin with a shield up beside them both turns half the blow, and their shield's
## guard pays for it. What's left of the damage.
static func protect(source: Fighter, victim: Fighter, damage: float) -> float:
	if victim.faction != Fighter.Faction.PARTY or not is_instance_valid(source) or not source.is_hostile_to(victim):
		return damage
	for guard: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if guard == victim or guard.faction != victim.faction or not guard.protects or not guard.has_effect("shield_up") \
				or guard.protect_wait > 0.0 or not guard.is_up():
			continue
		if guard.flat_distance(victim) <= PROTECT_REACH and guard.flat_distance(source) <= PROTECT_REACH + 0.5:
			guard.protect_wait = PROTECT_EVERY
			guard.shield_guard = maxf(guard.shield_guard - damage * 0.5, 0.0)
			Events.feature_used.emit(guard, victim, "PROTECTED", WHITE)
			return damage * 0.5
	return damage


# --- The Cleric ---

## A short rest: a node secured. Channel Divinity comes back, and Corrupt dice are clean again.
static func short_rest(f: Fighter) -> void:
	arcane_recovery(f)
	Tricks.rest(f)
	f.spent.erase("channel")
	f.spent.erase("mana_corrupt")
	f.mana_tapped = 0


static func channel_left(f: Fighter) -> bool:
	return float(f.spent.get("channel", 0.0)) < f.feature("channel")


## Destroy the Profane: the undead near you glow, and those that fail run from you. At level 5 the
## ordinary ones are destroyed instead.
static func destroy_the_profane(f: Fighter) -> String:
	if not channel_left(f):
		return "Channel Divinity is spent until you rest"
	var dead := AbilityRunner.foes_within(f, 9.0).filter(func(foe: Fighter) -> bool: return String(foe.data.get("race", "")) in UNHOLY)
	if dead.is_empty():
		return "No undead near enough"
	f.use_up("channel", 1.0)
	Events.say("%s presents the holy symbol" % f.display_name, WHITE)
	for foe: Fighter in dead:
		glow(f, foe, func(victim: Fighter) -> void:
			if f.feature("destroys") > 0.0 and not victim.data.get("elite", false):
				Events.feature_used.emit(f, victim, "DESTROYED", WHITE)
				victim.take_damage(victim.max_hp * 5.0, f, "Radiant")
			else:
				victim.commanded_by = f
				victim.add_effect("frightened", FRIGHTENED * control_share(victim))
				Events.feature_used.emit(f, victim, "FRIGHTENED", WHITE))
	return ""


## Warmth of Home, the Hearth's Channel Divinity: every friend near you heals, and the cold lets go.
static func warmth_of_home(f: Fighter) -> String:
	if not channel_left(f):
		return "Channel Divinity is spent until you rest"
	f.use_up("channel", 1.0)
	for friend in AbilityRunner.to_heal(f, 9.0):
		friend.heal(f.feature("warmth"))
		friend.effects.erase("slowed")
		Events.feature_used.emit(f, friend, "+%d" % roundi(f.feature("warmth")), RED)
	return ""


## Guardian Spirits: foes close by are slowed, and burn as they come in and every few seconds.
static func tend_spirits(f: Fighter, delta: float) -> void:
	for foe: Fighter in f.spirit_waits.keys():
		f.spirit_waits[foe] -= delta
		if not is_instance_valid(foe) or f.spirit_waits[foe] <= 0.0 and f.flat_distance(foe) > DIVINE.guardian_spirits.range:
			f.spirit_waits.erase(foe)
	for foe in AbilityRunner.foes_within(f, DIVINE.guardian_spirits.range):
		foe.add_effect("slowed", 0.3)
		if f.spirit_waits.get(foe, 0.0) > 0.0:
			continue
		f.spirit_waits[foe] = SPIRIT_EVERY
		var half := 0.5 if foe.state == Fighter.State.DODGE else 1.0
		foe.take_damage((SPIRIT_DIE + f.spirit_roll) * HeroKits.HP_SCALE * half * f.vigour(), f, "Radiant")


## Within the light of someone's Searing Daylight?
static func in_daylight(f: Fighter) -> bool:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.has_effect("daylight") and other.is_up() and other.flat_distance(f) <= DIVINE.searing_daylight.range:
			return true
	return false


## Hearthguard: a Hearth Cleric of level 4 close by.
static func hearthguarded(f: Fighter) -> bool:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and (other.feature("hearthguard") > 0.0 or other.feature("herald") > 0.0) and other.is_up() \
				and other.flat_distance(f) <= HEARTH_REACH:
			return true
	return false


# --- The Ranger ---

## Primeval Awareness: a mana die, and the land says which kinds of creature are in this dungeon,
## but not where or how many.
static func primeval_awareness(f: Fighter) -> String:
	if ready_dice(f) < 1:
		return "Not enough mana to read the land"
	var kinds: Array[String] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction != f.faction and other.state != Fighter.State.DEAD:
			_note_kind(kinds, ClassFeatures.kind_of(other.data))
	if Run.map != null:
		for node: Dictionary in Run.map.nodes:
			if node.get("status", 0) != DungeonMap.Status.SECURED:
				for id: String in Enemies.DATA:
					if String(Enemies.DATA[id].get("race", "")) == String(node.get("race", "")):
						_note_kind(kinds, ClassFeatures.kind_of(Enemies.DATA[id]))
	spend(f, 1)
	var said := "nothing but people" if kinds.is_empty() else ", ".join(kinds.map(func(k: String) -> String: return k if k in ["Bloomspawn", "Undead"] else k + "s"))
	Events.say("The land speaks of %s" % said, GREEN)
	return ""


static func _note_kind(kinds: Array[String], kind: String) -> void:
	if kind in PRIMEVAL and not kind in kinds:
		kinds.append(kind)


# --- The Wizard ---

## What Dispelling Touch ends.
const DISPELLED: Array[String] = ["burn", "bleed", "slowed", "root", "rooted", "hobbled", "exposed", "dropped", "poison", "blinded",
	"cheap_shot", "held", "muddled", "glowmoss", "festering", "frightened", "commanded_flee"]


## A Red area spell's burst: everyone in it glows, and takes `dice` (and the Mana Roll in it) eight
## times over, half if they dodge. Friends too, unless the Evoker sculpts it. ahead: a cone in front.
static func _burst(f: Fighter, id: String, centre: Vector3, radius: float, ahead: bool, dice: float, type: String, push: float) -> void:
	var hurt := dice * HeroKits.HP_SCALE * f.vigour() + Enchants.potent(f)  # Potent
	for other in caught(f, centre, radius, ahead):
		var part := FriendlyFire.share(f, other) if other.faction == f.faction else 1.0
		glow(f, other, func(victim: Fighter) -> void:
			victim.take_damage(hurt * part, f, type)
			if push > 0.0 and victim.is_up() and not WarPaths.steadfast(victim):
				victim.velocity += centre.direction_to(victim.global_position) * Vector3(1, 0, 1) * push * control_share(victim)
				victim.stagger(0.6 * control_share(victim)),
			func(victim: Fighter) -> void: victim.take_damage(hurt * part * 0.5, f, type))
	Events.feature_used.emit(f, f, spell_name(id).to_upper(), RED)


## Who a Wizard's area spell catches: foes, and friends unless the Evoker's Sculpt Spells spares them.
static func caught(f: Fighter, centre: Vector3, radius: float, ahead: bool) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other == f or not other.is_up() or other.pacified:
			continue
		var friend := other.faction == f.faction
		if friend and f.feature("sculpt") > 0.0 or not friend and not f.is_hostile_to(other):
			continue
		var flat := (other.global_position - centre) * Vector3(1, 0, 1)
		if flat.length() > radius or ahead and f.forward().dot(flat.normalized()) < 0.5:
			continue
		out.append(other)
	return out


## Hushing Word: every few seconds the muddled foe may shake it off.
static func _keep_muddled(f: Fighter, foe: Fighter) -> void:
	foe.get_tree().create_timer(TURN * control_share(foe), false, true).timeout.connect(func() -> void:
		if not holding(f, "hushing_word") or not is_instance_valid(foe) or not foe.has_effect("muddled") or not foe.is_up():
			return
		if f.rng.randf() < HOLD_BREAKS:
			lose_focus(f)
			Events.feature_used.emit(foe, foe, "SHAKES IT OFF", Color("8d8a80"))
		else:
			_keep_muddled(f, foe))


## Starless Shroud: is this hero inside a friend's darkness?
static func shrouded(f: Fighter) -> bool:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.has_effect("shroud") and other.is_up() and other.flat_distance(f) <= DIVINE.starless_shroud.range:
			return true
	return false


## Arcane Recovery: a node secured gives back a Burned die, two at level 5, once between camps.
static func arcane_recovery(f: Fighter) -> void:
	if f.feature("arcane_recovery") <= 0.0 or f.spent.has("arcane_recovered") or burned(f) <= 0:
		return
	var back := mini(int(f.feature("arcane_recovery")), burned(f))
	f.spent["mana_burned"] = burned(f) - back
	f.spent["arcane_recovered"] = 1
	Events.feature_used.emit(f, f, "ARCANE RECOVERY", MANA)
