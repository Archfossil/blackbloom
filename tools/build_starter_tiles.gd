extends SceneTree
## Wrote the starter tiles and materials. The .tscn files are the real thing now: edit those by hand.
## Running this again OVERWRITES hall, crossing, gallery and camp:
##   godot --headless --path . -s tools/build_starter_tiles.gd

const H := 4.5
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	_mats.floor = _material("floor", Color("3f3c3a"), 0.35)
	_mats.wall = _material("wall", Color("4e4b4c"), 0.3)
	_mats.wood = _material("wood", Color("4b3624"), 0.8)
	_mats.rubble = _material("rubble", Color("35322f"), 0.6)
	_mats.door = _material("door", Color("2c3b46"), 0.5)
	_hall()
	_crossing()
	_gallery()
	_camp()
	quit()


func _hall() -> void:
	_begin("hall", AABB(Vector3(-2, 0, -7), Vector3(7, H, 14)))
	_box("Floor", Vector3(-2, -T, -7), Vector3(2, 0, 7), "floor")
	_box("AlcoveFloor", Vector3(2, -T, -2), Vector3(5, 0, 2), "floor")
	_box("WallWest", Vector3(-2, 0, -7), Vector3(-1.5, H, 7), "wall")
	_box("WallEastA", Vector3(1.5, 0, -7), Vector3(2, H, -1.5), "wall")
	_box("WallEastB", Vector3(1.5, 0, 1.5), Vector3(2, H, 7), "wall")
	_box("AlcoveNorth", Vector3(2, 0, -2), Vector3(5, H, -1.5), "wall")
	_box("AlcoveSouth", Vector3(2, 0, 1.5), Vector3(5, H, 2), "wall")
	_box("AlcoveBack", Vector3(4.5, 0, -1.5), Vector3(5, H, 1.5), "wall")
	_box("LintelNorth", Vector3(-1.5, 3, -7), Vector3(1.5, H, -6.5), "wall")
	_box("LintelSouth", Vector3(-1.5, 3, 6.5), Vector3(1.5, H, 7), "wall")
	_box("Rib", Vector3(-1.5, 3.6, -3.2), Vector3(1.5, H, -2.8), "wall")
	_ceiling(Vector3(-2, H, -7), Vector3(5, H + 0.3, 7))
	_door("N", Vector3(0, 0, -7))
	_door("S", Vector3(0, 0, 7))
	_mark("Enemy1", TileMarker.Kind.ENEMY, Vector3(0, 0, -4.5))
	_mark("Enemy2", TileMarker.Kind.ENEMY, Vector3(0.3, 0, 3.5))
	_mark("Trap1", TileMarker.Kind.TRAP, Vector3(0, 0, 4.8))
	_mark("Loot1", TileMarker.Kind.LOOT, Vector3(3.9, 0, 0), PI * 1.5)
	_mark("Torch1", TileMarker.Kind.TORCH, Vector3(-1.45, 2.2, 0), PI / 2)
	_save()


func _crossing() -> void:
	_begin("crossing", AABB(Vector3(-7, 0, -7), Vector3(14, H, 14)))
	_room(7, 7, {"N": 0.0, "E": 0.0, "S": 0.0, "W": 0.0})
	for x: float in [-3.2, 3.2]:
		for z: float in [-3.2, 3.2]:
			_box("Pillar", Vector3(x - 0.5, 0, z - 0.5), Vector3(x + 0.5, H, z + 0.5), "wall")
	_box("CrateA", Vector3(-6.2, 0, 4.2), Vector3(-5.0, 1.15, 5.4), "wood")
	_box("CrateB", Vector3(-4.9, 0, 4.9), Vector3(-4.0, 0.9, 5.8), "wood")
	_box("CrateC", Vector3(4.3, 0, -5.9), Vector3(5.6, 1.15, -4.7), "wood")
	_mark("Enemy1", TileMarker.Kind.ENEMY, Vector3(0, 0, -1.5))
	_mark("Enemy2", TileMarker.Kind.ENEMY, Vector3(1.8, 0, 1.2))
	_mark("Enemy3", TileMarker.Kind.ENEMY, Vector3(-1.8, 0, 1.2))
	_mark("Enemy4", TileMarker.Kind.ENEMY, Vector3(5.2, 0, 4.8))
	_mark("Trap1", TileMarker.Kind.TRAP, Vector3(0, 0, 5.2))
	_mark("Trap2", TileMarker.Kind.TRAP, Vector3(-5.2, 0, 0), PI / 2)
	_mark("Loot1", TileMarker.Kind.LOOT, Vector3(-5.6, 0, -5.8))
	_mark("Torch1", TileMarker.Kind.TORCH, Vector3(3.8, 2.2, 6.45), PI)
	_mark("Torch2", TileMarker.Kind.TORCH, Vector3(-3.8, 2.2, -6.45))
	_save()


func _gallery() -> void:
	_begin("gallery", AABB(Vector3(-6, 0, -9), Vector3(12, H, 18)))
	_room(6, 9, {"N": 2.8, "S": -2.8, "W": -4.0})
	for z: float in [-5.5, 0.0, 5.5]:
		_box("ColumnWest", Vector3(-3.4, 0, z - 0.45), Vector3(-2.5, H, z + 0.45), "wall")
		_box("ColumnEast", Vector3(2.5, 0, z - 0.45), Vector3(3.4, H, z + 0.45), "wall")
	_box("LowWallA", Vector3(-1.6, 0, 2.6), Vector3(1.6, 1.1, 3.1), "rubble")
	_box("LowWallB", Vector3(3.6, 0, -2.9), Vector3(5.4, 1.1, -2.4), "rubble")
	_box("Table", Vector3(-1.1, 0, -3.6), Vector3(1.1, 0.85, -2.5), "wood")
	_mark("Enemy1", TileMarker.Kind.ENEMY, Vector3(0, 0, -1.2))
	_mark("Enemy2", TileMarker.Kind.ENEMY, Vector3(-1.9, 0, -5.0))
	_mark("Enemy3", TileMarker.Kind.ENEMY, Vector3(1.9, 0, -5.4))
	_mark("Enemy4", TileMarker.Kind.ENEMY, Vector3(4.4, 0, 2.4))
	_mark("Enemy5", TileMarker.Kind.ENEMY, Vector3(-4.6, 0, 2.2))
	_mark("Trap1", TileMarker.Kind.TRAP, Vector3(-2.2, 0, 7.4))
	_mark("Trap2", TileMarker.Kind.TRAP, Vector3(0.4, 0, 0.9))
	_mark("Loot1", TileMarker.Kind.LOOT, Vector3(4.6, 0, 7.6), PI)
	_mark("Loot2", TileMarker.Kind.LOOT, Vector3(-4.6, 0, -7.6))
	_mark("Torch1", TileMarker.Kind.TORCH, Vector3(5.45, 2.2, 0.5), -PI / 2)
	_mark("Torch2", TileMarker.Kind.TORCH, Vector3(-5.45, 2.2, 5.0), PI / 2)
	_save()


func _camp() -> void:
	_begin("camp", AABB(Vector3(-5, 0, -5), Vector3(10, H, 10)))
	_root.role = "camp"
	_room(5, 5, {"N": 0.0, "S": 0.0})
	_box("BedrollA", Vector3(-4.0, 0, -0.9), Vector3(-2.1, 0.14, -0.1), "wood")
	_box("BedrollB", Vector3(-4.0, 0, 0.7), Vector3(-2.1, 0.14, 1.5), "wood")
	_box("Crates", Vector3(3.2, 0, 2.6), Vector3(4.3, 1.1, 4.2), "wood")
	_mark("Campfire", TileMarker.Kind.CAMPFIRE, Vector3(1.6, 0, 0))
	_mark("Loot1", TileMarker.Kind.LOOT, Vector3(3.9, 0, -3.9))
	_mark("Torch1", TileMarker.Kind.TORCH, Vector3(-4.45, 2.2, -3.0), PI / 2)
	_save()


# --- Building blocks ---

func _begin(id: String, bounds: AABB) -> void:
	_root = MapTile.new()
	_root.name = id.capitalize()
	_root.tile_id = id
	_root.bounds = bounds
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)


## A rectangular room, half-extents hx by hz. doors = {side: offset along that wall}.
func _room(hx: float, hz: float, doors: Dictionary) -> void:
	_box("Floor", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), "floor")
	_ceiling(Vector3(-hx, H, -hz), Vector3(hx, H + 0.3, hz))
	for side: String in ["N", "E", "S", "W"]:
		var along_x := side == "N" or side == "S"
		var half := hx if along_x else hz
		var edge := (hz if along_x else hx) * (1.0 if side == "S" or side == "E" else -1.0)
		var inner := edge - signf(edge) * T
		var spans: Array = [[-half, half, 0.0]]
		if doors.has(side):
			var o: float = doors[side]
			spans = [[-half, o - 1.5, 0.0], [o + 1.5, half, 0.0], [o - 1.5, o + 1.5, 3.0]]
			_door(side, Vector3(o, 0, edge) if along_x else Vector3(edge, 0, o))
		for s: Array in spans:
			var a := Vector3(s[0], s[2], inner) if along_x else Vector3(inner, s[2], s[0])
			var b := Vector3(s[1], H, edge) if along_x else Vector3(edge, H, s[1])
			_box("Wall" + side, a.min(b), a.max(b), "wall")


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)


func _ceiling(from: Vector3, to: Vector3) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats.wall
	box.use_collision = true
	box.collision_layer = 2
	_own(box, "Ceiling", _root)


func _door(side: String, at: Vector3) -> void:
	var c := TileConnector.new()
	c.position = at
	c.rotation.y = YAW[side]
	_own(c, "Door" + side, _root)


func _mark(id: String, kind: TileMarker.Kind, at: Vector3, yaw := 0.0) -> void:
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
	var path := "res://scenes/tiles/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _material(id: String, color: Color, uv_scale: float) -> StandardMaterial3D:
	var path := "res://materials/%s.tres" % id
	var noise := FastNoiseLite.new()
	noise.seed = hash(id)
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = 0.02
	noise.fractal_octaves = 3
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.45, 0.45, 0.45))
	ramp.set_color(1, Color(1, 1, 1))
	var albedo := NoiseTexture2D.new()
	albedo.noise = noise
	albedo.seamless = true
	albedo.width = 512
	albedo.height = 512
	albedo.color_ramp = ramp
	var normal := NoiseTexture2D.new()
	normal.noise = noise
	normal.seamless = true
	normal.as_normal_map = true
	normal.bump_strength = 6.0
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = albedo
	m.normal_enabled = true
	m.normal_texture = normal
	m.roughness = 0.95
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * uv_scale
	ResourceSaver.save(m, path)
	return load(path)
