extends SceneTree
## Wrote Fernhollow's yard and the six rooms of its root cellar into scenes/tiles/cellar. Once
## hand-edited, the .tscn files are the real thing. Running this again OVERWRITES the rooms it's
## given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_cellar_tiles.gd -- old_roots

const H := 3.8
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["floor", "wall", "wood", "rubble", "turf", "mud", "bone"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.roots = _tinted("roots", Color("2a2018"))
	_mats.clay = _tinted("clay", Color("8a5a3a"))
	_mats.pool = _tinted("pool", Color("0c0a10"))
	var rooms := {"grange_yard": _yard, "root_stair": _stair, "cold_cellar": _cellar, "bunkroom": _bunkroom,
		"old_roots": _old_roots, "seed_vault": _vault}
	var asked := OS.get_cmdline_user_args()
	for id: String in rooms:
		if asked.is_empty() or id in asked:
			rooms[id].call()
	quit()


## Open to the sky: the grange's muddy yard between the barn and the fences, the barn door at the north end.
func _yard() -> void:
	_begin("grange_yard", AABB(Vector3(-6, 0, -6), Vector3(12, H + 1.0, 12)))
	_box("Yard", Vector3(-6, -T, -6), Vector3(6, 0, 6), "mud")
	_box("FenceWest", Vector3(-6, 0, -6), Vector3(-5.6, 1.4, 6), "wood")
	_box("FenceEast", Vector3(5.6, 0, -6), Vector3(6, 1.4, 6), "wood")
	_box("HedgeWest", Vector3(-6, 0, -6), Vector3(-5.6, 3.0, 6), "turf")
	_box("HedgeEast", Vector3(5.6, 0, -6), Vector3(6, 3.0, 6), "turf")
	_wall_with_door("N", 6, 6, 0.0, "wood")
	_wall_with_door("S", 6, 6, 0.0, "turf")
	for x: float in [-1.1, -0.4, 0.5, 1.2]:  # black roots pushing up through the barn door
		_decor("Root", Vector3(x, 0, -5.9), Vector3(x + 0.18, 1.2 + 0.5 * absf(x), -5.4), "roots")
	_decor("DogBowl", Vector3(3.6, 0, -2.2), Vector3(4.0, 0.12, -1.8), "clay")
	_decor("DogBowl", Vector3(4.2, 0, -2.2), Vector3(4.6, 0.12, -1.8), "clay")
	_box("Trough", Vector3(-4.8, 0, 1.0), Vector3(-3.8, 0.7, 3.4), "wood")
	_spot("Sky", SPOT, Vector3(0, 1, 0))
	_save()


## Down from the barn floor: a long narrow stair cut in the earth, roots hanging from the ceiling.
func _stair() -> void:
	_begin("root_stair", AABB(Vector3(-2, 0, -8), Vector3(4, H, 16)))
	_room(2, 8, {"N": 0.0, "S": 0.0}, "rubble")
	for z: float in [-6.0, -4.2, -2.0, 0.4, 2.8, 5.0]:
		for x: float in [-1.4, 0.2, 1.1]:
			_decor("Hanging", Vector3(x, H - 1.0 - 0.3 * sin(z + x), z), Vector3(x + 0.08, H, z + 0.08), "roots")
	_spot("Snare", SPOT, Vector3(0, 0, -1.0))
	_save()


## Shelves of jars and apple bins. The apples have gone black. A side door east to the bunkroom.
func _cellar() -> void:
	_begin("cold_cellar", AABB(Vector3(-5, 0, -5), Vector3(10, H, 10)))
	_room(5, 5, {"N": 0.0, "S": 0.0, "E": 0.0})
	for y: float in [0.7, 1.5, 2.3]:
		_box("Shelf", Vector3(-4.5, y, -3.4), Vector3(-4.0, y + 0.08, 3.4), "wood")
		for z: float in [-2.8, -1.4, 0.2, 1.8]:
			_decor("Jar", Vector3(-4.45, y + 0.08, z), Vector3(-4.1, y + 0.42, z + 0.32), "clay")
	for x: float in [-3.4, -1.9]:
		_box("Bin", Vector3(x, 0, -4.5), Vector3(x + 1.2, 0.9, -3.5), "wood")
		_decor("Apples", Vector3(x + 0.1, 0.9, -4.4), Vector3(x + 1.1, 0.95, -3.6), "roots")
	for x: float in [1.6, 3.1]:
		_box("Bin", Vector3(x, 0, -4.5), Vector3(x + 1.2, 0.9, -3.5), "wood")
	_box("Cask", Vector3(3.4, 0, 2.4), Vector3(4.5, 1.1, 3.6), "wood")
	_spot("Rat1", ENEMY, Vector3(-2.6, 0, -2.8))
	_spot("Rat2", ENEMY, Vector3(-1.0, 0, -3.0))
	_spot("Rat3", ENEMY, Vector3(2.2, 0, -2.8))
	_spot("Bins", SPOT, Vector3(-1.2, 0, -1.6))
	_spot("Pouch", SPOT, Vector3(-3.6, 0, 1.0), PI / 2)
	_spot("Cask", SPOT, Vector3(3.0, 0, 3.0), -PI / 2)
	_save()


## The farmhands' bunkroom: two rows of bunks, and two of them still standing in the dark.
func _bunkroom() -> void:
	_begin("bunkroom", AABB(Vector3(-4, 0, -3.5), Vector3(8, H, 7)))
	_root.role = "end"
	_room(4, 3.5, {"S": 0.0})
	for x: float in [-3.5, 2.5]:
		for z: float in [-2.9, -0.6]:
			_box("Bunk", Vector3(x, 0, z), Vector3(x + 1.0, 0.5, z + 1.8), "wood")
			_box("BunkTop", Vector3(x, 1.4, z), Vector3(x + 1.0, 1.5, z + 1.8), "wood")
	_box("Locker", Vector3(-0.7, 0, -3.0), Vector3(0.7, 1.2, -2.5), "wood")
	_spot("Hand1", ENEMY, Vector3(-1.4, 0, -1.4))
	_spot("Hand2", ENEMY, Vector3(1.4, 0, -1.8))
	_spot("Locker", SPOT, Vector3(0, 0, -1.8))
	_save()


## The cellar wall broken open into a cave. Roots as thick as your leg, and a black pool with the haze
## thick over it. The way on is a plank door hidden behind the roots at the north end.
func _old_roots() -> void:
	_begin("old_roots", AABB(Vector3(-6, 0, -6), Vector3(12, H + 0.6, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0}, "rubble", "rubble")
	for at: Vector3 in [Vector3(-4.2, 0, -3.6), Vector3(3.8, 0, -4.0), Vector3(-3.2, 0, 3.2), Vector3(4.4, 0, 1.6), Vector3(-5.0, 0, 0.2)]:
		_box("ThickRoot", at + Vector3(-0.35, 0, -0.35), at + Vector3(0.35, H, 0.35), "roots")
	for x: float in [-2.0, -1.0, 1.0, 2.0]:  # roots across the north wall, round the hidden door
		_decor("WallRoot", Vector3(x, 0, -5.55), Vector3(x + 0.25, H, -5.3), "roots")
	_decor("PoolWater", Vector3(-4.2, 0.01, -1.4), Vector3(-0.8, 0.03, 2.0), "pool")
	_spot("Ooze", ENEMY, Vector3(-2.5, 0, 0.3))
	_spot("Pool", SPOT, Vector3(-2.5, 0, 0.3))
	_spot("Pods", SPOT, Vector3(0.6, 0, -2.6))
	_spot("Blackcaps", SPOT, Vector3(4.6, 0, 3.6), -PI / 2)
	_spot("Hidden", SPOT, Vector3(0, 0, -6.0))
	_save()


## A low room lined with clay jars. In the middle, a brass-bound chest with the Bloom's heart growing out of it.
func _vault() -> void:
	_begin("seed_vault", AABB(Vector3(-4.5, 0, -4.5), Vector3(9, H, 9)))
	_root.role = "end"
	_room(4.5, 4.5, {"S": 0.0})
	for z: float in [-3.6, -2.2, -0.8, 0.6, 2.0]:
		for x: float in [-4.0, 3.5]:
			_decor("Jar", Vector3(x, 0, z), Vector3(x + 0.5, 0.8, z + 0.5), "clay")
	_box("SeedChest", Vector3(-0.7, 0, -3.05), Vector3(0.7, 0.7, -2.15), "wood")
	_decor("ChestBands", Vector3(-0.72, 0.2, -3.07), Vector3(0.72, 0.3, -2.13), "rubble")
	_spot("Heart", SPOT, Vector3(0, 0, -1.2))
	_spot("Keeper", ENEMY, Vector3(0, 0, 0.6))
	_spot("Hand1", ENEMY, Vector3(-2.2, 0, -0.4))
	_spot("Hand2", ENEMY, Vector3(2.2, 0, -0.4))
	_spot("Sickle", SPOT, Vector3(-3.0, 0, -3.4), PI / 4)
	_spot("Silver", SPOT, Vector3(3.0, 0, -3.4), -PI / 4)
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
	box.size = (to - from).abs()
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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/cellar")
	var path := "res://scenes/tiles/cellar/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	var path := "res://materials/%s.tres" % id
	ResourceSaver.save(m, path)
	return load(path)
