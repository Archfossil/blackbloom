class_name JourneyLevel
extends NodeLevel
## One leg of the road, or a night's camp: a small open-air area to walk through. The card's
## landmark is something to stop at (a RoadMark); what it does is shown by main.gd as a choice,
## through landmark_requested. Walk out of the far end to travel on.
## Out here there is no Bloom: Tension sleeps, nothing patrols, and dread doesn't grow.

signal landmark_requested(what: String, hero: Fighter)

const TILES := "res://scenes/tiles/road/"
const RAIDERS: Array[String] = ["giant_rat", "giant_rat", "giant_rat", "giant_rat"]
## Sky, ambient light and its strength by time of day.
const SKY := [[Color("8fa9c4"), Color("c8d0d8"), 0.95], [Color("c98a6a"), Color("b8907a"), 0.6], [Color("0b1020"), Color("4a5a80"), 0.16]]

## A JourneyCards id, or "camp".
var card := ""
var marks := {}
## The night's visitors, once they come.
var raiders: Pack
var _on: RoadMark


static func open_leg(id: String) -> JourneyLevel:
	var level := JourneyLevel.new()
	level.card = id
	level.setup({"id": 0, "kind": "road", "name": JourneyCards.CAMP.name if id == "camp" else JourneyCards.DATA[id].name,
		"seed": Run.journey.rng.randi(), "chain": 1, "threat": 0, "race": "", "shrine": false, "omens": [], "boons": []})
	return level


func setup(node_info: Dictionary) -> void:
	info = node_info
	_rng.seed = info.seed


func outdoors() -> bool:
	return true


## The time of day here.
func hour() -> Journey.Hour:
	return Run.journey.now


## Only at night do you need a light.
func burns_light() -> bool:
	return hour() == Journey.Hour.NIGHT


func _tile() -> String:
	return JourneyCards.CAMP.tile if card == "camp" else JourneyCards.DATA[card].tile


func _tiles_path() -> String:
	return TILES


func _lay_out() -> Array[Stitcher.Placed]:
	return Stitcher.fixed([{"path": _tiles_path() + _tile() + ".tscn", "entry": "DoorS", "exit": "DoorN"}])


func _build_environment() -> void:
	super()
	var sky: Array = SKY[hour()]
	_environment.background_color = sky[0]
	_environment.ambient_light_color = sky[1]
	_environment.ambient_light_energy = sky[2]
	_environment.fog_density = 0.006
	_environment.fog_light_color = sky[0].darkened(0.3)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad([-55.0, -12.0, -40.0][hour()]), deg_to_rad(35.0), 0)
	sun.light_color = [Color("fff1d8"), Color("ffb070"), Color("8ea0d0")][hour()]
	sun.light_energy = [1.3, 0.8, 0.12][hour()]
	sun.shadow_enabled = true
	add_child(sun)


## Daylight counts as light for seeing and being seen. Night has only what you carry.
func _place_torches() -> void:
	if hour() == Journey.Hour.NIGHT:
		return
	var box := tiles[0].box
	for z in range(int(box.position.z) + 4, int(box.end.z), 8):
		var sky := Daylight.new()
		add_child(sky)
		sky.global_position = Vector3(box.get_center().x, 0, z)


## No doors out here: the way you came is behind you, and the road goes on through the gap ahead.
func _seal_doors() -> void:
	var back := Stitcher.door(tiles[0], tiles[0].entry)
	var hedge := CSGBox3D.new()
	hedge.size = Vector3(3.2, 2.6, 0.5)
	hedge.use_collision = true
	hedge.collision_layer = 1
	hedge.material = load("res://materials/hedge.tres")
	_region.add_child(hedge)
	hedge.global_transform = back * Transform3D(Basis.IDENTITY, Vector3(0, 1.3, 0.25))
	_on = RoadMark.new()
	_on.radius = 3.0
	_on.on_use = func(_hero: Fighter) -> void: travel_on()
	_region.add_child(_on)
	_on.global_transform = Stitcher.door(tiles[0], tiles[0].exit) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.2))


func _spawn_props() -> void:
	var wagon := CaravanWagon.new()
	add_child(wagon)
	wagon.global_transform = tiles[0].node.spot("Wagon")
	match card:
		"waystone":
			_mark("Stone", "read", "Hold to read the marks on the stone")
		"fellow_travellers":
			_mark("Cart", "talk", "Hold to talk to the tinkers")
			_folk(tiles[0].node.spot("Cart"), [Color("8a5a7a"), Color("5a7a8a"), Color("a08a50")])
		"rutted_road":
			_mark("Ruts", "ruts", "Hold to decide how to cross the ruts")
		"camp":
			marks.fire = _mark("Fire", "camp", "Hold to make camp", true)


func _mark(spot: String, what: String, words: String, fire := false) -> RoadMark:
	var mark := RoadMark.new()
	mark.words = words
	mark.fire = fire
	mark.on_use = func(hero: Fighter) -> void: landmark_requested.emit(what, hero)
	add_child(mark)
	mark.global_transform = tiles[0].node.spot(spot)
	marks[what] = mark
	return mark


## People who aren't fighters: a few greybox figures standing about.
func _folk(around: Transform3D, coats: Array) -> void:
	for i in coats.size():
		var body := Node3D.new()
		add_child(body)
		body.global_transform = around * Transform3D(Basis.IDENTITY, Vector3(-0.9 + 0.9 * i, 0, -0.4 * (i % 2)))
		var small := 0.65 if i == coats.size() - 1 else 1.0  # and a child
		for part: Array in [[Vector3(0.45, 0.75, 0.3), Vector3(0, 1.15, 0), coats[i]], [Vector3(0.3, 0.3, 0.3), Vector3(0, 1.7, 0), Color("c8a080")],
				[Vector3(0.15, 0.8, 0.15), Vector3(-0.11, 0.4, 0), Color("3a3028")], [Vector3(0.15, 0.8, 0.15), Vector3(0.11, 0.4, 0), Color("3a3028")]]:
			var mesh := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = part[0] * small
			mesh.mesh = box
			mesh.position = part[1] * small
			var mat := StandardMaterial3D.new()
			mat.albedo_color = part[2]
			mesh.material_override = mat
			body.add_child(mesh)


func _spawn_packs() -> void:
	pass


## Something found the camp: it comes out of the dark at the clearing's edges.
## Without a watch, they're at the fire before anyone wakes.
func raid(watched: bool) -> void:
	var spots: Array = []
	var fire := tiles[0].node.spot("Fire").origin
	for i in RAIDERS.size():
		var at := tiles[0].node.spot("Rat%d" % (i + 1)).origin
		spots.append(at if watched else at.lerp(fire, 0.55))
	raiders = _make_pack("rat", RAIDERS, spots)
	raiders.turn_hostile(nearest_hero(spots[0]))
	Events.say("Something is in the grass. Rats, big as dogs, come for the supplies.", Color("c2452d"))


func _arrive() -> void:
	squad.command(Squad.Order.FOLLOW)


func _announce() -> void:
	var name: String = info.name
	Events.say("%s. %s" % [name, Journey.TIME_NAME[hour()]], Color("d9cfc0"))


func banner() -> String:
	return JourneyCards.CAMP.name if card == "camp" else JourneyCards.DATA[card].name


func objective() -> String:
	if card == "camp":
		return "Sit at the fire to make camp." if not Run.journey.done.has("camped") else "Break camp: take the road on."
	if card == "rutted_road" and not Run.journey.done.has("crossed"):
		return "The road is washed out. Decide how to get the wagon across."
	return "Take the road on, at the far end."


func _check_secured() -> void:
	if raiders and raiders.active_members().is_empty() and not Run.journey.done.has("raided"):
		Run.journey.done.append("raided")
		Events.say("The rats are dead or gone", Color("9fc08a"))
		landmark_requested.emit("raided", player.fighter if player else null)


func left_behind() -> Array[Fighter]:
	return []  # the wagon takes the fallen


func camp_problem() -> String:
	return ""


## A night's Long Rest, on the heroes in front of you: wounds and Exhaustion go, the fallen get up.
func rest_party() -> void:
	for hero in heroes:
		if hero.state == Fighter.State.DEAD:
			continue
		if hero.state == Fighter.State.DOWNED:
			hero.revive()
		hero.win_back()
		hero.heal(hero.max_hp)
		hero.exhaustion = 0.0
		hero.dread_meter = 0.0
		hero.stood = false
		hero.spent = {}


## Eight hours lost on the spot still wear you down.
func tire(points: float) -> void:
	for hero in heroes:
		if hero.state != Fighter.State.DEAD:
			hero.exhaustion = minf(hero.exhaustion + points, Fighter.MAX_STRAIN)


## Everyone climbs on the wagon, and the leg is done.
func travel_on() -> void:
	if card == "rutted_road" and not Run.journey.done.has("crossed"):
		Events.say("The wagon can't go on until you get it past the ruts")
		return
	if card == "camp" and not Run.journey.done.has("camped"):
		Events.say("Make camp first, at the fire")
		return
	leave()


func _ready() -> void:
	await super()
	Tension.ticking = false
