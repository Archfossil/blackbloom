extends Node
## Two copies of the game on one machine, over the network: this one hosts and starts the other as a
## guest. The guest joins, mirrors the host's dungeon, drives a hero with its buttons, and reports.
##   bash tools/test.sh online

const PORT := 24599
const LIMIT := 90.0
## Everything the guest reports, in the order it does.
const REPORTS := 28
## The guest's own heroes, for the roster news at a run's end.
const KEPT_ID := "online-test-hero"
const DOOMED_ID := "online-test-doomed"
const GUEST_LOG := "user://online_guest.log"

var fails := 0
var checks := 0
var _reports: Array = []
var _guest_pid := 0


func _ready() -> void:
	# Real time: headless frames otherwise outrun the network, and every timer with them.
	Engine.max_fps = 60
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[0] == "guest":
		await _guest()
	else:
		await _host()


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("  FAIL  ", what)


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


## Real seconds, whatever the frame rate.
func wait(seconds: float) -> void:
	await until(func() -> bool: return false, seconds)


## Wait for something, up to a limit in real seconds: headless frames outrun the network.
func until(test: Callable, seconds := 20.0) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not test.call():
		await get_tree().physics_frame
		if Time.get_ticks_msec() > end:
			return false
	return true


# --- The host ---

func _host() -> void:
	print("== online: host")
	check(Net.host(PORT) == OK, "the host listens on port %d" % PORT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GUEST_LOG))
	_guest_pid = OS.create_process(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path",
		ProjectSettings.globalize_path("res://"), "res://tests/online.tscn", "--", "guest"])
	check(_guest_pid > 0, "the guest starts")
	check(await until(func() -> bool: return not Net.guests.is_empty()), "the guest joins and says hello")
	check(Controls.remote_seats().size() == 1 and Controls.local_seats().size() == 1, "one seat here, one there")
	# The guest chooses their own hero, on their own screen.
	var picked := {}
	Net.hero_chosen.connect(func(_peer: int, _slot: int, sheet: Dictionary) -> void: picked.merge(sheet))
	var mates := HeroKits.companions()
	Net.ask_hero(Controls.remote_seats()[0], [mates[0].name], ["Choose."])
	check(await until(func() -> bool: return not picked.is_empty()), "the guest chooses a hero on their own screen")
	check(picked.get("name") == mates[2].name, "and the choice comes back (%s)" % picked.get("name"))
	var chosen: Array[CharacterSheet] = [mates[0], CharacterSheet.from_dict(picked)]
	Run.start_party(HeroKits.fill_party_with(chosen), 31)
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": "den", "seed": 31, "chain": 3, "threat": 2, "race": "goblin", "shrine": false})
	Net.begin_level(level)
	add_child(level)
	await until(func() -> bool: return level.ready_to_play)
	var guest: PlayerController = level.players[1] if level.players.size() > 1 else null
	check(guest != null and guest.seat.is_remote() and guest.fighter == level.heroes[1], "the guest's player drives the second hero")
	check(Run.party[1].data.name == mates[2].name, "the one they chose")
	check(guest and not guest.camera.camera.is_current() and level.player.camera.camera.is_current(), "and their camera doesn't take over this screen")
	check(Net.fighters.size() >= level.heroes.size() + 2, "every fighter is counted (%d)" % Net.fighters.size())
	# Something spent here, for the guest's HUD to show.
	if guest:
		guest.fighter.spent["online_test"] = 7
	# The guest walks forward and dodges, with its own buttons.
	var start := guest.fighter.global_position if guest else Vector3.ZERO
	var dodged := false
	var end := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < end and (_reports.size() < 7 or not dodged):
		await get_tree().physics_frame
		if guest and guest.fighter.state == Fighter.State.DODGE:
			dodged = true
	check(guest and guest.fighter.global_position.distance_to(start) > 1.0, "the guest's buttons move their hero here (%.1f m)" % (guest.fighter.global_position.distance_to(start) if guest else 0.0))
	check(dodged, "and a press over there is a dodge here")
	# Something said here is heard there.
	Events.say("A word for the guest")
	await until(func() -> bool: return _reports.size() >= 8, 5.0)
	# The guest's player speaks for the party: the talk is on their screen, the rules here.
	var talks: Array = []
	level.parley_requested.connect(func(s: ParleySession) -> void: talks.append(s))
	level.start_parley(level.packs[0], guest.fighter)
	var talk: ParleySession = talks[0]
	var patience := talk.patience
	check(talk.seat == guest.seat, "the guest's player has the words")
	check(await until(func() -> bool: return talk.over, 15.0), "the guest's choices come back, and they walk away")
	check(talk.patience == patience - 1, "one approach was made over there (patience %d, then %d)" % [patience, talk.patience])
	check(level.player.enabled and guest.enabled, "and everyone is free to move again")
	# Their backpack opens on their screen, with the pile at their feet; the packs come back changed.
	level.drop_pile([Items.treasure(["gem", "Stones", "High"])], guest.fighter.global_position)
	var had: int = Run.party[1].case.items().size()
	Net.open_case(guest)
	check(not guest.enabled, "the guest's backpack is open over there: their hero stands still")
	check(level.piles_near(guest.fighter.global_position, 3.0).is_empty(), "and the pile is lent to their screen")
	check(await until(func() -> bool: return Net._cases.is_empty(), 15.0), "the backpack comes back shut")
	check(Run.party[1].case.items().size() == had + 1 and guest.enabled, "with the gem in it, and the hero free to move")
	check(level.piles_near(guest.fighter.global_position, 3.0).is_empty(), "and no pile left behind")
	await until(func() -> bool: return _reports.size() >= 14, 5.0)
	# A shot in the air and a pile on the floor show over there; a pile picked up goes.
	Projectile.launch(level.heroes[0], {"speed": 3.0, "color": Color.RED, "damage": 0.0, "stagger": 0.0, "range": 9.0})
	var pile := level.drop_pile([Items.treasure(["silk", "Luxuries", "Good"])], level.heroes[0].global_position + Vector3(0.5, 0, 0))
	await until(func() -> bool: return _reports.size() >= 16, 8.0)
	pile.enabled = false
	pile.visible = false
	await until(func() -> bool: return _reports.size() >= 17, 8.0)
	# On the road, and in town: the guest plays there too.
	Net.end_level()
	level.queue_free()
	Run.contract = "barrow"
	Run.journey = Journey.out_to("barrow", Run.seed_value)
	var road := JourneyLevel.open_leg("waystone")
	Net.begin_level(road)
	add_child(road)
	check(await until(func() -> bool: return road.ready_to_play), "a leg of the road is up")
	check(road.players.size() == 2 and road.players[1].seat.is_remote() and road.players[1].fighter == road.heroes[1], "and the guest's player has their hero on it")
	await until(func() -> bool: return _reports.size() >= 19, 15.0)
	Net.end_level()
	road.queue_free()
	var town := TownLevel.open_town(Run.CONTRACTS.barrow.town)
	Net.begin_level(town)
	add_child(town)
	check(await until(func() -> bool: return town.ready_to_play), "the town is up")
	check(town.players.size() == 2 and town.players[1].seat.is_remote(), "and the guest's player walks it too")
	await until(func() -> bool: return _reports.size() >= 20, 15.0)
	var nothing := func() -> void: pass
	var stall := MenuScreen.create("The outfitter", ["Light and supplies."] as Array[String], [["Torch", nothing], ["Leave", nothing]])
	add_child(stall)
	Net.share_screen(stall)
	await until(func() -> bool: return _reports.size() >= 21, 8.0)
	stall.queue_free()
	await until(func() -> bool: return _reports.size() >= 22, 8.0)
	level = town
	# Out of the level, the host's screens go to the guests to watch: a menu, then the chart.
	Net.end_level()
	await wait(0.5)
	var menu := MenuScreen.create("The way on", ["Choose."] as Array[String], [["North", nothing], ["East", nothing], ["West", nothing]])
	add_child(menu)
	Net.share_screen(menu)
	await wait(0.5)
	menu.show_focus(2)
	await until(func() -> bool: return _reports.size() >= 24, 8.0)
	var chart := MapScreen.new()
	add_child(chart)
	Net.share_screen(chart)
	menu.queue_free()
	await until(func() -> bool: return _reports.size() >= 25, 8.0)
	chart.queue_free()
	await until(func() -> bool: return _reports.size() >= 26, 5.0)
	# The run ends: how the guest's heroes came back goes to the guest's own roster.
	var back := _test_hero(KEPT_ID, "Tobin Testwell")
	back.exp = 777
	Net.roster_news([back.to_dict()], [DOOMED_ID])
	await until(func() -> bool: return _reports.size() >= REPORTS, 10.0)
	for report: Array in _reports:
		check(report[1], "guest: " + str(report[0]))
	check(_reports.size() >= REPORTS, "the guest reported everything (%d)" % _reports.size())
	# The guest leaves: their hero goes back to the AI.
	if not Net.guests.is_empty():
		_bye.rpc_id(Net.guests.keys()[0])
	check(await until(func() -> bool: return Net.guests.is_empty(), 10.0), "the guest leaves")
	level.reseat()
	check(level.players.size() == 1 and level.heroes[1].brain.active, "and their hero fights on under the AI")
	_finish()


@rpc("any_peer", "call_remote", "reliable")
func _report(what: String, ok: bool) -> void:
	_reports.append([what, ok])


func _finish() -> void:
	Net.leave()
	if _guest_pid > 0 and OS.is_process_running(_guest_pid):
		OS.kill(_guest_pid)
	print("--- the guest said:")
	print(FileAccess.get_file_as_string(GUEST_LOG))
	print("\n%d checks, %d failed" % [checks, fails])
	get_tree().quit(fails)


func _test_hero(id: String, name: String) -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[3]
	sheet.id = id
	sheet.name = name
	return sheet


# --- The guest ---

func note(a: Variant, b: Variant = "") -> void:
	var f := FileAccess.open(GUEST_LOG, FileAccess.READ_WRITE if FileAccess.file_exists(GUEST_LOG) else FileAccess.WRITE)
	f.seek_end()
	f.store_line(str(a) + str(b))

func _say(what: String, ok: bool) -> void:
	_report.rpc_id(1, what, ok)


func _guest() -> void:
	var end := Time.get_ticks_msec() + int(LIMIT * 1000.0)
	var clock := func() -> void:
		while Time.get_ticks_msec() < end:
			await get_tree().process_frame
		note("out of time")
		get_tree().quit(1)
	clock.call()
	Roster.add(_test_hero(KEPT_ID, "Tobin Testwell"))
	Roster.add(_test_hero(DOOMED_ID, "Ada Doomed"))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var heard := []
	Events.toast.connect(func(text: String, _c: Color) -> void: heard.append(text))
	note("joining, ", Net.join("127.0.0.1", PORT))
	Net.joined_game.connect(func() -> void: note("connected"))
	Net.left_game.connect(func(why: String) -> void: note("left, ", why))
	Net.enter_requested.connect(func(_m: Dictionary) -> void: note("entering"))
	Net.wait_requested.connect(func(text: String) -> void: note("wait: ", text))
	Net.screen_shared.connect(func(v: Dictionary) -> void: note("screen: ", v.kind))
	var mates := HeroKits.companions()
	var asked := await until(func() -> bool: return main._ui.get_child_count() > 0 and main._ui.get_child(0) is MenuScreen and main._ui.get_child(0).heading == "Who are you?", 30.0)
	note("asked, ", asked)
	var offered: Array = []
	if asked:
		var menu: MenuScreen = main._ui.get_child(0)
		offered = menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with(mates[2].name + ","))
		_say("asked here for a hero, but not the host's", offered.size() == 1 and not menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with(mates[0].name + ",")))
	else:
		_say("asked here for a hero", false)
	if not offered.is_empty():
		offered[0][1].call()
	if not await until(func() -> bool: return main._level != null and main._level.ready_to_play, 40.0):
		return
	var level: NodeLevel = main._level
	note("level ready")
	await wait(0.5)
	_say("the level is a mirror, with the host's four heroes as puppets", level.mirror and level.heroes.size() == 4 and level.heroes.all(func(h: Fighter) -> bool: return h.puppet))
	_say("one player here, driving the host's second hero", level.players.size() == 1 and level.players[0].fighter == level.heroes[1])
	_say("nothing here thinks: no brains, no packs", level.packs.is_empty() and Net.fighters.values().all(func(f: Fighter) -> bool: return f.brain == null))
	var p := level.players[0]
	var before := p.fighter.global_position
	Input.action_press("move_forward")
	await wait(1.0)
	Input.action_press("dodge")
	await wait(0.1)
	Input.action_release("dodge")
	await wait(0.7)
	Input.action_release("move_forward")
	await wait(0.4)
	_say("the host moves this hero, and the puppet follows (%.1f m)" % p.fighter.global_position.distance_to(before), p.fighter.global_position.distance_to(before) > 1.0)
	_say("the HUD has the host's objective, and this hero's spent pools", not level.net_objective.is_empty()
		and await until(func() -> bool: return int(p.fighter.spent.get("online_test", 0)) == 7, 10.0))
	_say("the camera here follows the puppet", p.camera.camera.is_current())
	await until(func() -> bool: return "A word for the guest" in heard, 5.0)
	_say("the host's messages are heard here", "A word for the guest" in heard)
	# Speaking for the party, here.
	var opened := await until(func() -> bool: return Net._remote_talk != null, 10.0)
	var talk: RemoteParley = Net._remote_talk
	var windows: Array = main._ui.get_children().filter(func(c: Node) -> bool: return c is ParleyWindow)
	_say("the talk opens here, for this player", opened and windows.size() == 1 and talk.seat == Controls.local_seats()[0])
	if opened:
		var patience := talk.patience
		talk.choose("flatter")
		_say("the host's answer comes back", await until(func() -> bool: return talk.patience == patience - 1, 5.0))
		talk.walk_away()
		_say("and the talk ends here too", await until(func() -> bool: return talk.over and Net._remote_talk == null, 5.0))
	else:
		_say("no talk to answer", false)
		_say("no talk to end", false)
	# The backpack, here.
	var shown := await until(func() -> bool: return main._case != null, 10.0)
	_say("the backpack opens here, with the pile on the ground", shown and main._case.remote and main._case.ground.items().size() == 1)
	if shown:
		var item: Dictionary = main._case.ground.items()[0]
		main._case.ground.remove(item)
		_say("and the gem fits in this hero's pack", Run.party[main._case.me].case.stow(item))
		main._case.close()
		_say("then it shuts", main._case == null)
	else:
		_say("no backpack to fill", false)
		_say("no backpack to shut", false)
	# The host's shots and piles.
	_say("a shot from the host flies here, drawn and harmless", await until(func() -> bool: return Net._shots.values().any(func(s: Projectile) -> bool: return is_instance_valid(s) and s.ghost), 8.0))
	var piles := func() -> Array: return Net.props.values().filter(func(p: Interactable) -> bool: return is_instance_valid(p) and p is TreasurePile and p.visible)
	_say("a pile the host dropped shows here", await until(func() -> bool: return piles.call().size() == 1, 8.0))
	_say("and goes when it's picked up there", await until(func() -> bool: return piles.call().is_empty(), 8.0))
	# The road, then the town.
	var on_road := await until(func() -> bool: return main._level is JourneyLevel and not main._level is TownLevel and main._level.ready_to_play, 15.0)
	_say("the road leg is built here from the host's card", on_road and main._level.mirror and main._level.card == "waystone" and Run.journey != null)
	# The hero comes with the host's first snapshot there, a moment after the place is built.
	var same_hero := func() -> bool: return main._level is JourneyLevel and main._level.players.size() == 1 and main._level.players[0].fighter == main._level.heroes[1]
	_say("and this player has the same hero on it", on_road and await until(same_hero, 5.0))
	var in_town := await until(func() -> bool: return main._level is TownLevel and main._level.ready_to_play, 15.0)
	_say("the town is built here too", in_town and main._level.town == "Harrow's Ford" and main._level.players.size() == 1)
	_say("the host's menu shows over the town, to watch", await until(func() -> bool: return in_town and is_instance_valid(main._watched) and main._watched is MenuScreen and main._watched.heading == "The outfitter" and main._level != null, 8.0))
	_say("and goes when the host shuts it", await until(func() -> bool: return main._watched == null and main._level is TownLevel, 8.0))
	# Between places: watching the host choose.
	var watched := func(kind: String) -> bool: return is_instance_valid(main._watched) and main._watched.is_inside_tree() and \
		((kind == "menu" and main._watched is MenuScreen) or (kind == "map" and main._watched is MapScreen))
	var menu_up := await until(func() -> bool: return watched.call("menu") and main._watched.heading == "The way on", 10.0)
	_say("the host's menu shows here, to watch", menu_up and main._watched.buttons.size() == 3)
	_say("and its focus follows the host's", await until(func() -> bool: return menu_up and is_instance_valid(main._watched) and main._watched is MenuScreen and main._watched.focused() == 2, 5.0))
	var chart_up := await until(func() -> bool: return watched.call("map"), 10.0)
	_say("then the chart, as the host has it", chart_up and main._watched.watching and Run.map.nodes.size() > 1 and Run.current_id == 0)
	_say("and when it's gone, back to waiting", await until(func() -> bool: return main._ui.get_child_count() > 0 and main._ui.get_child(0) is MenuScreen and main._ui.get_child(0).heading == "Online", 10.0))
	# The run's end, on this roster.
	var kept := func() -> Array: return Roster.all().filter(func(s: CharacterSheet) -> bool: return s.id == KEPT_ID)
	_say("a run's end comes back to this roster: the hero as they came out", await until(func() -> bool: return kept.call().size() == 1 and kept.call()[0].exp == 777, 10.0))
	_say("and a hero dead for good is struck off", await until(func() -> bool: return not Roster.has(DOOMED_ID), 5.0))
	await until(func() -> bool: return false, LIMIT)


@rpc("authority", "call_remote", "reliable")
func _bye() -> void:
	Net.leave()
	get_tree().quit(0)
