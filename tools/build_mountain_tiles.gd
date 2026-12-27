extends SceneTree
## Writes the Goathorns: the Mountain road's open-air kit (scenes/tiles/wild/mountain_*: the same ten
## pieces as the Forest and Field looks, in red rock), the Mountain cards' places, the mountain look of
## the Road Cards that turn up up there (<tile>_mountain), and the mountain camp, into scenes/tiles/road.
## Once a tile is hand-edited, the .tscn is the real thing: running this OVERWRITES the tiles it's given
## (all of them if none):
##   godot --headless --path . -s tools/build_mountain_tiles.gd -- mountain_bend scree

const H := 12.0          ## half the side of a wild piece
const GAP := 1.5         ## half an opening
const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const OUT := {"N": Vector3(0, 0, -1), "S": Vector3(0, 0, 1), "E": Vector3(1, 0, 0), "W": Vector3(-1, 0, 0)}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY
const WILD := "res://scenes/tiles/wild/"
const ROAD := "res://scenes/tiles/road/"

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}
var _folder := WILD


func _init() -> void:
	for id: String in ["rubble", "wood", "wall", "road", "mud", "water", "bark", "bone", "cloth", "storm", "spring_water", "ash", "rust"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.redrock = _tinted("redrock", Color("8a3e2a"))
	_mats.redearth = _tinted("redearth", Color("9a6446"))
	_mats.scree = _tinted("scree", Color("6e3a2c"))
	_mats.pine = _tinted("pine", Color("2c3e2a"))
	_mats.ice = _tinted("ice", Color("c8dce8"))
	_mats.hide = _tinted("hide", Color("7a5a3e"))
	var tiles := {
		"mountain_straight": _straight, "mountain_bend": _bend, "mountain_fork": _fork, "mountain_ford": _ford,
		"mountain_rise": _rise, "mountain_narrow": _narrow, "mountain_clearing": _clearing, "mountain_thicket": _thicket,
		"mountain_gully": _gully, "mountain_ruin": _ruin,
		"scree": _scree, "ledge": _ledge, "razorhail": _razorhail, "ogre_camp": _ogre_camp, "giants_toll": _giants_toll,
		"wyvern_ledge": _wyvern_ledge, "hermitage": _hermitage, "aerie": _aerie,
		"travellers_mountain": _travellers, "rutted_road_mountain": _rutted_road, "ambush_mountain": _ambush,
		"patrol_mountain": _patrol, "mountain_camp": _camp}
	var asked := OS.get_cmdline_user_args()
	for id: String in tiles:
		if asked.is_empty() or id in asked:
			_folder = WILD if id.begins_with("mountain_") and id != "mountain_camp" else ROAD
			tiles[id].call(id)
	quit()


# --- The wild kit: road pieces ---

func _straight(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "W": "Path"})
	_boulders([Vector3(-6.5, 0, -6.0), Vector3(7.0, 0, 3.5)])
	_pine(Vector3(-7.5, 0, 6.5))
	_spot("Find1", SPOT, Vector3(-8.0, 0, -1.0))
	_spot("Foe1", ENEMY, Vector3(6.0, 0, -8.0))
	_save()


func _bend(id: String) -> void:
	_piece(id, {"S": "Road", "E": "Road", "N": "Path"})
	_boulders([Vector3(-6.0, 0, -6.5), Vector3(-4.5, 0, 2.0)])
	_pine(Vector3(-7.0, 0, 5.0))
	_pine(Vector3(6.5, 0, 7.0))
	_spot("Find1", SPOT, Vector3(-7.5, 0, -2.0))
	_spot("Foe1", ENEMY, Vector3(7.0, 0, -7.0))
	_save()


func _fork(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "E": "Road"})
	_box("Cairn", Vector3(2.2, 0, 2.2), Vector3(3.2, 1.2, 3.2), "wall")
	_box("CairnTop", Vector3(2.4, 1.2, 2.4), Vector3(3.0, 2.0, 3.0), "wall")
	_boulders([Vector3(-6.5, 0, -5.0), Vector3(7.0, 0, 7.0)])
	_pine(Vector3(-7.0, 0, 6.0))
	_spot("Find1", SPOT, Vector3(-7.5, 0, 0.5))
	_save()


## A snow-fed stream across the road, cold and fast over red stones.
func _ford(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road"})
	var water := CSGBox3D.new()
	water.size = Vector3(H * 2 - T * 2, 0.08, 3.0)
	water.material = _mats.spring_water
	_own(water, "WaterFord", _root)
	for x: float in [-6.0, -3.0, 4.0, 6.5]:
		_box("Stone", Vector3(x, 0, -0.6), Vector3(x + 0.9, 0.5, 0.4), "redrock")
	_boulders([Vector3(-7.0, 0, -7.0), Vector3(7.5, 0, -6.0)])
	_spot("Find1", SPOT, Vector3(8.0, 0, 3.5))
	_save()


## The road climbs between crags.
func _rise(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road", "E": "Path"})
	_box("Crag", Vector3(-8.0, 0, -4.0), Vector3(-3.0, 3.4, 3.0), "redrock")
	_box("Crag", Vector3(3.2, 0, -7.5), Vector3(6.5, 2.6, -2.5), "redrock")
	_box("Crag", Vector3(3.5, 0, 4.0), Vector3(7.5, 4.2, 8.0), "redrock")
	_boulders([Vector3(-5.0, 0, 7.0), Vector3(8.0, 0, 0.5)])
	_spot("Find1", SPOT, Vector3(8.5, 0, -1.5))
	_spot("Foe1", ENEMY, Vector3(-6.0, 0, -7.0))
	_save()


## Cliffs close in: a cleft the wagon barely fits.
func _narrow(id: String) -> void:
	_piece(id, {"S": "Road", "N": "Road"})
	_box("PinchW", Vector3(-H + T, 0, -6.0), Vector3(-3.4, 4.5, 6.0), "redrock")
	_box("PinchE", Vector3(3.4, 0, -6.0), Vector3(H - T, 4.0, 6.0), "redrock")
	_decor("Lip", Vector3(-4.0, 4.5, -5.0), Vector3(-3.1, 4.9, 5.0), "redrock")
	_boulders([Vector3(-6.5, 0, -9.0), Vector3(6.5, 0, 9.0)])
	_save()


# --- Off-road pieces: entered from the south ---

## A level shelf of turf and stones, with a view.
func _clearing(id: String) -> void:
	_piece(id, {"S": "Path", "N": "Path"})
	_decor("Turf", Vector3(-5.0, 0.01, -5.0), Vector3(4.0, 0.03, 2.0), "mud")
	_boulders([Vector3(-4.0, 0, 1.0), Vector3(7.0, 0, -7.5)])
	_pine(Vector3(-7.0, 0, -7.0))
	_spot("Find1", SPOT, Vector3(4.0, 0, -2.0))
	_spot("Foe1", ENEMY, Vector3(-5.0, 0, -6.0))
	_save()


## A boulder field: a winding way between rocks bigger than a man.
func _thicket(id: String) -> void:
	_piece(id, {"S": "Path"})
	_boulders([Vector3(-3.0, 0, 6.0), Vector3(3.5, 0, 4.0), Vector3(-5.5, 0, 1.0), Vector3(1.0, 0, -0.5), Vector3(5.5, 0, -2.5),
		Vector3(-2.5, 0, -4.5), Vector3(6.5, 0, -8.0), Vector3(-7.0, 0, -8.0), Vector3(2.0, 0, -8.5), Vector3(-8.0, 0, 7.0)], 1.4)
	_spot("Find1", SPOT, Vector3(-1.0, 0, -8.0))
	_spot("Foe1", ENEMY, Vector3(3.0, 0, -2.0))
	_save()


## A dry ravine between red walls, opening out east.
func _gully(id: String) -> void:
	_piece(id, {"S": "Path", "E": "Path"})
	_box("GullyW", Vector3(-H + T, 0, -H + T), Vector3(-3.0, 4.2, H - T - 3.0), "redrock")
	_box("GullyN", Vector3(-3.0, 0, -H + T), Vector3(H - T, 4.2, -4.0), "redrock")
	_box("GullyE", Vector3(3.0, 0, 3.0), Vector3(H - T, 4.2, H - T), "redrock")
	_rocks([Vector3(0.5, 0, -1.5), Vector3(-1.5, 0, 6.0)])
	_spot("Find1", SPOT, Vector3(-1.5, 0, -2.5))
	_spot("Foe1", ENEMY, Vector3(7.0, 0, -1.0))
	_save()


## An old watchtower's stump, and its fallen stones.
func _ruin(id: String) -> void:
	_piece(id, {"S": "Path"})
	_box("TowerW", Vector3(-6.0, 0, -6.0), Vector3(-5.4, 3.2, 0.0), "wall")
	_box("TowerN", Vector3(-6.0, 0, -6.0), Vector3(0.0, 2.4, -5.4), "wall")
	_box("TowerE", Vector3(-0.6, 0, -6.0), Vector3(0.0, 1.2, -2.0), "wall")
	_decor("Fallen", Vector3(1.5, 0, -2.0), Vector3(4.5, 0.7, -1.3), "wall")
	_decor("Floor", Vector3(-5.4, 0.01, -5.4), Vector3(-0.6, 0.03, 0.0), "rubble")
	_boulders([Vector3(7.5, 0, 7.0), Vector3(8.0, 0, -8.0)])
	_spot("Find1", SPOT, Vector3(-3.5, 0, -4.0))
	_spot("Foe1", ENEMY, Vector3(2.0, 0, -3.0))
	_save()


## Red dust, a wall of rock round the edge with a gap at each opening, the road from each Road opening
## to the middle, a faint track from each Path opening, and crags standing up off the walls.
func _piece(id: String, openings: Dictionary) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-H, 0, -H), Vector3(H * 2, BANK + 6.0, H * 2))
	_root.role = "chain" if openings.values().has("Road") else "end"
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-H, -T, -H), Vector3(H, 0, H), "redearth")
	for side: String in ["N", "S", "E", "W"]:
		var out: Vector3 = OUT[side]
		var across := Vector3(absf(out.z), 0, absf(out.x))
		var edge := out * H
		var inner := out * (H - T)
		if openings.has(side):
			for s: float in [-1.0, 1.0]:
				var a := edge + across * s * GAP
				var b := inner + across * s * H
				_box("Bank" + side, _lo(a, b), _hi(a, b) + Vector3.UP * BANK, "redrock")
			var c := TileConnector.new()
			c.position = edge
			c.rotation.y = YAW[side]
			_own(c, String(openings[side]) + side, _root)
			var road: bool = openings[side] == "Road"
			var half := 1.4 if road else 0.6
			var a2 := edge + across * half
			var b2 := -across * half
			_decor(("Road" if road else "Track") + side, _lo(a2, b2) + Vector3.UP * 0.005, _hi(a2, b2) + Vector3.UP * 0.02, "road" if road else "scree")
		else:
			var a := edge - across * H
			var b := inner + across * H
			_box("Bank" + side, _lo(a, b), _hi(a, b) + Vector3.UP * BANK, "redrock")
	if openings.values().count("Road") > 0:
		_decor("RoadMiddle", Vector3(-1.4, 0.005, -1.4), Vector3(1.4, 0.02, 1.4), "road")
	# Crags up off the walls, so the edges read as mountainside: tall, uneven, leaning in a little.
	for side: String in ["N", "S", "E", "W"]:
		var out: Vector3 = OUT[side]
		var across := Vector3(absf(out.z), 0, absf(out.x))
		var t := -H + 2.0
		var k := 0
		while t < H - 1.5:
			if absf(t) > GAP + 2.2 or not openings.has(side):
				_crag(out * H + across * t, out, 3.5 + 2.5 * absf(sin(t * 1.3 + out.x * 2.0 + out.z)), k)
			t += 3.4
			k += 1


## A crag standing up off a wall, from its outer edge inward: solid, and taller than the wall.
func _crag(edge: Vector3, out: Vector3, height: float, k: int) -> void:
	var across := Vector3(absf(out.z), 0, absf(out.x))
	var w := 1.0 + 0.4 * float(k % 3)
	var a := edge - out * w - across * w * 0.5
	var b := edge + across * w * 0.5 + Vector3.UP * height
	_box("Crag", _lo(a, b), _hi(a, b), "redrock")


func _boulders(list: Array, size := 1.0) -> void:
	for i in list.size():
		var at: Vector3 = list[i]
		var s := size * (1.0 + 0.25 * float(i % 3))
		_box("Boulder", at + Vector3(-0.9, 0, -0.8) * s, at + Vector3(0.9, 1.5, 0.8) * s, "redrock")


func _rocks(list: Array) -> void:
	for at: Vector3 in list:
		_box("Rock", at + Vector3(-0.7, 0, -0.6), at + Vector3(0.7, 0.9, 0.6), "rubble")


## A lone mountain pine: a trunk you bump into, and a dark narrow crown.
func _pine(at: Vector3) -> void:
	_box("Trunk", at + Vector3(-0.25, 0, -0.25), at + Vector3(0.25, 3.0, 0.25), "bark")
	_decor("Crown", at + Vector3(-1.1, 1.8, -1.1), at + Vector3(1.1, 4.4, 1.1), "pine")
	_decor("Top", at + Vector3(-0.6, 4.4, -0.6), at + Vector3(0.6, 5.8, 0.6), "pine")


# --- The Mountain cards ---

## A slope of loose rock above the road on the west, held up by nothing much.
func _scree(id: String) -> void:
	_ground(id)
	for i in 6:
		var z := -13.0 + 2.2 * i
		var slab := _decor("Slab", Vector3(-6.6, 0, z), Vector3(-2.2, 0.6, z + 2.4), "scree")
		slab.position.y += 1.6 + 0.3 * (i % 2)
		slab.rotation.z = 0.45
	_decor("Slope", Vector3(-6.6, 2.6, -14.0), Vector3(-4.0, 6.5, 0.0), "redrock").rotation.z = 0.25
	_rocks([Vector3(-2.0, 0, -6.0), Vector3(2.6, 0, -9.5), Vector3(-2.4, 0, -11.5)])
	_spot("Scree", SPOT, Vector3(0, 0, 0.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## The road becomes a shelf: a cliff above it on the west, and a long drop on the east behind a lip of rock.
func _ledge(id: String) -> void:
	_ground(id)
	_box("Face", Vector3(-6.5, 0, -12.0), Vector3(-2.2, 6.0, -1.0), "redrock")
	var gulf := CSGBox3D.new()
	gulf.size = Vector3(4.6, 8.0, 10.0)
	gulf.position = Vector3(4.6, -4.0, -6.5)
	gulf.operation = CSGShape3D.OPERATION_SUBTRACTION
	gulf.material = _mats.ash
	_own(gulf, "Gulf", _geo)
	_box("GulfFloor", Vector3(2.3, -8.5, -11.5), Vector3(6.9, -8.0, -1.5), "ash")
	_box("Lip", Vector3(1.8, -0.5, -11.5), Vector3(2.3, 1.1, -1.5), "redrock")
	_box("LipN", Vector3(1.8, -0.5, -12.0), Vector3(7.0, 1.1, -11.5), "redrock")
	_box("LipS", Vector3(1.8, -0.5, -1.5), Vector3(7.0, 1.1, -1.0), "redrock")
	_spot("Ledge", SPOT, Vector3(0, 0, 1.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## A pass under a bruised cloud, and the road beneath it littered with shards of ice.
func _razorhail(id: String) -> void:
	_ground(id)
	_decor("Cloud", Vector3(-7.0, 7.5, -15.0), Vector3(7.0, 10.0, -2.0), "storm")
	_decor("CloudLow", Vector3(-5.0, 6.5, -12.0), Vector3(5.0, 7.5, -5.0), "storm")
	for i in 14:
		var at := Vector3(-5.6 + 0.85 * i, 0.02, -12.5 + 1.7 * float((i * 5) % 7))
		_decor("Shard", at, at + Vector3(0.18, 0.12, 0.4), "ice").rotation.y = i * 1.1
	_spot("Hail", SPOT, Vector3(0, 0, 0.8), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## An ogre's lair by the road: a lean-to of hides, a fire pit, and cracked goat bones everywhere.
func _ogre_camp(id: String) -> void:
	_ground(id)
	_decor("Hides", Vector3(3.0, 0, -11.0), Vector3(6.4, 2.6, -7.5), "hide").rotation.z = -0.25
	_box("Pit", Vector3(2.6, 0, -5.8), Vector3(4.0, 0.4, -4.4), "wall")
	_decor("Ash", Vector3(2.8, 0.4, -5.6), Vector3(3.8, 0.45, -4.6), "ash")
	_box("Seat", Vector3(4.6, 0, -5.6), Vector3(6.2, 1.0, -4.2), "redrock")
	for i in 10:
		var at := Vector3(-5.5 + 1.1 * i, 0.03, -10.0 + 1.3 * float(i % 4))
		if absf(at.x + 0.2) < 1.7:
			continue
		_decor("Bones", at, at + Vector3(0.5, 0.08, 0.14), "bone").rotation.y = i * 0.8
	_spot("Ogre", SPOT, Vector3(0, 0, 0.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_spot("Foe1", ENEMY, Vector3(3.8, 0, -7.0))
	_save()


## A boulder across most of the pass, rocks piled ready for throwing, and room beside it for one wagon.
func _giants_toll(id: String) -> void:
	_ground(id)
	_box("Boulder", Vector3(-6.5, 0, -9.0), Vector3(-1.6, 3.2, -4.6), "redrock")
	_decor("BoulderTop", Vector3(-6.0, 3.2, -8.4), Vector3(-2.2, 4.0, -5.2), "redrock")
	for i in 6:
		var at := Vector3(3.0 + 0.9 * (i % 3), 0, -12.0 + 0.9 * floorf(i / 3.0))
		_box("Throw", at, at + Vector3(0.7, 0.6, 0.7), "rubble")
	_spot("Toll", SPOT, Vector3(0, 0, 0.4), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_spot("Foe1", ENEMY, Vector3(3.6, 0, -8.0))
	_save()


## A cliff on the east with a nest on a ledge high up it, and bones on the rocks below.
func _wyvern_ledge(id: String) -> void:
	_ground(id)
	_box("Cliff", Vector3(3.0, 0, -13.0), Vector3(6.5, 7.5, -5.0), "redrock")
	_decor("Shelf", Vector3(1.8, 5.6, -11.0), Vector3(3.0, 5.9, -7.0), "redrock")
	_decor("Nest", Vector3(1.9, 5.9, -10.4), Vector3(3.0, 6.4, -7.6), "bark")
	for i in 8:
		var at := Vector3(0.6 + 0.3 * (i % 3), 0.03, -12.0 + 0.9 * i)
		_decor("Bones", at, at + Vector3(0.55, 0.09, 0.15), "bone").rotation.y = i * 0.9
	_spot("Ledge", SPOT, Vector3(0, 0, 0.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_spot("Foe1", ENEMY, Vector3(-2.0, 0, -9.0))
	_save()


## A monastery front cut into the west cliff: steps, a door, narrow windows, a bell under a little roof,
## and a fire in the yard for travellers.
func _hermitage(id: String) -> void:
	_ground(id)
	_box("Cliff", Vector3(-6.5, 0, -14.0), Vector3(-4.2, 8.0, -1.0), "redrock")
	_box("Front", Vector3(-4.4, 0, -11.0), Vector3(-3.6, 5.0, -3.0), "wall")
	_decor("Door", Vector3(-3.62, 0, -7.8), Vector3(-3.55, 2.4, -6.2), "wood")
	for z: float in [-10.0, -4.4]:
		_decor("Window", Vector3(-3.62, 2.8, z), Vector3(-3.55, 4.0, z + 0.4), "ash")
	_box("Step", Vector3(-3.6, 0, -8.2), Vector3(-2.8, 0.25, -5.8), "wall")
	_decor("BellPost", Vector3(-3.4, 5.0, -7.2), Vector3(-3.2, 6.6, -6.9), "wood")
	_decor("BellRoof", Vector3(-3.8, 6.6, -7.6), Vector3(-2.8, 6.8, -6.5), "wood")
	_decor("Bell", Vector3(-3.5, 5.7, -7.25), Vector3(-3.1, 6.2, -6.85), "rust")
	_decor("Yard", Vector3(-2.8, 0.008, -10.0), Vector3(-1.4, 0.02, -4.0), "rubble")
	_spot("Hermitage", SPOT, Vector3(-2.6, 0, -7.0), -PI / 2)
	_spot("Fire", SPOT, Vector3(3.6, 0, -7.0))
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## A crag beside the road with nests of white feathers on top, and a pegasus grazing below it.
func _aerie(id: String) -> void:
	_ground(id)
	_box("Crag", Vector3(2.6, 0, -13.0), Vector3(6.4, 4.4, -8.0), "redrock")
	_box("CragTop", Vector3(3.2, 4.4, -12.4), Vector3(5.8, 6.4, -8.6), "redrock")
	for at: Vector3 in [Vector3(3.4, 6.4, -12.0), Vector3(4.6, 6.4, -10.0)]:
		_decor("Nest", at, at + Vector3(1.0, 0.35, 1.2), "bone")
	_decor("Grass", Vector3(1.6, 0.008, -7.5), Vector3(6.4, 0.02, -2.0), "mud")
	_spot("Aerie", SPOT, Vector3(0, 0, 0.6), PI)
	_spot("Pegasus", SPOT, Vector3(4.2, 0, -5.5), PI * 0.8)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


# --- Road Cards, in the mountains ---

func _travellers(id: String) -> void:
	_ground(id)
	_box("Cart", Vector3(3.0, 0, -4.8), Vector3(5.2, 1.6, -1.6), "wood")
	_decor("CartCanvas", Vector3(3.0, 1.6, -4.8), Vector3(5.2, 2.5, -1.6), "cloth")
	_spot("Cart", SPOT, Vector3(2.3, 0, -3.2), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## A rockslide over the road has been half cleared: ruts through the rubble.
func _rutted_road(id: String) -> void:
	_ground(id)
	for x: float in [-1.1, 0.9]:
		_decor("Rut", Vector3(x, 0.02, -4.5), Vector3(x + 0.35, 0.05, 1.5), "scree")
	_decor("Slide", Vector3(-2.6, 0.015, -3.0), Vector3(2.6, 0.06, 0.0), "rubble")
	_rocks([Vector3(-3.4, 0, -2.0), Vector3(3.6, 0, -1.0)])
	_spot("Ruts", SPOT, Vector3(0, 0, 2.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## Rocks rolled across the road, and boulders either side to hide behind.
func _ambush(id: String) -> void:
	_ground(id)
	for x: float in [-5.0, -3.2, -1.2, 0.8, 2.8]:
		_decor("Barricade", Vector3(x, 0, -4.2), Vector3(x + 1.4, 0.9, -3.4), "rubble")
	_box("CoverW", Vector3(-5.6, 0, -9.0), Vector3(-4.0, 1.4, -7.8), "redrock")
	_box("CoverE", Vector3(3.8, 0, -10.0), Vector3(5.4, 1.4, -8.8), "redrock")
	_spot("Ambush", SPOT, Vector3(0, 0, 0.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	var bandits: Array[Vector3] = [Vector3(-4.8, 0, -7.0), Vector3(4.6, 0, -8.0), Vector3(-2.0, 0, -6.0), Vector3(2.2, 0, -6.4), Vector3(-4.4, 0, -10.6)]
	for i in bandits.size():
		_spot("Foe%d" % (i + 1), ENEMY, bandits[i])
	_save()


## A House's checkpoint in a cleft: a barrier, a banner, a brazier, a stone hut.
func _patrol(id: String) -> void:
	_ground(id)
	_decor("Barrier", Vector3(-1.8, 0.9, -5.0), Vector3(1.8, 1.05, -4.8), "wood")
	for x: float in [-1.9, 1.7]:
		_decor("Trestle", Vector3(x, 0, -5.1), Vector3(x + 0.2, 1.1, -4.7), "wood")
	_decor("Pole", Vector3(2.6, 0, -5.6), Vector3(2.75, 4.0, -5.45), "wood")
	_spot("Banner", SPOT, Vector3(2.7, 3.0, -5.5))
	_box("Brazier", Vector3(-3.0, 0, -6.0), Vector3(-2.4, 0.9, -5.4), "wall")
	_box("Hut", Vector3(-6.4, 0, -11.0), Vector3(-3.6, 2.4, -8.0), "wall")
	_spot("Patrol", SPOT, Vector3(0, 0, -2.4), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	var soldiers: Array[Vector3] = [Vector3(-1.0, 0, -6.4), Vector3(1.0, 0, -6.4), Vector3(-2.6, 0, -7.4), Vector3(2.6, 0, -7.4), Vector3(-0.4, 0, -8.6)]
	for i in soldiers.size():
		_spot("Foe%d" % (i + 1), ENEMY, soldiers[i])
	_save()


## A hollow in the rocks off the road, out of the wind.
func _camp(id: String) -> void:
	_ground(id, 8.0, 9.0, false)
	_spot("Fire", SPOT, Vector3(0, 0, 0))
	_spot("Wagon", SPOT, Vector3(-4.5, 0, -2.0))
	_boulders([Vector3(5.0, 0, 5.5), Vector3(4.6, 0, -4.0)])
	var raiders: Array[Vector3] = [Vector3(-6.5, 0, -7.5), Vector3(-5.0, 0, -8.0), Vector3(6.0, 0, -7.0), Vector3(-6.8, 0, 6.5)]
	for i in raiders.size():
		_spot("Rat%d" % (i + 1), ENEMY, raiders[i])
	_save()


## Red dust between rock walls, crags along them, a road down the middle, a gap at each end.
func _ground(id: String, hx := 7.0, hz := 15.0, road := true) -> void:
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, BANK + 6.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), "redearth")
	if road:
		_decor("Road", Vector3(-1.4, 0.005, -hz), Vector3(1.4, 0.02, hz), "road")
	_box("BankW", Vector3(-hx, 0, -hz), Vector3(-hx + T, BANK, hz), "redrock")
	_box("BankE", Vector3(hx - T, 0, -hz), Vector3(hx, BANK, hz), "redrock")
	for side: String in ["N", "S"]:
		var edge := hz * (1.0 if side == "S" else -1.0)
		var inner := edge - signf(edge) * T
		_box("Bank" + side, Vector3(-hx, 0, minf(inner, edge)), Vector3(-1.5, BANK, maxf(inner, edge)), "redrock")
		_box("Bank" + side, Vector3(1.5, 0, minf(inner, edge)), Vector3(hx, BANK, maxf(inner, edge)), "redrock")
		var c := TileConnector.new()
		c.position = Vector3(0, 0, edge)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)
	var k := 0
	for x: float in [-hx, hx]:
		var z := -hz + 2.0
		while z < hz - 1.5:
			_crag(Vector3(signf(x) * hx, 0, z), Vector3(signf(x), 0, 0), 3.5 + 2.5 * absf(sin(z * 1.3 + x)), k)
			z += 3.4
			k += 1


# --- The kit ---

static func _lo(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z))


static func _hi(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))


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
	DirAccess.make_dir_recursive_absolute(_folder)
	var path := _folder + "%s.tscn" % _root.tile_id
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


## A new colour of an existing material, saved once; an existing file is left alone.
func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var path := "res://materials/%s.tres" % id
	if ResourceLoader.exists(path):
		return load(path)
	var m: StandardMaterial3D = (load("res://materials/rubble.tres") as StandardMaterial3D).duplicate()
	m.albedo_color = color
	ResourceSaver.save(m, path)
	return load(path)
