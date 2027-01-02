class_name Talents
## Talents: what a hero picks up besides their class, chosen at the level 4 Improvement.
## A sheet keeps each as "id" or "id:choice" (CharacterSheet.talents): the choice is a weapon, a
## colour, a damage type, a class, or the attribute it raised. Passive, all but Chef's treats.

## list: General, Magic, Martial or Technical. level and scores: what it takes. casts: Spellcasting.
## scores_any: one of these is enough. tongues: languages known (Talents.tongues).
## choice: what's picked with it. raise: the attributes it can raise by 1 (all of them for "both").
## again: it can be taken more than once.
const DATA := {
	"attribute_increase": {"name": "Attribute Score Increase", "list": "General", "level": 4, "again": true,
		"text": "+2 to one attribute and +1 to another, or +1 to three. None past 20."},
	"toughness": {"name": "Toughness", "list": "General",
		"text": "3 more HP for every level you have, and an extra d12 Hit Die (two from level 5)."},
	"quartermaster": {"name": "Quartermaster", "list": "General", "choice": "class", "again": true,
		"text": "Simple weapons, shields and armour of another class. Again for the same class: a step further."},
	"durable": {"name": "Durable", "list": "General",
		"text": "Fallen, you bleed out a third more slowly."},
	"resilience": {"name": "Resilience", "list": "General", "level": 4, "raise": Rulebook.ATTRIBUTES,
		"text": "+1 to an attribute. Conditions of its kind (body, mind or spirit) last a quarter less on you."},
	"arcanist": {"name": "Arcanist", "list": "Magic", "casts": true,
		"text": "One more die in your Mana Pool."},
	"combat_casting": {"name": "Combat Casting", "list": "Magic",
		"text": "A heavy blow doesn't break your Concentration."},
	"war_caster": {"name": "War Caster", "list": "Magic", "level": 4, "casts": true, "raise": ["CON", "cast"], "both": true,
		"text": "+1 CON and +1 to your casting attribute. A heavy blow doesn't break your Concentration, nor does a broken guard."},
	"mana_specialization": {"name": "Mana Specialization", "list": "Magic", "casts": true, "choice": "colour", "again": true,
		"text": "Draw on one more colour of mana, and its spells roll 1 higher on the Mana Roll."},
	"elemental_adept": {"name": "Elemental Adept", "list": "Magic", "casts": true, "choice": "type", "again": true,
		"text": "Your spells of one damage type ignore resistance to it."},
	"spell_duelist": {"name": "Spell Duelist", "list": "Magic", "casts": true,
		"text": "Spells you shoot reach twice as far, and spells of touch reach 4.5m."},
	"spell_sniper": {"name": "Spell Sniper", "list": "Magic", "level": 4, "casts": true, "scores_any": {"WIS": 13, "ATT": 13}, "raise": ["WIS", "ATT"],
		"text": "+1 WIS or ATT. Spells you shoot reach 15m further."},
	"elemental_savant": {"name": "Elemental Savant", "list": "Magic", "casts": true, "choice": "type", "again": true,
		"text": "When a heavy blow lands on you or a friend within 18m, a mana die turns its damage into your type, if they resist that and not the blow's own. Once every 6s."},
	"ritualist": {"name": "Ritualist", "list": "Magic", "casts": true,
		"text": "Buy any ritual of your Source, no higher than you cast, at a town's outfitter for its Market Price: you know it from then on."},
	"spiritual_fortitude": {"name": "Spiritual Fortitude", "list": "Magic",
		"text": "Once a minute, chains, a curse or Blight that lands on you is shrugged off at once. Under one of them, 1 Luck every 6s."},
	"armor_expert": {"name": "Armor Expert", "list": "Martial", "scores": {"STR": 13},
		"text": "+1 Defense in Medium or Heavy armour, and blows push you back half as far."},
	"shield_mastery": {"name": "Shield Mastery", "list": "Martial", "level": 4,
		"text": "Your raised shield holds half as much again, a blow it stops shoves the attacker back, and bursts and traps do half to you behind it."},
	"weapon_discipline": {"name": "Weapon Discipline", "list": "Martial", "choice": "weapon", "again": true,
		"text": "With one kind of weapon: +2 damage, and temporary HP when it fells a foe. Again for the same weapon: it stacks."},
	"defensive_duelist": {"name": "Defensive Duelist", "list": "Martial", "level": 4, "raise": ["DEX"],
		"text": "+1 DEX. With a Finesse weapon in hand, you can parry a little later."},
	"slasher": {"name": "Slasher", "list": "Martial", "level": 4, "raise": ["STR", "DEX"],
		"text": "+1 STR or DEX. Your Slash hits slow the foe for a moment."},
	"impaler": {"name": "Impaler", "list": "Martial", "level": 4, "raise": ["STR", "DEX"],
		"text": "+1 STR or DEX. Your Pierce hits go a little deeper."},
	"bludgeoner": {"name": "Bludgeoner", "list": "Martial", "level": 4, "raise": ["STR", "CON"],
		"text": "+1 STR or CON. Your Crush hits knock the foe back a step, every few seconds."},
	"furious_charge": {"name": "Furious Charge", "list": "Martial",
		"text": "Sprint into a blow with a weapon that isn't Light: it hits harder and drives the foe back."},
	"physical_fortitude": {"name": "Physical Fortitude", "list": "Martial",
		"text": "Once a minute, a hold, a slow, poison or bleeding that lands on you is shrugged off at once. Blows push you back half as far. Under any condition, 1 Luck every 6s."},
	"critical_training": {"name": "Critical Training", "list": "Martial",
		"text": "One melee blow in twenty is a critical: double damage."},
	"heavy_weapon_mastery": {"name": "Heavy Weapon Mastery", "list": "Martial", "level": 4,
		"text": "With a Heavy weapon: a critical makes your next swing come twice as fast, and every few seconds a heavy blow goes through resistance."},
	"opportunist": {"name": "Opportunist", "list": "Martial",
		"text": "Your blows on a staggered foe do 15% more."},
	"sentry": {"name": "Sentry", "list": "Martial", "level": 4, "raise": ["STR", "DEX", "PER"],
		"text": "+1 STR, DEX or PER. A foe you hit while it attacks someone else is rooted a moment."},
	"vanguard_tactics": {"name": "Vanguard Tactics", "list": "Martial",
		"text": "A foe winding up at someone else is open to you: your blow adds your Arsenal PB and slows it."},
	"dual_wielder": {"name": "Dual Wielder", "list": "Martial", "level": 4, "scores": {"STR": 13, "DEX": 13}, "raise": ["STR", "DEX"],
		"text": "+1 STR or DEX. The off hand's blow with two weapons is half as strong again."},
	"hand_to_hand": {"name": "Hand-to-Hand", "list": "Martial",
		"text": "Whatever holds you takes your STR in Crush each second, and you wriggle free twice as fast."},
	"mage_slayer": {"name": "Mage Slayer", "list": "Martial", "level": 4, "raise": ["STR"],
		"text": "+1 STR. Any blow of yours spoils a monster's wind-up, and you hit anything that casts a little harder."},
	"drill_routine": {"name": "Drill Routine", "list": "Martial",
		"text": "Your pack is sized as if your STR were 5 higher, and once between camps a secured place takes off a point of Exhaustion."},
	"field_medic": {"name": "Field Medic", "list": "Technical",
		"text": "You stabilize a fallen friend twice as fast, and First Aid takes half the time."},
	"inspiring_leader": {"name": "Inspiring Leader", "list": "Technical", "level": 4, "scores": {"INT": 13, "CHA": 13}, "raise": ["INT", "CHA"],
		"text": "+1 INT or CHA. At every camp, a few words give the whole party temporary HP."},
	"dungeon_dweller": {"name": "Dungeon Dweller", "list": "Technical",
		"text": "You spot traps from further off, disarm them faster, and take half their damage."},
	"quick": {"name": "Quick", "list": "Technical",
		"text": "Out of Medium and Heavy armour, you move a tenth faster."},
	"speedy": {"name": "Speedy", "list": "Technical", "level": 4, "scores": {"DEX": 15}, "raise": ["DEX", "CON"],
		"text": "+1 DEX or CON, and you move a tenth faster in anything."},
	"skulker": {"name": "Skulker", "list": "Technical", "level": 4, "scores": {"DEX": 13}, "raise": ["DEX", "PER"],
		"text": "+1 DEX or PER. You move more quietly, and in the dark you see traps close by as if by torchlight."},
	"actor": {"name": "Actor", "list": "Technical", "raise": ["CHA"],
		"text": "+1 CHA. Your first good answer in a parley lands half as well again."},
	"personality_mimic": {"name": "Personality Mimic", "list": "Technical", "tongues": 3,
		"text": "Good answers in a parley land a quarter better, half again in their own tongue, and you half-follow words you don't know."},
	"scrutinous": {"name": "Scrutinous", "list": "Technical", "level": 4, "scores_any": {"INT": 13, "PER": 13},
		"text": "Every PER skill goes up a tier."},
	"horizon_walker": {"name": "Horizon Walker", "list": "Technical",
		"text": "Your first point of Exhaustion doesn't touch you, and the road tires the party a point less a leg."},
	"aware": {"name": "Aware", "list": "Technical",
		"text": "Nothing catches you off guard: a spider dropping on you doesn't daze you."},
	"covert": {"name": "Covert", "list": "Technical",
		"text": "As a fight breaks out, a smoke pellet: you vanish for 3s. Once every half minute."},
	"comrade": {"name": "Comrade", "list": "Technical",
		"text": "A foe you hit takes 15% more from a friend's next blow, for 4s."},
	"chef": {"name": "Chef", "list": "Technical", "raise": ["CON"],
		"text": "+1 CON. Every camp you cook two treats: eat one for temporary HP of your Crafting PB."},
	"touch_of_luck": {"name": "Touch of Luck", "list": "Technical",
		"text": "A blow turned aside or a condition landing gives you 2 Luck, not 1. Over 5, your Luck rolls over to a d4 + 1."},
	"bountiful_luck": {"name": "Bountiful Luck", "list": "Technical",
		"text": "A natural 20 on a check gives the friend with least Luck 1. Over 5, roll twice for the reset and keep the better; a reroll for Luck rolls twice too. Your Luck can save a friend's check once theirs runs out."},
}

const MARTIAL: Array[String] = ["Fighter", "Paladin", "Ranger", "Rogue"]
const MAGIC: Array[String] = ["Cleric", "Paladin", "Ranger", "Wizard"]
const TYPES: Array[String] = ["Cold", "Curse", "Disruption", "Eldritch", "Heat", "Psychic", "Radiant", "Shock", "Soul", "Toxic"]
const MOST := 20                    ## no attribute past this

## What an AI companion takes at level 4, in order. One that isn't open gives way to Toughness, then Durable.
const DEFAULTS := {
	"Fighter": ["weapon_discipline", "toughness"],
	"Paladin": ["armor_expert", "toughness"],
	"Cleric": ["combat_casting", "toughness"],
	"Rogue": ["skulker", "field_medic"],
	"Ranger": ["weapon_discipline", "quick"],
	"Wizard": ["arcanist", "war_caster"],
}

const TOUGH := 3                    ## HP a level
const DURABLE := 0.67               ## how fast the Durable bleed out
const DISCIPLINE := 2.0             ## damage, before HeroKits.HP_SCALE
const SHIELD_HOLDS := 1.5
const SHIELD_SHOVE := 4.0
const SHOVE_EVERY := 2.0
const DUELIST := 1.5                ## the parry window
const SLASHED_FOR := 2.0
const SLASHED := 0.8                ## the pace a slashed foe keeps
const IMPALED := 1.1
const BLUDGEON_PUSH := 5.0
const BLUDGEON_EVERY := 3.0
const CHARGE_FOR := 0.8             ## seconds a sprint stays a charge
const CHARGE_PUSH := 7.0
const MEDIC := 2.0                  ## tending speed
const MEDIC_CAST := 0.5
const DWELLER_SIGHT := 1.5
const DWELLER_DISARM := 0.75
const DWELLER_HURT := 0.5
const QUICK := 1.1
const SKULKER_NOISE := 0.8
# The second batch
## Conditions by what withstands them: the body, the mind or the spirit (Resilience, the Fortitudes).
const KINDS := {
	"body": ["slowed", "root", "rooted", "grabbed", "poison", "bleed", "hobbled", "slashed", "webbed"],
	"mind": ["frightened", "muddled", "blinded", "dread"],
	"spirit": ["chained", "festering", "blighted", "cursed"],
}
const KIND_OF := {"STR": "body", "DEX": "body", "CON": "body", "INT": "mind", "PER": "mind", "CHA": "mind",
	"ATT": "spirit", "ESS": "spirit", "WIS": "spirit"}
const FORTITUDE := {"physical_fortitude": "body", "spiritual_fortitude": "spirit"}
const SHRUG_EVERY := 60.0
const SAVANT_BLOW := 0.2           ## Elemental Savant: a blow of at least this share of the health is worth a die
const SAVANT_REACH := 18.0
const SAVANT_EVERY := 6.0
const RESILIENT := 0.75
const CRIT_TRAINED := 0.05
const FOLLOW_THROUGH := 0.5         ## Heavy Weapon Mastery: the next swing's wind-up after a critical
const MASTERY_EVERY := 6.0
const OPPORTUNIST := 1.15
const VANGUARD_SLOW := 2.0
const SENTRY_ROOT := 1.0
const TWIN := 1.5
const MAGE_SLAYER := 1.0            ## damage, before HeroKits.HP_SCALE
const DRILL_STR := 5
const ACTOR := 1.5
const MIMIC := 1.25
const MIMIC_OWN_TONGUE := 1.5
const MIMIC_GRASP := 0.25
const COVERT := 3.0
const COVERT_EVERY := 30.0
const COMRADE := 1.15
const COMRADE_FOR := 4.0
const SPELL_TOUCH := 4.5            ## Spell Duelist: a touch spell's reach...
const TOUCH_UNDER := 2.4            ## ...for any this short
const SNIPER_REACH := 15.0
const TREATS := 2


static func title(id: String) -> String:
	return String(DATA.get(id, {}).get("name", id))


## "id:choice" -> "id".
static func id_of(entry: String) -> String:
	return entry.get_slice(":", 0)


static func choice_of(entry: String) -> String:
	return entry.get_slice(":", 1) if entry.contains(":") else ""


## How a sheet's Talent reads: "Weapon Discipline (Longsword)".
static func label(entry: String) -> String:
	var choice := choice_of(entry)
	return title(id_of(entry)) + (" (%s)" % choice if choice else "")


## The lists a class can choose from.
static func lists_for(job: String) -> Array[String]:
	var out: Array[String] = ["General", "Technical"]
	if job in MARTIAL:
		out.append("Martial")
	if job in MAGIC:
		out.append("Magic")
	return out


## Why this hero can't take it, or "".
static func refusal(sheet: CharacterSheet, id: String) -> String:
	var t: Dictionary = DATA[id]
	if not id in family(sheet):  # a Family Talent: anyone of the Line can take it
		if not String(t.list) in lists_for(sheet.job):
			return "not a %s's" % sheet.job
		var unmet := unmet(sheet, id)
		if not unmet.is_empty():
			return unmet
	if not t.get("again", false) and sheet.has_talent(id):
		return "taken"
	if t.has("choice") and choices(sheet, id).is_empty():
		return "nothing left to choose"
	return ""


## What it takes that this hero doesn't have: level, scores, Spellcasting. "" if nothing.
static func unmet(sheet: CharacterSheet, id: String) -> String:
	var t: Dictionary = DATA[id]
	if sheet.level < int(t.get("level", 1)):
		return "takes level %d" % int(t.level)
	for attribute: String in t.get("scores", {}):
		if sheet.score(attribute) < int(t.scores[attribute]):
			return "takes %s %d" % [attribute, int(t.scores[attribute])]
	var any: Dictionary = t.get("scores_any", {})
	if not any.is_empty() and not any.keys().any(func(a: String) -> bool: return sheet.score(a) >= int(any[a])):
		return "takes %s" % " or ".join(any.keys().map(func(a: String) -> String: return "%s %d" % [a, int(any[a])]))
	if tongues(sheet) < int(t.get("tongues", 0)):
		return "takes %d languages" % int(t.tongues)
	if t.get("casts", false) and not sheet.casts():
		return "takes Spellcasting"
	return ""


## The Family Talents of the hero's Line (Legacy): theirs to take whatever their class or scores.
static func family(sheet: CharacterSheet) -> Array:
	if sheet.line.is_empty():
		return []
	return Run.bloodlines.get(sheet.line, {}).get("talents", [])


## Every Talent this hero could take now, in the catalogue's order.
static func open_for(sheet: CharacterSheet) -> Array[String]:
	var out: Array[String] = []
	for id: String in DATA:
		if refusal(sheet, id).is_empty():
			out.append(id)
	return out


## What can be picked with it: weapons, colours, damage types, classes. Empty if nothing's picked.
static func choices(sheet: CharacterSheet, id: String) -> Array[String]:
	var out: Array[String] = []
	var taken := sheet.talent_choices(id)
	match String(DATA[id].get("choice", "")):
		"weapon":
			out = weapons(sheet)  # the same one again stacks
		"colour":
			for c: String in Rulebook.colours():
				if c != "Gold" and not c in taken:
					out.append(c)
		"type":
			for type in TYPES:
				if not type in taken:
					out.append(type)
		"class":
			for job: String in HeroKits.KITS:
				if job != sheet.job and taken.count(job) < 3:
					out.append(job)
	return out


## The weapons this hero can use, from their own Arsenal and any Quartermaster's.
static func weapons(sheet: CharacterSheet) -> Array[String]:
	var out: Array[String] = []
	var jobs: Array[String] = [sheet.job]
	jobs.append_array(sheet.talent_choices("quartermaster"))
	for job in jobs:
		var gear: Dictionary = Rulebook.classes().get(job, {}).get("gear", {})
		for name: String in gear:
			if Catalog.is_weapon(gear[name]) and not name in out and sheet.can_use(name):
				out.append(name)
	return out


## The attributes it raises, or offers to: "cast" is the hero's casting attribute.
static func raises(sheet: CharacterSheet, id: String) -> Array[String]:
	var out: Array[String] = []
	for attribute: String in DATA[id].get("raise", []):
		var real := sheet.casting_attribute() if attribute == "cast" else attribute
		if not real in out:
			out.append(real)
	return out


## Languages a hero knows: Madaic, their people's own, and Skritt once the party follows half of it.
static func tongues(sheet: CharacterSheet) -> int:
	return 1 + int(sheet.language != "Madaic") + int(Run.lexicon != null and Run.lexicon.fluency("goblin") >= 0.5)


## The temporary HP an Inspiring Leader gives at camp, before HeroKits.HP_SCALE.
static func inspiration(sheet: CharacterSheet) -> int:
	for entry in sheet.talents:
		if id_of(entry) == "inspiring_leader":
			return sheet.level + maxi(sheet.value(choice_of(entry) if choice_of(entry) in Rulebook.ATTRIBUTES else "CHA"), 0)
	return 0


# --- In play ---

static func has(f: Fighter, id: String) -> bool:
	for entry: String in f.data.get("talents", []):
		if id_of(entry) == id:
			return true
	return false


static func count(f: Fighter, id: String, choice: String) -> int:
	return Array(f.data.get("talents", [])).count("%s:%s" % [id, choice])


## Elemental Savant: a blow from a foe or a trap that's worth a mana die (a fifth of the health, or the last of
## it) turns into the type that lets the most of it off, if a Savant within reach has a die ready. Returns the type.
static func savant(f: Fighter, amount: float, type: String, source: Fighter) -> String:
	if f.faction != Fighter.Faction.PARTY or type.is_empty() or source and source.faction == f.faction:
		return type
	if amount < f.max_hp * SAVANT_BLOW and amount < f.hp + f.temp_hp:
		return type
	var level := f.get_parent() as NodeLevel
	if level == null:
		return type
	var best := type
	var best_share := f.type_share(type, source)
	var by: Fighter = null
	for friend: Fighter in level.heroes:
		if not friend.is_up() or friend.flat_distance(f) > SAVANT_REACH or Spells.ready_dice(friend) <= 0 or float(friend.war_waits.get("savant", 0.0)) > 0.0:
			continue
		for entry: String in friend.data.get("talents", []):
			if id_of(entry) != "elemental_savant":
				continue
			var share := f.type_share(choice_of(entry), source)
			if share < best_share:
				best = choice_of(entry)
				best_share = share
				by = friend
	if by == null:
		return type
	WarPaths.ready(by, "savant", SAVANT_EVERY)
	Spells._spell = "Elemental Savant"
	Spells.spend(by, 1)
	Spells._spell = ""
	Events.feature_used.emit(by, f, "ELEMENTAL SAVANT: %s" % best.to_upper(), Spells.MANA)
	return best


## Durable: how fast a fallen hero bleeds out.
static func bleed(f: Fighter) -> float:
	return DURABLE if has(f, "durable") else 1.0


## Field Medic: how fast this hero stabilizes someone.
static func tending(by: Fighter) -> float:
	return MEDIC if by and has(by, "field_medic") else 1.0


## War Caster: a broken guard leaves Concentration be.
static func keeps_focus(f: Fighter) -> bool:
	return has(f, "war_caster")


## Mana Specialization: what a spell of this colour adds to the Mana Roll.
static func mana_bonus(f: Fighter, colour: String) -> int:
	for entry: String in f.data.get("talents", []):
		if id_of(entry) == "mana_specialization" and colour.contains(choice_of(entry)):
			return 1
	return 0


## Elemental Adept: the source's spells go through resistance to this type.
static func pierces(source: Fighter, type: String) -> bool:
	return source != null and (count(source, "elemental_adept", type) > 0 or source.has_effect("mastered"))  # and Heavy Weapon Mastery


## Defensive Duelist: the parry window with a Finesse weapon.
static func parry_window(f: Fighter) -> float:
	return DUELIST if has(f, "defensive_duelist") and f.gear_tags.get("finesse", false) else 1.0


## Armor Expert and Physical Fortitude: how far blows push this hero.
static func knockback(f: Fighter) -> float:
	var out := 0.5 if has(f, "armor_expert") and String(f.gear_tags.get("armour", "None")) in ["Medium", "Heavy"] else 1.0
	return out * (0.5 if has(f, "physical_fortitude") else 1.0) * Heritage.knockback(f)  # the Shifter's Agile form


## Quick and Speedy.
static func speed(f: Fighter) -> float:
	var out := 1.0
	if has(f, "quick") and not String(f.gear_tags.get("armour", "None")) in ["Medium", "Heavy"]:
		out *= QUICK
	if has(f, "speedy"):
		out *= QUICK
	return out


## Furious Charge: a sprint stays a charge for a moment after.
static func tick(f: Fighter) -> void:
	if f.sprinting and has(f, "furious_charge"):
		f.add_effect("charging", CHARGE_FOR)


## Shield Mastery: bursts and traps behind a raised shield.
static func behind_shield(f: Fighter) -> float:
	return 0.5 if has(f, "shield_mastery") and f.has_effect("shield_up") else 1.0


## Shield Mastery: a blow the shield stops shoves the attacker back.
static func shield_shove(f: Fighter, source: Fighter) -> void:
	if not has(f, "shield_mastery") or source == null or not WarPaths.ready(f, "shield_shove", SHOVE_EVERY):
		return
	source.velocity += f.global_position.direction_to(source.global_position) * SHIELD_SHOVE
	Events.feature_used.emit(f, source, "SHIELD SHOVE", Color("c8c0a8"))


## Extra damage on a blow that lands: Impaler, Furious Charge, and the openings and marks of the second batch.
static func extra(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> float:
	if source == null:
		return damage
	damage = _openings(source, foe, swing, damage)
	if has(source, "impaler") and swing.type == "Pierce":
		damage *= IMPALED
	if has(source, "furious_charge") and source.has_effect("charging") and not swing.ranged and not source.gear_tags.get("light", false):
		source.effects.erase("charging")
		damage += float(source.data.get("arsenal_pbv", Rulebook.TRAINED)) * HeroKits.HP_SCALE
		foe.velocity += source.global_position.direction_to(foe.global_position) * CHARGE_PUSH
		Events.feature_used.emit(source, foe, "FURIOUS CHARGE", Color("e0913a"))
	return damage


## After the blow: Slasher, Bludgeoner and Mage Slayer.
static func landed(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source == null or not foe.is_up():
		return
	if has(source, "mage_slayer") and foe.state == Fighter.State.CAST and source.is_hostile_to(foe):
		foe.stagger(0.3)  # the wind-up is spoiled
		Events.feature_used.emit(source, foe, "SPOILED", Color("c8c0a8"))
	if has(source, "slasher") and swing.type == "Slash":
		foe.add_effect("slashed", SLASHED_FOR)
	if has(source, "bludgeoner") and swing.type == "Crush" and WarPaths.ready(source, "bludgeon", BLUDGEON_EVERY):
		foe.velocity += source.global_position.direction_to(foe.global_position) * BLUDGEON_PUSH
		Events.feature_used.emit(source, foe, "BLUDGEONED", Color("c8c0a8"))


## Weapon Discipline: temporary HP when the weapon fells a foe.
static func on_kill(source: Fighter, _foe: Fighter) -> void:
	if source == null:
		return
	var stacks := count(source, "weapon_discipline", String(source.gear_tags.get("main", "")))
	if stacks > 0:
		source.temp_hp = maxf(source.temp_hp, float(source.data.get("arsenal_pbv", Rulebook.TRAINED)) * stacks * HeroKits.HP_SCALE)


## Dungeon Dweller: a trap's damage, as this hero takes it.
static func trap_hurt(f: Fighter, amount: float) -> float:
	return amount * (DWELLER_HURT if has(f, "dungeon_dweller") else 1.0) * nimble(f)


## DEX (Agility): what's left of a trap's harm, and of how long it holds, slows or poisons you.
const NIMBLE: Array[float] = [1.0, 0.75, 0.6, 0.5]

static func nimble(f: Fighter) -> float:
	return NIMBLE[mini(int(f.data.get("agility", 0)), 3)]


## Inspiring Leader: at camp, the party's temporary HP.
static func camped(heroes: Array) -> void:
	var most := 0.0
	for hero: Fighter in heroes:
		most = maxf(most, float(hero.data.get("inspiration", 0)) * HeroKits.HP_SCALE)
	if most <= 0.0:
		return
	for hero: Fighter in heroes:
		if hero.is_up():
			hero.temp_hp = maxf(hero.temp_hp, most)
	Events.say("A few words by the fire: the party takes heart.", Color("e0913a"))


# --- The second batch ---

## Which of body, mind and spirit withstands this condition, or "".
static func kind_of(effect: String) -> String:
	for kind: String in KINDS:
		if effect in KINDS[kind]:
			return kind
	return ""


## The Fortitudes: once a minute a condition of their kind doesn't take. True if it's shrugged off.
static func shrugs(f: Fighter, effect: String) -> bool:
	var kind := kind_of(effect)
	if kind.is_empty() or f.faction != Fighter.Faction.PARTY:
		return false
	for id: String in FORTITUDE:
		if FORTITUDE[id] == kind and has(f, id) and WarPaths.ready(f, id, SHRUG_EVERY):
			Events.feature_used.emit(f, f, "SHRUGGED OFF", Color("c8c0a8"))
			return true
	return false


## Resilience: conditions of the raised attribute's kind last a quarter less.
static func resilient(f: Fighter, effect: String) -> float:
	var kind := kind_of(effect)
	if kind.is_empty():
		return 1.0
	for entry: String in f.data.get("talents", []):
		if id_of(entry) == "resilience" and KIND_OF.get(choice_of(entry), "") == kind:
			return RESILIENT
	return 1.0


## Critical Training: the chance a melee blow is a critical, on top of a Champion's.
static func crit_chance(f: Fighter) -> float:
	return CRIT_TRAINED if has(f, "critical_training") else 0.0


## A critical landed. Heavy Weapon Mastery: the next swing comes twice as fast.
static func critical(f: Fighter) -> void:
	if has(f, "heavy_weapon_mastery") and f.gear_tags.get("heavy_weapon", false):
		f.add_effect("follow_through", 2.0)


## Does something that casts: spells, or a monster's move with a wind-up.
static func casts(f: Fighter) -> bool:
	if not Array(f.data.get("mana", [])).is_empty():
		return true
	for flag: String in MonsterMoves.FLAGS:
		if f.data.get(flag, false):
			return true
	return false


## Openings: a foe busy with someone else, or staggered; a friend's mark; a mage; mastery of a Heavy weapon.
static func _openings(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> float:
	if not source.is_hostile_to(foe):
		return damage
	var elsewhere := not swing.ranged and foe.state == Fighter.State.WINDUP and is_instance_valid(foe.target) and foe.target != source
	if elsewhere and has(source, "vanguard_tactics"):
		damage += float(source.data.get("arsenal_pbv", Rulebook.TRAINED)) * HeroKits.HP_SCALE
		foe.add_effect("slowed", VANGUARD_SLOW)
		Events.feature_used.emit(source, foe, "VANGUARD", Color("e0913a"))
	if elsewhere and has(source, "sentry"):
		foe.add_effect("rooted", SENTRY_ROOT)
	if has(source, "opportunist") and foe.state == Fighter.State.STAGGER:
		damage *= OPPORTUNIST
	if has(source, "mage_slayer") and casts(foe):
		damage += MAGE_SLAYER * HeroKits.HP_SCALE
	if foe.has_effect("comraded") and foe.get_meta("comrade_by", null) != source:
		foe.effects.erase("comraded")
		damage *= COMRADE
	if has(source, "comrade") and source.faction == Fighter.Faction.PARTY:
		foe.add_effect("comraded", COMRADE_FOR)
		foe.set_meta("comrade_by", source)
	if has(source, "heavy_weapon_mastery") and swing.heavy and not swing.ranged and source.gear_tags.get("heavy_weapon", false) \
			and swing.type in foe.data.get("resists", []) and WarPaths.ready(source, "mastery", MASTERY_EVERY):
		source.add_effect("mastered", 0.2)  # this blow goes through resistance (pierces)
		Events.feature_used.emit(source, foe, "MASTERY", Color("e0913a"))
	return damage


## Dual Wielder: the off hand's blow.
static func twin(f: Fighter) -> float:
	return TWIN if has(f, "dual_wielder") else 1.0


## Horizon Walker: Exhaustion that doesn't touch this hero.
static func shrugged_exhaustion(f: Fighter) -> float:
	return 1.0 if has(f, "horizon_walker") else 0.0


## Horizon Walker in the party: what the road takes off each leg's Exhaustion.
static func road_spared(party: Array) -> float:
	for member: Dictionary in party:
		if member.get("alive", false) and Array(member.data.get("talents", [])).any(func(e: String) -> bool: return id_of(e) == "horizon_walker"):
			return 1.0
	return 0.0


## A place secured. Drill Routine: a point of Exhaustion off, once between camps.
static func secured(f: Fighter) -> void:
	if has(f, "drill_routine") and not f.spent.has("drill") and f.exhaustion > f.lasting():
		f.spent["drill"] = 1.0
		f.exhaustion = maxf(f.exhaustion - 1.0, f.lasting())
		Events.feature_used.emit(f, f, "DRILL ROUTINE", Color("9fc08a"))


## Covert: a fight breaks out, and every Covert hero vanishes in smoke.
static func fight_starts(heroes: Array) -> void:
	for hero: Fighter in heroes:
		if hero.is_up() and has(hero, "covert") and WarPaths.ready(hero, "covert", COVERT_EVERY):
			hero.add_effect("vanish", COVERT)
			hero.add_effect("smoked", COVERT)
			Events.feature_used.emit(hero, hero, "SMOKE PELLET", Color("9a9a9a"))


## Hand-to-Hand: each second held, the holder takes the hero's STR in Crush.
static func tick_held(victim: Fighter, delta: float) -> void:
	var holder := victim.held_by
	if holder == null or not has(victim, "hand_to_hand"):
		return
	var t := float(victim.get_meta("hand_to_hand", 0.0)) + delta
	if t >= 1.0:
		t -= 1.0
		holder.take_damage(maxf(float(victim.data.get("str_value", 1)), 1.0) * HeroKits.HP_SCALE, victim, "Crush")
	victim.set_meta("hand_to_hand", t)


## Hand-to-Hand: how much a wriggle counts.
static func wriggle(f: Fighter) -> float:
	return 2.0 if has(f, "hand_to_hand") else 1.0


## Spell Duelist and Spell Sniper: how far a spell you shoot goes.
static func shot_reach(f: Fighter, reach: float) -> float:
	if has(f, "spell_duelist"):
		reach *= 2.0
	if has(f, "spell_sniper"):
		reach += SNIPER_REACH
	return reach


## Spell Duelist: a spell of touch reaches further. Returns the spell as this caster casts it.
static func as_cast(f: Fighter, spell: Dictionary) -> Dictionary:
	var reach := float(spell.get("range", 0.0))
	if has(f, "spell_duelist") and reach > 0.0 and reach < TOUCH_UNDER:
		var out := spell.duplicate()
		out.range = SPELL_TOUCH
		return out
	return spell


## Actor and Personality Mimic: how well a good answer lands. first: the speaker's first good one.
static func parley_mult(hero: Fighter, race: String, first: bool) -> float:
	var out := 1.0
	if first and has(hero, "actor"):
		out *= ACTOR
	if has(hero, "personality_mimic"):
		out *= MIMIC_OWN_TONGUE if Lexicon.TONGUE.has(race) else MIMIC
	return out


## Personality Mimic: unknown words half followed.
static func grasp_bonus(hero: Fighter) -> float:
	return MIMIC_GRASP if has(hero, "personality_mimic") else 0.0


## Chef: a treat from the pack. "" if it was eaten, or why not.
static func eat_treat(f: Fighter) -> String:
	var left := int(f.data.get("treats", 0)) - int(f.spent.get("treats", 0))
	if left <= 0:
		return "No treats left until camp"
	f.spent["treats"] = float(f.spent.get("treats", 0)) + 1.0
	f.temp_hp = maxf(f.temp_hp, float(f.data.get("treat_hp", Rulebook.TRAINED)) * HeroKits.HP_SCALE)
	Events.feature_used.emit(f, f, "A TREAT (%d LEFT)" % (left - 1), Color("e0913a"))
	return ""
