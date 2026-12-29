class_name Household
## What the party keeps between runs, beside the heroes themselves (the Roster): the Estate, unspent
## Holdings and who put them in, the party's own wagon, its Followers, and the Lines with their Legacy.
## A run with a town starts with it, and saves it back at the end. Coin doesn't carry.
## Online, it's the host's household. The endless dungeon and tests don't touch it.
## See docs/DESIGN.md (Legacy) and docs/SMGS.md (the rulings).

const FILE := "household.json"  ## in the save slot being played (Saves)


static func path() -> String:
	return Saves.file(FILE)


## The saved household, or {} if there isn't one.
static func load_saved() -> Dictionary:
	if not FileAccess.file_exists(path()):
		return {}
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path()))
	return saved if saved is Dictionary else {}


static func save(d: Dictionary) -> void:
	var file := FileAccess.open(path(), FileAccess.WRITE)
	if file == null:
		push_error("Can't save the household: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(d, "\t"))


## JSON turns every number into a float: these keys go back to ints, at any depth.
static func ints(value: Variant) -> Variant:
	if value is Dictionary:
		var out := {}
		for key: Variant in value:
			out[key] = ints(value[key])
		return out
	if value is Array:
		return (value as Array).map(ints)
	if value is float and value == floorf(value):
		return int(value)
	return value
