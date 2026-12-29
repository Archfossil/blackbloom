class_name Roster
## The characters you've made, kept between sessions and between runs. Newest first.
## Death is for good: a hero who dies and isn't raised, or is lost in the dark, leaves the roster.

const FILE := "characters.json"  ## in the save slot being played (Saves)


static func path() -> String:
	return Saves.file(FILE)


static func all() -> Array[CharacterSheet]:
	var out: Array[CharacterSheet] = []
	if not FileAccess.file_exists(path()):
		return out
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path()))
	var named := false
	if saved is Array:
		for entry: Variant in saved:
			# Skip anything a rules update has made impossible, rather than crash on it.
			if entry is Dictionary and Rulebook.heritages().has(entry.get("heritage")) \
					and Rulebook.origins().has(entry.get("origin")) and HeroKits.KITS.has(entry.get("job")):
				var sheet := CharacterSheet.from_dict(entry)
				sheet.tidy()
				if sheet.id.is_empty():
					sheet.id = new_id()  # saved before heroes were kept between runs
					named = true
				out.append(sheet)
	if named:
		_save(out)
	return out


static func new_id() -> String:
	return "%d-%d" % [int(Time.get_unix_time_from_system()), randi()]


static func add(sheet: CharacterSheet) -> void:
	if sheet.id.is_empty():
		sheet.id = new_id()
	var sheets: Array[CharacterSheet] = [sheet]
	for other in all():
		if other.id != sheet.id:
			sheets.append(other)
	_save(sheets)


## A hero back from a run, as they are now. Ignored if they aren't on the roster (a companion, or
## someone else's hero).
static func update(sheet: CharacterSheet) -> void:
	var sheets := all()
	for i in sheets.size():
		if sheets[i].id == sheet.id:
			sheets[i] = sheet
			_save(sheets)
			return


## Gone for good.
static func remove(id: String) -> void:
	var sheets := all()
	var kept: Array[CharacterSheet] = []
	kept.assign(sheets.filter(func(s: CharacterSheet) -> bool: return s.id != id))
	if kept.size() < sheets.size():
		_save(kept)


static func has(id: String) -> bool:
	return all().any(func(s: CharacterSheet) -> bool: return s.id == id)


static func _save(sheets: Array[CharacterSheet]) -> void:
	var entries: Array = sheets.map(func(s: CharacterSheet) -> Dictionary: return s.to_dict())
	var file := FileAccess.open(path(), FileAccess.WRITE)
	if file == null:
		push_error("Can't save characters: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(entries, "\t"))
