class_name Legacy
## Legacy: what outlives a hero. Each hero's Line earns Legacy Points (LP) for great deeds, and spends
## them on its Scions. A Scion takes up the hero's place when they fall for good or retire.
## See docs/DESIGN.md (Legacy) and docs/SMGS.md (the rulings).

const BANISH := 1                   ## banishing a dungeon...
const BANISH_DEEP := 2              ## ...of DEEP_DIE or deeper
const DEEP_DIE := 10
const CONTRACT := 1                 ## a contract done and paid
const ESTATE := 1                   ## the Estate grown, to whoever's Term did it
const TOP_LEVEL := 1                ## reaching the top level (CharacterSheet.MAX_LEVEL)
const OFFICER := 2                  ## Officer of a Faction
const OFFICER_STANDING := 4
const SCION_LP := 1                 ## LP to raise a Scion a level
const MENTOR_EXP := 100             ## the hero's own Experience to raise their Scion a level, by Mentorship
const INFLUENCE_SHARE := 2          ## the heir gets the fallen hero's Influence in each town divided by this
## What a Line can be called. %s: the family name.
const FORMS: Array[String] = ["the %s line", "House %s", "Clan %s", "the %s kin"]


## A hero's family name: the last word of their name, or all of it.
static func surname(hero_name: String) -> String:
	var words := hero_name.strip_edges().split(" ", false)
	return words[-1] if not words.is_empty() else hero_name


static func new_line() -> Dictionary:
	return {"lp": 0, "earned": 0, "form": 0, "talents": [], "heirlooms": []}


## A Line's name as it's said: "the Holt line", "House Holt".
static func title(key: String, line: Dictionary) -> String:
	return FORMS[clampi(int(line.get("form", 0)), 0, FORMS.size() - 1)] % key


## The Influence an heir is left in each town: half of what the hero had there.
static func bequest(influence: Dictionary) -> Dictionary:
	var out := {}
	for town: String in influence:
		var share := int(influence[town]) / INFLUENCE_SHARE
		if share > 0:
			out[town] = share
	return out


## An heir made in the creator: their Line, the Experience for their level, training to it free, and what
## the fallen hero left them. The household forgets the heir, and the Holdings put in go under their name.
static func raise_heir(sheet: CharacterSheet, heir: Dictionary) -> void:
	sheet.line = String(heir.line)
	sheet.exp = CharacterSheet.exp_for(int(heir.level))
	sheet.free_to = int(heir.level)
	for town: String in heir.get("influence", {}):
		sheet.influence[town] = maxi(int(sheet.influence.get(town, 0)), int(heir.influence[town]))
	var home := Household.load_saved()
	var waiting: Array = home.get("heirs", [])
	home.heirs = waiting.filter(func(h: Dictionary) -> bool: return not (h.name == heir.name and h.from == heir.from))
	var paid: Dictionary = home.get("holding_paid", {})
	if paid.has(heir.from):
		paid[sheet.name] = int(paid.get(sheet.name, 0)) + int(paid[heir.from])
		paid.erase(heir.from)
		home.holding_paid = paid
	Household.save(home)


static func heirs() -> Array:
	return Household.ints(Household.load_saved()).get("heirs", [])
