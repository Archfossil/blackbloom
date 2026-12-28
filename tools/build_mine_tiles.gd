extends SceneTree
## Wrote the Deep Workings' tiles into scenes/tiles/mine: six galleries for the stitched mine (Stitcher.MINE_TILES),
## the miners' old camp, and the Breach's two rooms. Once hand-edited, the .tscn files are the real thing.
## Running this again OVERWRITES the tiles it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_mine_tiles.gd -- gallery shaft
## SPOT markers the level looks for by name (NodeLevel._spawn_mine_props): Vein*, Timbers*, Cart and CartEnd,
## Lift with Sump and Ladder, Rubble.

const H := 3.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY
const TRAP := TileMarker.Kind.TRAP
const LOOT := TileMarker.Kind.LOOT
const TORCH := TileMarker.Kind.TORCH
const SUMP := -6.0                ## the shaft's sump floor, under the gallery

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}


func _init() -> void:
	for id: String in ["wood", "rubble", "rust", "water", "redrock", "bone", "cloth", "ash"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.minerock = _tinted("minerock", Color("5a3a30"))
	_mats.minefloor = _tinted("minefloor", Color("4a3a32"))
	_mats.timber = _tinted("timber", Color("5a4430"))
	_mats.rotten = _tinted("rotten", Color("34342a"))
	_mats.silver = _tinted("silver", Color("b8c0cc"))
	_mats.blackrock = _tinted("blackrock", Color("1a161c"))
	_mats.bloomglass = _tinted("bloomglass", Color("6a2f8a"))
	var tiles := {"gallery": _gallery, "shaft": _shaft, "ore_chamber": _ore_chamber, "junction": _junction,
		"flooded": _flooded, "collapsed": _collapsed, "miners_camp": _camp, "breach_drift": _drift, "breach": _breach}
	var asked := OS.get_cmdline_user_args()
	for id: String in tiles:
		if asked.is_empty() or id in asked:
			tiles[id].call()
	quit()


## A long timbered gallery, sets of props every few metres, a side drift off to the east.
func _gallery() -> void:
	_begin("gallery", AABB(Vector3(-3, 0, -9), Vector3(6, H, 18)))
	_room(3, 9, {"N": 0.0, "S": 0.0, "E": 3.0})
	for z: float in [-6.0, -3.0, 0.0, 6.0]:
		_timber_set(z, 3.0)
	_rails(Vector3(0, 0, -8.5), Vector3(0, 0, 8.5))
	_spot("Timbers1", SPOT, Vector3(0, 0, 0))
	_spot("Vein1", SPOT, Vector3(-2.35, 0, -4.5), PI / 2)
	_spot("Rubble", SPOT, Vector3(-1.4, 0, 7.6), PI / 2)
	_spot("Enemy1", ENEMY, Vector3(0.6, 0, -5.0))
	_spot("Enemy2", ENEMY, Vector3(-0.6, 0, 3.5))
	_spot("Trap1", TRAP, Vector3(0, 0, -1.6))
	_spot("Loot1", LOOT, Vector3(2.0, 0, -7.5), PI)
	_spot("Torch1", TORCH, Vector3(-2.45, 2.0, 2.0), PI / 2)
	_save()


## The head of a shaft: the lift cage on its landing, the black mouth of the shaft fenced off beside it.
## Under the floor, the sump the cage goes down to, with a ladder back up.
func _shaft() -> void:
	_begin("shaft", AABB(Vector3(-6, SUMP - T, -6), Vector3(12, H - SUMP + T, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0, "W": 2.0})
	# The shaft mouth, fenced, and the headframe over it.
	_decor("ShaftMouth", Vector3(1.0, 0.01, -4.2), Vector3(4.0, 0.03, -1.2), "blackrock")
	_box("RailN", Vector3(0.9, 0, -4.4), Vector3(4.2, 1.0, -4.2), "timber")
	_box("RailE", Vector3(4.0, 0, -4.4), Vector3(4.2, 1.0, -1.0), "timber")
	_box("RailS", Vector3(2.2, 0, -1.2), Vector3(4.2, 1.0, -1.0), "timber")
	_box("RailW", Vector3(0.9, 0, -4.4), Vector3(1.1, 1.0, -2.8), "timber")
	for at: Vector3 in [Vector3(0.9, 0, -4.4), Vector3(4.0, 0, -4.4), Vector3(0.9, 0, -1.2), Vector3(4.0, 0, -1.2)]:
		_box("Headframe", at, at + Vector3(0.25, H, 0.25), "timber")
	_decor("Sheave", Vector3(2.2, H - 0.5, -2.9), Vector3(2.8, H - 0.1, -2.5), "rust")
	_box("Winch", Vector3(-4.5, 0, -5.4), Vector3(-2.8, 1.2, -4.2), "rust")
	_timber_set(3.5, 6.0)
	_spot("Lift", SPOT, Vector3(-0.4, 0, -2.0), -PI / 2)
	_spot("Vein1", SPOT, Vector3(-5.35, 0, 3.0), PI / 2)
	_spot("Rubble", SPOT, Vector3(4.8, 0, 3.6), -PI / 2)
	_spot("Enemy1", ENEMY, Vector3(-2.5, 0, 1.5))
	_spot("Enemy2", ENEMY, Vector3(2.5, 0, 2.5))
	_spot("Trap1", TRAP, Vector3(0, 0, 4.4))
	_spot("Torch1", TORCH, Vector3(5.45, 2.0, -0.5), -PI / 2)
	# The sump: a wet pocket of rock under the gallery floor, reached only by the cage.
	var y := SUMP
	_box("SumpFloor", Vector3(-1, y - T, -6), Vector3(6, y, 0), "minefloor")
	_box("SumpRoof", Vector3(-1, y + 3.0, -6), Vector3(6, y + 3.3, 0), "minerock")
	_box("SumpN", Vector3(-1, y, -6), Vector3(6, y + 3.0, -5.5), "minerock")
	_box("SumpS", Vector3(-1, y, -0.5), Vector3(6, y + 3.0, 0), "minerock")
	_box("SumpW", Vector3(-1, y, -6), Vector3(-0.5, y + 3.0, 0), "minerock")
	_box("SumpE", Vector3(5.5, y, -6), Vector3(6, y + 3.0, 0), "minerock")
	var water := CSGBox3D.new()
	water.size = Vector3(5.0, 0.05, 2.0)
	water.position = Vector3(3.0, y + 0.05, -4.2)
	water.material = _mats.water
	_own(water, "WaterSump", _root)
	_spot("Sump", SPOT, Vector3(2.5, y, -2.2), PI)
	_spot("Ladder", SPOT, Vector3(0.0, y, -2.8), -PI / 2)
	_spot("SecretSump", LOOT, Vector3(4.6, y, -1.4), -PI / 2)
	_spot("VeinSump", SPOT, Vector3(5.35, y, -3.4), -PI / 2)
	_save()


## A worked-out stope, wide and high, the roof held up by rock left standing. Silver still shows in the walls.
func _ore_chamber() -> void:
	_begin("ore_chamber", AABB(Vector3(-7, 0, -6), Vector3(14, H + 0.6, 12)))
	_room(7, 6, {"N": -2.0, "S": 2.0})
	for at: Vector3 in [Vector3(-3.0, 0, -1.5), Vector3(3.2, 0, 1.0)]:
		_box("RockPillar", at + Vector3(-0.9, 0, -0.9), at + Vector3(0.9, H, 0.9), "minerock")
	for z: float in [-4.0, 3.5]:
		for x: float in [-6.4, 6.0]:
			_decor("Streak", Vector3(x, 1.0 + 0.3 * z, z), Vector3(x + 0.4, 1.1 + 0.3 * z, z + 1.2), "silver")
	_box("OreHeap", Vector3(4.5, 0, -5.4), Vector3(6.4, 0.8, -3.8), "rubble")
	_spot("Vein1", SPOT, Vector3(-6.35, 0, -3.5), PI / 2)
	_spot("Vein2", SPOT, Vector3(6.35, 0, 3.0), -PI / 2)
	_spot("Vein3", SPOT, Vector3(-6.35, 0, 3.5), PI / 2)
	_spot("Timbers1", SPOT, Vector3(0.2, 0, -0.3))
	_spot("Rubble", SPOT, Vector3(1.0, 0, -5.35))
	_spot("Enemy1", ENEMY, Vector3(-1.0, 0, -3.5))
	_spot("Enemy2", ENEMY, Vector3(1.5, 0, 3.6))
	_spot("Enemy3", ENEMY, Vector3(-4.5, 0, 2.0))
	_spot("Trap1", TRAP, Vector3(2.0, 0, 4.6))
	_spot("Loot1", LOOT, Vector3(5.4, 0, -2.6), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-6.45, 2.0, 0.5), PI / 2)
	_save()


## Where four drifts meet. Rails cross in the middle, and an ore cart stands at the top of the north line.
func _junction() -> void:
	_begin("junction", AABB(Vector3(-6, 0, -6), Vector3(12, H, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0, "E": 0.0, "W": 0.0})
	for x: float in [-3.6, 3.6]:
		for z: float in [-3.6, 3.6]:
			_box("Prop", Vector3(x - 0.15, 0, z - 0.15), Vector3(x + 0.15, H, z + 0.15), "timber")
	_decor("CapNS", Vector3(-3.75, H - 0.3, -3.75), Vector3(-3.45, H, 3.75), "timber")
	_decor("CapNS", Vector3(3.45, H - 0.3, -3.75), Vector3(3.75, H, 3.75), "timber")
	_rails(Vector3(0, 0, -5.5), Vector3(0, 0, 5.5))
	_rails(Vector3(-5.5, 0, 0), Vector3(5.5, 0, 0))
	_box("Buffers", Vector3(-0.8, 0, 2.6), Vector3(0.8, 0.6, 2.9), "timber")  # clear of the south door
	_spot("Cart", SPOT, Vector3(0, 0, -4.2), PI)
	_spot("CartEnd", SPOT, Vector3(0, 0, 1.8))
	_spot("Rubble", SPOT, Vector3(-4.6, 0, -4.8), PI / 4)
	_spot("Enemy1", ENEMY, Vector3(-1.6, 0, 1.6))
	_spot("Enemy2", ENEMY, Vector3(1.8, 0, 2.2))
	_spot("Enemy3", ENEMY, Vector3(2.0, 0, -2.0))
	_spot("Trap1", TRAP, Vector3(-4.0, 0, 0.0))
	_spot("Loot1", LOOT, Vector3(4.8, 0, -4.8), -PI / 4)
	_spot("Torch1", TORCH, Vector3(-5.45, 2.0, 3.0), PI / 2)
	_save()


## A gallery the water got into: knee deep over the low middle, black and still.
func _flooded() -> void:
	_begin("flooded", AABB(Vector3(-3.5, 0, -8), Vector3(7, H, 16)))
	_room(3.5, 8, {"N": 0.0, "S": 0.0})
	for z: float in [-5.0, -1.5, 2.0, 5.5]:
		_timber_set(z, 3.5)
	var water := CSGBox3D.new()
	water.size = Vector3(6.0, 0.05, 7.0)
	water.position = Vector3(0, 0.04, 0.2)
	water.material = _mats.water
	_own(water, "WaterGallery", _root)
	_spot("Vein1", SPOT, Vector3(2.85, 0, -6.0), -PI / 2)
	_spot("Timbers1", SPOT, Vector3(0, 0, 2.0))
	_spot("Rubble", SPOT, Vector3(-2.0, 0, -7.0), PI / 2)
	_spot("Enemy1", ENEMY, Vector3(0.5, 0, -3.0))
	_spot("Enemy2", ENEMY, Vector3(-0.5, 0, 3.0))
	_spot("Trap1", TRAP, Vector3(0, 0, 6.2))
	_spot("Loot1", LOOT, Vector3(2.4, 0, 6.6), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-2.95, 2.0, -6.0), PI / 2)
	_save()


## Half the roof came down here. Heaps of fallen rock pinch the way to a crawl past the props still standing.
func _collapsed() -> void:
	_begin("collapsed", AABB(Vector3(-5, 0, -7), Vector3(10, H, 14)))
	_room(5, 7, {"N": 0.0, "S": 0.0, "W": -3.0})
	_box("FallEast", Vector3(1.8, 0, -3.0), Vector3(4.5, 1.6, 1.5), "rubble")
	_box("FallEastTop", Vector3(2.6, 1.6, -2.2), Vector3(4.5, 2.6, 0.8), "rubble")
	_box("FallWest", Vector3(-4.5, 0, 1.8), Vector3(-1.8, 1.2, 4.0), "rubble")
	_box("Slab", Vector3(-1.4, 0, -1.0), Vector3(0.2, 0.5, 0.4), "minerock")
	for x: float in [-3.0, 3.0]:
		_box("Prop", Vector3(x - 0.15, 0, 4.85), Vector3(x + 0.15, H, 5.15), "rotten")
	_decor("Cap", Vector3(-3.2, H - 0.3, 4.85), Vector3(3.2, H, 5.15), "rotten")
	_decor("BrokenCap", Vector3(1.0, 0, -4.8), Vector3(4.0, 0.25, -4.5), "rotten")
	_spot("Timbers1", SPOT, Vector3(0, 0, 5.0))
	_spot("Timbers2", SPOT, Vector3(-0.6, 0, -3.8))
	_spot("Rubble", SPOT, Vector3(3.0, 0, 1.9), PI)
	_spot("Enemy1", ENEMY, Vector3(-0.5, 0, -2.8))
	_spot("Enemy2", ENEMY, Vector3(0.6, 0, 3.2))
	_spot("Trap1", TRAP, Vector3(-0.8, 0, 0.9))
	_spot("Loot1", LOOT, Vector3(3.8, 0, 5.6), -PI / 2)
	_spot("Torch1", TORCH, Vector3(4.45, 2.0, 3.6), -PI / 2)
	_save()


## The miners' old camp: bunks, a cold stove, a door that bars. Somewhere to rest.
func _camp() -> void:
	_begin("miners_camp", AABB(Vector3(-5, 0, -5), Vector3(10, H, 10)))
	_root.role = "camp"
	_room(5, 5, {"N": 0.0, "S": 0.0})
	for z: float in [-3.8, -1.6, 0.6]:
		_box("Bunk", Vector3(-4.5, 0, z), Vector3(-3.6, 0.5, z + 1.8), "timber")
		_box("BunkTop", Vector3(-4.5, 1.4, z), Vector3(-3.6, 1.5, z + 1.8), "timber")
		_decor("Blanket", Vector3(-4.45, 0.5, z + 0.1), Vector3(-3.65, 0.56, z + 1.7), "cloth")
	_box("Stove", Vector3(3.4, 0, -1.0), Vector3(4.5, 1.1, 0.4), "rust")
	_decor("Flue", Vector3(3.8, 1.1, -0.6), Vector3(4.1, H, -0.3), "rust")
	_box("Table", Vector3(1.0, 0, 2.6), Vector3(3.0, 0.8, 3.8), "timber")
	_decor("Tally", Vector3(1.4, 0.8, 2.9), Vector3(2.2, 0.85, 3.4), "bone")
	_spot("Campfire", TileMarker.Kind.CAMPFIRE, Vector3(0.5, 0, -1.0))
	_spot("Loot1", LOOT, Vector3(4.2, 0, 3.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-4.45, 2.0, 3.6), PI / 2)
	_save()


## The Breach: the last timbered drift, the props giving out where the rock turns wet and black.
func _drift() -> void:
	_begin("breach_drift", AABB(Vector3(-3, 0, -8), Vector3(6, H, 16)))
	_room(3, 8, {"N": 0.0, "S": 0.0})
	for z: float in [3.0, 6.0]:
		_timber_set(z, 3.0)
	_decor("Blackening", Vector3(-2.5, 0.01, -7.5), Vector3(2.5, 0.03, -1.0), "blackrock")
	for z: float in [-6.5, -4.0, -2.0]:
		_decor("Vein", Vector3(-2.5, 0.8, z), Vector3(-2.4, 2.6, z + 0.15), "bloomglass")
	_box("TallyBox", Vector3(1.8, 0, 4.0), Vector3(2.5, 0.9, 5.0), "timber")
	_spot("Tally", SPOT, Vector3(1.4, 0, 4.5), -PI / 2)
	_spot("Snare", SPOT, Vector3(0, 0, 0.5))
	_spot("Shift1", SPOT, Vector3(-0.8, 0, -3.0))
	_spot("Shift2", SPOT, Vector3(0.9, 0, -4.4))
	_spot("Shift3", SPOT, Vector3(0, 0, -6.0))
	_save()


## The cave the miners broke into: black glassy rock older than the mountain, purple light, and the
## flower growing out of a fissure in the far wall. The foreman's hoard of silver by the wall.
func _breach() -> void:
	_begin("breach", AABB(Vector3(-7, 0, -7), Vector3(14, H + 1.4, 14)))
	_root.role = "end"
	_room(7, 7, {"S": 0.0}, "blackrock", "blackrock")
	_ceiling(Vector3(-7, H + 1.0, -7), Vector3(7, H + 1.3, 7))
	for at: Vector3 in [Vector3(-4.8, 0, -4.0), Vector3(4.5, 0, -3.0), Vector3(-5.2, 0, 3.2), Vector3(5.0, 0, 4.0)]:
		_box("Crystal", at + Vector3(-0.4, 0, -0.4), at + Vector3(0.4, 1.6 + absf(at.x) * 0.2, 0.4), "bloomglass")
	_decor("Fissure", Vector3(-0.6, 0, -6.55), Vector3(0.6, H, -6.4), "bloomglass")
	_box("BrokenWall", Vector3(-6.5, 0, 5.2), Vector3(-3.0, 1.4, 6.5), "minerock")
	_decor("Pick", Vector3(2.0, 0.02, 1.0), Vector3(2.9, 0.1, 1.15), "rust")
	_spot("Heart", SPOT, Vector3(0, 0, -5.0))
	_spot("Foreman", SPOT, Vector3(0, 0, -2.6))
	_spot("Guard1", SPOT, Vector3(-2.4, 0, -1.6))
	_spot("Guard2", SPOT, Vector3(2.4, 0, -1.6))
	_spot("Guard3", SPOT, Vector3(0, 0, 0.4))
	_spot("Vein", SPOT, Vector3(6.35, 0, -0.5), -PI / 2)
	_spot("Hoard", SPOT, Vector3(-5.6, 0, -1.0), PI / 2)
	_save()


# --- Mine pieces ---

## A set of timbering across a gallery hx wide: two props at the walls and a cap over them.
func _timber_set(z: float, hx: float) -> void:
	for x: float in [-hx + T + 0.15, hx - T - 0.15]:
		_box("Prop", Vector3(x - 0.15, 0, z - 0.15), Vector3(x + 0.15, H, z + 0.15), "timber")
	_decor("Cap", Vector3(-hx + T, H - 0.3, z - 0.15), Vector3(hx - T, H, z + 0.15), "timber")


## A pair of rails with sleepers, from a to b (straight, along x or z).
func _rails(a: Vector3, b: Vector3) -> void:
	var along_z := absf(b.z - a.z) > absf(b.x - a.x)
	for side: float in [-0.45, 0.45]:
		var off := Vector3(side, 0, 0) if along_z else Vector3(0, 0, side)
		var from := (a + off).min(b + off) - Vector3(0.04, 0, 0.04)
		var to := (a + off).max(b + off) + Vector3(0.04, 0.08, 0.04)
		_decor("Rail", from, to, "rust")
	var length := a.distance_to(b)
	for i in int(length / 0.9):
		var at := a.lerp(b, (i + 0.5) / int(length / 0.9))
		var half := Vector3(0.65, 0.04, 0.12) if along_z else Vector3(0.12, 0.04, 0.65)
		_decor("Sleeper", at - Vector3(half.x, 0, half.z), at + half, "timber")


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
func _room(hx: float, hz: float, doors: Dictionary, wall := "minerock", ground := "minefloor") -> void:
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
		if s[1] - s[0] <= 0.01:
			continue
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
	box.material = _mats.minerock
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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/mine")
	var path := "res://scenes/tiles/mine/%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = (load("res://materials/rubble.tres") as StandardMaterial3D).duplicate()
	m.albedo_color = color
	var path := "res://materials/%s.tres" % id
	ResourceSaver.save(m, path)
	return load(path)
