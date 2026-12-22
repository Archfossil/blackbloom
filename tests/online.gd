extends Node
## Two copies of the game on one machine, over the network: this one hosts and starts the other as a
## guest. The guest joins, mirrors the host's dungeon, drives a hero with its buttons, and reports.
##   bash tools/test.sh online

const PORT := 24599
const LIMIT := 60.0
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
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[0]), 31)
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": "den", "seed": 31, "chain": 3, "threat": 2, "race": "goblin", "shrine": false})
	Net.begin_level(level)
	add_child(level)
	await until(func() -> bool: return level.ready_to_play)
	var guest: PlayerController = level.players[1] if level.players.size() > 1 else null
	check(guest != null and guest.seat.is_remote() and guest.fighter == level.heroes[1], "the guest's player drives the second hero")
	check(guest and not guest.camera.camera.is_current() and level.player.camera.camera.is_current(), "and their camera doesn't take over this screen")
	check(Net.fighters.size() >= level.heroes.size() + 2, "every fighter is counted (%d)" % Net.fighters.size())
	# The guest walks forward and dodges, with its own buttons.
	var start := guest.fighter.global_position if guest else Vector3.ZERO
	var dodged := false
	var end := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < end and (_reports.size() < 6 or not dodged):
		await get_tree().physics_frame
		if guest and guest.fighter.state == Fighter.State.DODGE:
			dodged = true
	check(guest and guest.fighter.global_position.distance_to(start) > 1.0, "the guest's buttons move their hero here (%.1f m)" % (guest.fighter.global_position.distance_to(start) if guest else 0.0))
	check(dodged, "and a press over there is a dodge here")
	# Something said here is heard there.
	Events.say("A word for the guest")
	await until(func() -> bool: return _reports.size() >= 7, 5.0)
	for report: Array in _reports:
		check(report[1], "guest: " + str(report[0]))
	check(_reports.size() >= 7, "the guest reported everything (%d)" % _reports.size())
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
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var heard := []
	Events.toast.connect(func(text: String, _c: Color) -> void: heard.append(text))
	note("joining, ", Net.join("127.0.0.1", PORT))
	Net.joined_game.connect(func() -> void: note("connected"))
	Net.left_game.connect(func(why: String) -> void: note("left, ", why))
	Net.enter_requested.connect(func(_m: Dictionary) -> void: note("entering"))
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
	_say("the HUD has the host's objective", not level.net_objective.is_empty())
	_say("the camera here follows the puppet", p.camera.camera.is_current())
	await until(func() -> bool: return "A word for the guest" in heard, 5.0)
	_say("the host's messages are heard here", "A word for the guest" in heard)
	await until(func() -> bool: return false, LIMIT)


@rpc("authority", "call_remote", "reliable")
func _bye() -> void:
	Net.leave()
	get_tree().quit(0)
