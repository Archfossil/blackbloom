class_name LostLevel
extends JourneyLevel
## Off the road and Lost: pieces of the wild kit joined every which way with no road through them, the
## way you came grown over behind you, and 2 to 4 ways out, each with a sign at its edge (a cairn, smoke,
## a blazed tree). Walk to a sign and read it (INT (Survival)): a window on its chance of reaching the road.
## Take a way: the road at the start of the next card, or deeper in, another Lost area. main.gd decides,
## through way_requested. Eight hours a Lost area (Journey.wander); you can camp in one.

## A hero is at a way out. index: which of `ways`.
signal way_requested(index: int, hero: Fighter)

const SIGN_IN := 2.4               ## how far inside its opening a way's sign stands
const SIGN_ASIDE := 2.2            ## and to one side, so it doesn't stand in the gap
const LABEL_HIGH := 3.4

## The ways out: [{tile, door, odds (the truth, with the streak), sign, low, high, read: [party index], mark, label}].
var ways: Array = []
## Companions scattered by Break Rank and found here (party indices), waiting by their fire until called in.
var waiting: Array = []
var _strays_at := Vector3.INF


## strays: missing heroes found here (party indices). wagonless: the Caravan broke, and the wagon isn't with you.
static func open_lost(look: String, strays: Array = [], wagonless := false) -> LostLevel:
	var j := Run.journey
	var level := LostLevel.new()
	level.card = "lost"
	level.setup({"id": 0, "kind": "road", "name": "Lost", "seed": j.rng.randi(), "chain": 1, "threat": 0, "race": "", "shrine": false,
		"omens": [], "boons": [], "lost": {"seed": j.rng.randi(), "look": look, "streak": j.streak(), "areas": j.lost, "strays": strays, "wagonless": wagonless}})
	level.waiting = strays.duplicate()
	return level


func setup(node_info: Dictionary) -> void:
	super(node_info)
	if node_info.has("lost"):
		waiting = (node_info.lost.get("strays", []) as Array).duplicate()  # a guest's copy too


func stitched() -> bool:
	return true


func look() -> String:
	return str(info.lost.look)


func _lay_out() -> Array[Stitcher.Placed]:
	var ground := Wilds.lost(int(info.lost.seed), look())
	info.chain = 1
	_event = 0
	_camp_at = -1
	ground_card = ""
	finds = (ground.finds as Array).duplicate(true)
	ways = (ground.ways as Array).duplicate(true)
	var streak := int(info.lost.streak)
	for way: Dictionary in ways:
		way.odds = minf(float(way.odds) + Journey.LOST_STREAK * maxi(streak - 1, 0), Journey.LOST_CAP)
		way.low = 0.0
		way.high = 1.0
		way.read = []
	return ground.tiles


## Every opening but the ways out is grown over, the one you came in by too. The road pieces' road is
## only a deer track here.
func _seal_doors() -> void:
	for placed in tiles:
		for index in Stitcher.blueprint(placed.path).doors.size():
			if index in placed.used and not (placed == tiles[0] and index == placed.entry):
				continue
			if ways.any(func(w: Dictionary) -> bool: return tiles[w.tile] == placed and int(w.door) == index):
				continue
			_hedge(Stitcher.door(placed, index))
		_deer_tracks(placed.node)
	for way: Dictionary in ways:  # nothing past a way out's gap: an invisible edge
		var edge := StaticBody3D.new()
		edge.collision_layer = 1
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.6, 4.0, 0.5)
		shape.shape = box
		edge.add_child(shape)
		_region.add_child(edge)
		edge.global_transform = Stitcher.door(tiles[way.tile], int(way.door)) * Transform3D(Basis.IDENTITY, Vector3(0, 2.0, -0.3))


func _deer_tracks(tile: Node) -> void:
	var mud: Material = load("res://materials/mud.tres")
	for child in tile.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("Road"):
			var mesh := child as MeshInstance3D
			mesh.material_override = mud
			var size: Vector3 = (mesh.mesh as BoxMesh).size if mesh.mesh is BoxMesh else Vector3.ONE
			mesh.scale = Vector3(0.45 if size.x <= size.z else 1.0, 1.0, 0.45 if size.z <= size.x else 1.0)


## A way out: the sign just inside its gap, and the mark to read and take it.
func _way_out(i: int) -> void:
	var way: Dictionary = ways[i]
	var door := Stitcher.door(tiles[way.tile], int(way.door))
	var sign := RoadFinds.way_sign(way.sign, burns_light())
	add_child(sign)
	var at := door * Transform3D(Basis.IDENTITY, Vector3(SIGN_ASIDE * (1.0 if i % 2 == 0 else -1.0), 0, SIGN_IN))
	sign.global_transform = Transform3D(at.basis, _ground(at.origin))
	_spinning.append(sign.get_meta("spin"))
	way.sign_node = sign
	var mark := RoadMark.new()
	mark.radius = 3.0
	mark.on_use = func(hero: Fighter) -> void: way_requested.emit(i, hero)
	add_child(mark)
	mark.global_transform = door * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.2))
	way.mark = mark
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 40
	label.fixed_size = true  # readable from across the area, as near as far
	label.pixel_size = 0.0012
	label.outline_size = 10
	label.modulate = Color("e8dcc0")
	label.no_depth_test = true
	add_child(label)
	label.global_position = mark.global_position + Vector3.UP * LABEL_HIGH
	way.label = label
	_show_way(i)


## What a way's sign says over it, and what holding at it offers.
func _show_way(i: int) -> void:
	var way: Dictionary = ways[i]
	var name: String = RoadFinds.SIGN_NAME[way.sign]
	(way.label as Label3D).text = "?" if way.read.is_empty() else odds_text(way)
	(way.mark as RoadMark).words = "Hold at %s: read the signs, or take this way" % name if way.read.is_empty() \
		else "Hold at %s (%s): take this way, or read it again" % [name, odds_text(way)]


## "35% to 75%", or "60%" once read exactly.
static func odds_text(way: Dictionary) -> String:
	var low := roundi(float(way.low) * 100.0)
	var high := roundi(float(way.high) * 100.0)
	return "%d%%" % low if low == high else "%d%% to %d%%" % [low, high]


## A hero read a way: the narrowest window anyone has had is kept.
func read_way(i: int, who: int, total: int, roll_rng: RandomNumberGenerator) -> void:
	var way: Dictionary = ways[i]
	var seen := Journey.window(total, float(way.odds), roll_rng)
	if way.read.is_empty() or seen.y - seen.x < float(way.high) - float(way.low):
		way.low = seen.x
		way.high = seen.y
	if not who in way.read:
		way.read.append(who)
	_show_way(i)


## Somebody who knows tells you the best way out, exactly.
func show_best_way() -> int:
	var best := 0
	for i in ways.size():
		if float(ways[i].odds) > float(ways[best].odds):
			best = i
	ways[best].low = ways[best].odds
	ways[best].high = ways[best].odds
	if not -1 in ways[best].read:
		ways[best].read.append(-1)
	_show_way(best)
	return best


func _spawn_props() -> void:
	wagon = CaravanWagon.new()
	wagon.level = self
	add_child(wagon)
	var at := tiles[0].at * Transform3D(Basis.IDENTITY, Vector3(4.5, 0, 3.0))
	wagon.global_transform = Transform3D(at.basis, _ground(at.origin))
	if info.lost.get("wagonless", false):
		stow_wagon(false)
	_spawn_horses()
	_spawn_finds()
	for i in ways.size():
		_way_out(i)
	var fire := RoadMark.new()
	fire.words = "Hold to make camp here"
	fire.fire = true
	fire.on_use = func(hero: Fighter) -> void: landmark_requested.emit("lost_camp", hero)
	add_child(fire)
	fire.global_transform = tiles[0].at * Transform3D(Basis.IDENTITY, Vector3(-3.5, 0, 2.5))
	marks.fire = fire
	if not waiting.is_empty():
		_stray_camp()


# --- Companions found ---

## Where the found sit: the far piece of the area, by a fire of their own, under a column of smoke.
func _stray_camp() -> void:
	var far: Stitcher.Placed = tiles[-1] if tiles.size() > 1 else tiles[0]
	var spot := far.at * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0) if tiles.size() > 1 else Vector3(3.0, 0, -4.0))
	_strays_at = _ground(spot.origin)
	var smoke := RoadFinds.way_sign("smoke", burns_light())
	add_child(smoke)
	smoke.global_transform = Transform3D(spot.basis, _strays_at + spot.basis.x * 1.6)
	_spinning.append(smoke.get_meta("spin"))
	var call := RoadMark.new()
	call.fire = true
	call.radius = 3.5
	call.words = "Hold to call %s over" % " and ".join(waiting.map(func(i: int) -> String: return heroes[i].display_name))
	call.on_use = func(_hero: Fighter) -> void: call_in()
	add_child(call)
	call.global_position = _strays_at
	marks.strays = call
	for k in waiting.size():
		var hero: Fighter = heroes[int(waiting[k])]
		hero.global_position = _strays_at + Vector3(-1.2 + 2.4 * k, 0.05, 1.4)


## They're with you again, and follow.
func call_in() -> void:
	if waiting.is_empty():
		return
	var names: Array = waiting.map(func(i: int) -> String: return heroes[i].display_name)
	if Run.journey:
		Run.journey.rejoin(waiting)
		Run.journey.log.append("Day %d: found %s in the trees." % [Run.day(), " and ".join(names)])
	for i: int in waiting:
		heroes[i].brain.obey(Squad.Order.FOLLOW)
	waiting.clear()
	if marks.has("strays"):
		(marks.strays as RoadMark).queue_free()
		marks.erase("strays")
	Events.say("%s %s with you again" % [" and ".join(names), "is" if names.size() == 1 else "are"], Color("9fc08a"))


func _waiting_here() -> Array:
	return waiting


## No orders for a wagon that isn't going anywhere.
func ask_orders(_who: PlayerController) -> void:
	pass


func orders_prompt(_who: PlayerController) -> String:
	return ""


## The found wait by their fire until called in.
func guide_spot(f: Fighter) -> Vector3:
	var i := heroes.find(f)
	if i in waiting and _strays_at != Vector3.INF:
		return _strays_at + Vector3(-1.2 + 2.4 * waiting.find(i), 0, 1.4)
	return Vector3.INF


func banner() -> String:
	return "Lost"


func objective() -> String:
	return "Lost. Read the signs at the edges, then choose a way out."


func _announce() -> void:
	var areas := int(info.lost.get("areas", info.lost.streak))
	Events.say("Lost%s. %s" % ["" if areas <= 1 else ", %d areas in" % areas, Journey.TIME_NAME[hour()]], Color("d9cfc0"))


func blocked() -> bool:
	return false
