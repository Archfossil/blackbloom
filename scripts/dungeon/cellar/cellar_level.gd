class_name CellarLevel
extends FixedLevel
## Fernhollow: the grange's yard and the root cellar under it, six hand-made rooms played as one level.
## The seed chest is in the vault behind the old roots, with the Bloom's heart growing out of it. Cut the
## heart and every dead thing lies down; the crew carry the chest up to the wagon.
## What must outlast a retreat is in info: knows_name, knows_door, door_found, door_open, looted,
## besides FixedLevel's.

enum Room { YARD, STAIR, CELLAR, ROOTS, VAULT, BUNKROOM }

const TILES := "res://scenes/tiles/cellar/"
## See Stitcher.fixed(). In the order of Room.
const ROOMS: Array[Dictionary] = [
	{"path": TILES + "grange_yard.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "root_stair.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "cold_cellar.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "old_roots.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "seed_vault.tscn", "entry": "DoorS"},
	{"path": TILES + "bunkroom.tscn", "entry": "DoorS", "host": Room.CELLAR, "door": "DoorE"},
]
const TITLE: Array[String] = ["Fernhollow", "The Root Stair", "The Cold Cellar", "The Old Roots", "The Seed Vault",
	"The Farmhands' Bunkroom"]

## The roster in the example of play. The roll is capped by the Tension tier.
const PATROL_ROSTER: Array = [
	[],
	["rat", ["giant_rat", "giant_rat", "giant_rat"]],
	["undead", ["zombie"]],
	["spider", ["giant_spider"]],
]

var door: RootDoor
var feed: RatFeed


func _rooms() -> Array[Dictionary]:
	return ROOMS


func _titles() -> Array[String]:
	return TITLE


func _heart_room() -> int:
	return Room.VAULT


func _ooze_find() -> Array:
	return ["A Bloom-grown amethyst", "Stones", "Good"]


func _lay_out() -> Array[Stitcher.Placed]:
	if Rumours.knows("fernhollow", Run.rumours, "name"):
		info.knows_name = true
	if Rumours.knows("fernhollow", Run.rumours, "door"):
		info.knows_door = true
	return super()


func _arrive() -> void:
	phase_changed.emit(phase)
	if not info.has("memory"):
		Events.say("The yard is empty. The dog bowls are full and the milk has gone sour. Black roots push up through the barn floor.")


func _entered(room: int) -> void:
	if room == Room.ROOTS and info.get("knows_door", false) and not info.get("door_found", false):
		Events.say("\"Under the root cellar, behind the old roots.\" The north wall is all roots.", Color("d8b65a"))


# --- Goals and phases ---

func objective() -> String:
	if banished:
		return "The seed chest is free. Take what you can, then walk out: the crew will carry it up."
	if not left_behind().is_empty():
		return "Someone is down. Stop the bleeding, and get them to the entrance."
	match _where:
		Room.CELLAR:
			if feed and feed.can_use(player.fighter):
				return "The rats are watching. Food might do instead of a fight."
		Room.ROOTS:
			if not door.open:
				if door.found:
					return "Tear the roots away from the door."
				return "The chest is behind the old roots. Take your time by the north wall, with a light." if info.get("knows_door", false) \
					else "Look around, slowly and with a light. There's more down here than a cave."
		Room.VAULT:
			return "Cut the Bloom's heart out of the seed chest."
	return "Find the seed chest, somewhere under the cellar, and cut the Bloom out of it."


func banner() -> String:
	return ["It goes quiet", "They're on you", "Fernhollow is banished"][phase]


func _banish_line() -> String:
	return "The heart withers out of the seed chest. The miasma sinks into the floor, and every dead thing in Fernhollow lies down."


func _on_banish() -> void:
	if not info.get("looted", false):
		_take_wennas_ring()


# --- Patrols ---

func _patrols() -> Array:
	return PATROL_ROSTER


## Down the stair and through the cellar to the roots. Nothing patrols the vault but its keeper.
func _patrol_route() -> Array[Vector3]:
	var route: Array[Vector3] = [entrance_point()]
	for i in [Room.STAIR, Room.CELLAR, Room.ROOTS]:
		route.append(_ground(tiles[i].box.get_center() + (Vector3(2.0, 0, 0) if i == Room.ROOTS else Vector3.ZERO)))
	return route


## Nothing runs to, or comes hunting from, behind a door that's still shut.
func flee_point(from: Vector3) -> Vector3:
	if door == null or door.open:
		return super(from)
	var hero := nearest_hero(from)
	var best := from
	var best_d := -1.0
	for i in tiles.size():
		if i == Room.VAULT:
			continue
		var spot := _ground(tiles[i].box.get_center())
		var d := spot.distance_to(hero.global_position) if hero else 0.0
		if d > best_d:
			best_d = d
			best = spot
	return best


func _hunters() -> Array:
	return ["undead", ["ghoul", "zombie"] if Tension.tier() == Tension.Tier.IN_BLOOM else ["zombie", "zombie"]]


# --- Who and what is where ---

func _on_pack_challenged(pack: Pack) -> void:
	if pack.race == "keeper":
		Events.say("\"Who's that? Who's at my door?\" The old woman in the seed-keeper's apron turns from the chest.", Lexicon.COLOR.keeper)
	else:
		super(pack)


func _on_fighter_died(fighter: Fighter) -> void:
	super(fighter)
	if fighter.id == "wenna" and not info.get("looted", false):
		_take_wennas_ring()


func _take_wennas_ring() -> void:
	info.looted = true
	var at := _spot(Room.VAULT, "Keeper").origin
	for pack in packs:
		for member in pack.members:
			if member.id == "wenna":
				at = member.global_position
	stow(Items.treasure(["Wenna's keeping-ring", "Memento Mori", "Good"]), null, at)


func _place_torches() -> void:
	var sky := Daylight.new()
	add_child(sky)
	sky.global_transform = _spot(Room.YARD, "Sky")


func _spawn_props() -> void:
	_trap(Room.STAIR, "Snare", Trap.Kind.SNARE)
	_trap(Room.ROOTS, "Pods", Trap.Kind.SPORES)
	_goods(Room.CELLAR, "Pouch", "Hold to search the shelves", [["A pouch of the grange's copper", "Coins", "Low"]])
	_goods(Room.CELLAR, "Cask", "Hold to take the cask of cider", [["A cask of thirty-year cider", "Luxuries", "Good"]])
	_goods(Room.BUNKROOM, "Locker", "Hold to search the locker",
		[["A farmhand's carved pipe", "Heirlooms", "Low"], ["A dented brass locket", "Heirlooms", "Low"]])
	_goods(Room.ROOTS, "Blackcaps", "Hold to gather the blackcap mushrooms", [["Blackcap mushrooms", "Flora", "Low"]])
	_goods(Room.VAULT, "Sickle", "Hold to take the silver sickle", [["A silver harvest sickle", "Ornaments", "High"]])
	_masterwork_in(_goods(Room.VAULT, "Silver", "Hold to take the grange's silver", [["The grange's silver", "Coins", "Good"]]))
	door = RootDoor.new()
	door.level = self
	_place_prop(door, _spot(Room.ROOTS, "Hidden"))
	if info.get("door_open", false):
		door.open_up()
	elif info.get("door_found", false):
		door.reveal()
	feed = RatFeed.new()
	feed.level = self
	_place_prop(feed, _spot(Room.CELLAR, "Bins"))
	_ritual_shrine(Room.BUNKROOM, "Locker", Vector3(1.6, 0, 0))
	_place_heart()
	_heart.what = "the Bloom's heart"
	_haze_the_pool()


## The haze over the black pool, where the ooze waits.
func _haze_the_pool() -> void:
	var at := _spot(Room.ROOTS, "Pool")
	var sheet := BoxMesh.new()
	sheet.size = Vector3(4.0, 0.02, 4.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.35, 0.14, 0.5, 0.25)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh := MeshInstance3D.new()
	mesh.mesh = sheet
	mesh.material_override = mat
	add_child(mesh)
	mesh.global_position = at.origin + Vector3.UP * 0.4
	var glow := OmniLight3D.new()
	glow.light_color = Color("7a3fa6")
	glow.light_energy = 0.8
	glow.omni_range = 5.0
	add_child(glow)
	glow.global_position = at.origin + Vector3.UP


## Always in this order: a retreat remembers packs by their place in the list.
func _spawn_packs() -> void:
	var rats := _group(Room.CELLAR, "rat", ["giant_rat", "giant_rat", "giant_rat"], ["Rat1", "Rat2", "Rat3"])
	for rat in rats.members:
		rat.brain.patrol.clear()
	feed.pack = rats
	var hands := _group(Room.BUNKROOM, "undead", ["zombie", "zombie"], ["Hand1", "Hand2"])
	for hand in hands.members:
		hand.brain.patrol.clear()
		hand.brain.dormant = Tension.tier() < Tension.Tier.BLOODTHIRSTY  # standing facing the wall
		hand.rotation.y = tiles[Room.BUNKROOM].node.global_rotation.y
	_group(Room.ROOTS, "ooze", ["bloom_ooze"], ["Ooze"])
	# Wenna and two farmhands against four heroes; fewer heroes, fewer farmhands.
	var farmhands := clampi(Run.party.size() - 2, 0, 2)
	var household := _group(Room.VAULT, "keeper", ["wenna", "zombie", "zombie"].slice(0, 1 + farmhands), ["Keeper", "Hand1", "Hand2"])
	if info.get("knows_name", false):
		household.disposition = minf(household.disposition + ParleyLines.KNOWS_HIS_NAME, 100.0)
	for member in household.members:
		member.brain.patrol.clear()
		member.rotation.y = PI  # facing the way in
