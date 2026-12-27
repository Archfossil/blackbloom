extends Node
## Screenshots of map tiles in a real window: for each tile listed, a level that has it, the hero stood
## at a few spots inside looking a given way, once by the level's own light and once under a lamp.
##   godot --path . res://tests/shots_tiles.tscn -- <existing folder> [tile ...]
## With no tiles named, it does the newest ones. Point APPDATA somewhere else first, or it uses the real
## save. Heavy on the PC: ask first.

## tile: [[where the hero stands, which way they look], ...], in the tile's own frame.
const VIEWS := {
	"cells": [[Vector3(0, 0, -9.5), Vector3(0, 0, 1)], [Vector3(7, 0, -8), Vector3(0, 0, 1)], [Vector3(-3.5, 0, -1), Vector3(1, 0, 0)]],
	"audience_hall": [[Vector3(0, 0, 10), Vector3(0, 0, -1)], [Vector3(0, 1.2, -9), Vector3(0, 0, 1)], [Vector3(7, 0, 9), Vector3(0, 0, -1)]],
	"well": [[Vector3(-8, 0, 4.5), Vector3(1, 0, -0.4)], [Vector3(-1, -4, 2), Vector3(0.6, 0, -1)], [Vector3(4.5, -1.5, 0), Vector3(-1, 0, 0.3)], [Vector3(0, -4, 7.5), Vector3(0, 0, 1)]],
	# The Deep Workings (scenes/tiles/mine): the stitched galleries, then the Breach's two rooms.
	"gallery": [[Vector3(0, 0, 7.5), Vector3(0, 0, -1)], [Vector3(1.5, 0, -6), Vector3(-0.6, 0, 1)]],
	"shaft": [[Vector3(-4, 0, 3), Vector3(0.8, 0, -1)], [Vector3(-1.5, 0, -2), Vector3(1, 0, -0.2)], [Vector3(-0.2, -6, -1.0), Vector3(1, 0, -0.6)]],
	"ore_chamber": [[Vector3(2, 0, 5), Vector3(-0.4, 0, -1)], [Vector3(-5, 0, -4.5), Vector3(1, 0, 0.6)]],
	"junction": [[Vector3(0, 0, 5), Vector3(0, 0, -1)], [Vector3(-4.5, 0, 3.5), Vector3(1, 0, -0.6)]],
	"flooded": [[Vector3(0, 0, 7), Vector3(0, 0, -1)], [Vector3(-2, 0, -6.5), Vector3(0.4, 0, 1)]],
	"collapsed": [[Vector3(0, 0, 6.2), Vector3(0, 0, -1)], [Vector3(-3, 0, -5.5), Vector3(0.5, 0, 1)]],
	"miners_camp": [[Vector3(0, 0, 4), Vector3(0, 0, -1)], [Vector3(2.5, 0, -3.5), Vector3(-0.6, 0, 1)]],
	"breach_drift": [[Vector3(0, 0, 7), Vector3(0, 0, -1)]],
	"breach": [[Vector3(0, 0, 6), Vector3(0, 0, -1)], [Vector3(4, 0, 2), Vector3(-1, 0, -0.6)]],
}
const MINE := "res://scenes/tiles/mine/"
const BREACH := ["breach_drift", "breach"]
## The board's regions (tools/build_board_tiles.gd): "crypt/<tile>" or "ruin/<tile>", by half-size [x, z].
## Two views each: from the south door looking in, and from a far corner looking back.
const REGION_TILES := {
	"crypt/catacomb": [3, 8], "crypt/statue_hall": [7, 7], "crypt/tomb_row": [6, 8], "crypt/ossuary_pit": [6, 6],
	"crypt/shroud_chapel": [5, 8], "crypt/chantry": [5, 5], "crypt/heart_stair": [3, 8], "crypt/heart": [7, 7],
	"ruin/ivy_gallery": [3, 8], "ruin/root_hall": [7, 7], "ruin/tower_drum": [6, 6], "ruin/sunken_court": [8, 8],
	"ruin/trapdoor_cellar": [5, 6], "ruin/hunters_lodge": [5, 5], "ruin/heart_stair": [3, 8], "ruin/heart": [7, 7],
}
const LOOK := {"crypt": "crypt", "ruin": "wildwood"}

var out := ""
var level: NodeLevel


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	var wanted: Array = args.slice(1) if args.size() > 1 else VIEWS.keys()
	if wanted == ["regions"]:
		wanted = REGION_TILES.keys()
	for tile_name: String in wanted:
		var placed: Stitcher.Placed = null
		for s in 60:
			placed = await _find(200 + s, tile_name)
			if placed:
				break
			level.queue_free()
			await get_tree().process_frame
		if placed == null:
			print("no level has ", tile_name)
			continue
		var hero := level.player.fighter
		var cam := level.player.camera
		for pack in level.packs:
			for foe in pack.members:
				foe.pacified = true
		var lamp := OmniLight3D.new()
		lamp.light_energy = 0.0
		lamp.omni_range = 14.0
		level.add_child(lamp)
		var views: Array = VIEWS.get(tile_name, _region_views(tile_name))
		for i in views.size():
			var view: Array = views[i]
			var look: Vector3 = placed.at.basis * (view[1] as Vector3).normalized()
			hero.global_position = placed.at * (view[0] as Vector3) + Vector3.UP * 0.1
			hero.velocity = Vector3.ZERO
			hero.rotation.y = atan2(look.x, look.z)
			cam.yaw = atan2(-look.x, -look.z)
			cam.pitch = -0.2
			lamp.global_position = hero.global_position + Vector3.UP * 3.0
			lamp.light_energy = 0.0
			await wait(0.8)
			await shot("%s_%d" % [tile_name.replace("/", "_"), i + 1])
			lamp.light_energy = 2.5
			await wait(0.2)
			await shot("%s_%d_lamp" % [tile_name.replace("/", "_"), i + 1])
		level.queue_free()
		await get_tree().process_frame
	get_tree().quit()


func _region_views(tile_name: String) -> Array:
	var half: Array = REGION_TILES.get(tile_name, [4, 4])
	var hx := float(half[0])
	var hz := float(half[1])
	return [[Vector3(0, 0, hz - 1.2), Vector3(0, 0, -1)], [Vector3(hx - 1.2, 0, -hz + 1.2), Vector3(-hx, 0, hz).normalized()]]


## A level built from this seed, and the tile in it, if it has one.
func _find(map_seed: int, tile_name: String) -> Stitcher.Placed:
	Run.start("warrior", map_seed)
	if REGION_TILES.has(tile_name):
		var folder := tile_name.get_slice("/", 0)
		var look: String = LOOK[folder]
		if tile_name.ends_with("heart") or tile_name.ends_with("heart_stair"):
			Run.start_party(HeroKits.companions(), map_seed, "barrow")
			Run.board_job = {"region": look, "die": 6, "seed": map_seed, "tension": 45.0}
			level = NodeLevel.open(DungeonMap.job(map_seed, 6, look).nodes[-1])
		else:
			level = NodeLevel.new()
			level.setup({"id": 1, "name": "Shots", "kind": "camp" if tile_name.ends_with("chantry") or tile_name.ends_with("lodge") else "den",
				"seed": map_seed, "chain": 6, "threat": 2, "race": Board.RACE[look], "shrine": false, "mine": false, "look": look})
		add_child(level)
		while not level.ready_to_play:
			await get_tree().physics_frame
		for p in level.tiles:
			if p.path.ends_with(tile_name + ".tscn"):
				return p
		return null
	var mine := ResourceLoader.exists(MINE + tile_name + ".tscn")
	if tile_name in BREACH:
		Run.start_party(HeroKits.companions(), map_seed, "workings")
		level = NodeLevel.open(Run.map.nodes[-1])
	else:
		level = NodeLevel.new()
		level.setup({"id": 1, "name": "Shots", "kind": "camp" if tile_name == "miners_camp" else "den", "seed": map_seed, "chain": 6, "threat": 2,
			"race": "workings" if mine else "goblin", "shrine": false, "mine": mine})
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	for p in level.tiles:
		if p.path.get_file() == tile_name + ".tscn":
			return p
	return null


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
