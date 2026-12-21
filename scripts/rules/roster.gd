class_name Roster
## The characters you've made, kept between sessions. Newest first.

const PATH := "user://characters.json"


static func all() -> Array[CharacterSheet]:
	var out: Array[CharacterSheet] = []
	if not FileAccess.file_exists(PATH):
		return out
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if saved is Array:
		for entry: Variant in saved:
			# Skip anything a rules update has made impossible, rather than crash on it.
			if entry is Dictionary and Rulebook.heritages().has(entry.get("heritage")) \
					and Rulebook.origins().has(entry.get("origin")) and HeroKits.KITS.has(entry.get("job")):
				var sheet := CharacterSheet.from_dict(entry)
				sheet.tidy()
				out.append(sheet)
	return out


static func add(sheet: CharacterSheet) -> void:
	var entries: Array = [sheet.to_dict()]
	for other in all():
		entries.append(other.to_dict())
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("Can't save characters: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(entries, "\t"))
