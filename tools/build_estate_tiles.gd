extends SceneTree
## Wrote the Estate's tile (scenes/tiles/town/estate.tscn): open fields inside hedge banks, a lane up
## from the gate to the house's foundations, and ten plots along it, five a side. The house and what's
## built on the plots are put up by EstateLevel, by the Estate's size and buildings.
## Once hand-edited, the .tscn is the real thing. Running this again OVERWRITES it, hand edits included:
##   godot --headless --path . -s tools/build_estate_tiles.gd

const BANK := 2.6
const T := 0.5
const SPOT := TileMarker.Kind.SPOT
const HX := 16.0
const HZ := 18.0

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["grass", "hedge", "road", "wood", "turf", "mud", "rubble"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.leaf = _plain(Color("2f4a2c"))
	_mats.bark = _plain(Color("4a3a2a"))
	_mats.furrow = _plain(Color("5a4630"))
	_mats.crop = _plain(Color("6f7a3a"))
	_estate()
	quit()


func _estate() -> void:
	_root = MapTile.new()
	_root.name = "Estate"
	_root.tile_id = "estate"
	_root.bounds = AABB(Vector3(-HX, 0, -HZ), Vector3(HX * 2, BANK + 4.0, HZ * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-HX, -T, -HZ), Vector3(HX, 0, HZ), "grass")
	_box("BankW", Vector3(-HX, 0, -HZ), Vector3(-HX + T, BANK, HZ), "hedge")
	_box("BankE", Vector3(HX - T, 0, -HZ), Vector3(HX, BANK, HZ), "hedge")
	_box("BankN", Vector3(-HX, 0, -HZ), Vector3(HX, BANK, -HZ + T), "hedge")
	_box("BankS", Vector3(-HX, 0, HZ - T), Vector3(-1.8, BANK, HZ), "hedge")
	_box("BankS", Vector3(1.8, 0, HZ - T), Vector3(HX, BANK, HZ), "hedge")
	# The lane up from the gate, and the yard before the house.
	_decor("Lane", Vector3(-1.6, 0.005, -9.0), Vector3(1.6, 0.02, HZ), "road")
	_decor("Yard", Vector3(-5.0, 0.006, -10.5), Vector3(5.0, 0.021, -7.0), "road")
	_box("GatepostW", Vector3(-2.2, 0, HZ - 0.8), Vector3(-1.8, 2.2, HZ - 0.4), "wood")
	_box("GatepostE", Vector3(1.8, 0, HZ - 0.8), Vector3(2.2, 2.2, HZ - 0.4), "wood")
	_spot("Gate", SPOT, Vector3(0, 0, HZ - 2.0))
	# Doorways, as the towns have: the level hedges over the one it comes in by.
	for side: Array in [["DoorS", HZ, PI], ["DoorN", -HZ, 0.0]]:
		var c := TileConnector.new()
		c.position = Vector3(0, 0, side[1])
		c.rotation.y = side[2]
		_own(c, side[0], _root)
	# The house's foundations, north of the yard; the house itself goes up with the Estate's size.
	_decor("Footings", Vector3(-6.0, 0.007, -16.5), Vector3(6.0, 0.03, -10.5), "rubble")
	_spot("Hall", SPOT, Vector3(0, 0, -9.0), PI)
	# Ten plots, five a side of the lane, each a patch of bare earth with its spot at the lane's edge,
	# facing the plot (a building goes up along the spot's +Z).
	var n := 1
	for z: float in [-4.0, 1.0, 6.0, 11.0, 15.0]:
		for side: float in [-1.0, 1.0]:
			var near := 2.4 * side
			var far := 10.0 * side
			_decor("Plot%d" % n + "Earth", Vector3(minf(near, far), 0.006, z - 2.0), Vector3(maxf(near, far), 0.02, z + 2.0), "mud")
			_spot("Plot%d" % n, SPOT, Vector3(2.2 * side, 0, z), -PI / 2 if side < 0 else PI / 2)
			n += 1
	# Fields beyond the plots: furrows and a crop, as far as the banks.
	for side: float in [-1.0, 1.0]:
		for i in 7:
			var z := -15.0 + i * 4.6
			_decor("Furrow", Vector3(minf(10.8 * side, 15.2 * side), 0.01, z), Vector3(maxf(10.8 * side, 15.2 * side), 0.12, z + 1.4),
				"crop" if i % 2 == 0 else "furrow")
	for at: Vector3 in [Vector3(-9.0, 0, -14.5), Vector3(9.5, 0, -14.0), Vector3(-13.5, 0, 16.0), Vector3(13.0, 0, 16.2)]:
		_tree(at)
	_spot("Folk", SPOT, Vector3(-3.4, 0, -8.0))
	_save()


func _tree(at: Vector3) -> void:
	_box("Trunk", at + Vector3(-0.3, 0, -0.3), at + Vector3(0.3, 3.0, 0.3), "bark")
	_decor("Crown", at + Vector3(-1.4, 2.4, -1.4), at + Vector3(1.4, 5.4, 1.4), "leaf")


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


func _plain(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	return m
