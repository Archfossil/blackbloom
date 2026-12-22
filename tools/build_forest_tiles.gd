extends SceneTree
## Wrote the Wolfswood's road areas: one open-air tile per Forest card, and the forest camp, into
## scenes/tiles/road. Once hand-edited, the .tscn files are the real thing. Running this again
## OVERWRITES the tiles it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_forest_tiles.gd -- deadfall grove

const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["rubble", "wood", "wall", "road", "mud", "water"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.loam = _tinted("loam", Color("3f4a2e"))
	_mats.thicket = _tinted("thicket", Color("27361f"))
	_mats.leaf = _tinted("leaf", Color("2f4a2c"))
	_mats.bark = _tinted("bark", Color("4a3a2a"))
	_mats.silk = _tinted("silk", Color("b8b8b0"))
	var tiles := {"crossroads_shrine": _shrine, "deadfall": _deadfall, "woodcutters": _woodcutters, "wolf_pack": _wolf_pack,
		"grove": _grove, "webbed_hollow": _webbed_hollow, "tangled_trails": _tangled_trails, "forest_camp": _camp}
	var asked := OS.get_cmdline_user_args()
	for id: String in tiles:
		if asked.is_empty() or id in asked:
			tiles[id].call()
	quit()


## Where a track crosses the road, a little roofed shrine on the corner.
func _shrine() -> void:
	_woods("crossroads_shrine", 7.0, 15.0)
	_decor("CrossTrack", Vector3(-7, 0.01, -1.1), Vector3(7, 0.03, 1.1), "road")
	_box("Plinth", Vector3(2.4, 0, -3.2), Vector3(3.6, 1.1, -2.2), "wall")
	_box("Niche", Vector3(2.5, 1.1, -3.1), Vector3(3.5, 1.9, -2.9), "wall")
	_decor("ShrineRoof", Vector3(2.2, 1.9, -3.4), Vector3(3.8, 2.1, -2.0), "wood")
	_spot("Shrine", SPOT, Vector3(3.0, 0, -1.4), PI)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## Trunks down across the road, roots in the air on one side and crowns on the other.
func _deadfall() -> void:
	_woods("deadfall", 7.0, 15.0)
	for z: float in [-3.0, -1.6]:
		_decor("Trunk", Vector3(-6.4, 0, z), Vector3(5.8, 0.8, z + 0.8), "bark")
	_box("RootPlate", Vector3(-6.4, 0, -3.6), Vector3(-5.2, 2.6, -1.0), "mud")
	_box("Crowns", Vector3(4.6, 0, -4.2), Vector3(6.4, 2.0, -0.6), "leaf")
	_spot("Deadfall", SPOT, Vector3(0, 0, 1.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.8))
	_save()


## A clearing off the road: a lean-to, a woodpile, a smoking fire and a stump with an axe in it.
func _woodcutters() -> void:
	_woods("woodcutters", 7.0, 15.0)
	_decor("Clearing", Vector3(1.6, 0.006, -7.0), Vector3(6.5, 0.02, 0.0), "mud")
	_box("LeanTo", Vector3(4.6, 0, -6.6), Vector3(6.4, 2.0, -3.4), "wood")
	_decor("LeanToRoof", Vector3(4.2, 2.0, -6.8), Vector3(6.4, 2.15, -3.2), "leaf")
	_box("Woodpile", Vector3(2.0, 0, -6.8), Vector3(3.8, 0.9, -5.9), "bark")
	_box("Stump", Vector3(2.4, 0, -2.0), Vector3(3.0, 0.5, -1.4), "bark")
	_decor("Smoke", Vector3(3.3, 0.0, -4.0), Vector3(3.7, 0.3, -3.6), "rubble")
	_spot("Camp", SPOT, Vector3(2.6, 0, -3.4), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## Close trees on both sides, and the road narrowing ahead into shadow.
func _wolf_pack() -> void:
	_woods("wolf_pack", 7.0, 15.0)
	for at: Vector3 in [Vector3(-3.6, 0, -6.0), Vector3(3.8, 0, -8.5), Vector3(-4.2, 0, 3.5), Vector3(4.0, 0, 1.0)]:
		_tree(at)
	_spot("Howl", SPOT, Vector3(0, 0, 4.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 7.5))
	var wolves: Array[Vector3] = [Vector3(-1.0, 0, -11.0), Vector3(1.6, 0, -10.0), Vector3(-3.0, 0, -9.0), Vector3(3.2, 0, -12.0), Vector3(0.2, 0, -13.0)]
	for i in wolves.size():
		_spot("Foe%d" % (i + 1), ENEMY, wolves[i])
	_save()


## A ring of huge old trunks round a clearing, and a fire pit someone left long ago.
func _grove() -> void:
	_woods("grove", 9.0, 12.0)
	for i in 8:
		var angle := TAU * i / 8.0
		var at := Vector3(cos(angle) * 6.6, 0, sin(angle) * 6.6 - 1.0)
		if absf(at.x) < 2.4:
			continue  # leave the road through
		_box("OldTrunk", at + Vector3(-0.9, 0, -0.9), at + Vector3(0.9, 6.0, 0.9), "bark")
		_decor("OldCrown", at + Vector3(-2.6, 5.0, -2.6), at + Vector3(2.6, 8.5, 2.6), "leaf")
	_spot("Fire", SPOT, Vector3(-2.6, 0, -1.0))
	_spot("Wagon", SPOT, Vector3(2.6, 0, 3.5))
	_save()


## Grey silk strung overhead from tree to tree, thick enough to dim the light.
func _webbed_hollow() -> void:
	_woods("webbed_hollow", 7.0, 15.0)
	for z: float in [-10.0, -7.5, -5.0, -2.5]:
		_decor("Canopy", Vector3(-6.5, 3.4 + 0.2 * sin(z), z), Vector3(6.5, 3.45 + 0.2 * sin(z), z + 1.8), "silk")
	for x: float in [-1.8, 1.4]:
		_decor("Strand", Vector3(x, 0.3, -6.2), Vector3(x + 0.05, 3.4, -6.15), "silk")
	_decor("Cocoon", Vector3(4.6, 2.0, -8.0), Vector3(5.2, 3.3, -7.4), "silk")
	_spot("Webs", SPOT, Vector3(0, 0, 0.5), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.5))
	_spot("Foe1", ENEMY, Vector3(-2.0, 0, -8.5))
	_spot("Foe2", ENEMY, Vector3(2.2, 0, -10.0))
	_save()


## The road gives out into a fan of deer paths between the trees.
func _tangled_trails() -> void:
	_woods("tangled_trails", 7.0, 15.0, false)
	_decor("RoadEnd", Vector3(-1.4, 0.005, 2.0), Vector3(1.4, 0.02, 15.0), "road")
	for i in 5:
		var path := _decor("DeerPath", Vector3(-0.3, 0.008, -8.0), Vector3(0.3, 0.02, 2.0), "mud")
		path.position += Vector3(-4.0 + 2.0 * i, 0, 0)
		path.rotation.y = (i - 2) * 0.22
	_decor("RoadOn", Vector3(-1.4, 0.005, -15.0), Vector3(1.4, 0.02, -10.0), "road")
	for at: Vector3 in [Vector3(-3.0, 0, -4.0), Vector3(3.0, 0, -3.0), Vector3(-1.0, 0, -6.5), Vector3(5.0, 0, -7.0), Vector3(-5.2, 0, -8.0)]:
		_tree(at)
	_spot("Trails", SPOT, Vector3(0, 0, 3.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 7.0))
	_save()


## A clearing among the trees, off the road.
func _camp() -> void:
	_woods("forest_camp", 8.0, 9.0, false)
	_spot("Fire", SPOT, Vector3(0, 0, 0))
	_spot("Wagon", SPOT, Vector3(-4.5, 0, -2.0))
	for at: Vector3 in [Vector3(5.0, 0, 5.5), Vector3(4.6, 0, -4.0)]:
		_tree(at)
	var raiders: Array[Vector3] = [Vector3(-6.5, 0, -7.5), Vector3(-5.0, 0, -8.0), Vector3(6.0, 0, -7.0), Vector3(-6.8, 0, 6.5)]
	for i in raiders.size():
		_spot("Rat%d" % (i + 1), ENEMY, raiders[i])
	_save()


## Forest floor between two walls of thicket, trees along them, open to the sky, with a gap at each end.
func _woods(id: String, hx: float, hz: float, road := true) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, BANK + 6.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), "loam")
	if road:
		_decor("Road", Vector3(-1.4, 0.005, -hz), Vector3(1.4, 0.02, hz), "road")
	_box("BankW", Vector3(-hx, 0, -hz), Vector3(-hx + T, BANK, hz), "thicket")
	_box("BankE", Vector3(hx - T, 0, -hz), Vector3(hx, BANK, hz), "thicket")
	for side: String in ["N", "S"]:
		var edge := hz * (1.0 if side == "S" else -1.0)
		var inner := edge - signf(edge) * T
		_box("Bank" + side, Vector3(-hx, 0, minf(inner, edge)), Vector3(-1.5, BANK, maxf(inner, edge)), "thicket")
		_box("Bank" + side, Vector3(1.5, 0, minf(inner, edge)), Vector3(hx, BANK, maxf(inner, edge)), "thicket")
		var c := TileConnector.new()
		c.position = Vector3(0, 0, edge)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)
	# Trees stand along the thicket, so the walls read as woods.
	for x: float in [-hx + 1.2, hx - 1.2]:
		var z := -hz + 2.5
		while z < hz - 1.5:
			_tree(Vector3(x, 0, z + 0.7 * sin(z * 1.3 + x)))
			z += 4.5


## A greybox tree: a trunk you bump into and a crown you don't.
func _tree(at: Vector3) -> void:
	_box("Trunk", at + Vector3(-0.3, 0, -0.3), at + Vector3(0.3, 3.2, 0.3), "bark")
	_decor("Crown", at + Vector3(-1.5, 2.6, -1.5), at + Vector3(1.5, 5.6, 1.5), "leaf")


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
