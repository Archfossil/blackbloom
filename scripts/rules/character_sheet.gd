class_name CharacterSheet
extends RefCounted
## One level 1 character, built by the eight steps of the wiki's Character Builder.
## Holds the player's choices; every number is worked out from them and the Rulebook.
## Knows nothing about real-time combat: HeroKits turns a sheet into a fighter.

var name := ""
var heritage := "Tiriande Human"
var origin := "Acolyte"
var job := "Paladin"              ## the class. "class" is a keyword
var spent := {}                   ## attribute -> Build Points put into it
var picks: Array[String] = []     ## one skill per entry in skill_slots()
var language := "Tiriandi"
var primary := "White"
var secondary := "Gold"
var faction := "The Hearthroot Granges"


# --- Choices ---

func people() -> Dictionary:
	return Rulebook.heritages()[heritage]


func past() -> Dictionary:
	return Rulebook.origins()[origin]


func calling() -> Dictionary:
	return Rulebook.classes()[job]


func score(attribute: String) -> int:
	return int(people().array[attribute]) + int(spent.get(attribute, 0))


func value(attribute: String) -> int:
	return Rulebook.mod_value(score(attribute))


func points_left() -> int:
	var left := int(people().bp)
	for attribute: String in spent:
		left -= int(spent[attribute])
	return left


## Put a point in, or take one of yours back. Heritage points can't be sold.
func spend(attribute: String, amount: int) -> bool:
	var after := int(spent.get(attribute, 0)) + amount
	if after < 0 or amount > points_left() or (amount > 0 and score(attribute) + amount > Rulebook.MAX_SCORE):
		return false
	spent[attribute] = after
	return true


## Skills you get without choosing.
func given_skills() -> Array[String]:
	var out: Array[String] = []
	for skill: String in people().skills + past().skills:
		if skill not in out:
			out.append(skill)
	return out


## The choices still to make: [{from, options}]. When heritage and origin give the same
## skill, the second one becomes a free pick.
func skill_slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for options: Variant in people().choices:
		out.append({"from": heritage, "options": Rulebook.skills() if options is String else options})
	for i in int(people().skills.size() + past().skills.size()) - given_skills().size():
		out.append({"from": origin, "options": Rulebook.skills()})
	for i in int(calling().skill_count):
		out.append({"from": job, "options": calling().skills if not calling().skills.is_empty() else Rulebook.skills()})
	return out


## What slot `index` may hold, given everything else on the sheet.
func options_for(index: int) -> Array[String]:
	var taken := given_skills()
	for i in picks.size():
		if i != index:
			taken.append(picks[i])
	var out: Array[String] = []
	for skill: String in skill_slots()[index].options:
		if skill not in taken:
			out.append(skill)
	return out


## Keep the sheet legal after a change of heritage, origin or class.
func tidy() -> void:
	for attribute: String in spent.keys():
		spent[attribute] = clampi(spent[attribute], 0, maxi(0, Rulebook.MAX_SCORE - int(people().array[attribute])))
	for attribute: String in spent.keys():
		if points_left() < 0:
			spent[attribute] = maxi(0, int(spent[attribute]) + points_left())
	var wanted := picks.duplicate()
	picks.clear()
	for i in skill_slots().size():
		picks.append("")
	for i in picks.size():
		var options := options_for(i)
		picks[i] = wanted[i] if i < wanted.size() and wanted[i] in options else options[0]


func problems() -> Array[String]:
	var out: Array[String] = []
	if name.strip_edges().is_empty():
		out.append("Give your character a name.")
	if points_left() > 0:
		out.append("Spend %d more Build Point%s." % [points_left(), "" if points_left() == 1 else "s"])
	if primary == secondary:
		out.append("Choose two different Alignment colours.")
	return out


# --- Worked out ---

func skills() -> Array[String]:
	return given_skills() + picks


func trained(skill: String) -> bool:
	return skill in skills()


func gear() -> Array:
	return HeroKits.KITS[job].gear if HeroKits.KITS.has(job) else []


func max_hp() -> int:
	var hp := int(calling().hit_die) + value("CON")
	if people().lineage == "Dwarf":
		hp += 2 if heritage == "Cragmaw" else 1
	if trained("CON (Endurance)"):
		hp += 2
	return maxi(hp, 1)


func hit_dice() -> Array[int]:
	var out: Array[int] = [int(calling().hit_die)]
	if trained("CON (Endurance)"):
		out.append(6)
	if people().lineage == "Dwarf":
		out.append(6 if heritage == "Cragmaw" else 4)
	return out


func phase() -> int:
	return Rulebook.phase(score("DEX"))


func inventory_slots() -> int:
	return score("STR")


func follower_capacity() -> int:
	return ceili(score("CHA") / 2.0)


func casts() -> bool:
	return int(calling().source_level) == 1


## [how many, how many sides]. Empty if this character has no mana at level 1.
func mana_pool() -> Array[int]:
	var bonus := (1 if people().lineage == "Elf" else 0) + (1 if heritage == "Ash Elf" else 0)
	var sides := maxi(value("ESS") * 2, 4)
	var out: Array[int] = []
	if casts():
		out = [maxi(value("ESS") + int(calling().mana_dice) + bonus, 1), sides]
	elif heritage == "Ash Elf":
		out = [1, sides]
	return out


func casting_attribute() -> String:
	return "WIS" if calling().source in ["Arcane", "Primordial"] else "ATT"


func spell_dc() -> int:
	return score(casting_attribute()) + Rulebook.TRAINED if casts() else 0


func wealth() -> int:
	var gold := Rulebook.STARTING_GOLD
	for item: String in gear():
		gold -= int(calling().simple_gear[item].price)
	return gold + (50 if heritage == "Amber Elf" else 0)


func armour() -> Dictionary:
	for item: String in gear():
		if calling().simple_gear[item].has("armour"):
			return calling().simple_gear[item]
	return {"armour": "None", "ar": 0}


## Everything added to the d20: {dice: [signed sides], flat}.
func defense() -> Dictionary:
	var worn := armour()
	var dice: Array[int] = []
	match worn.armour:
		"Heavy":
			dice = [value("CON") * 2]
		"Medium":
			dice = [mini(value("DEX") * 2, 6), mini(value("CON") * 2, 6)]
		_:
			dice = [value("DEX") * 2]
	if heritage == "Ironheart" and worn.armour in ["Medium", "Heavy"]:
		dice.append(4)
	var flat := int(worn.ar) + (1 if people().lineage == "Raask" else 0)
	for item: String in gear():
		flat += int(calling().simple_gear[item].get("shield", 0))
	return {"dice": dice.filter(func(d: int) -> bool: return d != 0), "flat": flat}


func defense_text() -> String:
	var out := "d20"
	for sides: int in defense().dice:
		out += " %s d%d" % ["+" if sides > 0 else "-", absi(sides)]
	return out + (" + %d" % defense().flat if defense().flat > 0 else "")


## The average of what defense() adds to the d20.
func defense_bonus() -> float:
	var total := float(defense().flat)
	for sides: int in defense().dice:
		total += signf(sides) * (absi(sides) + 1) / 2.0
	return total


# --- Saving, random ---

func to_dict() -> Dictionary:
	return {"name": name, "heritage": heritage, "origin": origin, "job": job, "spent": spent, "picks": picks,
		"language": language, "primary": primary, "secondary": secondary, "faction": faction}


static func from_dict(from: Dictionary) -> CharacterSheet:
	var sheet := CharacterSheet.new()
	for key: String in ["name", "heritage", "origin", "job", "language", "primary", "secondary", "faction"]:
		sheet.set(key, from.get(key, sheet.get(key)))
	for attribute: String in from.get("spent", {}):
		sheet.spent[attribute] = int(from.spent[attribute])  # JSON turns ints into floats
	sheet.picks.assign(from.get("picks", []))
	return sheet


static func random(rng: RandomNumberGenerator) -> CharacterSheet:
	var any := func(options: Array) -> Variant: return options[rng.randi_range(0, options.size() - 1)]
	var sheet := CharacterSheet.new()
	sheet.name = any.call(HeroKits.NAMES)
	sheet.heritage = any.call(Rulebook.heritages().keys())
	sheet.origin = any.call(Rulebook.origins().keys())
	sheet.job = any.call(HeroKits.KITS.keys())
	sheet.settle_language(any.call(Rulebook.languages()))
	sheet.primary = any.call(Rulebook.colours())
	sheet.secondary = any.call(Rulebook.colours().filter(func(c: String) -> bool: return c != sheet.primary))
	sheet.faction = any.call(Rulebook.faction_names())
	sheet.tidy()
	for i in sheet.picks.size():
		sheet.picks[i] = any.call(sheet.options_for(i))
	# Random, but not foolish: most points go where the class needs them.
	while sheet.points_left() > 0:
		var wants: Array = HeroKits.KITS[sheet.job].wants if rng.randf() < 0.8 else Rulebook.ATTRIBUTES
		sheet.spend(any.call(wants), 1)
	return sheet


## Most heritages have a usual homeland. Where the wiki leaves it open, use `fallback`.
func settle_language(fallback := "Tiriandi") -> void:
	language = people().language if people().language in Rulebook.languages() else fallback
