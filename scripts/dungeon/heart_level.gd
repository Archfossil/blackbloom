class_name HeartLevel
extends FixedLevel
## The bottom of a board job's dungeon (Board, DungeonMap.job): a last passage, then the chamber where the
## black flower grows, with whatever the Bloom loves best standing over it. Cut it and the job is done.
## Each region has its own two rooms (tools/build_board_tiles.gd; the Silver City's are the Breach's), with
## the same SPOT names: Cache, Snare and Shift1-3 in the passage; Heart, Foreman, Guard1-3 and Hoard in the chamber.

enum Room { PASSAGE, HEART }

const ROOMS := {
	"crypt": ["res://scenes/tiles/crypt/heart_stair.tscn", "res://scenes/tiles/crypt/heart.tscn"],
	"wildwood": ["res://scenes/tiles/ruin/heart_stair.tscn", "res://scenes/tiles/ruin/heart.tscn"],
	"deep": ["res://scenes/tiles/mine/breach_drift.tscn", "res://scenes/tiles/mine/breach.tscn"],
}
const TITLES := {"crypt": ["The Last Stair", "The Heart of the Crypt"], "wildwood": ["The Last Stair", "The Heart of the Ruin"],
	"deep": ["The Last Drift", "The Heart of the Delve"]}
const ARRIVE := {
	"crypt": "The stair goes down past the last of the niches. At the bottom, purple light breathes on old stone.",
	"wildwood": "Roots have split the stair. Below, something purple breathes light among them.",
	"deep": "The timbering stops. Past it the rock is wet and black, and something purple breathes light at the end of the drift.",
}
const BANISH := {
	"crypt": "The black flower curls up and dies. In every niche and tomb, the dead lie down.",
	"wildwood": "The black flower rots where it grew. All through the ruin, the Bloom's things fall still.",
	"deep": "The black flower curls up and dies. Down every tunnel, the Bloom-taken lie down at last.",
}
const OOZE := {"crypt": ["A Bloom-grown reliquary", "Vestiges", "Good"], "wildwood": ["A Bloom-grown amber", "Stones", "Good"],
	"deep": ["A Bloom-grown silver nugget", "Stones", "Good"]}
const HOARD := {
	"crypt": [["A reliquary of saint's bones", "Memento Mori", "Good"], ["Burial gold", "Coins", "High"]],
	"wildwood": [["A lost lord's signet", "Heirlooms", "Good"], ["A hunter's silver horn", "Ornaments", "Good"]],
	"deep": [["A sack of raw silver", "Stones", "High"], ["A prospector's lucky nugget", "Stones", "Good"]],
}


func region() -> String:
	var at := String(info.get("look", Run.job_info().get("region", "crypt")))
	return at if ROOMS.has(at) else "crypt"


func _race() -> String:
	return String(Board.RACE.get(region(), "crypt"))


func _rooms() -> Array[Dictionary]:
	var paths: Array = ROOMS[region()]
	var out: Array[Dictionary] = [{"path": paths[0], "entry": "DoorS", "exit": "DoorN"}, {"path": paths[1], "entry": "DoorS"}]
	return out


func _titles() -> Array[String]:
	var out: Array[String] = []
	out.assign(TITLES[region()])
	return out


func _heart_room() -> int:
	return Room.HEART


func _ooze_find() -> Array:
	return OOZE[region()]


## A room of its own for Experience, apart from the town's own dungeon.
func exp_key(at: Vector3) -> String:
	var room := room_of(at)
	return "%s:job %d:room:%d" % [Run.contract, int(Run.job_info().get("seed", 0)), room if room >= 0 else maxi(_where, 0)]


func _arrive() -> void:
	phase_changed.emit(phase)
	if not info.has("memory"):
		Events.say(ARRIVE[region()])


func objective() -> String:
	if banished:
		return "It's done. Take what you can, then go back the way you came."
	if not left_behind().is_empty():
		return "Someone is down. Stop the bleeding, and get them to the entrance."
	if _where == Room.HEART:
		return "Cut down the black flower. Its guardian won't let you near it."
	return "Go down to the heart, and cut down the black flower."


func banner() -> String:
	return ["It goes quiet", "They're on you", "The Bloom is cut"][phase]


func _banish_line() -> String:
	return BANISH[region()]


func _place_torches() -> void:
	pass  # no light down here but what you brought, and the flower's


func _spawn_props() -> void:
	var deep := region() == "deep"
	var die := int(Run.job_info().get("die", 4))
	var cache := "Tally" if deep else "Cache"
	_goods(Room.PASSAGE, cache, "Hold to search what was left here", [["Offerings left by the last ones down", "Coins", "Low"]])
	_trap(Room.PASSAGE, "Snare", Trap.Kind.TRIPWIRE if die < 8 else Trap.Kind.SPIKES)
	if deep:
		_place_prop(OreVein.new(), _spot(Room.HEART, "Vein"))
	var hoard: Array = (HOARD[region()] as Array).duplicate(true)
	if die >= 8:
		hoard.append(["A Bloom-touched gem", "Stones", "High"])
	for piece: Array in hoard:
		piece[2] = Treasure.better(String(piece[2]), Run.loot_step())  # finer hoards at d8 and d12
	_masterwork_in(_goods(Room.HEART, "Hoard", "Hold to take what the Bloom hoarded", hoard))
	_ritual_shrine(Room.PASSAGE, cache, Vector3(-1.8, 0, 0))
	_place_heart()
	_heart.what = "the black flower"
	_heart.way_out = "Hold to go back the way you came"


## Always in this order: a retreat remembers packs by their place in the list.
func _spawn_packs() -> void:
	var race := _race()
	var die := int(Run.job_info().get("die", 4))
	var pool: Array = Enemies.pool(race, die)
	var bigger := 1 if die >= 8 else 0
	var shift: Array = []
	for i in 2 + int(Run.party.size() > 2) + bigger:
		shift.append(pool[_rng.randi_range(0, pool.size() - 1)])
	var first := _group(Room.PASSAGE, race, shift.slice(0, 3), ["Shift1", "Shift2", "Shift3"].slice(0, mini(shift.size(), 3)))
	for member in first.members:
		member.brain.patrol.clear()
	var hands := clampi(Run.party.size() - 1, 1, 3) if bigger else clampi(Run.party.size() - 2, 1, 2)
	# The region's leader stands over the flower from d8. Below that, the biggest of the place's own.
	var heavies: Array = pool.filter(func(id: String) -> bool: return int(Enemies.DATA[id].cost) >= 2)
	if heavies.is_empty():
		heavies = pool
	var guard: Array = [Enemies.LEADER[race] if bigger else heavies[_rng.randi_range(0, heavies.size() - 1)]]
	for i in mini(hands + bigger, 3):
		guard.append(pool[_rng.randi_range(0, pool.size() - 1)])
	var keepers := _group(Room.HEART, race, guard, ["Foreman", "Guard1", "Guard2", "Guard3"].slice(0, guard.size()))
	for member in keepers.members:
		member.brain.patrol.clear()
		member.rotation.y = PI  # facing the way in


func _hunters() -> Array:
	var race := _race()
	var pool: Array = Enemies.pool(race, int(Run.job_info().get("die", 12)))
	return [race, [pool[_rng.randi_range(0, pool.size() - 1)], pool[_rng.randi_range(0, pool.size() - 1)]]]
