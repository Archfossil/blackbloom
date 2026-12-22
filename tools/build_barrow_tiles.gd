extends SceneTree
## Wrote the eight rooms of the Harrow Barrow. The .tscn files are the real thing now: edit those by hand.
## Running this again OVERWRITES scenes/tiles/barrow, hand edits included:
##   godot --headless --path . -s tools/build_barrow_tiles.gd

const H := 4.5
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["floor", "wall", "wood", "rubble"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.turf = _tinted("turf", Color("6d7068"))
	_mats.bone = _tinted("bone", Color("a89f88"))
	_mound()
	_passage()
	_ossuary()
	_warren()
	_hall()
	_embalmers()
	_well()
	_chamber()
	quit()


## Open to the sky: grey turf between two banks, with the barrow's mouth at the north end.
func _mound() -> void:
	_begin("mound", AABB(Vector3(-6, 0, -6), Vector3(12, H, 12)))
	_box("Turf", Vector3(-6, -T, -6), Vector3(6, 0, 6), "turf")
	_box("BankWest", Vector3(-6, 0, -6), Vector3(-5, 3.2, 6), "turf")
	_box("BankEast", Vector3(5, 0, -6), Vector3(6, 3.2, 6), "turf")
	_box("SlopeWest", Vector3(-5, 0, -6), Vector3(-3.9, 1.5, 2), "turf")
	_box("SlopeEast", Vector3(3.9, 0, -6), Vector3(5, 1.5, 3), "turf")
	_wall_with_door("N", 6, 6, 0.0, "rubble")
	_wall_with_door("S", 6, 6, 0.0, "turf")
	_decor("FallenDoor", Vector3(-3.0, 0, -3.4), Vector3(-0.6, 0.12, 0.2), "wall")
	_spot("Sky", SPOT, Vector3(0, 1, 0))
	_save()


func _passage() -> void:
	_begin("passage", AABB(Vector3(-2, 0, -9), Vector3(4, H, 18)))
	_room(2, 9, {"N": 0.0, "S": 0.0})
	_box("Rib1", Vector3(-1.5, 3.2, 3.6), Vector3(1.5, H, 4.0), "rubble")
	_box("Rib2", Vector3(-1.5, 3.4, -3.4), Vector3(1.5, H, -3.0), "rubble")
	_decor("SaggingLintel", Vector3(-1.5, 2.35, 0.3), Vector3(1.5, 2.8, 0.8), "rubble")
	_spot("Lintel", SPOT, Vector3(0, 0, 0.5))
	_spot("Pit", SPOT, Vector3(0, 0, -6.4))
	_save()


func _ossuary() -> void:
	_begin("ossuary", AABB(Vector3(-5.5, 0, -5.5), Vector3(11, H, 11)))
	_room(5.5, 5.5, {"N": 0.0, "S": 0.0, "E": 1.5})
	_box("Bier", Vector3(-0.5, 0, -1.2), Vector3(0.5, 0.8, 1.2), "wall")
	for x: float in [-4.98, 3.0, -3.6]:
		for y: float in [0.5, 1.4, 2.3]:
			_decor("Bones", Vector3(x, y, -4.98), Vector3(x + 0.9, y + 0.35, -4.7), "bone")
	for z: float in [-3.4, -1.4, 0.6, 2.6]:
		for y: float in [0.5, 1.4, 2.3]:
			_decor("Bones", Vector3(-4.98, y, z), Vector3(-4.7, y + 0.35, z + 1.2), "bone")
	_spot("Guard1", ENEMY, Vector3(-4.0, 0, -3.8))
	_spot("Guard2", ENEMY, Vector3(3.9, 0, -3.9))
	_spot("Guard3", ENEMY, Vector3(-4.0, 0, 3.9))
	_spot("Niches", SPOT, Vector3(-4.5, 0, 0.2), PI / 2)
	_save()


func _warren() -> void:
	_begin("warren", AABB(Vector3(-4, 0, -6.5), Vector3(8, H, 13)))
	_root.role = "end"
	_room(4, 6.5, {"S": 0.0}, "rubble", "rubble")
	_box("RockA", Vector3(-3.5, 0, 1.0), Vector3(-2.0, 1.6, 2.6), "rubble")
	_box("RockB", Vector3(1.9, 0, -2.2), Vector3(3.5, 2.2, -0.6), "rubble")
	_box("RockC", Vector3(-3.5, 0, -3.2), Vector3(-2.6, 1.2, -2.0), "rubble")
	var rats: Array[Vector3] = [Vector3(-1.2, 0, -2.2), Vector3(0.4, 0, -1.2), Vector3(1.4, 0, -3.4),
		Vector3(-0.4, 0, -4.0), Vector3(1.0, 0, 1.0), Vector3(-2.0, 0, -0.6)]
	for i in rats.size():
		_spot("Rat%d" % (i + 1), ENEMY, rats[i])
	_spot("Nest", SPOT, Vector3(-1.6, 0, -5.0))
	_spot("Crawl", SPOT, Vector3(2.4, 0, -5.4))
	_save()


## The king's life runs up the west wall as you walk in. The faces and the sealed alcove are on the east.
func _hall() -> void:
	_begin("hall_of_kings", AABB(Vector3(-4, 0, -8.5), Vector3(10.5, H, 17)))
	_box("Floor", Vector3(-4, -T, -8.5), Vector3(6.5, 0, 8.5), "floor")
	_ceiling(Vector3(-4, H, -8.5), Vector3(6.5, H + 0.3, 8.5))
	_wall_with_door("N", 4, 8.5, 0.0, "wall")
	_wall_with_door("S", 4, 8.5, 0.0, "wall")
	_box("WallWest", Vector3(-4, 0, -8.5), Vector3(-3.5, H, 8.5), "wall")
	_box("WallEastA", Vector3(3.5, 0, -8.5), Vector3(4, H, -6.6), "wall")
	_box("WallEastB", Vector3(3.5, 0, -4.4), Vector3(4, H, 8.5), "wall")
	_box("AlcoveLintel", Vector3(3.5, 2.6, -6.6), Vector3(4, H, -4.4), "wall")
	_box("AlcoveNorth", Vector3(4, 0, -7.1), Vector3(6.5, H, -6.6), "wall")
	_box("AlcoveSouth", Vector3(4, 0, -4.4), Vector3(6.5, H, -3.9), "wall")
	_box("AlcoveBack", Vector3(6, 0, -6.6), Vector3(6.5, H, -4.4), "wall")
	_spot("Farmer", SPOT, Vector3(-3.45, 0, 5.2), PI / 2)
	_spot("Warrior", SPOT, Vector3(-3.45, 0, 0.8), PI / 2)
	_spot("King", SPOT, Vector3(-3.45, 0, -3.6), PI / 2)
	_spot("CrownFace", SPOT, Vector3(3.45, 0, -3.5), -PI / 2)
	_spot("SpearFace", SPOT, Vector3(3.45, 0, -2.2), -PI / 2)
	_spot("WheatFace", SPOT, Vector3(3.45, 0, -0.9), -PI / 2)
	_spot("Slab", SPOT, Vector3(3.75, 0, -5.5), -PI / 2)
	_spot("Hoard", SPOT, Vector3(5.2, 0, -5.5), -PI / 2)
	_spot("Bells", SPOT, Vector3(0, 0, -7.4))
	_save()


func _embalmers() -> void:
	_begin("embalmers", AABB(Vector3(-4, 0, -4), Vector3(8, H, 8)))
	_root.role = "camp"
	_room(4, 4, {"N": 0.0, "S": 0.0})
	for y: float in [0.8, 1.6, 2.4]:
		_box("Shelf", Vector3(-3.5, y, -2.6), Vector3(-3.05, y + 0.08, 2.6), "wood")
		for z: float in [-2.0, -0.9, 0.4, 1.7]:
			_decor("Jar", Vector3(-3.45, y + 0.08, z), Vector3(-3.15, y + 0.45, z + 0.3), "bone")
	_box("Table", Vector3(2.3, 0, -2.4), Vector3(3.3, 0.9, -0.4), "wall")
	_spot("Brazier", TileMarker.Kind.CAMPFIRE, Vector3(1.2, 0, 1.0))
	_spot("Bar", SPOT, Vector3(0, 0, 4), PI)
	_save()


func _well() -> void:
	_begin("bloom_well", AABB(Vector3(-6, 0, -6), Vector3(12, H, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0})
	# Fill the corners, so the room reads as round.
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			for cut: Array in [[3.4, 4.5], [4.5, 3.4]]:
				var a := Vector3(x * 5.5, 0, z * 5.5)
				var b := Vector3(x * float(cut[0]), H, z * float(cut[1]))
				_box("Corner", a.min(b), a.max(b), "wall")
	# The shaft: a low kerb round darkness.
	_box("KerbN", Vector3(-1.6, 0, -1.6), Vector3(1.6, 0.55, -1.2), "rubble")
	_box("KerbS", Vector3(-1.6, 0, 1.2), Vector3(1.6, 0.55, 1.6), "rubble")
	_box("KerbW", Vector3(-1.6, 0, -1.2), Vector3(-1.2, 0.55, 1.2), "rubble")
	_box("KerbE", Vector3(1.2, 0, -1.2), Vector3(1.6, 0.55, 1.2), "rubble")
	_spot("Shaft", SPOT, Vector3(0, 0, 0))
	_spot("Ooze", ENEMY, Vector3(-3.0, 0, 0.4))
	_spot("Glyph", SPOT, Vector3(0, 0, -4.7))
	_spot("Crawl", SPOT, Vector3(4.6, 0, 1.6), -PI / 2)
	_save()


func _chamber() -> void:
	_begin("kings_chamber", AABB(Vector3(-7.5, 0, -7.5), Vector3(15, H, 15)))
	_root.role = "end"
	_room(7.5, 7.5, {"S": 0.0})
	for x: float in [-4.6, 4.6]:
		for z: float in [-3.4, 3.0]:
			_box("Pillar", Vector3(x - 0.5, 0, z - 0.5), Vector3(x + 0.5, H, z + 0.5), "wall")
	_decor("Dais", Vector3(-2.6, 0, -6.9), Vector3(2.6, 0.03, -3.4), "wall")
	_box("Sarcophagus", Vector3(-0.9, 0, -6.4), Vector3(0.9, 0.9, -5.2), "wall")
	_decor("Lid", Vector3(1.3, 0, -6.6), Vector3(2.3, 0.2, -4.6), "wall")
	_spot("Heart", SPOT, Vector3(0, 0, -4.4))
	_spot("Throne", ENEMY, Vector3(0, 0, -2.4))
	_spot("Farmer1", ENEMY, Vector3(-2.4, 0, -3.0))
	_spot("Farmer2", ENEMY, Vector3(2.4, 0, -3.0))
	_save()


# --- Building blocks ---

func _begin(id: String, bounds: AABB) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = bounds
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)


## A rectangular room, half-extents hx by hz. doors = {side: offset along that wall}.
func _room(hx: float, hz: float, doors: Dictionary, wall := "wall", ground := "floor") -> void:
	_box("Floor", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), ground)
	_ceiling(Vector3(-hx, H, -hz), Vector3(hx, H + 0.3, hz))
	for side: String in ["N", "E", "S", "W"]:
		_wall_with_door(side, hx, hz, doors.get(side, INF), wall)


## One wall of a room. at = where the doorway is along it, INF for none.
func _wall_with_door(side: String, hx: float, hz: float, at: float, mat: String) -> void:
	var along_x := side == "N" or side == "S"
	var half := hx if along_x else hz
	var edge := (hz if along_x else hx) * (1.0 if side == "S" or side == "E" else -1.0)
	var inner := edge - signf(edge) * T
	var spans: Array = [[-half, half, 0.0]]
	if at != INF:
		spans = [[-half, at - 1.5, 0.0], [at + 1.5, half, 0.0], [at - 1.5, at + 1.5, 3.0]]
		var c := TileConnector.new()
		c.position = Vector3(at, 0, edge) if along_x else Vector3(edge, 0, at)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)
	for s: Array in spans:
		var a := Vector3(s[0], s[2], inner) if along_x else Vector3(inner, s[2], s[0])
		var b := Vector3(s[1], H, edge) if along_x else Vector3(edge, H, s[1])
		_box("Wall" + side, a.min(b), a.max(b), mat)


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)


## Something to look at that nobody bumps into.
func _decor(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = to - from
	mesh.mesh = box
	mesh.position = (from + to) * 0.5
	mesh.material_override = _mats[mat]
	_own(mesh, id, _root)


func _ceiling(from: Vector3, to: Vector3) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats.wall
	box.use_collision = true
	box.collision_layer = 2
	_own(box, "Ceiling", _root)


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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/barrow")
	var path := "res://scenes/tiles/barrow/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	var path := "res://materials/%s.tres" % id
	ResourceSaver.save(m, path)
	return load(path)
