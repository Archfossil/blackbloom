extends Node
## Screenshots of character creation, shrines, the duel rings and party orders, in a real window.
##   godot --path . res://tests/shots_party.tscn -- <existing folder>
## Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.show_controls()
	await wait(0.3)
	await shot("01_controls")
	main.choose_hero()
	await wait(0.3)
	await shot("02_heroes")
	main.create_character()
	await wait(0.4)
	await shot("03_creator")
	main.begin_with(HeroKits.companions()[1], 4, false)
	Run.accept_boon("red_edge")
	Run.accept_boon("gilded_road")
	await wait(0.4)
	await shot("04_chart")
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: NodeLevel = main._level
	var me := level.player.fighter
	var cam := level.player.camera
	for pack in level.packs:
		for foe in pack.members:
			foe.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(0.8)
	await shot("05_arrival")
	var shrine: Shrine = level._props.filter(func(p: Interactable) -> bool: return p is Shrine)[0]
	me.global_position = level._ground(shrine.global_position + shrine.global_basis.z * 2.0)
	var to := shrine.global_position - me.global_position
	cam.yaw = atan2(-to.x, -to.z)
	me.rotation.y = cam.yaw
	await wait(0.8)
	await shot("06_shrine")
	level.visit_shrine(shrine, me)
	await wait(0.4)
	await shot("07_shrine_menu")
	main._leave_shrine()

	# A duel in the biggest room, with a second foe on the flank.
	var room := level.tiles[1]
	for placed in level.tiles:
		if placed.box.size.x * placed.box.size.z > room.box.size.x * room.box.size.z:
			room = placed
	var spot := level._ground(room.box.get_center())
	level._make_pack("goblin", ["hobgoblin", "goblin_boss"] as Array[String], [spot])
	var foe := level.packs[-1].members[0]
	var other := level.packs[-1].members[1]
	for f: Fighter in [foe, other]:
		f.brain.process_mode = Node.PROCESS_MODE_DISABLED
	level.packs[-1].turn_hostile(me)
	me.global_position = spot + Vector3(0, 0, 1.6)
	foe.global_position = spot + Vector3(0, 0, -0.6)
	other.global_position = spot + Vector3(-1.9, 0, 1.9)
	me.max_hp = 9999.0
	me.hp = 9999.0
	for f: Fighter in [foe, other]:
		f.max_hp = 9999.0
		f.hp = 9999.0
	for hero in level.squad.members():
		hero.brain.obey(Squad.Order.HOLD, true)
	foe.target = me
	other.target = me
	Input.action_press("lock_on")
	await wait(1.2)
	me.target = foe
	me.guard = Dir.LEFT
	await wait(0.8)
	await shot("08_locked")
	foe.guard = Dir.RIGHT
	foe.intent.heavy = true
	await wait(0.5)
	await shot("09_incoming")
	await wait(1.6)
	me.guard = Dir.TOP
	other.guard = Dir.TOP
	other.intent.heavy = true
	await wait(0.5)
	await shot("10_flank")
	await wait(1.6)
	# A companion between you and your foe: in reach, then with a blow on its way.
	var friend: Fighter = level.squad.members()[0]
	var stood := friend.global_position
	friend.brain.process_mode = Node.PROCESS_MODE_DISABLED
	friend.global_position = me.global_position.lerp(foe.global_position, 0.5)
	await wait(0.3)
	await shot("10b_friend_in_reach")
	friend.global_position = me.global_position.lerp(foe.global_position, 0.5)
	me.intent.heavy = true
	await wait(0.3)
	await shot("10c_friend_about_to_be_hit")
	friend.global_position = stood
	friend.brain.process_mode = Node.PROCESS_MODE_INHERIT
	await wait(1.5)
	Input.action_press("focus")
	await wait(0.3)
	await shot("11_orders")
	Input.action_press("modifier")
	await wait(0.3)
	await shot("12_who")
	await tap("ability_up")
	Input.action_release("modifier")
	await tap("ability_down")
	await wait(0.3)
	await shot("13_orders_one")
	await tap("ability_down")
	Input.action_release("focus")
	await wait(0.4)
	await shot("14_confirm")
	main.resume()

	# The same duel with a wall behind the camera.
	var narrow := level.entrance_point()
	var inward := (level._ground(level.tiles[0].box.get_center()) - narrow).normalized()
	me.global_position = narrow + inward * 0.3
	foe.global_position = narrow + inward * 2.4
	other.global_position = spot
	await wait(1.4)
	me.target = foe
	await wait(0.8)
	await shot("15_against_wall")
	Input.action_release("lock_on")
	get_tree().quit()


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
