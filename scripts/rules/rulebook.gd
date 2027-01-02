class_name Rulebook
## Silver Moons & Golden Suns, as data. Built from the wiki by tools/import_rules.py;
## change a rule there, not in the JSON.

const ATTRIBUTES: Array[String] = ["STR", "DEX", "CON", "INT", "PER", "CHA", "ATT", "ESS", "WIS"]
const MAX_SCORE := 18             ## at creation
const STARTING_GOLD := 100
const TRAINED := 2                ## Proficiency Bonus Value. The die is twice this.

## The wiki has 33 skills; the game folds seven of them into others. The rules data keeps the wiki's
## names, and everything read through here has the game's.
const FOLDS := {
	"STR (Conditioning)": "STR (Athletics)",
	"PER (Investigation)": "PER (Awareness)",
	"INT (Recall)": "INT (Knowledge)",
	"INT (Language)": "INT (Knowledge)",
	"WIS (Lore)": "INT (Knowledge)",
	"ATT (Synchronize)": "INT (Use Magic Device)",
	"INT (Animal Handling)": "WIS (Ancient Customs)",
}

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


## The game's name for a skill, whichever name it was saved or written under.
static func fold(skill: String) -> String:
	return FOLDS.get(skill, skill)


## Skills a heritage and an origin give, under the wiki's own names: for reading older saves.
static func skills_as_written(heritage: String, origin: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(_written("heritages").get(heritage, {}).get("skills", []) + _written("origins").get(origin, {}).get("skills", []))
	return out


static func _written(id: String) -> Dictionary:
	return (load("res://data/rules/%s.json" % id) as JSON).data


static func _file(id: String) -> Dictionary:
	if not _files.has(id):
		_files[id] = _folded(_written(id))
	return _files[id]


## A copy with the folded names. A list to choose from loses the repeats this makes; the skills an
## origin gives keep theirs, since CharacterSheet.skill_slots turns a repeat into a free pick.
static func _folded(from: Variant, given := false) -> Variant:
	if from is String:
		var text: String = from
		for old: String in FOLDS:
			text = text.replace(old, FOLDS[old])
		return text
	if from is Array:
		var list := []
		for each: Variant in from:
			var new: Variant = _folded(each)
			if given or not (new is String and new in list and new in FOLDS.values()):
				list.append(new)
		return list
	if from is Dictionary:
		var out := {}
		for k: Variant in from:  # a class's skills, and the full list, are to choose from
			out[k] = _folded(from[k], str(k) == "skills" and not from.has("skill_count") and not from.has("languages"))
		return out
	return from
