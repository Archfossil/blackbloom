extends Node
## Screenshots of the River Road in a real window: the wagon screen, each card, each landmark
## area by its time of day, the camp at night with rats, and arriving at the barrow.
##   godot --path . res://tests/shots_road.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	await shot("01_wagon")
	main._next_leg()
	await wait(0.3)
	await shot("02_between_legs")
	var n := 3
	for id: String in ["waystone", "fellow_travellers"]:
		main._show_card(Run.journey.draw())
		await wait(0.3)
		await shot("%02d_card_%s" % [n, id])
		n += 1
		await walk(id)
		await shot("%02d_area_%s" % [n, id])
		n += 1
		main._on_landmark("read" if id == "waystone" else "talk", null)
		await wait(0.3)
		await shot("%02d_choice_%s" % [n, id])
		n += 1
		main.resume()
	main._enter_road("camp")
	await ready_level()
	await shot("%02d_camp_night" % n)
	n += 1
	main._camp()
	await wait(0.3)
	await shot("%02d_camp_work" % n)
	n += 1
	main.resume()
	main._level.raid(true)
	await wait(1.5)
	await shot("%02d_rats" % n)
	n += 1
	main._show_card(Run.journey.draw())
	await wait(0.3)
	await shot("%02d_card_ruts" % n)
	n += 1
	await walk("rutted_road")
	main._ruts()
	await wait(0.3)
	await shot("%02d_ruts_choice" % n)
	n += 1
	main.resume()
	await shot("%02d_area_ruts" % n)
	get_tree().quit()


func walk(_id: String) -> void:
	main._enter_road(Run.journey.current())
	await ready_level()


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
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
