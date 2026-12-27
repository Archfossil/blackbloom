class_name BreachLevel
extends FixedLevel
## The Breach, at the bottom of the Deep Workings: the last drift, and the cave the miners broke into.
## The black flower grows there, and the foreman who went in to pick it stands guard over it now, with
## what is left of his shift. Cut it and every Bloom-taken thing in the Workings lies down.

enum Room { DRIFT, BREACH }

const TILES := "res://scenes/tiles/mine/"
const ROOMS: Array[Dictionary] = [
	{"path": TILES + "breach_drift.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "breach.tscn", "entry": "DoorS"},
]
const TITLE: Array[String] = ["The Last Drift", "The Breach"]


func _rooms() -> Array[Dictionary]:
	return ROOMS


func _titles() -> Array[String]:
	return TITLE


func _heart_room() -> int:
	return Room.BREACH


func _ooze_find() -> Array:
	return ["A Bloom-grown silver nugget", "Stones", "Good"]


func _arrive() -> void:
	phase_changed.emit(phase)
	if not info.has("memory"):
		Events.say("The timbering stops. Past it the rock is wet and black, and something purple breathes light at the end of the drift.")


func objective() -> String:
	if banished:
		return "The Workings are clear. Take what you can, then climb back up to the pithead."
	if not left_behind().is_empty():
		return "Someone is down. Stop the bleeding, and get them to the entrance."
	if _where == Room.BREACH:
		return "Cut down the black flower. The foreman won't let you near it."
	return "Go down through the last drift to the Breach, and cut down the black flower."


func banner() -> String:
	return ["It goes quiet", "They're on you", "The Workings are clear"][phase]


func _banish_line() -> String:
	return "The black flower curls up and dies. Down every gallery, the night shift lies down at last."


func _place_torches() -> void:
	pass  # there's no light down here but what you brought, and the flower's


func _spawn_props() -> void:
	_goods(Room.DRIFT, "Tally", "Hold to search the tally box", [["The night shift's tally tokens", "Coins", "Low"]])
	_trap(Room.DRIFT, "Snare", Trap.Kind.TRIPWIRE)
	var vein := OreVein.new()
	_place_prop(vein, _spot(Room.BREACH, "Vein"))
	_masterwork_in(_goods(Room.BREACH, "Hoard", "Hold to take what the foreman hoarded",
		[["A sack of raw silver", "Stones", "High"], ["The foreman's watch", "Heirlooms", "Good"]]))
	_ritual_shrine(Room.DRIFT, "Tally", Vector3(-1.8, 0, 0))
	_place_heart()
	_heart.what = "the black flower"
	_heart.way_out = "Hold to climb back up to the pithead"


## Always in this order: a retreat remembers packs by their place in the list.
func _spawn_packs() -> void:
	var shift := _group(Room.DRIFT, "workings", ["taken_miner", "taken_miner", "deep_ghoul"].slice(0, 2 + int(Run.party.size() > 2)),
		["Shift1", "Shift2", "Shift3"])
	for member in shift.members:
		member.brain.patrol.clear()
	var hands := clampi(Run.party.size() - 1, 1, 3)
	var guard := _group(Room.BREACH, "workings", ["foreman", "taken_miner", "taken_miner", "taken_miner"].slice(0, 1 + hands),
		["Foreman", "Guard1", "Guard2", "Guard3"])
	for member in guard.members:
		member.brain.patrol.clear()
		member.rotation.y = PI  # facing the way in


func _patrols() -> Array:
	return MINE_PATROLS


func _hunters() -> Array:
	return ["workings", ["deep_ghoul", "deep_ghoul"] if Tension.tier() == Tension.Tier.IN_BLOOM else ["deep_ghoul", "taken_miner"]]
