extends SceneTree
## Wrote the towns: one open-air tile each, a square with its districts' doors around it.
## Once hand-edited, the .tscn files are the real thing. Running this again OVERWRITES
## scenes/tiles/town, hand edits included:
##   godot --headless --path . -s tools/build_town_tiles.gd

const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["grass", "hedge", "road", "wood", "wall", "turf", "mud", "water", "rubble"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.jade = _plain(Color("4f8a6a"))
	_mats.black = _plain(Color("26262a"))
	_mats.thatch = _plain(Color("8a7444"))
	_mats.canvas = _plain(Color("b8a27a"))
	_mats.white = _plain(Color("d8d0c0"))
	_mats.plaster = _plain(Color("a8977a"))
	_mats.chalk = _plain(Color("c9c2b4"))
	_harrows_ford()
	quit()


## Harrow's Ford: a river town on the old road. The Common on the west side (the inn, the
## outfitter, the healer), the Market on the east (the Faction halls and the stall), Tavern Row in
## the south-east corner, and the road north to the barrow, where the wagon waits.
func _harrows_ford() -> void:
	_field("harrows_ford", 13.0, 16.0)
	_decor("Square", Vector3(-6.5, 0.008, -7.0), Vector3(6.5, 0.022, 6.0), "road")
	_decor("River", Vector3(-13.0, 0.01, 14.0), Vector3(-2.0, 0.03, 15.5), "water")
	# The Common
	_house("Inn", Vector3(-12.5, 0, -12.0), Vector3(-7.0, 4.2, -3.5), "thatch", "white", "plaster")
	_spot("Inn", SPOT, Vector3(-6.0, 0, -7.75), -PI / 2)
	_house("Outfitter", Vector3(-12.5, 0, -1.5), Vector3(-7.5, 3.4, 4.5), "wood", "wood", "plaster")
	_spot("Outfitter", SPOT, Vector3(-6.5, 0, 1.5), -PI / 2)
	_house("Healer", Vector3(-12.5, 0, 6.5), Vector3(-8.0, 3.8, 12.5), "white", "jade", "chalk")
	_box("HealerSpire", Vector3(-11.0, 3.8, 8.5), Vector3(-9.5, 6.2, 10.0), "chalk")
	_spot("Healer", SPOT, Vector3(-7.0, 0, 9.5), -PI / 2)
	# The Market
	_house("Hearthroot", Vector3(7.0, 0, -12.0), Vector3(12.5, 3.8, -5.0), "thatch", "jade", "plaster")
	_spot("Hearthroot", SPOT, Vector3(6.0, 0, -8.5), PI / 2)
	_house("Saltway", Vector3(7.0, 0, -3.0), Vector3(12.5, 3.8, 3.0), "black", "black", "wall")
	_spot("Saltway", SPOT, Vector3(6.0, 0, 0.0), PI / 2)
	_box("Stall", Vector3(2.8, 0, -4.4), Vector3(5.2, 1.0, -3.2), "wood")
	_decor("StallCanvas", Vector3(2.6, 2.1, -4.6), Vector3(5.4, 2.2, -3.0), "canvas")
	for x: float in [2.7, 5.2]:
		_box("StallPost", Vector3(x, 1.0, -4.5), Vector3(x + 0.1, 2.1, -4.4), "wood")
	_spot("Market", SPOT, Vector3(4.0, 0, -2.4), PI)
	# Tavern Row
	_house("Tavern", Vector3(7.0, 0, 6.0), Vector3(12.5, 4.0, 14.0), "thatch", "wood", "plaster")
	_spot("Tavern", SPOT, Vector3(6.0, 0, 10.0), PI / 2)
	# The road out
	_spot("Wagon", SPOT, Vector3(3.6, 0, -13.0))
	_spot("Folk", SPOT, Vector3(-1.5, 0, 3.0))
	_save()


## A house: walls, a roof that overhangs, and a band of colour over the door (the side facing the square).
func _house(id: String, from: Vector3, to: Vector3, roof: String, band: String, walls: String) -> void:
	_box(id, from, to, walls)
	_decor(id + "Roof", Vector3(from.x - 0.3, to.y, from.z - 0.3), Vector3(to.x + 0.3, to.y + 0.35, to.z + 0.3), roof)
	var door_x := to.x if from.x < 0 else from.x
	var out := 0.06 if from.x < 0 else -0.06
	var mid := (from.z + to.z) * 0.5
	_decor(id + "Door", Vector3(door_x, 0, mid - 0.7) + Vector3(minf(out, 0), 0, 0), Vector3(door_x, 2.2, mid + 0.7) + Vector3(maxf(out, 0), 0, 0), "wood")
	_decor(id + "Band", Vector3(door_x, 2.6, from.z + 0.4) + Vector3(minf(out, 0), 0, 0), Vector3(door_x, 3.0, to.z - 0.4) + Vector3(maxf(out, 0), 0, 0), band)


## Grass inside hedge banks, open to the sky, with a gap at each end and the road down the middle.
func _field(id: String, hx: float, hz: float) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, BANK + 4.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), "grass")
	_decor("Road", Vector3(-1.6, 0.005, -hz), Vector3(1.6, 0.02, hz), "road")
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
	box.size = (to - from).abs()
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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/town")
	var path := "res://scenes/tiles/town/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


## Saved inside the scene: these colours belong to the town alone.
func _plain(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	return m
