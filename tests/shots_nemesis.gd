extends Node
## Screenshots of the five Nemeses in a real window: each up close, then the moves you can see coming.
##   godot --path . res://tests/shots_nemesis.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var level: NodeLevel
var cam: CameraRig


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.begin("warrior", 4)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	cam = level.player.camera
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
			foe.retire()
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	for hero in level.heroes:
		hero.max_hp = 99999.0
		hero.hp = 99999.0
	Run.switch_light(0)
	Run.coins = 1000
	for shape: String in Nemeses.ORDER:
		Run.nemesis = {}
		Tension.reset(60.0)
		Run.call_nemesis(shape, 4, 0)
		var beast := level.wake_nemesis()
		for member in beast.brain.pack.members:
			member.brain.process_mode = Node.PROCESS_MODE_DISABLED
		await close_up(beast, 3.4)
		await shot("%s" % shape)
		match shape:
			"warden":
				beast.monster_cast("quake", level.player.fighter)
				await wait(0.5)
				await shot("warden_quake_windup")
				level.rubble_at(beast.global_position + Vector3(1.5, 0, 0))
				await wait(0.3)
				await shot("warden_rubble")
			"saint":
				MonsterMoves.fire(beast, "penance", level.player.fighter)
				await wait(0.3)
				await shot("saint_penance")
			"eater":
				await wait(0.5)
				await shot("eater_dimmed_light")
		for member in beast.brain.pack.members:
			member.retire()
		MonsterMoves.release(level.player.fighter)
	main.get_tree().quit()


func close_up(foe: Fighter, gap: float) -> void:
	var me := level.player.fighter
	foe.global_position = level._ground(me.global_position + me.global_basis.z * -gap) + Vector3.UP * 0.05
	await wait(0.2)
	var away := me.global_position - foe.global_position
	away.y = 0.0
	away = away.normalized()
	var side := away.cross(Vector3.UP)
	face(foe.global_position + side * 1.0)
	foe.rotation.y = atan2(away.x, away.z)
	var others := level.squad.members()
	for i in others.size():
		others[i].global_position = level._ground(me.global_position - side * (2.0 + i)) + Vector3.UP * 0.05
	await wait(0.8)


func face(point: Vector3) -> void:
	var me := level.player.fighter
	var to := point - me.global_position
	cam.yaw = atan2(-to.x, -to.z)
	me.rotation.y = cam.yaw


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
