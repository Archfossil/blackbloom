extends SceneTree
## Writes the open-air kit a Journey card is stitched from, into scenes/tiles/wild: road pieces
## (straight, bend, fork, ford, rise, narrow) the wagon rolls along, and off-road pieces (clearing,
## thicket, gully, ruin) that hang off them as side ground. Each comes in a Forest and a Field look.
## Every piece is 24 m square with its openings in the middle of its sides, so any of them joins any other.
## "Road" openings carry the road on; "Path" openings lead off it. Once a tile is hand-edited, the
## .tscn is the real thing: running this OVERWRITES the tiles it's given (all of them if none):
##   godot --headless --path . -s tools/build_wild_tiles.gd -- forest_bend field_ruin

const H := 12.0          ## half the side of a piece
const GAP := 1.5         ## half an opening: 3 m, the same as every doorway
const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const OUT := {"N": Vector3(0, 0, -1), "S": Vector3(0, 0, 1), "E": Vector3(1, 0, 0), "W": Vector3(-1, 0, 0)}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY
const FOLDER := "res://scenes/tiles/wild/"

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}
var _biome := ""


func _init() -> void:
	for id: String in ["rubble", "wood", "wall", "road", "mud", "water", "loam", "thicket", "leaf", "bark", "grass", "hedge"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	var pieces := {"straight": _straight, "bend": _bend, "fork": _fork, "ford": _ford, "rise": _rise, "narrow": _narrow,
		"clearing": _clearing, "thicket": _thicket, "gully": _gully, "ruin": _ruin}
	var asked := OS.get_cmdline_user_args()
	for biome: String in ["forest", "field"]:
		_biome = biome
		for piece: String in pieces:
			if asked.is_empty() or "%s_%s" % [biome, piece] in asked:
				pieces[piece].call("%s_%s" % [biome, piece])
	quit()


# --- Road pieces ---

func _straight(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "W": "Path"})
	_trees([Vector3(-6.5, 0, -6.0), Vector3(7.0, 0, 3.5), Vector3(-7.5, 0, 6.5)])
	_spot("Find1", SPOT, Vector3(-8.0, 0, -1.0))
	_spot("Foe1", ENEMY, Vector3(6.0, 0, -8.0))
	_save()


## The road turns: in from the south, out to the east.
func _bend(id: String) -> void:
	_piece(id, {"S": "Road", "E": "Road", "N": "Path"})
	_trees([Vector3(-6.0, 0, -6.5), Vector3(-7.0, 0, 5.0), Vector3(6.5, 0, 7.0)])
	_rocks([Vector3(-4.5, 0, 2.0)])
	_spot("Find1", SPOT, Vector3(-7.5, 0, -2.0))
	_spot("Foe1", ENEMY, Vector3(7.0, 0, -7.0))
	_save()


## The road splits: on to the north, and a lesser road east.
func _fork(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "E": "Road"})
	_stone("Signpost", Vector3(2.2, 0, 2.2), Vector3(2.4, 2.2, 2.4), "wood")
	_decor("SignArm", Vector3(2.3, 1.8, 1.6), Vector3(3.6, 2.0, 1.8), "wood")
	_trees([Vector3(-6.5, 0, -5.0), Vector3(-7.0, 0, 6.0), Vector3(7.0, 0, 7.0), Vector3(7.0, 0, -7.0)])
	_spot("Find1", SPOT, Vector3(-7.5, 0, 0.5))
	_save()


## A stream across the road, shallow enough to wade, and the road muddy either side of it.
func _ford(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road"})
	_decor("FordMudS", Vector3(-2.2, 0.01, 2.0), Vector3(2.2, 0.03, 4.0), "mud")
	_decor("FordMudN", Vector3(-2.2, 0.01, -4.0), Vector3(2.2, 0.03, -2.0), "mud")
	var water := CSGBox3D.new()
	water.size = Vector3(H * 2 - T * 2, 0.08, 4.0)
	water.position = Vector3(0, 0.0, 0)
	water.material = _mats.water
	_own(water, "WaterFord", _root)
	for x: float in [-6.0, 5.5]:
		_stone("Stone", Vector3(x, 0, -0.6), Vector3(x + 1.0, 0.5, 0.5), "rubble")
	_trees([Vector3(-7.0, 0, -7.0), Vector3(7.0, 0, 7.5), Vector3(7.5, 0, -6.0)])
	_spot("Find1", SPOT, Vector3(8.0, 0, 3.5))
	_save()


## A rocky rise the road climbs through: outcrops close in on both sides.
func _rise(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "E": "Path"})
	_stone("Outcrop", Vector3(-8.0, 0, -4.0), Vector3(-3.0, 2.4, 3.0), "rubble")
	_stone("Outcrop", Vector3(3.2, 0, -7.5), Vector3(6.5, 1.8, -2.5), "rubble")
	_stone("Outcrop", Vector3(3.5, 0, 4.0), Vector3(7.5, 3.0, 8.0), "rubble")
	_rocks([Vector3(-5.0, 0, 7.0), Vector3(-7.0, 0, -8.5), Vector3(8.0, 0, 0.5)])
	_spot("Find1", SPOT, Vector3(8.5, 0, -1.5))
	_spot("Foe1", ENEMY, Vector3(-6.0, 0, -7.0))
	_save()


## The banks close in: a stretch where two can barely walk beside the wagon.
func _narrow(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road"})
	var wall := "thicket" if _biome == "forest" else "hedge"
	_box("PinchW", Vector3(-H + T, 0, -6.0), Vector3(-3.4, BANK, 6.0), wall)
	_box("PinchE", Vector3(3.4, 0, -6.0), Vector3(H - T, BANK, 6.0), wall)
	_trees([Vector3(-6.5, 0, -9.0), Vector3(6.5, 0, 9.0), Vector3(-7.0, 0, 9.0), Vector3(7.0, 0, -9.5)])
	_save()


# --- Off-road pieces: entered from the south ---

func _clearing(id: String) -> void:
	_piece(id, {"S": "Path", "N": "Path"})
	_decor("Log", Vector3(-4.0, 0, 1.0), Vector3(1.0, 0.6, 1.7), "bark")
	_decor("Flowers", Vector3(2.0, 0.01, -4.0), Vector3(6.0, 0.03, 0.0), "leaf")
	_trees([Vector3(-7.0, 0, -7.0), Vector3(7.0, 0, -7.5), Vector3(7.5, 0, 7.0)])
	_spot("Find1", SPOT, Vector3(4.0, 0, -2.0))
	_spot("Foe1", ENEMY, Vector3(-5.0, 0, -6.0))
	_save()


## Close growth: a winding way between trunks and bushes, easy to lose sight of each other in.
func _thicket(id: String) -> void:
	_piece(id, {"S": "Path"})
	_trees([Vector3(-3.0, 0, 6.0), Vector3(3.5, 0, 4.0), Vector3(-5.5, 0, 1.0), Vector3(1.0, 0, -0.5), Vector3(5.5, 0, -2.5),
		Vector3(-2.5, 0, -4.5), Vector3(6.5, 0, -8.0), Vector3(-7.0, 0, -8.0), Vector3(2.0, 0, -8.5), Vector3(-8.0, 0, 7.0)])
	var bush := "thicket" if _biome == "forest" else "hedge"
	_box("Bush", Vector3(-1.5, 0, 2.0), Vector3(1.0, 1.2, 3.0), bush)
	_box("Bush", Vector3(2.5, 0, -6.0), Vector3(4.5, 1.2, -4.5), bush)
	_spot("Find1", SPOT, Vector3(-1.0, 0, -8.0))
	_spot("Foe1", ENEMY, Vector3(3.0, 0, -2.0))
	_save()


## A dry gully between earth walls, opening out east.
func _gully(id: String) -> void:
	_piece(id, {"S": "Path", "E": "Path"})
	_box("GullyW", Vector3(-H + T, 0, -H + T), Vector3(-3.0, 3.2, H - T - 3.0), "mud")
	_box("GullyN", Vector3(-3.0, 0, -H + T), Vector3(H - T, 3.2, -4.0), "mud")
	_box("GullyE", Vector3(3.0, 0, 3.0), Vector3(H - T, 3.2, H - T), "mud")
	_rocks([Vector3(0.5, 0, -1.5), Vector3(-1.5, 0, 6.0)])
	_spot("Find1", SPOT, Vector3(-1.5, 0, -2.5))
	_spot("Foe1", ENEMY, Vector3(7.0, 0, -1.0))
	_save()


## Old stones: a broken wall, a fallen pillar, the outline of a room.
func _ruin(id: String) -> void:
	_piece(id, {"S": "Path"})
	_box("WallW", Vector3(-6.0, 0, -6.0), Vector3(-5.4, 2.2, 2.0), "wall")
	_box("WallN", Vector3(-6.0, 0, -6.0), Vector3(1.5, 1.4, -5.4), "wall")
	_box("WallNE", Vector3(4.0, 0, -6.0), Vector3(6.0, 0.8, -5.4), "wall")
	_box("Pillar", Vector3(3.6, 0, 0.6), Vector3(4.4, 3.0, 1.4), "wall")
	_decor("Fallen", Vector3(-3.0, 0, -2.0), Vector3(1.5, 0.7, -1.3), "wall")
	_decor("Floor", Vector3(-5.4, 0.01, -5.4), Vector3(6.0, 0.03, 2.0), "rubble")
	_trees([Vector3(7.5, 0, 7.0), Vector3(-8.0, 0, 7.5), Vector3(8.0, 0, -8.0)])
	_spot("Find1", SPOT, Vector3(-3.5, 0, -4.0))
	_spot("Foe1", ENEMY, Vector3(2.0, 0, -3.0))
	_save()


# --- The kit ---

## Ground, a bank round the edge with a gap at each opening, the road from each Road opening to the
## middle, a faint track from each Path opening, and trees along the banks.
func _piece(id: String, openings: Dictionary) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-H, 0, -H), Vector3(H * 2, BANK + 6.0, H * 2))
	_root.role = "chain" if openings.values().has("Road") else "end"
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	var forest := _biome == "forest"
	_box("Ground", Vector3(-H, -T, -H), Vector3(H, 0, H), "loam" if forest else "grass")
	var wall := "thicket" if forest else "hedge"
	for side: String in ["N", "S", "E", "W"]:
		var out: Vector3 = OUT[side]
		var across := Vector3(absf(out.z), 0, absf(out.x))  # along the edge
		var edge := out * H
		var inner := out * (H - T)
		if openings.has(side):
			for s: float in [-1.0, 1.0]:
				var a := edge + across * s * GAP
				var b := inner + across * s * H
				_box("Bank" + side, _lo(a, b), _hi(a, b) + Vector3.UP * BANK, wall)
			var c := TileConnector.new()
			c.position = edge
			c.rotation.y = YAW[side]
			_own(c, String(openings[side]) + side, _root)
			var track := "road" if openings[side] == "Road" else "mud"
			var half := 1.4 if openings[side] == "Road" else 0.6
			var a2 := edge + across * half
			var b2 := -across * half + Vector3.ZERO
			_decor(("Road" if openings[side] == "Road" else "Track") + side, _lo(a2, b2) + Vector3.UP * 0.005, _hi(a2, b2) + Vector3.UP * 0.02, track)
		else:
			var a := edge - across * H
			var b := inner + across * H
			_box("Bank" + side, _lo(a, b), _hi(a, b) + Vector3.UP * BANK, wall)
	var roads := openings.values().count("Road")
	if roads > 0:
		_decor("RoadMiddle", Vector3(-1.4, 0.005, -1.4), Vector3(1.4, 0.02, 1.4), "road")
	# Trees along the banks, so the edges read as woods or hedgerow; fewer out in the fields.
	var step := 4.5 if forest else 9.0
	for side: String in ["N", "S", "E", "W"]:
		var out: Vector3 = OUT[side]
		var across := Vector3(absf(out.z), 0, absf(out.x))
		var t := -H + 2.5
		while t < H - 2.0:
			if absf(t) > GAP + 2.0 or not openings.has(side):
				_tree(out * (H - 1.3) + across * (t + 0.6 * sin(t * 1.7 + out.x * 3.0)))
			t += step


func _trees(list: Array) -> void:
	for at: Vector3 in list:
		if _biome == "forest":
			_tree(at)
		else:
			_bush(at)


## A greybox tree: a trunk you bump into and a crown you don't.
func _tree(at: Vector3) -> void:
	_box("Trunk", at + Vector3(-0.3, 0, -0.3), at + Vector3(0.3, 3.2, 0.3), "bark")
	_decor("Crown", at + Vector3(-1.5, 2.6, -1.5), at + Vector3(1.5, 5.6, 1.5), "leaf")


## Out in the fields, a lone bush or a hawthorn instead of a tree.
func _bush(at: Vector3) -> void:
	_box("Bush", at + Vector3(-0.9, 0, -0.9), at + Vector3(0.9, 1.3, 0.9), "hedge")


func _rocks(list: Array) -> void:
	for at: Vector3 in list:
		_stone("Rock", at + Vector3(-0.7, 0, -0.6), at + Vector3(0.7, 0.9, 0.6), "rubble")


func _stone(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	_box(id, from, to, mat)


static func _lo(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z))


static func _hi(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)


func _decor(id: String, from: Vector3, to: Vector3, mat: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = (to - from).abs()
	mesh.mesh = box
	mesh.position = (from + to) * 0.5
	mesh.material_override = _mats[mat]
	_own(mesh, id, _root)
	return mesh


func _spot(id: String, kind: TileMarker.Kind, at: Vector3, yaw := 0.0) -> void:
	var m := TileMarker.new()
	m.kind = kind
	m.position = at
	m.rotation.y = yaw
	_own(m, id, _root)


func _own(node: Node, id: String, parent: Node) -> void:
	node.name = id
	parent.add_child(node, true)
	node.owner = _root


func _save() -> void:
	var scene := PackedScene.new()
	scene.pack(_root)
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := FOLDER + "%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()
