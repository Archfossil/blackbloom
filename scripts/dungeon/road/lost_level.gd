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


static func open_lost(look: String) -> LostLevel:
	var j := Run.journey
	var level := LostLevel.new()
	level.card = "lost"
	level.setup({"id": 0, "kind": "road", "name": "Lost", "seed": j.rng.randi(), "chain": 1, "threat": 0, "race": "", "shrine": false,
		"omens": [], "boons": [], "lost": {"seed": j.rng.randi(), "look": look, "streak": j.lost}})
	return level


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
	label.font_size = 56
	label.pixel_size = 0.008
	label.outline_size = 12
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


## No orders for a wagon that isn't going anywhere.
func ask_orders(_who: PlayerController) -> void:
	pass


func guide_spot(_f: Fighter) -> Vector3:
	return Vector3.INF


func banner() -> String:
	return "Lost"


func objective() -> String:
	return "Lost. Read the signs at the edges, then choose a way out."


func _announce() -> void:
	var streak := int(info.lost.streak)
	Events.say("Lost%s. %s" % ["" if streak <= 1 else ", %d areas in" % streak, Journey.TIME_NAME[hour()]], Color("d9cfc0"))


func blocked() -> bool:
	return false
