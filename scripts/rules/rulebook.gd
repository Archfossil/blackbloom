class_name Rulebook
## Silver Moons & Golden Suns, as data. Built from the wiki by tools/import_rules.py;
## change a rule there, not in the JSON.

const ATTRIBUTES: Array[String] = ["STR", "DEX", "CON", "INT", "PER", "CHA", "ATT", "ESS", "WIS"]
const MAX_SCORE := 18             ## at creation
const STARTING_GOLD := 100
const TRAINED := 2                ## Proficiency Bonus Value. The die is twice this.

static var _files := {}


static func heritages() -> Dictionary:
	return _file("heritages")


static func origins() -> Dictionary:
	return _file("origins")


static func classes() -> Dictionary:
	return _file("classes")


static func monsters() -> Dictionary:
	return _file("monsters")


static func skills() -> Array:
	return _file("lists").skills


static func colours() -> Array:
	return _file("lists").colours


static func languages() -> Array:
	return _file("lists").languages


## [{colour, faction, favours, reduced, rejects}]
static func factions() -> Array:
	return _file("lists").factions


static func faction_names() -> Array:
	return factions().map(func(f: Dictionary) -> String: return f.faction)


## Attribute score -> Modifier Value, -6 to 6. The modifier die has twice as many sides.
static func mod_value(score: int) -> int:
	if score >= 12:
		return mini(score / 2 - 4, 6)
	if score >= 10:
		return 0
	return maxi(score / 2 - 6, -6)


## "+d8", "-d4" or "+0".
static func mod_text(score: int) -> String:
	var value := mod_value(score)
	return "+0" if value == 0 else "%sd%d" % ["+" if value > 0 else "-", absi(value) * 2]


## Which of the four Phases a DEX score acts in.
static func phase(dexterity: int) -> int:
	if dexterity >= 16:
		return 1
	if dexterity >= 11:
		return 2
	return 3 if dexterity >= 6 else 4


static func _file(id: String) -> Dictionary:
	if not _files.has(id):
		_files[id] = (load("res://data/rules/%s.json" % id) as JSON).data
	return _files[id]
