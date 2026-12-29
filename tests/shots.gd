extends Node
## Drives the real game in a window and saves screenshots.
##   godot --path . res://tests/shots.tscn -- <output folder>
var out := ""
var main: Node

func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	await shot("1_title")
	main.begin("warrior", 4)
	await wait(0.4)
	print("chart size ", main._ui.get_child(0).size)
	await shot("2_chart")
	Run.approach = Run.Approach.CASE
	main.travel_to(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	await wait(1.5)
	await shot("3_casing")
	var level: NodeLevel = main._level
	var me := level.player.fighter
	var pack := level.packs[0]
	var foe := pack.leader()
	me.global_position = foe.global_position + foe.forward() * 3.0
	me.rotation.y = foe.rotation.y + PI
	level.player.camera.yaw = me.rotation.y
	# First contact, exactly as a player meets it: they challenge, you press interact.
	for turn in 16:
		var spot := foe.global_position + Vector3.FORWARD.rotated(Vector3.UP, TAU * turn / 16.0) * 4.5
		if foe.can_see(spot + Vector3.UP) and level._ground(spot).distance_to(spot) < 0.3:
			me.global_position = spot
			break
	var to := foe.global_position - me.global_position
	me.rotation.y = atan2(-to.x, -to.z)
	level.player.camera.yaw = me.rotation.y
	pack.notice(foe.brain, me)
	await wait(0.8)
	await shot("4_challenge")
	await pad(JOY_BUTTON_A)
	await wait(0.8)
	print("parley open: ", pack.state == Pack.State.PARLEY)
	await shot("4_parley")
	await pad(JOY_BUTTON_B)
	await wait(2.5)
	print("controls back: ", level.player.enabled)
	me.global_position = foe.global_position + foe.forward() * 3.0
	Input.action_press("lock_on")
	pack.turn_hostile(me)
	for goblin in pack.active_members():
		goblin.data.minion = false  # not dropped by any solid blow, so a hit leaves one standing for the number shot
		goblin.max_hp *= 3.0
		goblin.hp = goblin.max_hp
	var taken := 0
	# A few frames after contact, for the spray, the recoil and the camera's kick (Feel).
	var struck := [-1, 0]
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void:
		if struck[0] < 0 and result != Fighter.Result.MISS and result != Fighter.Result.DODGED:
			struck[0] = 4
	Events.hit_resolved.connect(on_hit)
	# Your number by the reticle: a hit on the one you're locked onto, still standing.
	var numbered := [-1]
	var on_damage := func(by: Node3D, victim: Node3D, _amount: float, _heavy: bool) -> void:
		if numbered[0] == -1 and by == me and victim == me.target and (victim as Fighter).hp > 0.0:
			numbered[0] = 6
	Events.damage_dealt.connect(on_damage)
	for i in 60 * 12:
		await get_tree().physics_frame
		if numbered[0] > 0:
			numbered[0] -= 1
			if numbered[0] == 0:
				numbered[0] = -2
				await shot("4_number")
		if struck[0] > 0:
			struck[0] -= 1
			if struck[0] == 0 and struck[1] < 4:
				struck[1] += 1
				await shot("4_contact%d" % struck[1])
				struck[0] = -1 if struck[1] < 4 else -2
		if i % 50 == 20:
			Input.action_press("light")
		if i % 50 == 23:
			Input.action_release("light")
		if taken < 3 and is_instance_valid(foe) and foe.state == Fighter.State.WINDUP and foe.time_to_impact() < 0.3 and i > 40 * (taken + 1):
			taken += 1
			await shot("4_fight%d" % taken)
	Events.hit_resolved.disconnect(on_hit)
	Events.damage_dealt.disconnect(on_damage)
	Input.action_release("lock_on")
	await shot("5_after_fight")
	print("fight survived, phase ", level.phase)
	level.leave()
	await wait(0.5)
	await shot("6_chart_after")
	get_tree().quit()  # no pause here: the game only pauses in a level

## A real controller event, through the real bindings.
func pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		Input.parse_input_event(e)
		await wait(0.1)

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
