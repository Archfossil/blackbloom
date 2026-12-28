extends SceneTree
## Wrote the cities: one walled tile each, a plaza with its districts' doors around it.
## Once hand-edited, the .tscn files are the real thing. Running this again OVERWRITES the cities
## it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_city_tiles.gd -- silver_city

const WALL := 6.0
const T := 0.8
const GATE := 2.0              ## half the gate's width: the road is 3.6 wide
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
## The six Faction halls on Guild Row: the first three down its west side, the rest down its east, north
## to south. TownLevel finds them as "Hall_<faction>".
const HALLS: Array[String] = ["quarrymasters", "red_vigil", "vendetta", "scarlet_salon", "counting_house", "honest_scriveners"]
const HALL_COLOURS := {"quarrymasters": "silver", "red_vigil": "crimson", "vendetta": "crimson", "scarlet_salon": "crimson",
	"counting_house": "black", "honest_scriveners": "gold"}

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["road", "wood", "wall", "rubble", "water"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.redstone = _plain(Color("8e4632"))       # the Goathorns' rock, cut and laid
	_mats.redwall = _plain(Color("7a3a2a"))
	_mats.dust = _plain(Color("8a5a42"))           # red earth between the flags
	_mats.flags = _plain(Color("9a6a52"))
	_mats.tile = _plain(Color("6a2a22"))           # roof tiles
	_mats.slate = _plain(Color("3a3436"))
	_mats.plaster = _plain(Color("c4a888"))
	_mats.marble = _plain(Color("d8d2c8"))
	_mats.silver = _plain(Color("b8bcc4"))
	_mats.crimson = _plain(Color("a8322c"))
	_mats.gold = _plain(Color("e8c45a"))
	_mats.black = _plain(Color("26262a"))
	_mats.sand = _plain(Color("c8a878"))
	_mats.canvas = _plain(Color("c8a46a"))
	_mats.dark = _plain(Color("141214"))
	var banner := StandardMaterial3D.new()
	banner.albedo_texture = load("res://materials/carmesi_banner.png")
	banner.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats.banner = banner
	var cities := {"silver_city": _silver_city}
	var asked := OS.get_cmdline_user_args()
	for id: String in cities:
		if asked.is_empty() or id in asked:
			cities[id].call()
	quit()


## The Silver City, House Carmesi's seat in the Goathorns. The Common down the west side (the inn and
## its training yard, the wagon yard, the outfitter, the healer), Guild Row east of the plaza with the six
## Faction halls facing each other across it, the Library and Carmesi's manor (the Noble Quarter) along
## the north wall behind their forecourts, the Arena in the south-east, Tavern Row and the stair down to
## the Undercity in the south-west with a lane between. The road comes in through both gates; the wagon
## waits at the north one, for the mine. At least 5 m between buildings, no two prompts closer than 3 m.
func _silver_city() -> void:
	_walled("silver_city", 36.0, 45.0)
	_decor("Plaza", Vector3(-12.0, 0.008, -12.0), Vector3(12.0, 0.022, 12.0), "flags")
	# The silver statue the city's named for: Edric Carmesi, last king, on a plinth.
	_box("Plinth", Vector3(-7.4, 0, -6.4), Vector3(-4.6, 1.2, -3.6), "marble")
	_box("Statue", Vector3(-6.5, 1.2, -5.5), Vector3(-5.5, 4.0, -4.5), "silver")
	_decor("StatueArms", Vector3(-7.0, 3.0, -5.2), Vector3(-5.0, 3.3, -4.8), "silver")
	# The Common
	_house("Inn", Vector3(-22.0, 0, -28.0), Vector3(-14.0, 5.0, -18.0), "E", "tile", "gold", "plaster")
	_spot("Inn", SPOT, Vector3(-13.0, 0, -23.0), -PI / 2)
	_spot("Terms", SPOT, Vector3(-13.0, 0, -19.5), -PI / 2)
	_yard("TrainingYard", -22.0, -14.5, -15.0, -8.0)
	_box("Dummy", Vector3(-18.6, 0, -11.6), Vector3(-18.4, 1.8, -11.4), "wood")
	_decor("DummyArms", Vector3(-18.58, 1.25, -12.2), Vector3(-18.42, 1.4, -10.8), "wood")
	_decor("DummyHead", Vector3(-18.72, 1.8, -11.72), Vector3(-18.28, 2.2, -11.28), "canvas")
	_spot("Train", SPOT, Vector3(-13.0, 0, -11.5), -PI / 2)
	_yard("WagonYard", -22.0, -14.5, -6.5, -2.0)
	_box("YardCart", Vector3(-19.5, 0.4, -5.8), Vector3(-16.5, 1.0, -2.8), "wood")
	_spot("Wagons", SPOT, Vector3(-13.0, 0, -4.25), -PI / 2)
	_house("Outfitter", Vector3(-22.0, 0, 3.0), Vector3(-14.0, 4.2, 12.0), "E", "tile", "wood", "plaster")
	_spot("Outfitter", SPOT, Vector3(-13.0, 0, 7.5), -PI / 2)
	_house("Healer", Vector3(-22.0, 0, 16.0), Vector3(-14.0, 4.4, 25.0), "E", "slate", "marble", "plaster")
	_spot("Healer", SPOT, Vector3(-13.0, 0, 20.5), -PI / 2)
	# The Library: tall, columned, its door on the plaza side, a paved forecourt before it.
	_decor("LibraryCourt", Vector3(-30.0, 0.008, -36.0), Vector3(-8.0, 0.022, -30.0), "flags")
	_house("Library", Vector3(-30.0, 0, -44.2), Vector3(-8.0, 8.0, -36.0), "S", "slate", "silver", "marble")
	for x: float in [-26.0, -22.0, -16.0, -12.0]:
		_box("Column", Vector3(x - 0.35, 0, -35.9), Vector3(x + 0.35, 7.0, -35.2), "marble")
	_spot("Library", SPOT, Vector3(-19.0, 0, -34.4), PI)
	# The Noble Quarter: Carmesi's manor behind a low wall round its forecourt, banners over the door.
	_decor("NobleCourt", Vector3(8.0, 0.008, -37.0), Vector3(34.2, 0.022, -31.0), "flags")
	_house("Noble", Vector3(8.0, 0, -44.2), Vector3(34.2, 8.0, -37.0), "S", "tile", "crimson", "redstone")
	_box("NobleTower", Vector3(29.0, 8.0, -43.5), Vector3(33.0, 12.0, -39.5), "redstone")
	for x: float in [12.0, 30.0]:
		_banner("NobleBanner", Vector3(x, 5.6, -36.9), 0.0, 2.4)
	_box("NobleWall", Vector3(8.0, 0, -31.25), Vector3(18.5, 1.1, -30.75), "redstone")
	_box("NobleWall", Vector3(23.5, 0, -31.25), Vector3(34.2, 1.1, -30.75), "redstone")
	_box("NobleWall", Vector3(8.0, 0, -37.0), Vector3(8.5, 1.1, -31.25), "redstone")
	_spot("Noble", SPOT, Vector3(21.0, 0, -34.5), PI)
	# Guild Row: the Faction halls facing each other across their own street, each with its colour over the door.
	_decor("GuildRow", Vector3(20.0, 0.008, -30.0), Vector3(28.5, 0.022, 14.0), "flags")
	for k in HALLS.size():
		var z0: float = [-28.0, -13.0, 3.0][k % 3]
		var id := "Hall_" + HALLS[k]
		var walls := "redstone" if k % 2 == 0 else "plaster"
		if k < 3:
			_house(id, Vector3(13.0, 0, z0), Vector3(20.0, 5.0, z0 + 10.0), "E", "tile", HALL_COLOURS[HALLS[k]], walls)
			_spot(id, SPOT, Vector3(21.0, 0, z0 + 5.0), -PI / 2)
		else:
			_house(id, Vector3(28.5, 0, z0), Vector3(35.2, 5.0, z0 + 10.0), "W", "tile", HALL_COLOURS[HALLS[k]], walls)
			_spot(id, SPOT, Vector3(27.5, 0, z0 + 5.0), PI / 2)
	# The market stall and the moneychanger's booth, in the plaza.
	_box("Stall", Vector3(4.0, 0, -8.0), Vector3(7.4, 1.0, -6.6), "wood")
	_decor("StallCanvas", Vector3(3.8, 2.1, -8.2), Vector3(7.6, 2.2, -6.4), "canvas")
	for x: float in [3.9, 7.4]:
		_box("StallPost", Vector3(x, 1.0, -8.1), Vector3(x + 0.1, 2.1, -8.0), "wood")
	_spot("Market", SPOT, Vector3(5.7, 0, -5.6), PI)
	_box("Booth", Vector3(6.6, 0, 4.0), Vector3(8.6, 2.4, 6.0), "wall")
	_decor("BoothRoof", Vector3(6.3, 2.4, 3.8), Vector3(8.8, 2.6, 6.2), "slate")
	_box("BoothCounter", Vector3(6.0, 0, 4.3), Vector3(6.6, 1.0, 5.7), "black")
	_spot("Moneychanger", SPOT, Vector3(4.8, 0, 5.0), PI / 2)
	# The contract board, on its own posts at the plaza's west side.
	_spot("Board", SPOT, Vector3(-8.0, 0, 4.0), -PI / 2)
	# The Arena: a ring of red stone with a gap to the north, sand inside, a walkway, then the stands.
	var ring := Vector3(20.0, 0, 31.0)
	for k in 20:
		var angle := TAU * (k + 0.5) / 20.0
		if absf(angle - 3.0 * PI / 2.0) < 0.5:
			continue  # the way in, from Guild Row
		var at := ring + Vector3(cos(angle), 0, sin(angle)) * 8.0
		var seg := _box("Ring", at + Vector3(-1.35, 0, -0.4), at + Vector3(1.35, 1.4, 0.4), "redstone")
		seg.rotation.y = -angle + PI / 2.0
		var back := ring + Vector3(cos(angle), 0, sin(angle)) * 10.4
		var stand := _box("Stand", back + Vector3(-1.7, 0, -0.6), back + Vector3(1.7, 2.8, 0.6), "redwall")
		stand.rotation.y = -angle + PI / 2.0
	_decor("Sand", ring + Vector3(-7.6, 0.012, -7.6), ring + Vector3(7.6, 0.03, 7.6), "sand")
	_banner("ArenaBanner", ring + Vector3(0, 3.6, 11.2), PI, 2.4)
	_spot("Arena", SPOT, ring + Vector3(0, 0, -12.5), 0.0)
	_spot("Ring", SPOT, ring + Vector3(0, 0, -4.0), PI)
	_spot("Corner", SPOT, ring + Vector3(0, 0, 4.0), 0.0)
	# Tavern Row, along the south wall west of the gate.
	_house("Tavern", Vector3(-20.0, 0, 37.0), Vector3(-3.5, 4.6, 44.2), "N", "tile", "wood", "plaster")
	_spot("Tavern", SPOT, Vector3(-11.75, 0, 36.0), 0.0)
	_spot("Den", SPOT, Vector3(-7.5, 0, 36.0), 0.0)
	# The Undercity: a dark stair down behind a grate, in the south-west corner, a lane from Tavern Row.
	_house("Undercity", Vector3(-35.2, 0, 33.0), Vector3(-28.0, 2.8, 44.2), "E", "slate", "dark", "redwall")
	_decor("Stair", Vector3(-28.0, 0.01, 36.5), Vector3(-27.2, 0.04, 39.5), "dark")
	_spot("Undercity", SPOT, Vector3(-26.6, 0, 38.0), -PI / 2)
	# Carmesi's banners at both gates.
	for z: float in [-44.3, 44.3]:
		for x: float in [-4.6, 4.6]:
			_banner("GateBanner", Vector3(x, 4.2, z - signf(z) * 0.95), 0.0 if z < 0 else PI, 2.2)
	_spot("Wagon", SPOT, Vector3(3.6, 0, -39.0))
	_box("Signpost", Vector3(-3.68, 0, -39.88), Vector3(-3.52, 2.4, -39.72), "wood")
	_decor("SignArm", Vector3(-4.5, 1.9, -39.86), Vector3(-3.5, 2.2, -39.74), "wood")
	_spot("Estate", SPOT, Vector3(-3.6, 0, -39.0))
	_spot("Folk", SPOT, Vector3(-3.0, 0, 8.0))
	_spot("Folk2", SPOT, Vector3(24.0, 0, -8.0), -PI / 2)
	_spot("Folk3", SPOT, ring + Vector3(-9.2, 0, 0), PI / 2)
	_spot("Folk4", SPOT, ring + Vector3(9.2, 0, 0), -PI / 2)
	_spot("Folk5", SPOT, Vector3(-24.0, 0, 33.0))
	_save()


## A yard open to the street: a board fence down the back and both sides. `front` is the street side's x.
func _yard(id: String, back: float, front: float, z0: float, z1: float) -> void:
	var lo := minf(back, front)
	var hi := maxf(back, front)
	_box(id + "Back", Vector3(back, 0, z0), Vector3(back + 0.16, 1.1, z1), "wood")
	for z: float in [z0, z1]:
		_box(id + "Side", Vector3(lo, 0, z - 0.08), Vector3(hi, 1.1, z + 0.08), "wood")
	_decor(id + "Ground", Vector3(lo, 0.006, z0), Vector3(hi, 0.018, z1), "dust")


## A house: walls, a roof that overhangs, a door and a band of colour over it on the `face` side (N, S, E or W).
func _house(id: String, from: Vector3, to: Vector3, face: String, roof: String, band: String, walls: String) -> void:
	_box(id, from, to, walls)
	_decor(id + "Roof", Vector3(from.x - 0.3, to.y, from.z - 0.3), Vector3(to.x + 0.3, to.y + 0.4, to.z + 0.3), roof)
	var out := 0.06
	match face:
		"E", "W":
			var x := to.x if face == "E" else from.x
			var s := out if face == "E" else -out
			var mid := (from.z + to.z) * 0.5
			_decor(id + "Door", Vector3(x, 0, mid - 0.8), Vector3(x + s, 2.4, mid + 0.8), "wood")
			_decor(id + "Band", Vector3(x, 2.8, from.z + 0.4), Vector3(x + s, 3.2, to.z - 0.4), band)
		"N", "S":
			var z := from.z if face == "N" else to.z
			var s := -out if face == "N" else out
			var mid := (from.x + to.x) * 0.5
			_decor(id + "Door", Vector3(mid - 0.8, 0, z), Vector3(mid + 0.8, 2.4, z + s), "wood")
			_decor(id + "Band", Vector3(from.x + 0.4, 2.8, z), Vector3(to.x - 0.4, 3.2, z + s), band)


## Carmesi's banner: red, a gold chevron, the silver eagle. Hung flat against a wall, facing `yaw`.
func _banner(id: String, at: Vector3, yaw: float, width: float) -> void:
	var mesh := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(width, width * 217.0 / 328.0)
	mesh.mesh = quad
	mesh.position = at
	mesh.rotation.y = yaw
	mesh.material_override = _mats.banner
	_own(mesh, id, _root)


## Red earth inside red walls, open to the sky, a gate at each end with a tower either side and the road through.
func _walled(id: String, hx: float, hz: float) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, WALL + 6.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -0.5, -hz), Vector3(hx, 0, hz), "dust")
	_decor("Road", Vector3(-1.8, 0.005, -hz), Vector3(1.8, 0.02, hz), "road")
	_decor("Cross", Vector3(-hx, 0.006, -1.6), Vector3(hx, 0.021, 1.6), "road")
	_box("WallW", Vector3(-hx, 0, -hz), Vector3(-hx + T, WALL, hz), "redwall")
	_box("WallE", Vector3(hx - T, 0, -hz), Vector3(hx, WALL, hz), "redwall")
	for side: String in ["N", "S"]:
		var edge := hz * (1.0 if side == "S" else -1.0)
		var inner := edge - signf(edge) * T
		_box("Wall" + side, Vector3(-hx, 0, minf(inner, edge)), Vector3(-GATE, WALL, maxf(inner, edge)), "redwall")
		_box("Wall" + side, Vector3(GATE, 0, minf(inner, edge)), Vector3(hx, WALL, maxf(inner, edge)), "redwall")
		for x: float in [-GATE - 1.8, GATE + 1.8]:
			_box("Tower" + side, Vector3(x - 1.6, 0, minf(inner, edge) - 0.6), Vector3(x + 1.6, WALL + 2.5, maxf(inner, edge) + 0.6), "redstone")
		var c := TileConnector.new()
		c.position = Vector3(0, 0, edge)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> CSGBox3D:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)
	return box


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


## Saved inside the scene: these colours belong to the city alone.
func _plain(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.rubble.duplicate()
	m.albedo_color = color
	return m
