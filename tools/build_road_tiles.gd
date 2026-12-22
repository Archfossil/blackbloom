extends SceneTree
## Wrote the road's landmark areas: one open-air tile per Overworld card, and the camp.
## Once hand-edited, the .tscn files are the real thing. Running this again OVERWRITES
## scenes/tiles/road, hand edits included:
##   godot --headless --path . -s tools/build_road_tiles.gd

const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	_mats.turf = load("res://materials/turf.tres")
	_mats.rubble = load("res://materials/rubble.tres")
	_mats.wood = load("res://materials/wood.tres")
	_mats.wall = load("res://materials/wall.tres")
	_mats.grass = _tinted("grass", Color("5d7a45"))
	_mats.hedge = _tinted("hedge", Color("3f5a33"))
	_mats.road = _tinted("road", Color("7a6a52"))
	_mats.mud = _tinted("mud", Color("3e3326"))
	_mats.water = _tinted("water", Color("2f4a5e"))
	_waystone()
	_travellers()
	_rutted_road()
	_camp()
	quit()


## A crossroads with a standing stone in the corner.
func _waystone() -> void:
	_field("waystone", 7.0, 15.0)
	_decor("CrossRoad", Vector3(-7, 0.01, -1.3), Vector3(7, 0.03, 1.3), "road")
	_box("Stone", Vector3(2.4, 0, -2.6), Vector3(3.2, 2.6, -2.0), "wall")
	_decor("StoneCap", Vector3(2.3, 2.6, -2.7), Vector3(3.3, 2.8, -1.9), "wall")
	_spot("Stone", SPOT, Vector3(2.8, 0, -1.2), PI)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## A painted cart pulled off to one side.
func _travellers() -> void:
	_field("travellers", 7.0, 15.0)
	_box("Cart", Vector3(3.0, 0, -4.8), Vector3(5.2, 1.6, -1.6), "wood")
	_decor("CartCanvas", Vector3(3.0, 1.6, -4.8), Vector3(5.2, 2.5, -1.6), "grass")
	_spot("Cart", SPOT, Vector3(2.3, 0, -3.2), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## The road washed out halfway along: the ruts are in the way.
func _rutted_road() -> void:
	_field("rutted_road", 7.0, 15.0)
	for x: float in [-1.1, 0.9]:
		_decor("Rut", Vector3(x, 0.02, -4.5), Vector3(x + 0.35, 0.05, 1.5), "mud")
	_decor("Washout", Vector3(-2.6, 0.015, -3.0), Vector3(2.6, 0.03, 0.0), "mud")
	_spot("Ruts", SPOT, Vector3(0, 0, 2.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## A clearing by the river, off the road.
func _camp() -> void:
	_field("camp", 8.0, 9.0, false)
	_decor("River", Vector3(5.5, 0.01, -9), Vector3(8, 0.03, 9), "water")
	_spot("Fire", SPOT, Vector3(0, 0, 0))
	_spot("Wagon", SPOT, Vector3(-4.5, 0, -2.0))
	var rats: Array[Vector3] = [Vector3(-6.5, 0, -7.5), Vector3(-5.0, 0, -8.0), Vector3(6.0, 0, -7.0), Vector3(-6.8, 0, 6.5)]
	for i in rats.size():
		_spot("Rat%d" % (i + 1), ENEMY, rats[i])
	_save()


## Grass between two hedge banks, open to the sky, with a gap at each end. road: a track down the middle.
func _field(id: String, hx: float, hz: float, road := true) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, BANK + 2.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), "grass")
	if road:
		_decor("Road", Vector3(-1.4, 0.005, -hz), Vector3(1.4, 0.02, hz), "road")
	_box("BankW", Vector3(-hx, 0, -hz), Vector3(-hx + T, BANK, hz), "hedge")
	_box("BankE", Vector3(hx - T, 0, -hz), Vector3(hx, BANK, hz), "hedge")
	for side: String in ["N", "S"]:
		var edge := hz * (1.0 if side == "S" else -1.0)
		var inner := edge - signf(edge) * T
		_box("Bank" + side, Vector3(-hx, 0, minf(inner, edge)), Vector3(-1.5, BANK, maxf(inner, edge)), "hedge")
		_box("Bank" + side, Vector3(1.5, 0, minf(inner, edge)), Vector3(hx, BANK, maxf(inner, edge)), "hedge")
		var c := TileConnector.new()
		c.position = Vector3(0, 0, edge)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)


func _decor(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = to - from
	mesh.mesh = box
	mesh.position = (from + to) * 0.5
	mesh.material_override = _mats[mat]
	_own(mesh, id, _root)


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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/road")
	var path := "res://scenes/tiles/road/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	var path := "res://materials/%s.tres" % id
	ResourceSaver.save(m, path)
	return load(path)
