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
const HEIRLOOM_LP := 2              ## LP to make a weapon, armour or shield an Heirloom
const HEIRLOOMS_MOST := 3           ## a Line's
const HEIRLOOM_TOP := 3             ## the most an Heirloom grows: +1 a generation
const FAMILY_LP := 3                ## LP for a Family Talent...
const FAMILY_EVERY := 10            ## ...one for every this many LP the Line has earned
const SWORN_LP := 5                 ## LP to become a Sworn House...
const SWORN_EARNED := 15            ## ...with this many earned,
const SWORN_TIER := 2               ## an Estate this size or bigger (a Hall),
const SWORN_INFLUENCE := 5          ## and this much Influence in a town the House rules, held by one of the Line
const SWORN_WELCOME := 1            ## Influence the first time each hero of a Sworn House comes to a town of its House
const SWORN_PATRONAGE := 1          ## Limelight off Patronage in the House's towns: they count as nobility there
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
	for item: Dictionary in heir.get("heirlooms", []):  # sent on, into their pack on their first run
		sheet.waiting.append(item)
	var home := Household.load_saved()
	var waiting: Array = home.get("heirs", [])
	home.heirs = waiting.filter(func(h: Dictionary) -> bool: return not (h.name == heir.name and h.from == heir.from))
	var paid: Dictionary = home.get("holding_paid", {})
	if paid.has(heir.from):
		paid[sheet.name] = int(paid.get(sheet.name, 0)) + int(paid[heir.from])
		paid.erase(heir.from)
		home.holding_paid = paid
	Household.save(home)


## A piece that could be made an Heirloom: a weapon, armour or a shield, not one already.
static func can_heirloom(item: Dictionary) -> bool:
	if item.get("kind", "") != "gear" or item.has("heirloom") or Ammo.is_case(item):
		return false
	var e := Catalog.entry(String(item.name))
	return Catalog.is_weapon(e) or Catalog.is_armour(e) or Catalog.is_shield(e)


## An Heirloom passed to a new generation: a step stronger, as far as HEIRLOOM_TOP.
static func grown(item: Dictionary) -> Dictionary:
	var out := item.duplicate(true)
	out.step = mini(int(item.get("step", 0)) + 1, HEIRLOOM_TOP)
	return out


## Family Talents the Line could still choose: one for every FAMILY_EVERY LP earned.
static func family_room(line: Dictionary) -> int:
	return int(line.get("earned", 0)) / FAMILY_EVERY - Array(line.get("talents", [])).size()


## The Great House that rules a town, or "".
static func house_of(town: String) -> String:
	return String(Towns.DATA.get(town, {}).get("house", ""))


static func heirs() -> Array:
	return Household.ints(Household.load_saved()).get("heirs", [])
