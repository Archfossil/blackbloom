extends Node
## The playtest-ready screens: title, How to play, Online, a failed join and a new household; then on the
## road, the wagon's prompt, a failed check's Luck and Omen questions, and their pause-menu setting.
##   godot --audio-driver Dummy --path . res://tests/shots_ready.tscn -- <output folder>
var out := ""
var main: Node

func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	await shot("1_title")
	main._clear()
	main._ui.add_child(MenuScreen.create("How to play", main.HOW_TO_PLAY, [["Back", main.show_title]], main.show_title))
	await wait(0.3)
	await shot("2_how_to_play")
	main.show_online()
	await wait(0.3)
	await shot("3_online")
	main._net_left(Net.unreachable())
	await wait(0.3)
	await shot("4_unreachable")
	Household.save({})
	main.choose_hero()
	await wait(0.3)
	await shot("5_choose_hero")
	main._new_household()
	await wait(0.3)
	await shot("6_new_household")
	main.queue_free()
	await wait(0.3)
	await _road()
	get_tree().quit()


func _road() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	Run.journey.now = Journey.Hour.DAY
	Run.journey.time = Journey.Hour.DAY
	main.resume()
	Run.journey.deck.push_front("deadfall")
	main._enter_road(Run.journey.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.0)
	var me := level.player.fighter
	var w := level.wagon.global_position
	var from := w + level.wagon.global_basis.x * 3.0
	me.global_position = from + Vector3.UP * 0.1
	var look := (w - from) * Vector3(1, 0, 1)
	me.rotation.y = atan2(look.x, look.z)
	level.player.camera.yaw = atan2(-look.x, -look.z) + 0.5
	level.player.camera.pitch = -0.25
	await wait(1.0)
	print("prompt: ", level.player.prompt)
	await shot("7_wagon_prompt")
	# A failed check, asked as in the real game
	Journey.chooser = main._choose_dice
	Run.party[0]["luck"] = 5
	Run.journey.rng.seed = 11
	Run.journey.hero_test(0, "STR (Athletics)", 24)
	await wait(2.0)
	await shot("8_tray")
	_close_tray()
	await wait(0.4)
	await shot("9_luck_question")
	_press("Keep the roll")
	await wait(2.0)
	_close_tray()
	await wait(0.4)
	await shot("10_omen_question")
	_press("Take the failure")
	await wait(0.4)
	Journey.chooser = Callable()
	main.pause()
	await wait(0.3)
	await shot("11_pause")
	main._choose_omen(0)
	await wait(0.3)
	await shot("12_luck_and_omen")
	main.resume()


func _close_tray() -> void:
	for t in main._ui.get_children():
		if t is DiceTray:
			t.closed.emit()
			t.queue_free()


func _press(text: String) -> void:
	for b in main._ui.find_children("*", "Button", true, false):
		if (b as Button).text == text and b.is_visible_in_tree():
			(b as Button).pressed.emit()
			return
	print("no button: ", text)

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
