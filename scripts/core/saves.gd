class_name Saves
extends RefCounted
## Save slots: each one party's world, in a folder of its own under `root`: its heroes (Roster), its
## household (Household), the words it has learned (Run.lexicon), and the trip it's on, if any. A trip
## is saved at every rest and at the end of every Term (save_run), and picked up from there by Load Game.
## Nothing here is Godot's resource format: the trip is plain data, written as JSON.

const SLOT_FILE := "slot.json"     ## the slot's name and what the Load Game list says about it
const RUN_FILE := "run.json"       ## the trip in progress, when there is one
const LOOSE := "_loose"            ## where saves go when no slot is chosen (tests, screenshots): never listed
const LEGACY := ["characters.json", "household.json", "lexicon.json"]  ## the single save from before slots

## Every slot lives in here. Tests point it somewhere of their own, so they never touch a player's saves.
const HOME := "user://saves"
static var root := HOME
## The slot being played: a folder name under root. "" is none chosen.
static var slot := ""


static func folder(id := "") -> String:
	return "%s/%s" % [root, id if id else (slot if slot else LOOSE)]


## A save file in the slot being played (Roster, Household and the lexicon keep theirs here).
static func file(name: String) -> String:
	var dir := folder()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	return "%s/%s" % [dir, name]


# --- Slots ---

## Every slot, the most recently played first: [{id, name, made, played, heroes: [[name, job, level]], where, trip}].
static func slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var dir := DirAccess.open(root)
	if dir == null:
		return out
	for id in dir.get_directories():
		if id.begins_with("_"):
			continue
		var meta := _read_json("%s/%s/%s" % [root, id, SLOT_FILE])
		if meta.is_empty():
			continue
		meta.id = id
		meta.trip = FileAccess.file_exists("%s/%s/%s" % [root, id, RUN_FILE])
		out.append(meta)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("played", 0)) > int(b.get("played", 0)))
	return out


## A new, empty slot, now the one being played.
static func new_slot(name: String) -> String:
	var id := "slot_%d_%d" % [int(Time.get_unix_time_from_system()), randi() % 10000]
	slot = id
	_write_json(file(SLOT_FILE), {"name": name, "made": int(Time.get_unix_time_from_system()), "played": int(Time.get_unix_time_from_system()), "heroes": [], "where": ""})
	return id


static func use(id: String) -> void:
	slot = id


static func meta(id := "") -> Dictionary:
	return _read_json("%s/%s" % [folder(id), SLOT_FILE])


static func rename(name: String) -> void:
	if not slot:
		return
	var m := meta()
	m.name = name
	_write_json(file(SLOT_FILE), m)


## Writes down who's in the party and where they are, for the Load Game list.
static func note(heroes: Array, where: String) -> void:
	if not slot:
		return
	var m := meta()
	m.played = int(Time.get_unix_time_from_system())
	m.heroes = heroes
	m.where = where
	_write_json(file(SLOT_FILE), m)


## Gone for good: the slot's heroes, household, words and trip.
static func delete_slot(id: String) -> void:
	if id.is_empty() or id.begins_with("_"):
		return
	var path := folder(id)
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for name in dir.get_files():
		dir.remove(name)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if slot == id:
		slot = ""


## The single save from before slots, moved into a first slot of its own. Once: after that the old files are gone.
static func migrate(from := "user://") -> void:
	if root != HOME and from == "user://":
		return  # a test's own saves: the player's old files stay where they are
	var old: Array[String] = []
	for name: String in LEGACY:
		if FileAccess.file_exists(from + name):
			old.append(name)
	if old.is_empty():
		return
	var was := slot
	new_slot("Your first party")
	for name in old:
		DirAccess.rename_absolute(ProjectSettings.globalize_path(from + name), ProjectSettings.globalize_path(file(name)))
	var m := meta()
	m.heroes = Roster.all().map(func(s: CharacterSheet) -> Array: return [s.name, s.job, s.level])
	m.where = "Between trips"
	_write_json(file(SLOT_FILE), m)
	slot = was


## A whole save root gone, slots and all: for tests, which keep their own.
static func wipe_root() -> void:
	if root == HOME:
		return
	var dir := DirAccess.open(root)
	if dir == null:
		return
	for id in dir.get_directories():
		var sub := DirAccess.open("%s/%s" % [root, id])
		for name in sub.get_files():
			sub.remove(name)
		dir.remove(id)
	for name in dir.get_files():
		dir.remove(name)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(root))


# --- The trip ---

## Is there a trip saved in this slot (the one being played, if none named)?
static func has_run(id := "") -> bool:
	return FileAccess.file_exists("%s/%s" % [folder(id), RUN_FILE])


## The trip as it stands, to be picked up from `where` (town, estate, road or dungeon).
static func save_run(where: String) -> void:
	var run := {}
	for prop in Run.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not prop.name in SKIP:
			run[prop.name] = pack(Run.get(prop.name))
	var tension := {}
	for prop in Tension.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			tension[prop.name] = pack(Tension.get(prop.name))
	_write_json(file(RUN_FILE), {"version": 1, "where": where, "run": run, "tension": tension})
	Run.lexicon.save_to(file("lexicon.json"))
	Run.save_household()


## The run's variables that aren't the trip's: kept elsewhere, or the player's settings.
const SKIP := ["lexicon", "ask_luck", "ask_omen", "omen_call"]


## The trip saved in this slot, back into Run and Tension. Returns where to pick it up, or "" if there's none.
static func load_run() -> String:
	var saved := _read_json(file(RUN_FILE))
	if saved.is_empty():
		return ""
	var run: Dictionary = saved.get("run", {})
	for name: String in run:
		_put(Run, name, unpack(run[name]))
	var tension: Dictionary = saved.get("tension", {})
	for name: String in tension:
		_put(Tension, name, unpack(tension[name]))
	Tension.fighting = false
	Run.lexicon.load_from(file("lexicon.json"))
	return String(saved.get("where", ""))


## The trip is over: the next Load Game starts a new one.
static func clear_run() -> void:
	if FileAccess.file_exists(file(RUN_FILE)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file(RUN_FILE)))


# --- Plain data ---

## A value as plain data: objects of the game's own classes become {"$class", "$props"}, dice their seed
## and state. Nodes, callables and signals aren't the trip's, and are left out.
static func pack(v: Variant) -> Variant:
	match typeof(v):
		TYPE_OBJECT:
			if v == null or v is Node:
				return null
			if v is RandomNumberGenerator:
				return {"$rng": [(v as RandomNumberGenerator).seed, (v as RandomNumberGenerator).state]}
			var script: Script = (v as Object).get_script()
			if script == null:
				return null
			var props := {}
			for prop in (v as Object).get_property_list():
				if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
					props[prop.name] = pack((v as Object).get(prop.name))
			return {"$class": script.resource_path, "$props": props}
		TYPE_ARRAY:
			return (v as Array).map(pack)
		TYPE_DICTIONARY:
			var out := {}
			for key: Variant in v:
				out[key] = pack(v[key])
			return out
		TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return null
	return v


static func unpack(v: Variant) -> Variant:
	if v is Dictionary:
		var d: Dictionary = v
		if d.has("$rng"):
			var rng := RandomNumberGenerator.new()
			rng.seed = int(d["$rng"][0])
			rng.state = int(d["$rng"][1])
			return rng
		if d.has("$class"):
			var path := String(d["$class"])
			if not path.begins_with("res://scripts/") or not ResourceLoader.exists(path):
				return null  # only the game's own classes come back
			var obj: Object = (load(path) as Script).new()
			var props: Dictionary = d["$props"]
			for name: String in props:
				_put(obj, name, unpack(props[name]))
			return obj
		var out := {}
		for key: Variant in d:
			out[key] = unpack(d[key])
		return out
	if v is Array:
		return (v as Array).map(unpack)
	return v


## Sets a variable, keeping a typed array or dictionary typed.
static func _put(obj: Object, name: String, value: Variant) -> void:
	var here: Variant = obj.get(name)
	if here is Array and value is Array and (here as Array).is_typed():
		(here as Array).assign(value)
	elif here is Dictionary and value is Dictionary and (here as Dictionary).is_typed():
		(here as Dictionary).assign(value)
	else:
		obj.set(name, value)


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	var native: Variant = JSON.to_native(parsed)
	return native if native is Dictionary else {}


static func _write_json(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(JSON.from_native(data)))
