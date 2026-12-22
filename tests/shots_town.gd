extends Node
## Screenshots of Harrow's Ford in a real window: the square on arrival, each place from in front,
## the steward's offer, the outfitter, the tavern, a Faction hall, the healer with a dead hero,
## a pack with no lantern yet, and the road out.
##   godot --path . res://tests/shots_town.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	await shot("01_arrival")
	main.open_case()
	await wait(0.4)
	await shot("02_pack_no_lantern")
	main._case.close()
	await wait(0.3)
	var n := 3
	for place: String in ["Inn", "Outfitter", "Healer", "Market", "Hearthroot", "Saltway", "Tavern", "Wagon"]:
		await stand_at(place)
		await shot("%02d_at_%s" % [n, place.to_lower()])
		n += 1
	main._steward()
	await wait(0.3)
	await shot("%02d_steward" % n)
	n += 1
	main.resume()
	main._haggle(0)
	await wait(0.3)
	await shot("%02d_haggled" % n)
	n += 1
	main.resume()
	main._take_job()
	main.resume()
	main._buy("lantern")
	main.resume()
	main._buy("oil")
	await wait(0.3)
	await shot("%02d_outfitter" % n)
	n += 1
	main.resume()
	Run.coins += 5
	main._tavern()
	await wait(0.2)
	main._pause_menu.buttons[0][1].call()
	await wait(0.3)
	await shot("%02d_tavern" % n)
	n += 1
	main.resume()
	Run.wagon.append(Items.treasure(["a seed pouch", "Flora", "Good"]))
	Run.wagon.append(Items.treasure(["a saint's finger", "Vestiges", "Good"]))
	main._trade("hearthroot_granges")
	await wait(0.3)
	await shot("%02d_hall" % n)
	n += 1
	main.resume()
	Run.party[2].alive = false
	Run.party[2].deaths = 2
	Run.party[3].alive = false
	Run.party[3].lost = true
	main._healer()
	await wait(0.3)
	await shot("%02d_healer" % n)
	n += 1
	main.resume()
	main._leave_town()
	await wait(0.3)
	await shot("%02d_set_out" % n)
	get_tree().quit()


## The lead a few steps in front of a place, facing it.
func stand_at(place: String) -> void:
	var level: TownLevel = main._level
	var spot: Transform3D = level.tiles[0].node.spot(place)
	var hero: Fighter = level.player.fighter
	var back := -spot.basis.z.normalized()  # the spots face the door
	if place == "Wagon":
		back = Vector3(0, 0, 1)
	hero.global_position = spot.origin + back * 4.5 + Vector3.UP * 0.05
	var to := spot.origin - hero.global_position
	level.player.camera.yaw = atan2(-to.x, -to.z)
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
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
