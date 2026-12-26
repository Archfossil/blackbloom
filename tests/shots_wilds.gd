extends Node
## Screenshots of a Journey card's stitched country in a real window: from above, behind the party at
## the start, the wagon on the road, the card's place, and a piece of side ground. A Forest card and a
## Field one, by day. Then Lost areas, by day and by night: their ways out, a reading, and the chart.
##   godot --path . res://tests/shots_wilds.tscn -- <existing folder> [lost]   (lost: only the Lost areas)
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	var only_lost := OS.get_cmdline_user_args().has("lost")
	for job: Array in [] if only_lost else [["fernhollow", "deadfall"], ["barrow", "waystone"], ["fernhollow", "wolf_pack"]]:
		main = load("res://scenes/main.tscn").instantiate()
		add_child(main)
		await wait(0.5)
		main.take_contract(job[0])
		main.begin_with(HeroKits.companions()[1], 7, false)
		await wait(0.3)
		Run.journey.now = Journey.Hour.DAY
		Run.journey.time = Journey.Hour.DAY
		main.resume()
		Run.journey.deck.push_front(job[1])
		main._enter_road(Run.journey.draw())
		while main._level == null or not main._level.ready_to_play:
			await get_tree().process_frame
		var level: JourneyLevel = main._level
		for hero in level.squad.members():
			hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
		await wait(1.0)
		await _views(level, job[1])
		if job[1] == "deadfall":
			await _charts(level)
		main.queue_free()
		await wait(0.3)
	for job: Array in [["fernhollow", Journey.Hour.DAY], ["barrow", Journey.Hour.NIGHT]]:
		main = load("res://scenes/main.tscn").instantiate()
		add_child(main)
		await wait(0.5)
		main.take_contract(job[0])
		main.begin_with(HeroKits.companions()[1], 7, false)
		await wait(0.3)
		main.resume()
		Run.journey.time = job[1]
		Run.journey.behind.append(Run.journey.deck.pop_front())
		main._get_lost(["Shots."] as Array[String])
		await wait(0.3)
		main._ui.get_child(-1).buttons[0][1].call()
		while main._level == null or not main._level.ready_to_play:
			await get_tree().process_frame
		var level := main._level as LostLevel
		for hero in level.squad.members():
			hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
		await wait(1.0)
		await _lost_views(level, "lost_%s" % ["day", "twilight", "night"][job[1]])
		main.queue_free()
		await wait(0.3)
	get_tree().quit()


func _lost_views(level: LostLevel, id: String) -> void:
	var all := AABB(level.tiles[0].box.position, Vector3.ZERO)
	for placed in level.tiles:
		all = all.merge(placed.box)
	var above := Camera3D.new()
	level.add_child(above)
	above.projection = Camera3D.PROJECTION_ORTHOGONAL
	above.size = maxf(all.size.x, all.size.z) + 6.0
	above.far = 400.0
	above.global_position = all.get_center() + Vector3.UP * 120.0
	above.rotation = Vector3(-PI / 2, 0, 0)
	above.current = true
	await wait(0.6)
	await shot("%s_1_above" % id)
	above.current = false
	above.queue_free()
	for c in level.player.camera.find_children("*", "Camera3D", true, false):
		(c as Camera3D).current = true
	var hero := level.player.fighter
	var cam := level.player.camera
	var middle := level.tiles[0].at.origin
	var far: Vector3 = level.ways[0].sign_node.global_position
	await _look(hero, cam, middle, far)
	cam.pitch = -0.05
	await wait(0.4)
	await shot("%s_2_start" % id)
	for i in level.ways.size():
		var sign: Node3D = level.ways[i].sign_node
		var host: Vector3 = level.tiles[level.ways[i].tile].at.origin
		await _look(hero, cam, host + (host - sign.global_position).normalized() * 2.0, sign.global_position)
		cam.pitch = -0.08
		await wait(0.4)
		await shot("%s_3_way_%s" % [id, level.ways[i].sign])
	main._read_way(0, 0)
	await wait(0.3)
	main.resume()
	var mark: Vector3 = level.ways[0].mark.global_position
	await _look(hero, cam, mark + (level.tiles[level.ways[0].tile].at.origin - mark).normalized() * 6.0, mark)
	await shot("%s_4_read" % id)
	main._on_way(0, hero)
	await wait(0.4)
	await shot("%s_5_way_menu" % id)
	main.resume()
	for i in level.finds.size():
		var lure: Node3D = level.finds[i].lure
		await _look(hero, cam, lure.global_position + (middle - lure.global_position).normalized() * 7.0, lure.global_position)
		await shot("%s_6_find_%s" % [id, level.finds[i].kind])
	main.show_road_chart(main.resume)
	await wait(0.4)
	await shot("%s_7_chart" % id)
	main.resume()


func _views(level: JourneyLevel, id: String) -> void:
	var all := AABB(level.tiles[0].box.position, Vector3.ZERO)
	for placed in level.tiles:
		all = all.merge(placed.box)
	var above := Camera3D.new()
	level.add_child(above)
	above.projection = Camera3D.PROJECTION_ORTHOGONAL
	above.size = maxf(all.size.x, all.size.z) + 6.0
	above.far = 400.0
	above.global_position = all.get_center() + Vector3.UP * 120.0
	above.rotation = Vector3(-PI / 2, 0, 0)
	above.current = true
	await wait(0.6)
	await shot("%s_1_above" % id)
	above.current = false
	above.queue_free()
	for c in level.player.camera.find_children("*", "Camera3D", true, false):
		(c as Camera3D).current = true
	var hero := level.player.fighter
	var cam := level.player.camera
	await _look(hero, cam, hero.global_position, level.wagon.global_position)
	await shot("%s_2_start" % id)
	level.wagon.set_along(minf(level.wagon.hold_at, 40.0))
	var w := level.wagon.global_position
	await _look(hero, cam, w + level.wagon.global_basis.z * 7.0 + level.wagon.global_basis.x * 2.0, w)
	await shot("%s_3_wagon" % id)
	await _look(hero, cam, w + level.wagon.global_basis.z * 18.0, w)
	await shot("%s_3b_ring" % id)
	var place := level.event_tile()
	var entry := Stitcher.door(place, place.entry)
	await _look(hero, cam, entry * Vector3(1.5, 0, 3.0), place.at.origin)
	await shot("%s_4_place" % id)
	for placed in level.tiles:
		if placed.branch:
			var door := Stitcher.door(placed, placed.entry)
			await _look(hero, cam, door * Vector3(0, 0, -1.5), placed.at.origin)
			await shot("%s_5_side" % id)
			break
	for i in level.finds.size():
		var lure: Node3D = level.finds[i].lure
		var host := level.tiles[level.finds[i].tile]
		var door := Stitcher.door(host, host.entry)
		await _look(hero, cam, door * Vector3(0, 0, -6.0), lure.global_position)
		cam.pitch = -0.05
		await wait(0.4)
		await shot("%s_6_lure_%s" % [id, level.finds[i].kind])
		await _look(hero, cam, lure.global_position + (door.origin - lure.global_position).normalized() * 6.0, lure.global_position)
		await shot("%s_7_find_%s" % [id, level.finds[i].kind])
	level.climb_aboard(hero)
	for k in range(1, level.heroes.size()):
		level.climb_aboard(level.heroes[k])
	await wait(0.5)
	cam.yaw = level.wagon.global_basis.get_euler().y + 0.6
	await wait(0.6)
	await shot("%s_8_aboard" % id)
	for k in level.heroes.size():
		level.climb_down(level.heroes[k])
	main._caravan_orders(level.player)
	await wait(0.4)
	await shot("%s_9_orders" % id)
	main.resume()


func _charts(level: JourneyLevel) -> void:
	Run.journey.done.append("crossed")
	level.wagon.set_along(level.wagon.length() * 0.4)
	main.show_road_chart(main.resume)
	await wait(0.4)
	await shot("chart_1_underway")
	main.resume()
	Run.journey.side_offer.clear()
	main._end_of_card()
	await wait(0.4)
	await shot("chart_2_end_of_card")
	main._camp_here()
	await wait(1.0)
	var hero := level.player.fighter
	var fire: Vector3 = level.marks.fire.global_position
	await _look(hero, level.player.camera, fire + Vector3(4, 0, 4), fire)
	await shot("chart_3_camp_here")
	Run.journey.done.append("camped")
	level.travel_on()
	await wait(0.6)
	await shot("chart_4_morning")


func _look(hero: Fighter, cam: Node, from: Vector3, at: Vector3) -> void:
	hero.global_position = from + Vector3.UP * 0.1
	hero.velocity = Vector3.ZERO
	var look := (at - from) * Vector3(1, 0, 1)
	hero.rotation.y = atan2(look.x, look.z)
	cam.yaw = atan2(-look.x, -look.z)
	cam.pitch = -0.25
	await wait(0.8)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
