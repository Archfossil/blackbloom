extends "res://tests/shots.gd"
## Close-ups: both doors, the ranged heroes and a trap prompt.
##   godot --path . res://tests/shots_new.tscn -- <existing folder>

func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.choose_hero()
	await wait(0.4)
	await shot("a_heroes")
	main.begin("mage", 4, "ranger")
	Run.approach = Run.Approach.CASE
	main.travel_to(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: NodeLevel = main._level
	var me := level.player.fighter
	for pack in level.packs:
		for foe in pack.members:
			foe.process_mode = Node.PROCESS_MODE_DISABLED
	for hero in level.heroes:
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	var doors := {}
	for thing in get_tree().get_nodes_in_group("interactables"):
		if thing is DungeonDoor:
			doors[thing.kind] = thing
	for kind: int in [DungeonDoor.Kind.ENTRANCE, DungeonDoor.Kind.EXIT]:
		var door: DungeonDoor = doors[kind]
		_stand(level, me, door.global_transform * Vector3(-0.5, 0, 2.2), door.global_position)
		await wait(1.2)
		await shot("b_door_%d" % kind)
	var spotted: Trap = level._traps[0] if not level._traps.is_empty() else null
	if spotted:
		spotted.spot()
		_stand(level, me, spotted.global_transform * Vector3(0.3, 0, 2.0), spotted.global_position)
		await wait(1.0)
		await shot("c_trap")
	for i in 2:
		me = level.heroes[i]
		level.player.take(me)
		var foe := level.packs[0].leader()
		foe.process_mode = Node.PROCESS_MODE_DISABLED
		for turn in 16:
			var spot := foe.global_position + Vector3.FORWARD.rotated(Vector3.UP, TAU * turn / 16.0) * 5.5
			if foe.can_see(spot + Vector3.UP) and level._ground(spot).distance_to(spot) < 0.3:
				_stand(level, me, spot, foe.global_position)
				break
		me.ranged_mode = true
		Input.action_press("lock_on")
		await wait(0.8)
		me.intent.guard = Dir.LEFT
		me.intent.heavy = true
		while me.state != Fighter.State.WINDUP:
			await get_tree().physics_frame
		while me.time_to_impact() > 0.15:
			await get_tree().physics_frame
		await shot("d_%s_draw" % me.id)
		while me.state == Fighter.State.WINDUP:
			await get_tree().physics_frame
		await get_tree().physics_frame
		await shot("d_%s_loose" % me.id)
		Input.action_release("lock_on")
		await wait(0.5)
	get_tree().quit()


func _stand(level: NodeLevel, me: Fighter, at: Vector3, look: Vector3) -> void:
	me.global_position = Vector3(at.x, 0.05, at.z)
	var to := look - me.global_position
	me.rotation.y = atan2(-to.x, -to.z)
	level.player.camera.yaw = me.rotation.y
	level.player.camera.pitch = -0.05
