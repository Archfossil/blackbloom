extends Node
## Screenshots of light, dread, bandits, falling, carrying and being finished off, in a real window.
##   godot --path . res://tests/shots_fallen.tscn -- <existing folder> [late]
## late: only from the first fall on. Point APPDATA somewhere else first, or it uses the real save.
## Heavy on the PC: ask first.

var out := ""
var main: Node
var level: NodeLevel
var cam: CameraRig


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.create_character()
	await wait(0.4)
	await shot("01_creator")
	main.begin_with(HeroKits.companions()[1], 4, false)
	Run.party[0].dread = 2.0
	Run.party[1].exhaustion = 3.0
	await wait(0.3)
	await shot("02_chart")
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	cam = level.player.camera
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
			foe.retire()
	var me := level.player.fighter
	var room := level.tiles[1]
	for placed in level.tiles:
		if placed.box.size.x * placed.box.size.z > room.box.size.x * room.box.size.z:
			room = placed
	var spot := level._ground(room.box.get_center())
	for torch: Torch in get_tree().get_nodes_in_group("torches"):
		if torch.lit:
			torch.use(me)
	var others := level.squad.members()
	for hero in others:
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	me.global_position = spot + Vector3(0, 0, 1.5)
	for i in others.size():
		others[i].global_position = spot + Vector3(-1.6 + 1.6 * i, 0, -1.4)
		others[i].rotation.y = PI
	face(spot + Vector3(0, 0, -2))
	for hero in level.heroes:
		hero.dread_meter = 0.6
	if not "late" in OS.get_cmdline_user_args():
		await _lights(others)
	Run.light = Run.Light.TORCH
	Run.bearer = 0

	# Bandits, waiting to hear what you have to say.
	level._make_pack("bandit", ["bandit_captain", "bandit"] as Array[String], [spot + Vector3(0, 0, -3.5)])
	var gang := level.packs[-1]
	for hero in others:
		hero.global_position = spot + Vector3(3.0, 0, 2.5 + others.find(hero))
	for foe in gang.members:
		foe.brain.process_mode = Node.PROCESS_MODE_DISABLED
		foe.rotation.y = PI
	await wait(1.0)
	await shot("08_bandits")

	# Down, then stabilized, then carried.
	var friend: Fighter = others[0]
	friend.global_position = spot + Vector3(0.6, 0, -0.4)
	friend.take_damage(99999.0)
	await wait(1.0)
	friend.intent.move = Vector3.LEFT
	await shot("09_fallen")
	me.global_position = friend.global_position + Vector3(-0.4, 0, 1.2)
	Input.action_press("interact")
	await wait(1.2)
	await shot("10_stabilize")
	await wait(2.0)
	Input.action_release("interact")
	gang.parley_spent = true  # or the button would talk to them instead
	await wait(0.2)
	await tap("interact")
	face(spot + Vector3(-3, 0, -2))
	await wait(0.8)
	await shot("11_carrying")
	Input.action_press("move_left")
	await wait(0.5)
	await shot("12_carrying_walk")
	Input.action_release("move_left")

	# The door, with someone still inside.
	friend.stable = true
	me.put_down()
	friend.global_position = spot
	gang.turn_hostile(me)
	me.global_position = level.entrance_point()
	face(level.entrance_point() - (level._ground(level.tiles[0].box.get_center()) - level.entrance_point()))
	await wait(1.0)
	await shot("13_door")
	level.go_out(me, false)
	await wait(1.0)
	await shot("14_taken_over")

	# Everyone down.
	for hero in others.slice(1):
		hero.escaped = true
		hero.retire()
	level.player.take(friend)
	gang.members[0].global_position = spot + Vector3(-1.2, 0, -2.6)
	gang.members[1].global_position = spot + Vector3(1.4, 0, -3.4)
	face(spot + Vector3(0, 0, -3))
	for foe in gang.members:
		foe.brain.process_mode = Node.PROCESS_MODE_INHERIT
	await wait(1.4)
	await shot("15_they_come")
	for i in 300:
		if gang.members.any(func(f: Fighter) -> bool: return f.state == Fighter.State.WINDUP):
			break
		await get_tree().physics_frame
	await wait(0.4)
	await shot("16_the_blow")
	get_tree().quit()


func _lights(others: Array[Fighter]) -> void:
	await wait(1.2)
	await shot("03_lanterns")
	level.player.crouching = true
	await wait(1.0)
	await shot("04_hooded")
	level.player.crouching = false
	Run.switch_light(0)
	await wait(1.2)
	await shot("05_torch")
	for i in others.size():
		Run.bearer = level.heroes.find(others[i])
		await wait(0.8)
		await shot("06_bearer_%s" % others[i].id)
	Run.light = Run.Light.DARK
	await wait(1.0)
	await shot("07_dark")


func face(point: Vector3) -> void:
	var me := level.player.fighter
	var to := point - me.global_position
	cam.yaw = atan2(-to.x, -to.z)
	me.rotation.y = cam.yaw


func tap(action: String) -> void:
	Input.action_press(action)
	await wait(0.08)
	Input.action_release(action)
	await wait(0.08)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
