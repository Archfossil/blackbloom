extends Node
## The playtest-ready screens: title, How to play, Online, a failed join and a new household.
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
	get_tree().quit()

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
