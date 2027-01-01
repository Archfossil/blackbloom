extends Node
## Screenshots of a Journey card's stitched country in a real window: from above, behind the party at
## the start, the wagon on the road, the card's place, and a piece of side ground. A Forest card and a
## Field one, by day. Then Lost areas, by day and by night: their ways out, a reading, and the chart. Then
## Break Rank: the question, the scattered found under their smoke, the overrun wagon by a signal fire.
## Then a side road: the fork, the fingerpost and its choice, a footpath, and the chart with the card gone round.
## Or `cards <id> ...`: each card's place from above and up close, by day, and its foes on the field.
##   godot --path . res://tests/shots_wilds.tscn -- <existing folder> [lost | broke | sideroads | roadchart | odds | cards <id> ...]   (only those)
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	var only_lost := OS.get_cmdline_user_args().has("lost")
	var only_broke := OS.get_cmdline_user_args().has("broke")
	if only_broke:
		await _break_views()
		get_tree().quit()
		return
	var args := OS.get_cmdline_user_args()
	if args.has("cards"):
		for id: String in args.slice(args.find("cards") + 1):
			await _card_views(id)
		get_tree().quit()
		return
	if args.has("odds"):
		await _odds_views()
		get_tree().quit()
		return
	if args.has("roadchart"):
		await _road_chart_views()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("sideroads"):
		await _side_views()
		get_tree().quit()
		return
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
		if level.finds[i].get("road", false):
			continue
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
		if level.finds[i].get("road", false):
			continue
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


## One card: its place, then its foes (a threat card), lit by a lamp and by the day.
func _card_views(id: String) -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract({"Forest": "fernhollow", "Mountain": "workings"}.get(JourneyCards.DATA[id].get("biome", ""), "barrow"))
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	var night: bool = id == "thing_in_the_wolfswood"
	Run.journey.now = Journey.Hour.NIGHT if night else Journey.Hour.DAY
	Run.journey.time = Run.journey.now
	main.resume()
	Run.journey.deck.push_front(id)
	main._enter_road(Run.journey.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.0)
	var hero := level.player.fighter
	var cam := level.player.camera
	var place := level.event_tile()
	var entry := Stitcher.door(place, place.entry)
	await _look(hero, cam, entry * Vector3(1.5, 0, 3.0), place.at.origin)
	await shot("%s_1_place" % id)
	await _look(hero, cam, place.at.origin + (entry.origin - place.at.origin).normalized() * 7.0, place.at.origin)
	await shot("%s_2_close" % id)
	var foes: Array[Fighter] = []
	if level.unicorn:
		foes.assign(level.unicorn.members)
	elif level.pegasus:
		foes.assign(level.pegasus.members)
	elif id in JourneyLevel.BLOCKING:
		main._fight_threat(false)
		await wait(0.5)
		if level.threat:
			foes.assign(level.threat.members)
	var lamp := OmniLight3D.new()
	lamp.omni_range = 12.0
	lamp.light_energy = 2.0
	level.add_child(lamp)
	for i in foes.size():
		var foe := foes[i]
		foe.pacified = true
		if foe.brain:
			foe.brain.process_mode = Node.PROCESS_MODE_DISABLED
		var side := foe.global_basis.x * 4.5
		await _look(hero, cam, foe.global_position + side, foe.global_position)
		cam.pitch = -0.1
		lamp.global_position = foe.global_position + side * 0.5 + Vector3.UP * 3.0
		await wait(0.4)
		await shot("%s_3_%s_%d" % [id, foe.id, i + 1])
	if id in ["griffon_hunt", "wyvern_ledge"] and not foes.is_empty():
		# Let it fly against the party for a while: aloft, diving, landed.
		var g := foes[0]
		g.pacified = false
		g.brain.process_mode = Node.PROCESS_MODE_INHERIT
		hero.global_position = g.global_position + Vector3(0, 0, 6)
		lamp.light_energy = 0.0
		for k in 8:
			await wait(1.2)
			await _look(hero, cam, hero.global_position, g.global_position)
			cam.pitch = 0.15 if Wings.aloft(g) else -0.15
			await wait(0.1)
			await shot("%s_4_flight_%d_%s" % [id, k + 1, "aloft" if Wings.aloft(g) else "down"])
	main.queue_free()
	await wait(0.3)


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


func _side_views() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	j.time = Journey.Hour.DAY
	main.resume()
	var camp := JourneyLevel.TILES + JourneyCards.camp_tile("fernhollow") + ".tscn"
	for s in 60:
		var g := Wilds.plan(s, JourneyLevel.TILES + "deadfall.tscn", "forest", false, camp, true)
		if int(g.fork) >= 0 and (g.spur as Array).size() == 2:
			j.grounds["deadfall"] = s
			break
	j.deck.push_front("deadfall")
	main._enter_road(j.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.0)
	await _views_above(level, "side_1_above")
	var hero := level.player.fighter
	var cam := level.player.camera
	var fork: Stitcher.Placed = level.tiles[level.fork_at]
	var before: Stitcher.Placed = level.tiles[level.fork_at - 1]
	var first: Stitcher.Placed = level.tiles[level.spur[0]]
	await _look(hero, cam, before.at.origin, first.at.origin)
	cam.pitch = -0.1
	await wait(0.4)
	await shot("side_2_fork")
	var post: Vector3 = level.marks.fingerpost.global_position
	await _look(hero, cam, post + (first.at.origin - post).normalized() * 7.0, post)
	cam.pitch = -0.05
	await wait(0.4)
	await shot("side_3_fingerpost")
	for placed in level.tiles:
		if placed.branch:
			var door := Stitcher.door(placed, placed.entry)
			await _look(hero, cam, door * Vector3(0, 0, -6.0), placed.at.origin)
			cam.pitch = -0.2
			await wait(0.4)
			await shot("side_4_footpath")
			break
	j.done.append("crossed")
	level.take_side_road(true)
	level.wagon.set_along(level.wagon.length())
	level._at_fingerpost()
	await wait(0.6)
	await shot("side_5_choice")
	main._pause_menu.buttons[0][1].call()
	await wait(1.5)
	var chart := RoadChart.make("The chart", [] as Array[String], [], j)
	main._ui.add_child(chart)
	await wait(0.4)
	await shot("side_6_chart")
	chart.queue_free()
	main.queue_free()
	await wait(0.3)


func _views_above(level: JourneyLevel, id: String) -> void:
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
	await shot(id)
	above.current = false
	above.queue_free()
	for c in level.player.camera.find_children("*", "Camera3D", true, false):
		(c as Camera3D).current = true


## Break Rank on the Deadfall, by day: wolves at the wagon, the question, a found pair by their fire, the
## wreck by a signal fire, and the chart with its red cross.
func _break_views() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main._party_size = 4
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	j.time = Journey.Hour.DAY
	main.resume()
	j.deck.push_front("deadfall")
	main._enter_road(j.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	await wait(1.0)
	level.set_on(["wolf", "wolf", "wolf"] as Array[String], true)
	var hero := level.player.fighter
	await _look(hero, level.player.camera, level.wagon.global_position + Vector3(4, 0, 5), level.wagon.global_position)
	main._on_rout(null)
	await wait(0.4)
	await shot("broke_1_ask")
	main._pause_menu.buttons[1][1].call()
	await wait(0.6)
	await shot("broke_2_running")
	for i: int in level.caught if is_instance_valid(level) else []:
		if level.heroes[i].is_up():
			level.heroes[i].global_position = level.nearest_edge(level.heroes[i].global_position) + Vector3.UP * 0.1
	var screen: MenuScreen = null
	while screen == null:
		await get_tree().process_frame
		for k in range(main._ui.get_child_count() - 1, -1, -1):
			var child: Node = main._ui.get_child(k)
			if child is MenuScreen and (child as MenuScreen).heading == "Lost":
				screen = child
	await wait(0.4)
	await shot("broke_3_scattered")
	if not j.missing.is_empty():
		j.missing[0].since = 5
	screen.buttons[0][1].call()
	while not (main._level is LostLevel) or not main._level.ready_to_play:
		await get_tree().process_frame
	var lost := main._level as LostLevel
	for h in lost.squad.members():
		if not h in lost.waiting.map(func(i: int) -> Fighter: return lost.heroes[i]):
			h.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.5)
	hero = lost.player.fighter
	var camp: Vector3 = lost.marks.strays.global_position if lost.marks.has("strays") else lost.tiles[0].at.origin
	await _look(hero, lost.player.camera, camp + (lost.tiles[0].at.origin - camp).normalized() * 9.0 + Vector3(0, 0, 0.01), camp)
	lost.player.camera.pitch = -0.08
	await wait(0.4)
	await shot("broke_4_found")
	var far := lost.tiles[0].at.origin
	await _look(hero, lost.player.camera, far, camp)
	lost.player.camera.pitch = -0.02
	await wait(0.4)
	await shot("broke_5_smoke_from_afar")
	j.fate = "overrun"
	for w: Dictionary in lost.ways:
		w.odds = 1.0
	Run.coins = 200
	main._take_way(0)
	await wait(0.6)
	await shot("broke_6_overrun")
	for k in range(main._ui.get_child_count() - 1, -1, -1):
		var child: Node = main._ui.get_child(k)
		if child is MenuScreen and (child as MenuScreen).heading == "Overrun":
			var b: Array = (child as MenuScreen).buttons.filter(func(e: Array) -> bool: return str(e[0]).contains("signal fire"))
			b[0][1].call()
			break
	while main._level == null or main._level.card != "camp" or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	await wait(1.0)
	await _look(level.player.fighter, level.player.camera, level.wagon.global_position + Vector3(5, 0, 4), level.wagon.global_position)
	await shot("broke_7_wreck")
	main.show_road_chart(main.resume)
	await wait(0.4)
	await shot("broke_8_chart")
	main.resume()
	main.queue_free()
	await wait(0.3)


## The road chart anywhere: straight onto a card, the chart mid-road, a rush refused, the trouble's choice
## opening as you reach it, camp from the chart, the morning, and breaking camp straight onto the next card.
func _road_chart_views() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	j.time = Journey.Hour.DAY
	main.resume()
	j.deck.push_front("deadfall")
	main._show_card(j.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(0.6)
	await shot("rc_1_straight_onto_the_card")
	main._chart_wanted(level.player)
	await wait(0.4)
	await shot("rc_2_chart_mid_road")
	main._pause_menu.buttons.filter(func(e: Array) -> bool: return not MenuScreen.is_heading(e))[0][1].call()
	await wait(0.3)
	await shot("rc_3_rush_refused")
	level._event_met = false
	var hero := level.player.fighter
	var mark: Vector3 = level.marks.deadfall.global_position
	await _look(hero, level.player.camera, mark + Vector3(2.5, 0, 2.5), mark)
	await wait(0.6)
	await shot("rc_4_trouble_opens_on_reaching_it")
	main.resume()
	j.done.append("crossed")
	main._chart_wanted(level.player)
	await wait(0.4)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	main._pause_menu.buttons[labels.find("Make camp here")][1].call()
	await wait(1.0)
	await shot("rc_5_camp_from_the_chart")
	main.resume()
	var fire: Vector3 = level.marks.fire.global_position
	await _look(hero, level.player.camera, fire + Vector3(5, 0, 5), fire)
	await shot("rc_6_round_the_fire")
	j.done.append("camped")
	main._after_the_night()
	await wait(0.5)
	await shot("rc_7_morning")
	main._pause_menu.buttons[0][1].call()
	for t in 600:
		await get_tree().process_frame
		if main._level != level and main._level and main._level.ready_to_play:
			break
	await wait(0.8)
	await shot("rc_8_broke_camp_next_card")


## The odds and where the dice come from: a road card's check, the camp tasks, and the Term's Lifestyles.
func _odds_views() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	j.time = Journey.Hour.DAY
	main.resume()
	j.deck.push_front("deadfall")
	main._show_card(j.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(0.6)
	main.resume()
	main._deadfall()
	await _focus_on(func(label: String) -> bool: return label.contains("%") or label.contains("certain"))
	await shot("od_1_deadfall_odds")
	await _focus_on(func(label: String) -> bool: return label.contains("%") or label.contains("certain"), 1)
	await shot("od_2_deadfall_odds_second_hero")
	main.resume()
	main._choose_work(0)
	await _focus_on(func(label: String) -> bool: return label.begins_with("Forage"))
	await shot("od_3_camp_forage_range")
	await _focus_on(func(label: String) -> bool: return label.begins_with("Tend"))
	await shot("od_4_camp_tend_range")
	main.resume()
	main._pick_life(0)
	await _focus_on(func(label: String) -> bool: return label.contains("most rolls"))
	await shot("od_5_lifestyle_range")
	await _focus_on(func(label: String) -> bool: return label.contains("most rolls"), 2)
	await shot("od_6_lifestyle_range_other")


## Highlights the nth menu button whose label passes.
func _focus_on(pick: Callable, nth := 0) -> void:
	await wait(0.5)
	var menu: MenuScreen = main._pause_menu
	var seen := 0
	for i in menu.buttons.size():
		if not MenuScreen.is_heading(menu.buttons[i]) and pick.call(String(menu.buttons[i][0])):
			if seen == nth:
				menu.show_focus(i)
				break
			seen += 1
	await wait(0.3)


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
