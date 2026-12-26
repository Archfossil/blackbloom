extends SceneTree
## Wrote the places of the Overworld cards added with the Grasslands and the Road Cards, into
## scenes/tiles/road: the Grasslands cards in open country, and each Road Card twice, in open country
## and in the woods (`<tile>_forest`), since a Road Card turns up in any biome. Also the other look of
## the Road Cards that only had one. Once hand-edited, the .tscn files are the real thing. Running this
## again OVERWRITES the tiles it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_card_tiles.gd -- farmsteads ford

const BANK := 2.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}
var _look := "field"


func _init() -> void:
	for id: String in ["rubble", "wood", "wall", "road", "mud", "water", "grass", "hedge", "loam", "thicket", "leaf", "bark", "bone"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.ash = _tinted("ash", Color("2a2624"))
	_mats.blight = _tinted("blight", Color("8a8680"))
	_mats.rust = _tinted("rust", Color("7a4a32"))
	_mats.cloth = _tinted("cloth", Color("8a2a2a"))
	_mats.storm = _tinted("storm", Color("4a2a6a"))
	_mats.tallgrass = _tinted("tallgrass", Color("a89a58"))
	_mats.pale = _tinted("pale_bark", Color("b8b0a0"))
	_mats.clear = _tinted("spring_water", Color("6a9ab8"))
	var tiles := {
		"farmsteads": _farmsteads.bind("field"), "ford": _ford.bind("field"), "battlefield": _battlefield.bind("field"),
		"market": _market.bind("field"),
		"ambush": _ambush.bind("field"), "ambush_forest": _ambush.bind("forest"),
		"seep": _seep.bind("field"), "seep_forest": _seep.bind("forest"),
		"gatestorm": _gatestorm.bind("field"), "gatestorm_forest": _gatestorm.bind("forest"),
		"bridge": _bridge.bind("field"), "bridge_forest": _bridge.bind("forest"),
		"travellers_forest": _travellers.bind("forest"), "rutted_road_forest": _rutted_road.bind("forest"),
		"waystone_forest": _waystone.bind("forest"), "crossroads_shrine_field": _shrine.bind("field"),
		"pride": _pride.bind("field"), "herd": _herd.bind("field"), "outcrop": _outcrop.bind("field"),
		"patrol": _patrol.bind("field"), "patrol_forest": _patrol.bind("forest"),
		"silent_wood": _silent_wood.bind("forest"), "spring": _spring.bind("forest")}
	var asked := OS.get_cmdline_user_args()
	for id: String in tiles:
		if asked.is_empty() or id in asked:
			tiles[id].call()
	quit()


# --- Grasslands ---

## Black fields either side of the road, and two burned houses, roofless, off to one side.
func _farmsteads(look: String) -> void:
	_ground("farmsteads", look)
	_decor("BurntW", Vector3(-6.5, 0.006, -12.0), Vector3(-1.6, 0.02, 6.0), "ash")
	_decor("BurntE", Vector3(1.6, 0.006, -12.0), Vector3(6.5, 0.02, 6.0), "ash")
	for at: Vector3 in [Vector3(4.2, 0, -6.0), Vector3(-4.4, 0, -1.5)]:
		_box("WallN", at + Vector3(-1.6, 0, -1.6), at + Vector3(1.6, 1.8, -1.3), "wall")
		_box("WallW", at + Vector3(-1.6, 0, -1.6), at + Vector3(-1.3, 1.2, 1.6), "wall")
		_box("WallE", at + Vector3(1.3, 0, -1.6), at + Vector3(1.6, 2.2, 0.4), "wall")
		_decor("Beam", at + Vector3(-1.4, 1.9, -0.2), at + Vector3(1.2, 2.05, 0.0), "ash").rotation.z = 0.2
	_spot("Ruins", SPOT, Vector3(2.4, 0, -3.6), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## A brown river right across the road, banks churned to mud where the ford was.
func _ford(look: String) -> void:
	_ground("ford", look)
	_decor("Mud", Vector3(-6.5, 0.01, -7.6), Vector3(6.5, 0.025, -1.0), "mud")
	_decor("River", Vector3(-6.5, 0.03, -6.6), Vector3(6.5, 0.05, -2.0), "water")
	_spot("Ford", SPOT, Vector3(0, 0, 0.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## Broken banners on poles, bones in the grass, a toppled cart. Its dead lie where they fell.
func _battlefield(look: String) -> void:
	_ground("battlefield", look)
	var poles: Array[Vector3] = [Vector3(-4.6, 0, -8.0), Vector3(3.6, 0, -5.5), Vector3(5.2, 0, -10.5), Vector3(-3.2, 0, -2.0)]
	for i in poles.size():
		var at := poles[i]
		_decor("Pole", at + Vector3(-0.08, 0, -0.08), at + Vector3(0.08, 3.2 - 0.4 * i, 0.08), "wood").rotation.z = 0.15 * (i - 1.5)
		_decor("Banner", at + Vector3(0.1, 2.0 - 0.4 * i, -0.03), at + Vector3(1.0, 2.9 - 0.4 * i, 0.03), "cloth")
	for i in 9:
		var at := Vector3(-5.0 + 1.25 * i, 0.03, -11.0 + 1.6 * (i % 4))
		if absf(at.x) < 1.6:
			continue
		_decor("Bones", at, at + Vector3(0.6, 0.08, 0.15), "bone").rotation.y = i * 0.9
	_box("Cart", Vector3(-6.0, 0, -6.4), Vector3(-3.8, 0.9, -5.0), "wood")
	_spot("Field", SPOT, Vector3(2.6, 0, -3.0), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	var risers: Array[Vector3] = [Vector3(-4.0, 0, -9.0), Vector3(4.2, 0, -8.0), Vector3(-2.6, 0, -11.5), Vector3(3.0, 0, -12.0), Vector3(0.0, 0, -13.0)]
	for i in risers.size():
		_spot("Foe%d" % (i + 1), ENEMY, risers[i])
	_save()


## A market day in a village green: stalls under awnings, a well, and a fire where the drovers sit.
func _market(look: String) -> void:
	_ground("market", look)
	_decor("Green", Vector3(1.6, 0.006, -11.0), Vector3(6.5, 0.02, -1.0), "road")
	for z: float in [-9.5, -6.5, -3.5]:
		_box("Stall", Vector3(4.6, 0, z), Vector3(6.2, 0.9, z + 1.8), "wood")
		_decor("Awning", Vector3(4.3, 2.0, z - 0.2), Vector3(6.4, 2.12, z + 2.0), "cloth" if z < -5.0 else "grass")
		_decor("Post", Vector3(4.4, 0, z), Vector3(4.55, 2.0, z + 0.15), "wood")
	_box("Well", Vector3(2.2, 0, -8.0), Vector3(3.2, 0.8, -7.0), "wall")
	_spot("Market", SPOT, Vector3(3.6, 0, -5.4), -PI / 2)
	_spot("Fire", SPOT, Vector3(-3.6, 0, -6.0))
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


## Long grass either side of the road, higher than a man's waist, and a flattened place where the pride lies up.
func _pride(look: String) -> void:
	_ground("pride", look)
	for i in 14:
		var x := (-6.0 + (i % 7) * 0.7) if i < 7 else (2.0 + (i % 7) * 0.7)
		var z := -11.0 + float(i % 5) * 2.2 + (0.6 if i % 2 else 0.0)
		_decor("Grass", Vector3(x - 0.5, 0, z - 0.8), Vector3(x + 0.5, 1.3 + 0.2 * (i % 3), z + 0.8), "tallgrass")
	_decor("LyingUp", Vector3(2.2, 0.01, -6.2), Vector3(5.4, 0.03, -3.4), "mud")
	_spot("Pride", SPOT, Vector3(0, 0, 1.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	for i in 2:
		_spot("Foe%d" % (i + 1), ENEMY, Vector3(3.0 + 1.6 * i, 0, -5.0 + 0.6 * i))
	_save()


## Open grazing land, cropped short, with a herd-clan's marker of stacked stones and a pole of horsetails.
func _herd(look: String) -> void:
	_ground("herd", look)
	_decor("Cropped", Vector3(-6.5, 0.006, -14.0), Vector3(6.5, 0.02, -3.0), "road")
	_box("Marker", Vector3(-4.0, 0, -6.0), Vector3(-3.0, 1.4, -5.0), "wall")
	_decor("Pole", Vector3(-3.6, 1.4, -5.6), Vector3(-3.4, 4.2, -5.4), "wood")
	for i in 3:
		_decor("Horsetail", Vector3(-3.3, 3.2 - 0.3 * i, -5.55), Vector3(-3.25, 4.0 - 0.3 * i, -5.45), "mud")
	_spot("Herd", SPOT, Vector3(0, 0, -1.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	for i in 3:
		_spot("Foe%d" % (i + 1), ENEMY, Vector3(-2.0 + 2.0 * i, 0, -11.0 + absf(i - 1) * 1.0))
	_save()


## A crag of rock beside the road with a nest of sticks on top, and old horse bones under it.
func _outcrop(look: String) -> void:
	_ground("outcrop", look)
	_box("Crag", Vector3(2.4, 0, -9.0), Vector3(6.2, 3.6, -4.6), "wall")
	_box("CragTop", Vector3(3.0, 3.6, -8.4), Vector3(5.6, 5.0, -5.4), "wall")
	_decor("Nest", Vector3(3.4, 5.0, -7.8), Vector3(5.2, 5.5, -6.0), "bark")
	for i in 5:
		_decor("Bones", Vector3(0.8 + 0.5 * i, 0.03, -3.6 + 0.3 * (i % 2)), Vector3(1.3 + 0.5 * i, 0.1, -3.45 + 0.3 * (i % 2)), "bone")
	_spot("Outcrop", SPOT, Vector3(0, 0, 0.5), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_spot("Foe1", ENEMY, Vector3(4.3, 0, -3.6))
	_save()


## A House's checkpoint: a barrier across the road, a banner on a pole, a brazier.
func _patrol(look: String) -> void:
	_ground("patrol" if look == "field" else "patrol_forest", look)
	_decor("Barrier", Vector3(-1.8, 0.9, -5.0), Vector3(1.8, 1.05, -4.8), "wood")
	for x: float in [-1.9, 1.7]:
		_decor("Trestle", Vector3(x, 0, -5.1), Vector3(x + 0.2, 1.1, -4.7), "wood")
	_decor("Pole", Vector3(2.6, 0, -5.6), Vector3(2.75, 4.0, -5.45), "wood")
	_spot("Banner", SPOT, Vector3(2.7, 3.0, -5.5))
	_box("Brazier", Vector3(-3.0, 0, -6.0), Vector3(-2.4, 0.9, -5.4), "wall")
	_spot("Patrol", SPOT, Vector3(0, 0, -2.4), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	var soldiers: Array[Vector3] = [Vector3(-1.0, 0, -6.4), Vector3(1.0, 0, -6.4), Vector3(-2.6, 0, -7.4), Vector3(2.6, 0, -7.4), Vector3(-0.4, 0, -8.6)]
	for i in soldiers.size():
		_spot("Foe%d" % (i + 1), ENEMY, soldiers[i])
	_save()


## Dead quiet: pale trunks close to the road, claw marks on them, and a deer half under the ferns.
func _silent_wood(look: String) -> void:
	_ground("silent_wood", look)
	for at: Vector3 in [Vector3(-3.4, 0, -4.0), Vector3(3.6, 0, -6.5), Vector3(-4.0, 0, -9.5), Vector3(3.2, 0, -11.0), Vector3(-3.0, 0, 2.0)]:
		_box("PaleTrunk", at + Vector3(-0.35, 0, -0.35), at + Vector3(0.35, 4.2, 0.35), "pale")
		_decor("Claws", at + Vector3(0.36, 1.4, -0.2), at + Vector3(0.38, 2.0, 0.2), "mud")
	_decor("Deer", Vector3(2.0, 0, -2.4), Vector3(3.2, 0.4, -1.8), "bark")
	_spot("Silence", SPOT, Vector3(0, 0, 1.4), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.8))
	var foes: Array[Vector3] = [Vector3(0.0, 0, -12.0), Vector3(-3.0, 0, -10.0), Vector3(3.0, 0, -10.5)]
	for i in foes.size():
		_spot("Foe%d" % (i + 1), ENEMY, foes[i])
	_save()


## A clear spring in a ring of white stones just off the road, the trees standing back from it.
func _spring(look: String) -> void:
	_ground("spring", look)
	_decor("Pool", Vector3(2.2, 0.02, -7.8), Vector3(5.6, 0.05, -4.4), "clear")
	for i in 8:
		var a := TAU * i / 8.0
		var at := Vector3(3.9 + cos(a) * 2.1, 0, -6.1 + sin(a) * 2.1)
		_box("WhiteStone", at + Vector3(-0.25, 0, -0.25), at + Vector3(0.25, 0.4, 0.25), "bone")
	_spot("Unicorn", SPOT, Vector3(4.0, 0, -9.2), PI * 0.8)
	_spot("Spring", SPOT, Vector3(1.6, 0, -3.6), -PI / 2)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


# --- Road Cards: in open country and in the woods ---

## A tree felled across the road, and cover either side for whoever felled it.
func _ambush(look: String) -> void:
	_ground("ambush" if look == "field" else "ambush_forest", look)
	_decor("Felled", Vector3(-5.6, 0, -4.2), Vector3(5.0, 0.8, -3.4), "bark")
	_decor("Crown", Vector3(-6.4, 0, -5.0), Vector3(-4.4, 1.8, -2.6), "leaf")
	_box("CoverW", Vector3(-5.6, 0, -9.0), Vector3(-4.0, 1.2, -7.8), "wood" if look == "field" else "bark")
	_box("CoverE", Vector3(3.8, 0, -10.0), Vector3(5.4, 1.2, -8.8), "wood" if look == "field" else "bark")
	_spot("Ambush", SPOT, Vector3(0, 0, 0.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	var bandits: Array[Vector3] = [Vector3(-4.8, 0, -7.0), Vector3(4.6, 0, -8.0), Vector3(-2.0, 0, -6.0), Vector3(2.2, 0, -6.4), Vector3(-5.2, 0, -10.0)]
	for i in bandits.size():
		_spot("Foe%d" % (i + 1), ENEMY, bandits[i])
	_save()


## Grey ground across the road, the grass dead and rust-red at the edges.
func _seep(look: String) -> void:
	_ground("seep" if look == "field" else "seep_forest", look)
	_decor("Edge", Vector3(-6.5, 0.01, -9.0), Vector3(6.5, 0.025, -1.5), "rust")
	_decor("Grey", Vector3(-5.6, 0.03, -8.2), Vector3(5.6, 0.045, -2.4), "blight")
	for at: Vector3 in [Vector3(-2.6, 0, -5.0), Vector3(2.0, 0, -6.6), Vector3(4.0, 0, -4.0)]:
		_decor("Vent", at, at + Vector3(0.5, 0.25, 0.5), "rust")
	_spot("Seep", SPOT, Vector3(0, 0, 0.4), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## Open road, and over the far end of it a wall of wrong-coloured weather.
func _gatestorm(look: String) -> void:
	_ground("gatestorm" if look == "field" else "gatestorm_forest", look)
	_decor("StormWall", Vector3(-7.0, 5.0, -15.0), Vector3(7.0, 14.0, -14.0), "storm")
	_decor("Gully", Vector3(3.0, 0.01, -2.0), Vector3(6.4, 0.03, 4.0), "mud")
	_spot("Storm", SPOT, Vector3(0, 0, 1.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 5.0))
	_save()


## A river across the road with a bridge over it, and a man in a chair in the middle of the bridge.
func _bridge(look: String) -> void:
	_ground("bridge" if look == "field" else "bridge_forest", look)
	_decor("River", Vector3(-6.5, 0.03, -7.0), Vector3(6.5, 0.05, -1.6), "water")
	_decor("Deck", Vector3(-1.8, 0.1, -7.4), Vector3(1.8, 0.35, -1.2), "wood")
	for x: float in [-1.8, 1.6]:
		_decor("Rail", Vector3(x, 0.35, -7.4), Vector3(x + 0.2, 1.1, -1.2), "wood")
	_decor("Chair", Vector3(0.6, 0.35, -4.6), Vector3(1.2, 1.2, -4.0), "wood")
	_spot("Bridge", SPOT, Vector3(0, 0, 0.2), PI)
	_spot("Keeper", SPOT, Vector3(0.9, 0.35, -4.0), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


# --- The other look of the Road Cards that had one ---

func _travellers(look: String) -> void:
	_ground("travellers_forest", look)
	_box("Cart", Vector3(3.0, 0, -4.8), Vector3(5.2, 1.6, -1.6), "wood")
	_decor("CartCanvas", Vector3(3.0, 1.6, -4.8), Vector3(5.2, 2.5, -1.6), "leaf")
	_spot("Cart", SPOT, Vector3(2.3, 0, -3.2), -PI / 2)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


func _rutted_road(look: String) -> void:
	_ground("rutted_road_forest", look)
	for x: float in [-1.1, 0.9]:
		_decor("Rut", Vector3(x, 0.02, -4.5), Vector3(x + 0.35, 0.05, 1.5), "mud")
	_decor("Washout", Vector3(-2.6, 0.015, -3.0), Vector3(2.6, 0.03, 0.0), "mud")
	_spot("Ruts", SPOT, Vector3(0, 0, 2.6), PI)
	_spot("Wagon", SPOT, Vector3(0, 0, 4.6))
	_save()


## A stone where a track crosses the road, for the Collectors in the woods.
func _waystone(look: String) -> void:
	_ground("waystone_forest", look)
	_decor("CrossTrack", Vector3(-7, 0.01, -1.3), Vector3(7, 0.03, 1.3), "mud")
	_box("Stone", Vector3(2.4, 0, -2.6), Vector3(3.2, 2.6, -2.0), "wall")
	_decor("StoneCap", Vector3(2.3, 2.6, -2.7), Vector3(3.3, 2.8, -1.9), "wall")
	_spot("Stone", SPOT, Vector3(2.8, 0, -1.2), PI)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


func _shrine(look: String) -> void:
	_ground("crossroads_shrine_field", look)
	_decor("CrossTrack", Vector3(-7, 0.01, -1.1), Vector3(7, 0.03, 1.1), "road")
	_box("Plinth", Vector3(2.4, 0, -3.2), Vector3(3.6, 1.1, -2.2), "wall")
	_box("Niche", Vector3(2.5, 1.1, -3.1), Vector3(3.5, 1.9, -2.9), "wall")
	_decor("ShrineRoof", Vector3(2.2, 1.9, -3.4), Vector3(3.8, 2.1, -2.0), "wood")
	_spot("Shrine", SPOT, Vector3(3.0, 0, -1.4), PI)
	_spot("Wagon", SPOT, Vector3(-2.8, 0, 8.5))
	_save()


# --- The ground ---

## Grass between hedge banks, or forest floor between thicket with trees along it; a road down the middle,
## open to the sky, a gap at each end.
func _ground(id: String, look: String) -> void:
	_look = look
	var hx := 7.0
	var hz := 15.0
	var floor_mat := "grass" if look == "field" else "loam"
	var bank_mat := "hedge" if look == "field" else "thicket"
	_root = MapTile.new()
	_root.name = id.to_pascal_case()
	_root.tile_id = id
	_root.bounds = AABB(Vector3(-hx, 0, -hz), Vector3(hx * 2, BANK + 6.0, hz * 2))
	_geo = CSGCombiner3D.new()
	_geo.use_collision = true
	_geo.collision_layer = 1
	_own(_geo, "Geometry", _root)
	_box("Ground", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), floor_mat)
	_decor("Road", Vector3(-1.4, 0.005, -hz), Vector3(1.4, 0.02, hz), "road")
	_box("BankW", Vector3(-hx, 0, -hz), Vector3(-hx + T, BANK, hz), bank_mat)
	_box("BankE", Vector3(hx - T, 0, -hz), Vector3(hx, BANK, hz), bank_mat)
	for side: String in ["N", "S"]:
		var edge := hz * (1.0 if side == "S" else -1.0)
		var inner := edge - signf(edge) * T
		_box("Bank" + side, Vector3(-hx, 0, minf(inner, edge)), Vector3(-1.5, BANK, maxf(inner, edge)), bank_mat)
		_box("Bank" + side, Vector3(1.5, 0, minf(inner, edge)), Vector3(hx, BANK, maxf(inner, edge)), bank_mat)
		var c := TileConnector.new()
		c.position = Vector3(0, 0, edge)
		c.rotation.y = YAW[side]
		_own(c, "Door" + side, _root)
	if look == "forest":
		for x: float in [-hx + 1.2, hx - 1.2]:
			var z := -hz + 2.5
			while z < hz - 1.5:
				_tree(Vector3(x, 0, z + 0.7 * sin(z * 1.3 + x)))
				z += 4.5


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
	var path := "res://scenes/tiles/road/%s.tscn" % _root.tile_id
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
