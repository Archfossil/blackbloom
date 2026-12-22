class_name BarrowLevel
extends NodeLevel
## The Harrow Barrow: eight hand-made rooms in a fixed order, played as one level.
## It has no far door. You're done when somebody cuts down the flower in the King's Chamber.
##   CASING  - nobody is after you. It comes back once a fight is over.
##   LOUD    - somebody is.
##   SECURED - the barrow is banished.
## What must outlast a retreat is in info: seen, solved, knows_name, cleared, garnet, looted.

enum Room { MOUND, PASSAGE, OSSUARY, HALL, EMBALMERS, WELL, CHAMBER, WARREN }

const TILES := "res://scenes/tiles/barrow/"
## See Stitcher.fixed(). In the order of Room.
const ROOMS: Array[Dictionary] = [
	{"path": TILES + "mound.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "passage.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "ossuary.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "hall_of_kings.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "embalmers.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "bloom_well.tscn", "entry": "DoorS", "exit": "DoorN"},
	{"path": TILES + "kings_chamber.tscn", "entry": "DoorS"},
	{"path": TILES + "warren.tscn", "entry": "DoorS", "host": Room.OSSUARY, "door": "DoorE"},
]
const TITLE: Array[String] = ["The Mound", "The Long Passage", "The Ossuary", "The Hall of Kings", "The Embalmers' Room",
	"The Bloom Well", "The King's Chamber", "The Rat Warren"]

## The roster on the wiki. The roll is capped by the Tension tier.
const PATROL_ROSTER: Array = [
	[],
	["rat", ["giant_rat", "giant_rat", "giant_rat"]],
	["undead", ["skeleton", "skeleton"]],
	["undead", ["ghoul"]],
]
const QUIET_AFTER := 10.0         ## seconds without a fight before you can sneak again
const MOVES_ON := 0.6             ## chance a patrol gives up on a barred door
const SIEGE := 20.0               ## seconds it holds if they don't
const RELIEF := -40.0             ## what cutting the flower does to Tension

var banished := false

var _bar: BarDoor
var _faces: Array[StoneFace] = []
var _pressed := 0
var _slab: StaticBody3D
var _hoard: GraveGoods
var _heart: BloomHeart
var _quiet := 0.0
var _siege := 0.0
var _behind_door := 0             ## which patrol is breaking it down
var _where := -1


func _lay_out() -> Array[Stitcher.Placed]:
	if Rumours.knows("barrow", Run.rumours, "name"):
		info.knows_name = true  # heard in town
	return Stitcher.fixed(ROOMS)


## Everyone goes in together.
func _arrive() -> void:
	phase_changed.emit(phase)
	if not info.has("memory"):
		Events.say("The grass on the hill has gone grey. The stone door lies flat: something pushed it out from inside.")


func exit_point() -> Vector3:
	return _ground(_spot(Room.CHAMBER, "Heart").origin)


func _spot(room: Room, id: String) -> Transform3D:
	return tiles[room].node.spot(id)


func _physics_process(delta: float) -> void:
	super(delta)
	if not ready_to_play or _done:
		return
	_note_room()
	if _siege > 0.0:
		_siege -= delta
		if _siege <= 0.0:
			_bar.smash()
			Events.say("The door comes down!", Color("c2452d"))
			super.send_patrol(_behind_door)
	_quiet = 0.0 if Tension.fighting else _quiet + delta
	if phase == Phase.LOUD and _quiet > QUIET_AFTER:
		phase = Phase.CASING
		phase_changed.emit(phase)


## -1 between rooms.
func room_of(point: Vector3) -> int:
	return tiles.find_custom(func(placed: Stitcher.Placed) -> bool:
		return placed.box.has_point(Vector3(point.x, placed.box.get_center().y, point.z)))


## The name of a room the first time you walk into it.
func _note_room() -> void:
	var here := room_of(player.fighter.global_position)
	if here < 0 or here == _where:
		return
	_where = here
	var seen: Array = info.get_or_add("seen", [Room.MOUND])
	if not here in seen:
		seen.append(here)
		Events.say(TITLE[here], Color("d8b65a"))


# --- Goals and phases ---

func objective() -> String:
	if banished:
		return "The barrow is banished. Take what you can, then walk out."
	if not left_behind().is_empty():
		return "Someone is down. Stop the bleeding, and get them to the entrance."
	match _where:
		Room.HALL:
			if not info.get("solved", false):
				return "Go on down, or find out what the three faces guard."
		Room.EMBALMERS:
			return "Bar the door and you can camp here."
		Room.CHAMBER:
			return "Cut down the black flower, king or no king."
	return "Find the black flower at the heart of the barrow, and cut it down."


func banner() -> String:
	return ["It goes quiet", "They're on you", "The barrow is banished"][phase]


## Clearing a room doesn't secure the barrow, but the air gets easier.
func _check_secured() -> void:
	if phase == Phase.SECURED:
		return
	var cleared: Array = info.get_or_add("cleared", [])
	for i in mini(_residents, packs.size()):
		if packs[i].state in [Pack.State.GONE, Pack.State.PACIFIED] and not i in cleared:
			cleared.append(i)
			Tension.add(Tension.SECURED, "The air clears")


## The flower falls: the Bloom lets go of everything it was holding up.
func banish() -> void:
	if banished:
		return
	banished = true
	_siege = 0.0
	phase = Phase.SECURED
	if not info.get("looted", false):
		_take_the_kings_things()
	for pack in packs:
		pack.state = Pack.State.GONE
		for member in pack.members:
			if not member.is_up() or not member.visible:
				continue
			if pack.race == "rat":
				member.brain.flee()
			else:
				member.crumble()
	Tension.add(RELIEF, "The Bloom lets go")
	Events.say("The miasma sinks into the floor. Every dead thing in the barrow lies down.", Color("9fc08a"))
	Sfx.play("learn", _heart)
	squad.stand_easy()
	phase_changed.emit(phase)


## Out through the entrance with the job done is the same as walking out.
func retreat() -> void:
	if banished:
		leave()
	else:
		super()


## An ooze cut in two comes back whole if either half lived.
func _remember() -> void:
	super()
	for i in _residents:
		if packs[i].race == "ooze" and not packs[i].active_members().is_empty():
			info.memory.packs[i].alive[0] = true


# --- The door, camping and patrols ---

func all_with_you() -> bool:
	return heroes.all(func(h: Fighter) -> bool:
		return h.escaped or h.state == Fighter.State.DEAD or room_of(h.global_position) == Room.EMBALMERS)


func camp_problem() -> String:
	return "" if _bar.barred or banished else "Bar the door before you camp"


func _patrols() -> Array:
	return PATROL_ROSTER


## No deeper than the well: the king keeps his own hall.
func _patrol_route() -> Array[Vector3]:
	var route: Array[Vector3] = [entrance_point()]
	for i in range(Room.PASSAGE, Room.CHAMBER):
		var aside := Vector3(2.6, 0, 0) if i == Room.WELL else Vector3(1.2 if i == Room.OSSUARY else 0.0, 0, 0)
		route.append(_ground(tiles[i].box.get_center() + aside))
	return route


func send_patrol(which: int) -> void:
	if not _bar.barred or _patrols()[which].is_empty():
		super(which)
	elif _siege > 0.0:
		return
	elif _rng.randf() < MOVES_ON:
		Events.say("Something tries the barred door, and moves on", Color("8d8a80"))
	else:
		_siege = SIEGE
		_behind_door = which
		Events.say("Something is breaking the door down", Color("c2452d"))
		Sfx.play("alarm", null, -14.0)


func _hunters() -> Array:
	return ["undead", ["ghoul", "skeleton"] if Tension.tier() == Tension.Tier.IN_BLOOM else ["ghoul"]]


# --- The Hall of Kings ---

func learn_the_name() -> void:
	if info.get("knows_name", false):
		return
	info.knows_name = true
	for pack in packs:
		if pack.race == "wight":
			pack.disposition = minf(pack.disposition + ParleyLines.KNOWS_HIS_NAME, 100.0)
	Events.say("You know the king's name now. He may listen to someone who does.", Color("9fe3ff"))


func press(face: StoneFace) -> void:
	face.sink(true)
	Sfx.play("block", face, -10.0)
	if face.step != _pressed:
		_pressed = 0
		for other in _faces:
			other.sink(false)
		Tension.add(Tension.TRAP, "The faces grind back")
		Events.say("Wrong. The faces grind back out of the wall, and the whole hill hears it.", Color("c2452d"))
		Events.noise.emit(face.global_position, 18.0, null)
		return
	_pressed += 1
	if _pressed == _faces.size():
		info.solved = true
		Events.say("Farmer, warrior, king. Stone slides aside.", Color("9fc08a"))
		Sfx.play("learn", face)
		_open_alcove()


func _open_alcove() -> void:
	_slab.collision_layer = 0
	_hoard.sealed = false
	create_tween().tween_property(_slab, "position:y", -2.55, 1.2)


# --- Who and what is where ---

func _on_pack_challenged(pack: Pack) -> void:
	if pack.race == "wight":
		Events.say("\"Who opens my door?\" The king lifts his sword, and waits.", Color("9fe3ff"))
	else:
		super(pack)


func _on_fighter_died(fighter: Fighter) -> void:
	super(fighter)
	if fighter.id == "bloom_ooze" and not info.get("garnet", false) \
			and packs.all(func(p: Pack) -> bool: return p.race != "ooze" or p.active_members().is_empty()):
		info.garnet = true
		stow(Items.treasure(["An uncut garnet the size of an egg", "Stones", "Good"]), null, fighter.global_position)
	elif fighter.id == "barrow_king":
		_take_the_kings_things()
		for pack in packs:
			if pack.race == "wight" and pack.state == Pack.State.GONE:
				for member in pack.members:
					member.crumble()  # sworn to stand aside, and now there's nobody to stand for


func _take_the_kings_things() -> void:
	info.looted = true
	var at := Vector3.ZERO
	for pack in packs:
		for member in pack.members:
			if member.id == "barrow_king":
				at = member.global_position
	stow(Items.treasure(["Harrowmund's bronze death-mask", "Memento Mori", "High"]), null, at)
	stow(Items.treasure(["Harrowmund's signet ring", "Heirlooms", "Good"]), null, at)


func _place_torches() -> void:
	var sky := Daylight.new()
	add_child(sky)
	sky.global_transform = _spot(Room.MOUND, "Sky")


func _spawn_props() -> void:
	for trap: Array in [[Room.PASSAGE, "Lintel", Trap.Kind.LINTEL], [Room.PASSAGE, "Pit", Trap.Kind.PIT],
			[Room.HALL, "Bells", Trap.Kind.TRIPWIRE], [Room.WELL, "Glyph", Trap.Kind.FROST]]:
		var snag := Trap.new()
		snag.kind = trap[2]
		add_child(snag)
		_traps.append(snag)
		snag.global_transform = _spot(trap[0], trap[1])
	var niches := _goods(Room.OSSUARY, "Niches", "Hold to search the niches",
		[["A bronze torc", "Heirlooms", "Low"], ["A bronze cup", "Heirlooms", "Low"], ["A pouch of square coins", "Coins", "Low"]])
	niches.hold_seconds = 4.0
	niches.disturbed = _wake_the_guards
	_goods(Room.WARREN, "Nest", "Hold to dig through the nest",
		[["Old gold coins on a wire", "Coins", "Good"], ["A fistful of bright coins", "Coins", "Low"]])
	_build_the_hall()
	_bar = BarDoor.new()
	_bar.level = self
	_place_prop(_bar, _spot(Room.EMBALMERS, "Bar"))
	var fire := Campfire.new()
	fire.level = self
	_place_prop(fire, _spot(Room.EMBALMERS, "Brazier"))
	var ends: Array[Crawlway] = [Crawlway.new(), Crawlway.new()]
	_place_prop(ends[0], _spot(Room.WARREN, "Crawl"))
	_place_prop(ends[1], _spot(Room.WELL, "Crawl"))
	ends[0].other_end = ends[1]
	ends[1].other_end = ends[0]
	_heart = BloomHeart.new()
	_heart.level = self
	_place_prop(_heart, _spot(Room.CHAMBER, "Heart"))
	_fill_the_shaft()


func _goods(room: Room, id: String, words: String, treasures: Array) -> GraveGoods:
	var goods := GraveGoods.new()
	goods.words = words
	goods.treasures = treasures
	_place_prop(goods, _spot(room, id))
	return goods


## The paintings, the faces, and the alcove they open.
func _build_the_hall() -> void:
	_hoard = _goods(Room.HALL, "Hoard", "Hold to take what's in the alcove", [["A bronze sun-disc", "Ornaments", "Good"]])
	if Run.party.size() >= 5:
		_hoard.treasures.append(["Harrowmund's plough-blade, set with garnets", "Heirlooms", "High"])
	for i in 3:
		var mural := Mural.new()
		mural.picture = i as Mural.Scene
		mural.level = self
		_place_prop(mural, _spot(Room.HALL, ["Farmer", "Warrior", "King"][i]))
		var face := StoneFace.new()
		face.step = i
		face.level = self
		_place_prop(face, _spot(Room.HALL, ["WheatFace", "SpearFace", "CrownFace"][i]))
		_faces.append(face)
	_slab = StaticBody3D.new()
	_slab.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 2.6, 0.4)
	shape.shape = box
	shape.position.y = 1.3
	_slab.add_child(shape)
	var stone := BoxMesh.new()
	stone.size = box.size
	var mesh := MeshInstance3D.new()
	mesh.mesh = stone
	mesh.position.y = 1.3
	mesh.material_override = load("res://materials/rubble.tres")
	_slab.add_child(mesh)
	add_child(_slab)
	_slab.global_transform = _spot(Room.HALL, "Slab")
	if info.get("solved", false):
		_open_alcove()
	else:
		_hoard.sealed = true


## Darkness going down, and the miasma coming up.
func _fill_the_shaft() -> void:
	var at := _spot(Room.WELL, "Shaft")
	for layer: Array in [[Color(0, 0, 0, 1), 2.4, 0.03], [Color(0.35, 0.14, 0.5, 0.35), 2.4, 0.5], [Color(0.35, 0.14, 0.5, 0.18), 5.0, 0.08]]:
		var sheet := BoxMesh.new()
		sheet.size = Vector3(layer[1], 0.02, layer[1])
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = layer[0]
		if layer[0].a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var mesh := MeshInstance3D.new()
		mesh.mesh = sheet
		mesh.material_override = mat
		add_child(mesh)
		mesh.global_position = at.origin + Vector3.UP * float(layer[2])
	var glow := OmniLight3D.new()
	glow.light_color = Color("7a3fa6")
	glow.light_energy = 1.2
	glow.omni_range = 7.0
	add_child(glow)
	glow.global_position = at.origin + Vector3.UP


## Always in this order: a retreat remembers packs by their place in the list.
func _spawn_packs() -> void:
	var guards := _group(Room.OSSUARY, "undead", ["skeleton", "skeleton", "skeleton"], ["Guard1", "Guard2", "Guard3"])
	for guard in guards.members:
		guard.brain.patrol.clear()
		guard.brain.dormant = Tension.tier() < Tension.Tier.BLOODTHIRSTY  # past that, they don't wait
		var to := tiles[Room.OSSUARY].box.get_center() - guard.global_position
		guard.rotation.y = atan2(-to.x, -to.z)
	var rats := ["giant_rat", "giant_rat", "giant_rat", "giant_rat", "giant_rat", "giant_rat"]
	if Tension.tier() == Tension.Tier.IN_BLOOM:
		rats[0] = "rat_king"
	_group(Room.WARREN, "rat", rats, ["Rat1", "Rat2", "Rat3", "Rat4", "Rat5", "Rat6"])
	_group(Room.WELL, "ooze", ["bloom_ooze"], ["Ooze"])
	# Two farmers against five heroes, one against four, none against fewer.
	var farmers := clampi(Run.party.size() - 3, 0, 2)
	var court := _group(Room.CHAMBER, "wight", ["barrow_king", "zombie", "zombie"].slice(0, 1 + farmers), ["Throne", "Farmer1", "Farmer2"])
	if info.get("knows_name", false):
		court.disposition += ParleyLines.KNOWS_HIS_NAME
	for member in court.members:
		member.brain.patrol.clear()
		member.rotation.y = PI  # facing the way in


func _group(room: Room, race: String, ids: Array, spots: Array) -> Pack:
	var who: Array[String] = []
	who.assign(ids)
	return _make_pack(race, who, spots.map(func(id: String) -> Vector3: return _spot(room, id).origin))


func _wake_the_guards() -> void:
	for member in packs[0].active_members():
		if member.brain.dormant:
			Events.say("Bones scrape. The guards step out of the corners.", Color("c2452d"))
			packs[0].turn_hostile(nearest_hero(member.global_position))
			return
