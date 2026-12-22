extends Node
## Screenshots of sharing a screen: who's playing, a guest choosing their hero, then the cellar
## split two ways and four ways, locked on in two panes at once, and a player watching once their
## hero is gone. No controllers are needed: the seats just sit idle.
##   godot --path . res://tests/shots_coop.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var n := 1


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.show_players()
	await wait(0.2)
	var screen: PlayersScreen = main._ui.get_child(0)
	screen.devices.assign([Seat.KEYBOARD, 0, 1])
	await wait(0.2)
	await shot("players")
	Controls.set_seats([Seat.KEYBOARD, 0])
	main.show_title()
	await wait(0.2)
	await shot("title")
	main.take_contract("fernhollow")
	main._chosen.append(HeroKits.companions()[1])
	main._choose_for()
	await wait(0.3)
	await shot("guest_chooses")

	for seats: Array[int] in [[Seat.KEYBOARD, 0] as Array[int], [Seat.KEYBOARD, 0, 1, 2] as Array[int]]:
		Controls.set_seats(seats)
		main._chosen.clear()
		for i in seats.size():
			main._chosen.append(HeroKits.companions()[i])
		main.begin_with(main._chosen[0], 7, false)
		Run.journey = null
		main.enter_node(1)
		await ready_level()
		var level: CellarLevel = main._level
		await shot("yard_%d" % seats.size())
		await put(level, CellarLevel.Room.CELLAR, "Bins", 6.0)
		await shot("cellar_%d" % seats.size())
		for p in level.players.slice(0, 2):
			p._lock_toggled = true
		await wait(1.5)
		await shot("locked_%d" % seats.size())
	var level: CellarLevel = main._level
	level.players[3].fighter._die()
	await wait(1.0)
	await shot("watching")
	get_tree().quit()


## Everyone a few steps back from a spot, each camera facing it.
func put(level: FixedLevel, room: int, spot: String, back: float) -> void:
	var at: Transform3D = level._spot(room, spot)
	for i in level.heroes.size():
		var hero: Fighter = level.heroes[i]
		hero.global_position = level._ground(at * Vector3((i - 1.5) * 1.2, 0, back)) + Vector3.UP * 0.05
	for p in level.players:
		var to := at.origin - p.fighter.global_position
		p.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


func ready_level() -> void:
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	for hero in main._level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.2)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, n, id])
	print("shot ", id)
	n += 1
