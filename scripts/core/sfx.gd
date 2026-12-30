extends Node
## Sound. Every sound is a file in sounds/, built by tools/sounds.py (synthesised, no recordings), and
## played here by name. Sound is for the players only: what denizens hear is `Events.noise`, not this.
##
## Four channels, each with its own volume, kept in user://sound.json: Effects (blows, steps, shots,
## spells), Voices (denizens' cries and the Nemeses' stings), Ambience (each place's air and the
## dungeon's drone, which swells with Tension) and Interface.

const PATH := "user://sound.json"
const BUSES: Array[String] = ["Effects", "Voices", "Ambience", "Interface"]
## Volume steps a menu cycles through, as a share of full.
const STEPS: Array[float] = [1.0, 0.8, 0.6, 0.4, 0.2, 0.0]

## Every sound file, by name. A name with variants (step_stone1..4) is played by its stem.
const NAMES: Array[String] = ["swing", "swing_heavy", "dodge", "throw", "hit", "hit_slash", "hit_pierce", "heavy", "hit_crush", "hit_magic",
	"block", "block_shield", "block_steel", "parry", "knockdown", "fall", "death",
	"step_stone1", "step_stone2", "step_stone3", "step_stone4", "step_water1", "step_water2", "step_water3",
	"bow", "crossbow", "cast_white", "cast_red", "cast_blue", "cast_green", "cast_black",
	"goblin_spot", "goblin_hurt", "hobgoblin_spot", "hobgoblin_hurt", "orc_spot", "orc_hurt", "bandit_spot", "bandit_hurt",
	"dead_spot", "dead_hurt", "beast_spot", "beast_hurt", "vermin_spot", "vermin_hurt",
	"nemesis_hound", "nemesis_king", "nemesis_warden", "nemesis_saint", "nemesis_eater",
	"amb_dungeon", "amb_road", "amb_town", "drone", "alarm", "learn", "coin", "door", "tick",
	"grind", "bellows", "bubble", "stir", "pour"]
const VARIANTS := {"step_stone": 4, "step_water": 3}
const PHYSICAL := {"Slash": "hit_slash", "Pierce": "hit_pierce", "Crush": "hit_crush"}
## Who cries how, by race, then by body.
const VOICE_OF := {"goblin": "goblin", "hobgoblin": "hobgoblin", "orc": "orc", "bandit": "bandit", "watch": "bandit",
	"undead": "dead", "wight": "dead", "keeper": "dead", "dead": "dead",
	"wolf": "beast", "hound": "beast", "horse": "beast", "rat": "vermin", "spider": "vermin", "ooze": "vermin"}
const HURT_AGAIN := 1.2   ## seconds before the same denizen cries out again
const STEP_DB := -20.0
const DRONE_DB := Vector2(-34.0, -14.0)   ## the dungeon's drone at no Tension and at full

## Tests: every sound asked for, by name, even headless.
var heard: Array[String] = []
var volumes := {"Effects": 1.0, "Voices": 1.0, "Ambience": 1.0, "Interface": 1.0}

var _streams := {}
var _ambience: AudioStreamPlayer
var _drone: AudioStreamPlayer
var _place := ""
var _last_cry := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for id in NAMES:
		var path := "res://sounds/%s.wav" % id
		if ResourceLoader.exists(path):
			_streams[id] = load(path)
	for id: String in ["amb_dungeon", "amb_road", "amb_town", "drone"]:
		var stream := _streams.get(id) as AudioStreamWAV
		if stream:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = stream.data.size() / 2
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var at := AudioServer.bus_count - 1
			AudioServer.set_bus_name(at, bus)
			AudioServer.set_bus_send(at, "Master")
	_load()


func has(id: String) -> bool:
	return _streams.has(id)


func bus_of(id: String) -> String:
	if id.ends_with("_spot") or id.ends_with("_hurt") or id.begins_with("nemesis_"):
		return "Voices"
	if id.begins_with("amb_") or id == "drone":
		return "Ambience"
	if id in ["tick", "learn", "coin"]:
		return "Interface"
	return "Effects"


## A sound, at a node if given (so it's heard from there), else flat. The host sends it to guests too,
## unless `relay` is off: for sounds every screen makes for itself, such as footsteps.
func play(id: String, at: Node3D = null, volume_db := -8.0, relay := true) -> void:
	if relay and Net.is_host():
		Net.sound(id, at, volume_db)
	if VARIANTS.has(id):
		id = "%s%d" % [id, randi_range(1, VARIANTS[id])]
	heard.append(id)
	if heard.size() > 200:
		heard = heard.slice(-100)
	if not _streams.has(id) or DisplayServer.get_name() == "headless":
		return
	var player: Node
	if at and at.is_inside_tree():
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 6.0
		p.max_distance = 35.0
		p.bus = bus_of(id)
		p.volume_db = volume_db
		p.pitch_scale = randf_range(0.93, 1.07)
		p.stream = _streams[id]
		player = p
		get_tree().current_scene.add_child(p)
		p.global_position = at.global_position + Vector3.UP
	else:
		var p := AudioStreamPlayer.new()
		p.bus = bus_of(id)
		p.volume_db = volume_db
		p.pitch_scale = randf_range(0.97, 1.03)
		p.stream = _streams[id]
		player = p
		add_child(p)
	player.finished.connect(player.queue_free)
	player.call("play")


# --- What to play for what ---

## A blow landing, by its damage type: Slash, Pierce and Crush have their own; anything else is magic.
func hit_for(type: String) -> String:
	return PHYSICAL.get(type, "hit_magic")


## A spell going off, by its colour ("White or Red" counts as White).
func cast_for(colour: String) -> String:
	var first := colour.split(" ")[0].to_lower() if not colour.is_empty() else "white"
	return "cast_" + first if has("cast_" + first) else "cast_white"


## Which cry a fighter has, or "" for one that doesn't cry out (heroes, Followers, Nemeses).
func voice_of(f: Fighter) -> String:
	if f.faction == Fighter.Faction.PARTY or f.data.has("ritual"):
		return ""
	var look: Dictionary = f.data.get("look", {})
	for key: String in [str(look.get("people", "")), str(f.data.get("race", "")), str(look.get("form", ""))]:
		if VOICE_OF.has(key):
			return VOICE_OF[key]
	return ""


## A denizen's cry: on spotting the party ("spot") or on being hurt ("hurt", not too often).
func cry(f: Fighter, what: String) -> void:
	var kind := voice_of(f)
	if kind.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	if what == "hurt":
		if now - float(_last_cry.get(f.get_instance_id(), -10.0)) < HURT_AGAIN:
			return
		_last_cry[f.get_instance_id()] = now
	play("%s_%s" % [kind, what], f, -10.0)


## A footfall, made on every screen for itself. Quieter crouched; a splash in water.
func step(f: Fighter) -> void:
	if not f.visible:
		return
	play("step_water" if f.has_effect("wading") else "step_stone", f, STEP_DB - (8.0 if f.crouched else 0.0), false)


# --- A place's air ---

## The loop for a kind of place: "dungeon" (with the drone), "road", "town", or "" for quiet.
func ambience(kind: String) -> void:
	if kind == _place:
		return
	_place = kind
	for old: AudioStreamPlayer in [_ambience, _drone]:
		if old and is_instance_valid(old):
			var gone := create_tween()
			gone.tween_property(old, "volume_db", -60.0, 1.5)
			gone.tween_callback(old.queue_free)
	_ambience = null
	_drone = null
	if kind.is_empty() or DisplayServer.get_name() == "headless":
		return
	_ambience = _loop("amb_" + kind, -12.0 if kind == "dungeon" else -15.0)  # the open air soft enough to sit under a headset
	if kind == "dungeon":
		_drone = _loop("drone", _drone_db())


func place() -> String:
	return _place


func _loop(id: String, volume_db: float) -> AudioStreamPlayer:
	if not _streams.has(id):
		return null
	var p := AudioStreamPlayer.new()
	p.stream = _streams[id]
	p.bus = "Ambience"
	p.volume_db = -60.0
	add_child(p)
	p.play()
	create_tween().tween_property(p, "volume_db", volume_db, 2.0)
	return p


func _drone_db() -> float:
	return lerpf(DRONE_DB.x, DRONE_DB.y, clampf(Tension.value / 100.0, 0.0, 1.0))


func _process(delta: float) -> void:
	if _drone and is_instance_valid(_drone) and _drone.volume_db > -59.0:
		_drone.volume_db = move_toward(_drone.volume_db, _drone_db(), 6.0 * delta)
		_drone.pitch_scale = 1.0 + 0.06 * clampf(Tension.value / 100.0, 0.0, 1.0)


# --- Volume ---

func set_volume(bus: String, share: float) -> void:
	volumes[bus] = clampf(share, 0.0, 1.0)
	_apply(bus)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(volumes))


## The next step down, wrapping from silent back to full: what a menu entry does.
func next_volume(bus: String) -> void:
	var now := float(volumes[bus])
	var at := 0
	for i in STEPS.size():
		if absf(STEPS[i] - now) < 0.05:
			at = i
	set_volume(bus, STEPS[(at + 1) % STEPS.size()])


func label(bus: String) -> String:
	return "%s: %d%%" % [bus, roundi(float(volumes[bus]) * 100.0)]


func _apply(bus: String) -> void:
	var at := AudioServer.get_bus_index(bus)
	if at < 0:
		return
	var share := float(volumes[bus])
	AudioServer.set_bus_mute(at, share <= 0.0)
	AudioServer.set_bus_volume_db(at, linear_to_db(maxf(share, 0.001)))


func _load() -> void:
	if FileAccess.file_exists(PATH):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if data is Dictionary:
			for bus in BUSES:
				if (data as Dictionary).has(bus):
					volumes[bus] = clampf(float(data[bus]), 0.0, 1.0)
	for bus in BUSES:
		_apply(bus)
