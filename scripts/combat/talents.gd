class_name Talents
## Talents: what a hero picks up besides their class, chosen at the level 4 Improvement.
## A sheet keeps each as "id" or "id:choice" (CharacterSheet.talents): the choice is a weapon, a
## colour, a damage type, a class, or the attribute it raised. Passive, every one: no button.

## list: General, Magic, Martial or Technical. level and scores: what it takes. casts: Spellcasting.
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
	if t.get("casts", false) and not sheet.casts():
		return "takes Spellcasting"
	return ""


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
	return source != null and count(source, "elemental_adept", type) > 0


## Defensive Duelist: the parry window with a Finesse weapon.
static func parry_window(f: Fighter) -> float:
	return DUELIST if has(f, "defensive_duelist") and f.gear_tags.get("finesse", false) else 1.0


## Armor Expert: how far blows push this hero.
static func knockback(f: Fighter) -> float:
	return 0.5 if has(f, "armor_expert") and String(f.gear_tags.get("armour", "None")) in ["Medium", "Heavy"] else 1.0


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


## Extra damage on a blow that lands: Impaler and Furious Charge.
static func extra(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> float:
	if source == null:
		return damage
	if has(source, "impaler") and swing.type == "Pierce":
		damage *= IMPALED
	if has(source, "furious_charge") and source.has_effect("charging") and not swing.ranged and not source.gear_tags.get("light", false):
		source.effects.erase("charging")
		damage += float(source.data.get("arsenal_pbv", Rulebook.TRAINED)) * HeroKits.HP_SCALE
		foe.velocity += source.global_position.direction_to(foe.global_position) * CHARGE_PUSH
		Events.feature_used.emit(source, foe, "FURIOUS CHARGE", Color("e0913a"))
	return damage


## After the blow: Slasher and Bludgeoner.
static func landed(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source == null or not foe.is_up():
		return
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
	return amount * (DWELLER_HURT if has(f, "dungeon_dweller") else 1.0)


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
