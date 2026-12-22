extends Node
## Screenshots of Fernhollow in a real window: Thornwick's square and Workshops, the reeve's offer,
## every Wolfswood card (the wolves' choice and a fight with them, the webs and their spiders), a side
## path, the forest camp, then the cellar room by room: the snare, the rats and their food, the
## hidden door before and after, Wenna in front of the chest, and the heart cut.
##   godot --path . res://tests/shots_fernhollow.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var n := 1


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	await shot("thornwick")
	for place: String in ["Inn", "Workshops", "Tavern", "Wagon"]:
		await stand_at(place)
		await shot("at_%s" % place.to_lower())
	main._on_town_place("workshops", null)
	await wait(0.3)
	await shot("workshops")
	main.resume()
	main._steward()
	await wait(0.3)
	await shot("reeve")
	main.resume()
	main._take_job()
	main.resume()
	main._set_out()
	await wait(0.4)
	await shot("wagon_posts")

	for card: String in ["crossroads_shrine", "deadfall", "woodcutters_camp", "wolf_pack", "webbed_hollow", "tangled_trails", "the_grove"]:
		await road(card)
		await shot("road_%s" % card)
		match card:
			"wolf_pack":
				main._wolves()
				await wait(0.3)
				await shot("wolves_choice")
				main.resume()
				main._fight_threat(false)
				await wait(2.5)
				await shot("wolves_fight")
			"webbed_hollow":
				main._fight_threat(false)
				await wait(2.5)
				await shot("spiders")
			"deadfall":
				main._deadfall()
				await wait(0.3)
				await shot("deadfall_choice")
				main.resume()
	main.resume()
	Run.journey.side_offer.clear()
	main._side_path()
	await wait(0.3)
	await shot("side_path")
	main._enter_road("camp")
	await ready_level()
	Run.journey.now = Journey.Hour.NIGHT
	await shot("forest_camp")

	Run.journey = null
	main.enter_node(1)
	await ready_level()
	var level: CellarLevel = main._level
	await shot("yard")
	for spot: Array in [[CellarLevel.Room.STAIR, "Snare"], [CellarLevel.Room.CELLAR, "Bins"], [CellarLevel.Room.BUNKROOM, "Locker"],
			[CellarLevel.Room.ROOTS, "Hidden"]]:
		await put(level, spot[0], spot[1], 4.0)
		await shot("room_%s" % CellarLevel.TITLE[spot[0]].to_lower().replace(" ", "_").replace("'", ""))
	level.door.reveal(level.player.fighter)
	await wait(0.3)
	await shot("door_found")
	level.door.use(level.player.fighter)
	await wait(0.3)
	await shot("door_open")
	await put(level, CellarLevel.Room.VAULT, "Heart", 5.0)
	await shot("wenna")
	level._heart.use(level.player.fighter)
	await wait(1.5)
	await shot("heart_cut")
	get_tree().quit()


## A road card on top of the deck, drawn and walked into.
func road(card: String) -> void:
	main.resume()
	Run.journey.deck.push_front(card)
	main._enter_road(Run.journey.draw())
	await ready_level()


func put(level: FixedLevel, room: int, spot: String, back: float) -> void:
	var at: Transform3D = level._spot(room, spot)
	var hero: Fighter = level.player.fighter
	hero.global_position = level._ground(at * Vector3(0, 0, back)) + Vector3.UP * 0.05
	var to := at.origin - hero.global_position
	level.player.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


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
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, n, id])
	print("shot ", id)
	n += 1
