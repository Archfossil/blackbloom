extends SceneTree
## Wrote the towns: one open-air tile each, a square with its districts' doors around it.
## Once hand-edited, the .tscn files are the real thing. Running this again OVERWRITES the towns
## it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_town_tiles.gd -- thornwick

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
	_mats.leaf = _plain(Color("2f4a2c"))
	_mats.bark = _plain(Color("4a3a2a"))
	_mats.iron = _plain(Color("5a5e62"))
	var towns := {"harrows_ford": _harrows_ford, "thornwick": _thornwick}
	var asked := OS.get_cmdline_user_args()
	for id: String in towns:
		if asked.is_empty() or id in asked:
			towns[id].call()
	quit()


## Harrow's Ford: a river town on the old road. The Common down the west side (the inn and its
## training yard, the outfitter and its wagon yard, the healer), the Market on the east (the Faction
## halls, the stall and the moneychanger's booth), Tavern Row in the south-east, and the road north to
## the barrow, where the wagon waits. Every door has its own frontage and every errand its own spot:
## at least 5 m between buildings, the street 14 m wide, no two prompts closer than 3 m.
func _harrows_ford() -> void:
	_field("harrows_ford", 20.0, 26.0)
	_decor("Square", Vector3(-7.0, 0.008, -16.0), Vector3(7.0, 0.022, 12.0), "road")
	_decor("River", Vector3(-19.5, 0.01, 23.6), Vector3(-2.0, 0.03, 25.2), "water")
	# The Common
	_house("Inn", Vector3(-15.0, 0, -24.0), Vector3(-7.0, 4.8, -14.0), "thatch", "white", "plaster")
	_spot("Inn", SPOT, Vector3(-6.0, 0, -19.0), -PI / 2)
	_spot("Terms", SPOT, Vector3(-6.0, 0, -15.5), -PI / 2)
	_yard("TrainingYard", -15.0, -7.5, -12.0, -5.0)
	_dummy(Vector3(-11.5, 0, -8.5))
	_spot("Train", SPOT, Vector3(-6.0, 0, -8.5), -PI / 2)
	_house("Outfitter", Vector3(-15.0, 0, -3.0), Vector3(-7.0, 3.8, 6.0), "wood", "wood", "plaster")
	_spot("Outfitter", SPOT, Vector3(-6.0, 0, 1.5), -PI / 2)
	_yard("WagonYard", -15.0, -7.5, 8.0, 13.0)
	_cart(Vector3(-11.5, 0, 10.5))
	_spot("Wagons", SPOT, Vector3(-6.0, 0, 10.5), -PI / 2)
	_house("Healer", Vector3(-15.0, 0, 15.0), Vector3(-7.0, 4.2, 22.0), "white", "jade", "chalk")
	_box("HealerSpire", Vector3(-12.0, 4.2, 17.8), Vector3(-10.5, 6.8, 19.3), "chalk")
	_spot("Healer", SPOT, Vector3(-6.0, 0, 18.5), -PI / 2)
	# The Market
	_house("Hearthroot", Vector3(7.0, 0, -23.0), Vector3(15.0, 4.2, -14.0), "thatch", "jade", "plaster")
	_spot("Hearthroot", SPOT, Vector3(6.0, 0, -18.5), PI / 2)
	_house("Saltway", Vector3(7.0, 0, -10.0), Vector3(15.0, 4.2, -1.0), "black", "black", "wall")
	_spot("Saltway", SPOT, Vector3(6.0, 0, -5.5), PI / 2)
	_stall(8.0, 2.0, 5.0)
	_spot("Market", SPOT, Vector3(7.0, 0, 3.5), PI / 2)
	_booth(8.0, 7.5, 9.5)
	_spot("Moneychanger", SPOT, Vector3(6.8, 0, 8.5), PI / 2)
	# Tavern Row
	_house("Tavern", Vector3(7.0, 0, 12.0), Vector3(15.0, 4.4, 22.0), "thatch", "wood", "plaster")
	_spot("Tavern", SPOT, Vector3(6.0, 0, 17.0), PI / 2)
	_spot("Den", SPOT, Vector3(6.0, 0, 20.5), PI / 2)
	# The contract board, on its own posts in the square
	_spot("Board", SPOT, Vector3(3.5, 0, -11.0), PI / 2)
	for at: Vector3 in [Vector3(17.5, 0, -5.5), Vector3(17.5, 0, 9.0), Vector3(-17.5, 0, -8.5), Vector3(-17.5, 0, 4.0)]:
		_tree(at)
	# The road out
	_spot("Wagon", SPOT, Vector3(3.6, 0, -22.0))
	_signpost(Vector3(-3.6, 0, -22.0))
	_spot("Estate", SPOT, Vector3(-3.6, 0, -21.2))
	_spot("Folk", SPOT, Vector3(-2.8, 0, 3.0))
	_spot("Folk2", SPOT, Vector3(2.8, 0, -15.0), PI)
	_spot("Folk3", SPOT, Vector3(-2.8, 0, 15.0))
	_save()


## Thornwick: a market town on the edge of the Wolfswood. The Common down the west side (the inn
## and its training yard, the outfitter and its wagon yard, the healer and the tavern), the Market on
## the east (the Faction halls, the stall and the moneychanger), the Workshops and the wainwright's
## shed at the south-east, and the road out at the north, where the woods begin.
func _thornwick() -> void:
	_field("thornwick", 20.0, 30.0)
	_decor("Square", Vector3(-7.0, 0.008, -20.0), Vector3(7.0, 0.022, 6.0), "road")
	# The Common
	_house("Inn", Vector3(-15.0, 0, -28.0), Vector3(-7.0, 4.8, -18.0), "thatch", "white", "plaster")
	_spot("Inn", SPOT, Vector3(-6.0, 0, -23.0), -PI / 2)
	_spot("Terms", SPOT, Vector3(-6.0, 0, -19.5), -PI / 2)
	_yard("TrainingYard", -15.0, -7.5, -16.0, -9.0)
	_dummy(Vector3(-11.5, 0, -12.5))
	_spot("Train", SPOT, Vector3(-6.0, 0, -12.5), -PI / 2)
	_house("Outfitter", Vector3(-15.0, 0, -7.0), Vector3(-7.0, 3.8, 2.0), "wood", "wood", "plaster")
	_spot("Outfitter", SPOT, Vector3(-6.0, 0, -2.5), -PI / 2)
	_yard("WagonYard", -15.0, -7.5, 4.0, 9.0)
	_cart(Vector3(-11.5, 0, 6.5))
	_spot("Wagons", SPOT, Vector3(-6.0, 0, 6.5), -PI / 2)
	_house("Healer", Vector3(-15.0, 0, 11.0), Vector3(-7.0, 4.2, 18.0), "white", "jade", "chalk")
	_box("HealerSpire", Vector3(-12.0, 4.2, 13.8), Vector3(-10.5, 6.8, 15.3), "chalk")
	_spot("Healer", SPOT, Vector3(-6.0, 0, 14.5), -PI / 2)
	_house("Tavern", Vector3(-15.0, 0, 20.0), Vector3(-7.0, 4.4, 28.0), "thatch", "wood", "plaster")
	_spot("Tavern", SPOT, Vector3(-6.0, 0, 24.0), -PI / 2)
	_spot("Den", SPOT, Vector3(-6.0, 0, 27.5), -PI / 2)
	# The Market
	_house("Hearthroot", Vector3(7.0, 0, -27.0), Vector3(15.0, 4.2, -18.0), "thatch", "jade", "plaster")
	_spot("Hearthroot", SPOT, Vector3(6.0, 0, -22.5), PI / 2)
	_house("Saltway", Vector3(7.0, 0, -14.0), Vector3(15.0, 4.2, -5.0), "black", "black", "wall")
	_spot("Saltway", SPOT, Vector3(6.0, 0, -9.5), PI / 2)
	_stall(8.0, -2.0, 1.0)
	_spot("Market", SPOT, Vector3(7.0, 0, -0.5), PI / 2)
	_booth(8.0, 3.5, 5.5)
	_spot("Moneychanger", SPOT, Vector3(6.8, 0, 4.5), PI / 2)
	# The Workshops: a wheelwright's yard with a wide door and a wheel against the wall; the
	# wainwright's open shed beyond, a cart bed waiting under it.
	_house("Workshops", Vector3(7.0, 0, 9.0), Vector3(15.0, 4.8, 20.0), "rubble", "iron", "wall")
	_decor("Wheel", Vector3(6.85, 0.1, 16.6), Vector3(6.95, 1.5, 18.0), "bark")
	_spot("Workshops", SPOT, Vector3(6.0, 0, 14.5), PI / 2)
	_shed(Vector3(8.0, 0, 23.0), Vector3(14.0, 3.4, 28.0))
	_box("CartBed", Vector3(9.5, 0, 24.0), Vector3(11.5, 0.7, 27.0), "wood")
	_spot("Wainwright", SPOT, Vector3(6.8, 0, 25.5), PI / 2)
	# The contract board the farmers stand around, and the well.
	_spot("Board", SPOT, Vector3(-3.5, 0, -8.0), -PI / 2)
	_box("Well", Vector3(2.6, 0, -15.0), Vector3(4.2, 0.8, -13.4), "rubble")
	# The Wolfswood starts at the gate.
	for at: Vector3 in [Vector3(-4.8, 0, -28.6), Vector3(-4.4, 0, 28.6), Vector3(4.4, 0, 28.6), Vector3(-17.5, 0, -12.5),
			Vector3(17.5, 0, -11.5), Vector3(-17.5, 0, 6.5), Vector3(17.5, 0, 2.0), Vector3(17.5, 0, 21.5)]:
		_tree(at)
	_spot("Wagon", SPOT, Vector3(3.4, 0, -25.0))
	_signpost(Vector3(-3.6, 0, -26.0))
	_spot("Estate", SPOT, Vector3(-3.6, 0, -25.2))
	_spot("Folk", SPOT, Vector3(-2.4, 0, -5.8))
	_spot("Folk2", SPOT, Vector3(3.0, 0, 8.0), PI)
	_spot("Folk3", SPOT, Vector3(-2.8, 0, 19.0))
	_save()


## A yard open to the street: a board fence down the back and both sides. `front` is the street side's x.
func _yard(id: String, back: float, front: float, z0: float, z1: float) -> void:
	var lo := minf(back, front)
	var hi := maxf(back, front)
	var bx := back - 0.08 if back < front else back + 0.08
	_box(id + "Back", Vector3(minf(bx, back), 0, z0), Vector3(maxf(bx, back), 1.1, z1), "wood")
	for z: float in [z0, z1]:
		_box(id + "Side", Vector3(lo, 0, z - 0.08), Vector3(hi, 1.1, z + 0.08), "wood")
	_decor(id + "Ground", Vector3(lo, 0.006, z0), Vector3(hi, 0.018, z1), "mud")


## A practice post: a stake with a crossbar and a straw head.
func _dummy(at: Vector3) -> void:
	_box("Dummy", at + Vector3(-0.12, 0, -0.12), at + Vector3(0.12, 1.8, 0.12), "bark")
	_decor("DummyArms", at + Vector3(-0.08, 1.25, -0.7), at + Vector3(0.08, 1.4, 0.7), "bark")
	_decor("DummyHead", at + Vector3(-0.22, 1.8, -0.22), at + Vector3(0.22, 2.2, 0.22), "thatch")
	_box("Target", at + Vector3(-1.0, 0, 2.0), at + Vector3(-0.8, 1.6, 3.2), "thatch")


## A spare cart in the wagon yard: a bed and its wheels.
func _cart(at: Vector3) -> void:
	_box("YardCart", at + Vector3(-1.0, 0.4, -1.5), at + Vector3(1.0, 1.0, 1.5), "wood")
	for side: float in [-1.0, 1.0]:
		_decor("YardWheel", at + Vector3(side * 1.05 - 0.05, 0, -0.7), at + Vector3(side * 1.05 + 0.05, 1.2, 0.5), "bark")


## The market stall: a counter facing the street (west), its posts and a canvas over it.
func _stall(x: float, z0: float, z1: float) -> void:
	_box("Stall", Vector3(x, 0, z0), Vector3(x + 1.2, 1.0, z1), "wood")
	_decor("StallCanvas", Vector3(x - 0.3, 2.1, z0 - 0.2), Vector3(x + 1.6, 2.2, z1 + 0.2), "canvas")
	for z: float in [z0, z1 - 0.1]:
		_box("StallPost", Vector3(x + 1.1, 1.0, z), Vector3(x + 1.2, 2.1, z + 0.1), "wood")


## The moneychanger's booth: a little iron-banded strongroom with a counter to the street.
func _booth(x: float, z0: float, z1: float) -> void:
	_box("Booth", Vector3(x + 0.6, 0, z0), Vector3(x + 2.6, 2.4, z1), "wall")
	_decor("BoothRoof", Vector3(x + 0.3, 2.4, z0 - 0.2), Vector3(x + 2.8, 2.6, z1 + 0.2), "black")
	_box("BoothCounter", Vector3(x, 0, z0 + 0.3), Vector3(x + 0.6, 1.0, z1 - 0.3), "iron")


## An open shed: four posts and a roof.
func _shed(from: Vector3, to: Vector3) -> void:
	for x: float in [from.x, to.x - 0.2]:
		for z: float in [from.z, to.z - 0.2]:
			_box("ShedPost", Vector3(x, 0, z), Vector3(x + 0.2, to.y, z + 0.2), "bark")
	_decor("ShedRoof", Vector3(from.x - 0.3, to.y, from.z - 0.3), Vector3(to.x + 0.3, to.y + 0.25, to.z + 0.3), "thatch")


## The signpost by the gate, pointing out to the Estate's road.
func _signpost(at: Vector3) -> void:
	_box("Signpost", at + Vector3(-0.08, 0, -0.08), at + Vector3(0.08, 2.4, 0.08), "bark")
	_decor("SignArm", at + Vector3(-0.9, 1.9, -0.06), at + Vector3(0.1, 2.2, 0.06), "wood")


## A greybox tree: a trunk you bump into and a crown you don't.
func _tree(at: Vector3) -> void:
	_box("Trunk", at + Vector3(-0.3, 0, -0.3), at + Vector3(0.3, 3.0, 0.3), "bark")
	_decor("Crown", at + Vector3(-1.4, 2.4, -1.4), at + Vector3(1.4, 5.4, 1.4), "leaf")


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
