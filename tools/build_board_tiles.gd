extends SceneTree
## Wrote the contract board's region tiles: Harrow's Ford's crypts (scenes/tiles/crypt) and Thornwick's
## overgrown ruins (scenes/tiles/ruin). Five rooms each for the stitched places (Stitcher.CRYPT_TILES,
## RUIN_TILES), a camp, and the heart's two rooms (HeartLevel). Once hand-edited, the .tscn files are the
## real thing. Running this again OVERWRITES the tiles it's given (all of them if none), hand edits included:
##   godot --headless --path . -s tools/build_board_tiles.gd -- catacomb statue_hall
## The heart rooms' SPOT names, which HeartLevel looks for: Cache, Snare, Shift1-3 in heart_stair; Heart,
## Foreman, Guard1-3 and Hoard in heart.

const H := 3.6
const T := 0.5
const YAW := {"N": 0.0, "E": -PI / 2, "S": PI, "W": PI / 2}
const SPOT := TileMarker.Kind.SPOT
const ENEMY := TileMarker.Kind.ENEMY
const TRAP := TileMarker.Kind.TRAP
const LOOT := TileMarker.Kind.LOOT
const TORCH := TileMarker.Kind.TORCH

var _root: MapTile
var _geo: CSGCombiner3D
var _mats := {}
var _folder := ""
var _wall := ""
var _ground := ""


func _init() -> void:
	for id: String in ["wood", "rubble", "rust", "bone", "cloth", "ash", "blackrock", "bloomglass", "roots", "leaf", "bark", "timber"]:
		_mats[id] = load("res://materials/%s.tres" % id)
	_mats.cryptstone = _tinted("cryptstone", Color("5b5c63"))
	_mats.cryptfloor = _tinted("cryptfloor", Color("45444a"))
	_mats.marble = _tinted("marble", Color("9a968c"))
	_mats.ruinstone = _tinted("ruinstone", Color("5d6352"))
	_mats.ruinfloor = _tinted("ruinfloor", Color("4a4a3c"))
	_mats.moss = _tinted("moss", Color("3d5a2e"))
	_mats.ivy = _tinted("ivy", Color("2e4a26"))
	var crypt := {"catacomb": _catacomb, "statue_hall": _statue_hall, "tomb_row": _tomb_row, "ossuary_pit": _ossuary_pit,
		"shroud_chapel": _shroud_chapel, "chantry": _chantry, "heart_stair": _crypt_stair, "heart": _crypt_heart}
	var ruin := {"ivy_gallery": _ivy_gallery, "root_hall": _root_hall, "tower_drum": _tower_drum, "sunken_court": _sunken_court,
		"trapdoor_cellar": _trapdoor_cellar, "hunters_lodge": _hunters_lodge, "heart_stair": _ruin_stair, "heart": _ruin_heart}
	var asked := OS.get_cmdline_user_args()
	_use("crypt", "cryptstone", "cryptfloor")
	for id: String in crypt:
		if asked.is_empty() or id in asked or "crypt/" + id in asked:
			crypt[id].call()
	_use("ruin", "ruinstone", "ruinfloor")
	for id: String in ruin:
		if asked.is_empty() or id in asked or "ruin/" + id in asked:
			ruin[id].call()
	quit()


func _use(folder: String, wall: String, ground: String) -> void:
	_folder = folder
	_wall = wall
	_ground = ground


# --- The crypts (Harrow's Ford) ---

## A long catacomb passage, burial shelves stacked three high down both walls. Side passages are made of it.
func _catacomb() -> void:
	_begin("catacomb", AABB(Vector3(-3, 0, -8), Vector3(6, H, 16)))
	_room(3, 8, {"N": 0.0, "S": 0.0})
	for side: float in [-1.0, 1.0]:
		for z: float in [-6.0, -3.0, 0.5, 3.5]:
			_shelves(side * 2.5, z, side)
	_spot("Enemy1", ENEMY, Vector3(0.5, 0, -4.0))
	_spot("Enemy2", ENEMY, Vector3(-0.5, 0, 3.0))
	_spot("Trap1", TRAP, Vector3(0, 0, -0.8))
	_spot("Loot1", LOOT, Vector3(1.6, 0, -7.0), PI)
	_spot("Torch1", TORCH, Vector3(-2.45, 2.0, -1.4), PI / 2)
	_save()


## A square hall round a great statue on its plinth, arms held out over the floor. Four pillars hold the roof.
func _statue_hall() -> void:
	_begin("statue_hall", AABB(Vector3(-7, 0, -7), Vector3(14, H + 1.2, 14)))
	_room(7, 7, {"N": 0.0, "S": 0.0, "W": 2.0}, H + 1.2)
	_box("Plinth", Vector3(-1.2, 0, -1.2), Vector3(1.2, 0.7, 1.2), "marble")
	_box("StatueLegs", Vector3(-0.45, 0.7, -0.3), Vector3(0.45, 2.3, 0.3), "marble")
	_decor("StatueBody", Vector3(-0.6, 2.3, -0.35), Vector3(0.6, 3.6, 0.35), "marble")
	_decor("StatueHead", Vector3(-0.25, 3.6, -0.25), Vector3(0.25, 4.1, 0.25), "marble")
	_decor("StatueArms", Vector3(-2.2, 3.2, -0.18), Vector3(2.2, 3.45, 0.18), "marble")
	for at: Vector3 in [Vector3(-4, 0, -4), Vector3(4, 0, -4), Vector3(-4, 0, 4), Vector3(4, 0, 4)]:
		_box("Pillar", at - Vector3(0.45, 0, 0.45), at + Vector3(0.45, H + 1.2, 0.45), _wall)
	_decor("Offerings", Vector3(-0.9, 0.7, 1.0), Vector3(0.9, 0.78, 1.2), "bone")
	_spot("Enemy1", ENEMY, Vector3(-3.0, 0, -1.5))
	_spot("Enemy2", ENEMY, Vector3(3.0, 0, 1.5))
	_spot("Enemy3", ENEMY, Vector3(0, 0, -4.5))
	_spot("Trap1", TRAP, Vector3(0, 0, 3.2))
	_spot("Loot1", LOOT, Vector3(5.8, 0, -5.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(6.45, 2.0, 0.0), -PI / 2)
	_spot("Torch2", TORCH, Vector3(-6.45, 2.0, -3.0), PI / 2)
	_save()


## Rows of stone coffins under a low vault. A false door is carved into the west wall: nothing behind it.
func _tomb_row() -> void:
	_begin("tomb_row", AABB(Vector3(-6, 0, -8), Vector3(12, H, 16)))
	_room(6, 8, {"N": -2.0, "S": -2.0, "E": 0.0})
	for x: float in [0.8, 3.6]:
		for z: float in [-5.5, -1.5, 2.5]:
			_box("Coffin", Vector3(x - 0.55, 0, z - 1.1), Vector3(x + 0.55, 0.85, z + 1.1), "marble")
			_decor("Lid", Vector3(x - 0.6, 0.85, z - 1.15), Vector3(x + 0.6, 0.95, z + 1.15), _wall)
	_decor("FalseDoorFrame", Vector3(-5.55, 0, 2.2), Vector3(-5.45, 2.8, 5.0), "marble")
	_decor("FalseDoor", Vector3(-5.6, 0.2, 2.6), Vector3(-5.5, 2.5, 4.6), "blackrock")
	_spot("Enemy1", ENEMY, Vector3(-2.0, 0, -3.0))
	_spot("Enemy2", ENEMY, Vector3(2.2, 0, 4.8))
	_spot("Trap1", TRAP, Vector3(-2.0, 0, 1.0))
	_spot("Loot1", LOOT, Vector3(-4.8, 0, 3.6), PI / 2)
	_spot("Torch1", TORCH, Vector3(5.45, 2.0, -5.0), -PI / 2)
	_save()


## A charnel pit in the middle of the floor, ringed by a low curb, with a walkway round it. The bones go down a long way.
func _ossuary_pit() -> void:
	_begin("ossuary_pit", AABB(Vector3(-6, 0, -6), Vector3(12, H, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0, "W": 0.0})
	_decor("Pit", Vector3(-2.2, 0.01, -2.2), Vector3(2.2, 0.03, 2.2), "blackrock")
	_box("CurbN", Vector3(-2.4, 0, -2.4), Vector3(2.4, 0.5, -2.1), _wall)
	_box("CurbS", Vector3(-2.4, 0, 2.1), Vector3(-0.6, 0.5, 2.4), _wall)
	_box("CurbS2", Vector3(0.6, 0, 2.1), Vector3(2.4, 0.5, 2.4), _wall)
	_box("CurbE", Vector3(2.1, 0, -2.4), Vector3(2.4, 0.5, 2.4), _wall)
	_box("CurbW", Vector3(-2.4, 0, -2.4), Vector3(-2.1, 0.5, 2.4), _wall)
	_decor("BoneHeap", Vector3(-1.4, 0.03, -1.2), Vector3(1.0, 0.4, 1.1), "bone")
	for at: Vector3 in [Vector3(-5.0, 0, -5.0), Vector3(5.0, 0, -5.0), Vector3(5.0, 0, 5.0)]:
		_decor("Skulls", at - Vector3(0.6, 0, 0.6), at + Vector3(0.6, 1.2, 0.6), "bone")
	_spot("Enemy1", ENEMY, Vector3(-4.0, 0, 0.0))
	_spot("Enemy2", ENEMY, Vector3(4.0, 0, -3.0))
	_spot("Trap1", TRAP, Vector3(0, 0, 3.2))
	_spot("Loot1", LOOT, Vector3(4.8, 0, 4.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(5.45, 2.0, 0.0), -PI / 2)
	_save()


## A long chapel hung with grave-shrouds from the vault, each a curtain you can't see past. An altar at the far end.
func _shroud_chapel() -> void:
	_begin("shroud_chapel", AABB(Vector3(-5, 0, -8), Vector3(10, H + 0.8, 16)))
	_room(5, 8, {"N": 0.0, "S": 0.0, "E": -4.0}, H + 0.8)
	for z: float in [-2.5, 2.5]:
		for x: float in [-3.6, -1.4, 1.4, 3.6]:
			_decor("Shroud", Vector3(x - 0.9, 0.5, z - 0.03), Vector3(x + 0.9, H + 0.6, z + 0.03), "cloth")
	_box("Altar", Vector3(-1.4, 0, -5.4), Vector3(1.4, 1.0, -4.4), "marble")  # clear of the north door
	_decor("AltarCloth", Vector3(-1.45, 1.0, -5.45), Vector3(1.45, 1.05, -4.35), "cloth")
	for z: float in [4.2, 6.0]:
		_box("Pew", Vector3(-3.8, 0, z), Vector3(-1.2, 0.5, z + 0.5), "wood")
		_box("Pew", Vector3(1.2, 0, z), Vector3(3.8, 0.5, z + 0.5), "wood")
	_spot("Enemy1", ENEMY, Vector3(-2.5, 0, 0.0))
	_spot("Enemy2", ENEMY, Vector3(2.8, 0, -4.8))
	_spot("Trap1", TRAP, Vector3(0, 0, -4.0))
	_spot("Loot1", LOOT, Vector3(-3.5, 0, -6.8), PI)
	_spot("Torch1", TORCH, Vector3(-4.45, 2.0, -4.0), PI / 2)
	_save()


## A small chantry with a door that bars: candles, benches, a cold font. Somewhere to rest.
func _chantry() -> void:
	_begin("chantry", AABB(Vector3(-5, 0, -5), Vector3(10, H, 10)))
	_root.role = "camp"
	_room(5, 5, {"N": 0.0, "S": 0.0})
	for z: float in [-3.5, -1.5]:
		_box("Bench", Vector3(-4.4, 0, z), Vector3(-2.0, 0.5, z + 0.6), "wood")
	_box("Font", Vector3(3.2, 0, -3.8), Vector3(4.2, 1.0, -2.8), "marble")
	_decor("Candles", Vector3(3.6, 0, 2.8), Vector3(4.4, 1.2, 3.6), "bone")
	_spot("Campfire", TileMarker.Kind.CAMPFIRE, Vector3(0.5, 0, 0.5))
	_spot("Loot1", LOOT, Vector3(4.2, 0, 3.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-4.45, 2.0, 3.0), PI / 2)
	_save()


## The last stair down: the shelves give out, and the stone darkens toward the bottom.
func _crypt_stair() -> void:
	_begin("heart_stair", AABB(Vector3(-3, 0, -8), Vector3(6, H, 16)))
	_room(3, 8, {"N": 0.0, "S": 0.0})
	for z: float in [3.0, 6.0]:
		_shelves(-2.5, z, -1.0)
		_shelves(2.5, z, 1.0)
	_decor("Blackening", Vector3(-2.5, 0.01, -7.5), Vector3(2.5, 0.03, -1.0), "blackrock")
	for z: float in [-6.5, -4.0, -2.0]:
		_decor("Vein", Vector3(-2.5, 0.8, z), Vector3(-2.4, 2.6, z + 0.15), "bloomglass")
	_box("Reliquary", Vector3(1.8, 0, 4.0), Vector3(2.5, 0.9, 5.0), "marble")
	_spot("Cache", SPOT, Vector3(1.4, 0, 4.5), -PI / 2)
	_spot("Snare", SPOT, Vector3(0, 0, 0.5))
	_spot("Shift1", SPOT, Vector3(-0.8, 0, -3.0))
	_spot("Shift2", SPOT, Vector3(0.9, 0, -4.4))
	_spot("Shift3", SPOT, Vector3(0, 0, -6.0))
	_save()


## A saint's tomb broken open from inside. The black flower grows out of the coffin, crystals in the corners.
func _crypt_heart() -> void:
	_begin("heart", AABB(Vector3(-7, 0, -7), Vector3(14, H + 1.4, 14)))
	_root.role = "end"
	_room(7, 7, {"S": 0.0}, H + 1.4)
	_box("Tomb", Vector3(-1.2, 0, -6.6), Vector3(1.2, 1.0, -4.0), "marble")
	_decor("BrokenLid", Vector3(1.4, 0, -5.4), Vector3(2.8, 0.2, -3.6), "marble")
	for at: Vector3 in [Vector3(-4.8, 0, -4.0), Vector3(4.5, 0, -3.0), Vector3(-5.2, 0, 3.2), Vector3(5.0, 0, 4.0)]:
		_box("Crystal", at + Vector3(-0.4, 0, -0.4), at + Vector3(0.4, 1.6 + absf(at.x) * 0.2, 0.4), "bloomglass")
	_box("Sarcophagus", Vector3(-6.5, 0, 4.8), Vector3(-4.2, 0.9, 6.5), "marble")
	_spot("Heart", SPOT, Vector3(0, 0, -3.6))
	_spot("Foreman", SPOT, Vector3(0, 0, -1.8))
	_spot("Guard1", SPOT, Vector3(-2.4, 0, -1.0))
	_spot("Guard2", SPOT, Vector3(2.4, 0, -1.0))
	_spot("Guard3", SPOT, Vector3(0, 0, 1.0))
	_spot("Hoard", SPOT, Vector3(-5.6, 0, -1.0), PI / 2)
	_save()


# --- The overgrown ruins (Thornwick) ---

## A ruined gallery, ivy hanging from the broken vault and a fallen column across one side. Side passages are made of it.
func _ivy_gallery() -> void:
	_begin("ivy_gallery", AABB(Vector3(-3, 0, -8), Vector3(6, H, 16)))
	_room(3, 8, {"N": 0.0, "S": 0.0})
	for z: float in [-6.0, -2.5, 1.0, 4.5]:
		_decor("Ivy", Vector3(-2.5, 1.2, z), Vector3(-2.4, H, z + 1.6), "ivy")
		_decor("Ivy", Vector3(2.4, 1.6, z + 0.8), Vector3(2.5, H, z + 2.0), "ivy")
	_box("FallenColumn", Vector3(0.6, 0, -1.0), Vector3(2.5, 0.8, 0.0), _wall)
	_decor("Moss", Vector3(-2.5, 0.01, 2.0), Vector3(0.5, 0.03, 6.5), "moss")
	_spot("Enemy1", ENEMY, Vector3(-0.6, 0, -4.0))
	_spot("Enemy2", ENEMY, Vector3(0.5, 0, 3.0))
	_spot("Trap1", TRAP, Vector3(-0.8, 0, 0.6))
	_spot("Loot1", LOOT, Vector3(1.6, 0, -7.0), PI)
	_spot("Torch1", TORCH, Vector3(-2.45, 2.0, -1.4), PI / 2)
	_save()


## A great hall a tree has grown through: its roots come down through the roof like pillars and crack the floor.
func _root_hall() -> void:
	_begin("root_hall", AABB(Vector3(-7, 0, -7), Vector3(14, H + 1.2, 14)))
	_room(7, 7, {"N": 0.0, "S": 0.0, "E": 2.0}, H + 1.2)
	for at: Vector3 in [Vector3(-3.5, 0, -3.0), Vector3(2.5, 0, -4.0), Vector3(-2.0, 0, 3.5), Vector3(3.8, 0, 3.0)]:
		_box("Root", at - Vector3(0.5, 0, 0.5), at + Vector3(0.5, H + 1.2, 0.5), "roots")
		_decor("RootFoot", at - Vector3(1.0, 0, 0.3), at + Vector3(1.0, 0.35, 0.3), "roots")
	_decor("Crack", Vector3(-6.0, 0.01, -0.3), Vector3(5.0, 0.03, 0.3), "blackrock")
	_decor("Moss", Vector3(-6.5, 0.01, 2.0), Vector3(-1.0, 0.03, 6.5), "moss")
	_box("Rubble", Vector3(4.0, 0, -6.5), Vector3(6.5, 1.0, -4.8), "rubble")
	_spot("Enemy1", ENEMY, Vector3(0, 0, -1.5))
	_spot("Enemy2", ENEMY, Vector3(-4.5, 0, 1.0))
	_spot("Enemy3", ENEMY, Vector3(4.5, 0, 0.5))
	_spot("Trap1", TRAP, Vector3(0, 0, 3.0))
	_spot("Loot1", LOOT, Vector3(-5.8, 0, -5.8), PI / 2)
	_spot("Torch1", TORCH, Vector3(6.45, 2.0, -2.0), -PI / 2)
	_save()


## The foot of a fallen tower: the corners filled in to make it round, a stone stair winding up the central
## pillar to a landing that isn't there any more.
func _tower_drum() -> void:
	_begin("tower_drum", AABB(Vector3(-6, 0, -6), Vector3(12, H + 2.0, 12)))
	_room(6, 6, {"N": 0.0, "S": 0.0, "W": 0.0}, H + 2.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box_turned("Corner", Vector3(sx * 5.2, 0, sz * 5.2), Vector3(2.6, H + 2.0, 1.4), PI / 4 * sx * sz, _wall)
	_box("Pillar", Vector3(-0.8, 0, -0.8), Vector3(0.8, H + 2.0, 0.8), _wall)
	for k in 8:
		var a := k * TAU / 10.0
		var at := Vector3(sin(a), 0, cos(a)) * 1.5
		_decor("Step", at + Vector3(-0.45, 0.35 * k, -0.45), at + Vector3(0.45, 0.35 * k + 0.2, 0.45), _wall)
	_decor("Ivy", Vector3(-0.85, 1.0, -0.85), Vector3(-0.8, H + 1.5, 0.4), "ivy")
	_spot("Enemy1", ENEMY, Vector3(-3.0, 0, 2.5))
	_spot("Enemy2", ENEMY, Vector3(3.0, 0, -2.0))
	_spot("Trap1", TRAP, Vector3(0, 0, 3.4))
	_spot("Loot1", LOOT, Vector3(3.6, 0, 2.4), -PI / 2)
	_spot("Torch1", TORCH, Vector3(5.45, 2.0, 0.0), -PI / 2)
	_save()


## A sunken courtyard: a dead tree in the middle, broken walls knee-high across it, moss over the flags.
func _sunken_court() -> void:
	_begin("sunken_court", AABB(Vector3(-8, 0, -8), Vector3(16, H + 2.4, 16)))
	_room(8, 8, {"N": 0.0, "S": 0.0, "E": 0.0, "W": 0.0}, H + 2.4)
	_box("Trunk", Vector3(-0.7, 0, -0.7), Vector3(0.7, H + 1.0, 0.7), "bark")
	_decor("Bough", Vector3(-3.5, H - 0.2, -0.25), Vector3(0.0, H + 0.2, 0.25), "bark")
	_decor("Bough", Vector3(0.0, H + 0.4, -0.2), Vector3(0.25, H + 0.8, 3.0), "bark")
	_box("LowWall", Vector3(-6.5, 0, -3.5), Vector3(-2.5, 0.9, -3.0), _wall)
	_box("LowWall", Vector3(2.5, 0, 3.0), Vector3(6.5, 0.9, 3.5), _wall)
	_box("LowWall", Vector3(3.0, 0, -6.0), Vector3(3.5, 0.9, -2.5), _wall)
	_decor("Moss", Vector3(-7.5, 0.01, 1.0), Vector3(-1.5, 0.03, 7.5), "moss")
	_decor("Moss", Vector3(1.5, 0.01, -7.5), Vector3(7.5, 0.03, -4.0), "moss")
	_spot("Enemy1", ENEMY, Vector3(-4.5, 0, -5.0))
	_spot("Enemy2", ENEMY, Vector3(4.5, 0, 5.0))
	_spot("Enemy3", ENEMY, Vector3(-2.0, 0, 2.5))
	_spot("Trap1", TRAP, Vector3(0, 0, -4.0))
	_spot("Loot1", LOOT, Vector3(6.8, 0, -6.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-7.45, 2.0, 4.0), PI / 2)
	_save()


## A storeroom under the old house: crates and barrels, a trapdoor in the floor, one corner fallen in.
func _trapdoor_cellar() -> void:
	_begin("trapdoor_cellar", AABB(Vector3(-5, 0, -6), Vector3(10, H, 12)))
	_room(5, 6, {"N": 0.0, "S": 0.0, "E": 2.0})
	for at: Vector3 in [Vector3(-4.0, 0, -4.8), Vector3(-4.0, 0, -3.6), Vector3(-2.8, 0, -4.8)]:
		_box("Crate", at - Vector3(0.5, 0, 0.5), at + Vector3(0.5, 1.0, 0.5), "wood")
	_box("Barrels", Vector3(3.2, 0, -5.4), Vector3(4.5, 1.2, -3.6), "timber")
	_decor("Trapdoor", Vector3(-0.8, 0.01, -0.8), Vector3(0.8, 0.05, 0.8), "wood")
	_decor("TrapdoorRing", Vector3(-0.1, 0.05, 0.4), Vector3(0.1, 0.08, 0.6), "rust")
	_box("FallenCorner", Vector3(-4.5, 0, 3.0), Vector3(-1.8, 1.6, 5.5), "rubble")
	_decor("Roots", Vector3(-4.5, 1.6, 3.0), Vector3(-1.8, H, 3.2), "roots")
	_spot("Enemy1", ENEMY, Vector3(1.5, 0, -2.5))
	_spot("Enemy2", ENEMY, Vector3(-1.0, 0, 2.0))
	_spot("Trap1", TRAP, Vector3(0, 0, 0))
	_spot("Loot1", LOOT, Vector3(-3.4, 0, -2.4), PI / 2)
	_spot("Torch1", TORCH, Vector3(4.45, 2.0, 2.0), -PI / 2)
	_save()


## An old hunters' lodge inside the ruin: bedrolls, a rack for the kill, a door that bars. Somewhere to rest.
func _hunters_lodge() -> void:
	_begin("hunters_lodge", AABB(Vector3(-5, 0, -5), Vector3(10, H, 10)))
	_root.role = "camp"
	_room(5, 5, {"N": 0.0, "S": 0.0})
	for z: float in [-3.5, -1.5, 0.5]:
		_decor("Bedroll", Vector3(-4.4, 0, z), Vector3(-3.0, 0.15, z + 1.6), "cloth")
	_box("Rack", Vector3(3.6, 0, -2.5), Vector3(4.4, 2.0, 1.5), "wood")
	_decor("Antlers", Vector3(3.7, 2.0, -1.0), Vector3(4.3, 2.6, 0.0), "bone")
	_spot("Campfire", TileMarker.Kind.CAMPFIRE, Vector3(0.5, 0, 0.5))
	_spot("Loot1", LOOT, Vector3(4.2, 0, 3.8), -PI / 2)
	_spot("Torch1", TORCH, Vector3(-4.45, 2.0, 3.0), PI / 2)
	_save()


## The last stair down, split by roots, the stone darkening toward the bottom.
func _ruin_stair() -> void:
	_begin("heart_stair", AABB(Vector3(-3, 0, -8), Vector3(6, H, 16)))
	_room(3, 8, {"N": 0.0, "S": 0.0})
	for z: float in [-5.0, 0.0, 5.0]:
		_decor("Root", Vector3(-2.5, H - 0.6, z), Vector3(2.5, H - 0.2, z + 0.5), "roots")
	_decor("Blackening", Vector3(-2.5, 0.01, -7.5), Vector3(2.5, 0.03, -1.0), "blackrock")
	for z: float in [-6.5, -4.0, -2.0]:
		_decor("Vein", Vector3(2.4, 0.8, z), Vector3(2.5, 2.6, z + 0.15), "bloomglass")
	_box("Chest", Vector3(1.8, 0, 4.0), Vector3(2.5, 0.9, 5.0), "wood")
	_spot("Cache", SPOT, Vector3(1.4, 0, 4.5), -PI / 2)
	_spot("Snare", SPOT, Vector3(0, 0, 0.5))
	_spot("Shift1", SPOT, Vector3(-0.8, 0, -3.0))
	_spot("Shift2", SPOT, Vector3(0.9, 0, -4.4))
	_spot("Shift3", SPOT, Vector3(0, 0, -6.0))
	_save()


## The ruin's old chapel, the roof gone to a tree the Bloom has taken: its trunk black and glassy, the
## flower growing out of the split in it.
func _ruin_heart() -> void:
	_begin("heart", AABB(Vector3(-7, 0, -7), Vector3(14, H + 2.4, 14)))
	_root.role = "end"
	_room(7, 7, {"S": 0.0}, H + 2.4)
	_box("BloomTrunk", Vector3(-1.0, 0, -6.8), Vector3(1.0, H + 2.4, -4.8), "blackrock")
	_decor("Split", Vector3(-0.3, 0.4, -4.8), Vector3(0.3, 2.4, -4.7), "bloomglass")
	for at: Vector3 in [Vector3(-3.5, 0, -5.5), Vector3(3.2, 0, -5.0), Vector3(-5.0, 0, 0.0), Vector3(5.0, 0, 1.5)]:
		_box("Root", at - Vector3(0.6, 0, 0.6), at + Vector3(0.6, 0.6, 0.6), "roots")
	for at: Vector3 in [Vector3(-4.8, 0, 4.0), Vector3(4.5, 0, 4.5)]:
		_box("Crystal", at + Vector3(-0.4, 0, -0.4), at + Vector3(0.4, 2.0, 0.4), "bloomglass")
	_spot("Heart", SPOT, Vector3(0, 0, -3.6))
	_spot("Foreman", SPOT, Vector3(0, 0, -1.8))
	_spot("Guard1", SPOT, Vector3(-2.4, 0, -1.0))
	_spot("Guard2", SPOT, Vector3(2.4, 0, -1.0))
	_spot("Guard3", SPOT, Vector3(0, 0, 1.0))
	_spot("Hoard", SPOT, Vector3(-5.6, 0, -2.0), PI / 2)
	_save()


# --- Pieces ---

## Burial shelves against a wall at x, three high, with the bones on them. side: -1 west wall, 1 east.
func _shelves(x: float, z: float, side: float) -> void:
	for y: float in [0.3, 1.3, 2.3]:
		_decor("Shelf", Vector3(x - 0.05 * side, y, z), Vector3(x - 0.6 * side, y + 0.12, z + 2.0), _wall)
		_decor("Bones", Vector3(x - 0.15 * side, y + 0.12, z + 0.3), Vector3(x - 0.5 * side, y + 0.35, z + 1.7), "bone")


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


## A rectangular room, half-extents hx by hz. doors = {side: offset along that wall}. high: its roof.
func _room(hx: float, hz: float, doors: Dictionary, high := H) -> void:
	_box("Floor", Vector3(-hx, -T, -hz), Vector3(hx, 0, hz), _ground)
	_ceiling(Vector3(-hx, high, -hz), Vector3(hx, high + 0.3, hz))
	for side: String in ["N", "E", "S", "W"]:
		_wall_with_door(side, hx, hz, doors.get(side, INF), high)


## One wall of a room. at = where the doorway is along it, INF for none.
func _wall_with_door(side: String, hx: float, hz: float, at: float, high: float) -> void:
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
		var b := Vector3(s[1], high, edge) if along_x else Vector3(edge, high, s[1])
		_box("Wall" + side, a.min(b), a.max(b), _wall)


func _box(id: String, from: Vector3, to: Vector3, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = to - from
	box.position = (from + to) * 0.5
	box.material = _mats[mat]
	_own(box, id, _geo)


## A solid box standing on the floor at `at`, `size` big, turned by yaw.
func _box_turned(id: String, at: Vector3, size: Vector3, yaw: float, mat: String) -> void:
	var box := CSGBox3D.new()
	box.size = size
	box.position = at + Vector3(0, size.y * 0.5, 0)
	box.rotation.y = yaw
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
	box.material = _mats[_wall]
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
	DirAccess.make_dir_recursive_absolute("res://scenes/tiles/" + _folder)
	var path := "res://scenes/tiles/%s/%s.tscn" % [_folder, _root.tile_id]
	print(path, " ", error_string(ResourceSaver.save(scene, path)))
	_root.free()


func _tinted(id: String, color: Color) -> StandardMaterial3D:
	var path := "res://materials/%s.tres" % id
	if ResourceLoader.exists(path):
		return load(path)
	var m: StandardMaterial3D = (load("res://materials/rubble.tres") as StandardMaterial3D).duplicate()
	m.albedo_color = color
	ResourceSaver.save(m, path)
	return load(path)
