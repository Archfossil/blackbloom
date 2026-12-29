extends Node
## Online play, by IP address. The host runs the game: guests send their buttons, as counted presses
## and held bits a seat at a time, and draw what the host sends back. A guest's level is a mirror:
## the same tiles and props from the same seed, with the host's fighters as puppets.
## Offline, nothing here does anything.

## Guest: in, or out again with a reason to show.
signal joined_game
signal left_game(reason: String)
## Host: someone came or went.
signal guests_changed
## Guest: build this level and mirror it. Or the host has left it: wait.
signal enter_requested(message: Dictionary)
signal wait_requested(text: String)
## Guest: one of this machine's players is speaking for the party.
signal parley_opened(session: ParleySession)
## Guest: one of this machine's players opened their backpack. The packs are fresh from the host.
signal case_opened(slot: int, me: int, ground: Backpack)
## Guest: the host wants a hero for one of this machine's players, not one of these names.
signal hero_asked(slot: int, taken: Array, lines: Array)
## Host: a guest's player chose. Empty: they left it to the companions.
signal hero_chosen(peer: int, slot: int, sheet: Dictionary)
## Guest: the host's screen between places, to watch. Then where its focus moves.
signal screen_shared(view: Dictionary)
signal screen_focus(index: int)
signal screen_unshared

enum Role { OFFLINE, HOST, GUEST }

const PORT := 24565
const MAX_GUESTS := 7
const SNAPSHOT_EVERY := 3       ## physics frames: twenty a second
const PROPS_EVERY := 20
## Fighters a snapshot packet carries: more and it outgrows one network packet, and is easily lost.
const ROWS_PER_PACKET := 4

var role := Role.OFFLINE
## Host: peer id -> how many seats they brought.
var guests := {}
## The level being played, or mirrored.
var level: NodeLevel
var fighters := {}
var props := {}
## Guest: the host's fighters to build puppets from, once the level is up.
var roster: Array = []
## Guest: piles already on the floor, to lay out once the level is up.
var _piles_waiting: Array = []
## Shots in the air: the host numbers them, guests draw them.
var _next_shot := 0
var _shots := {}

var _next_fighter := 0
var _next_prop := 0
var _frame := 0
var _sent_enter := false
## Host: the talk a guest is leading. Guest: their side of it.
var _talk: ParleySession
var _remote_talk: RemoteParley
## Host: backpacks open on a guest's screen, by "peer:slot": the packs as sent, the ground lent out,
## and whose they are. And when each last shut, so the press that shut it doesn't open it again.
var _cases := {}
var _case_closed := {}
## Host: the menu or chart guests are watching, and where its focus last was.
var _shown: Control
var _shown_focus := -2
var _view := {}
## Host: the journey as guests last had it.
var _road_sent := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(func(_id: int) -> void: pass)
	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(func() -> void: _drop(unreachable()))
	multiplayer.server_disconnected.connect(func() -> void: _drop("The host has gone."))
	Events.toast.connect(func(text: String, color: Color) -> void:
		if _relaying():
			_toast.rpc(text, color))
	Events.words_learned.connect(func(race: String, words: Array) -> void:
		if _relaying():
			_words.rpc(race, words))
	Events.feature_used.connect(func(user: Node3D, victim: Node3D, text: String, color: Color) -> void:
		if _relaying():
			_feature.rpc(_id_of(user), _id_of(victim), text, color))
	Events.mana_rolled.connect(func(caster: Node3D, roll: Dictionary) -> void:
		if _relaying():
			_mana.rpc(_id_of(caster), roll))
	Events.hit_dice_rolled.connect(func(hero: Node3D, roll: Dictionary) -> void:
		if _relaying():
			_hit_dice.rpc(_id_of(hero), roll))
	Events.hit_resolved.connect(func(attacker: Node3D, victim: Node3D, result: int, at: Vector3) -> void:
		if _relaying():
			_hit.rpc(_id_of(attacker), _id_of(victim), result, at))
	Events.damage_dealt.connect(func(attacker: Node3D, victim: Node3D, amount: float, heavy: bool) -> void:
		if _relaying():
			_damage.rpc(_id_of(attacker), _id_of(victim), amount, heavy))
	Tension.changed.connect(func(_value: float, delta: float, reason: String) -> void:
		if _relaying() and not reason.is_empty():
			_tension_note.rpc(delta, reason))


## Said when a join fails: the usual reasons, in order of likelihood.
static func unreachable() -> String:
	return "\n".join(["Couldn't reach the host. Check that:",
		"- the address is right: the host's Online screen shows it;",
		"- the host forwarded port %d (UDP) on their router, if you're not on the same home network;" % PORT,
		"- Windows Firewall lets the game through on the host's machine (it asks the first time they host);",
		"- you're both on the same version of the game."])


## This machine's addresses on its home network, for a guest there to type in. Not the internet address.
static func local_addresses() -> Array[String]:
	var out: Array[String] = []
	for address in IP.get_local_addresses():
		if address.begins_with("192.168.") or address.begins_with("10.") or address.begins_with("172."):
			out.append(address)
	return out


func online() -> bool:
	return role != Role.OFFLINE


func is_host() -> bool:
	return role == Role.HOST


func is_guest() -> bool:
	return role == Role.GUEST


func _relaying() -> bool:
	return role == Role.HOST and level != null and not guests.is_empty()


# --- Connecting ---

func host(port := PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_GUESTS)
	if err != OK:
		return err
	multiplayer.multiplayer_peer = peer
	role = Role.HOST
	return OK


func join(address: String, port := PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		return err
	multiplayer.multiplayer_peer = peer
	role = Role.GUEST
	return OK


func leave() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	for id: int in guests:
		Controls.set_remote_seats(id, 0)
	guests.clear()
	_shown = null
	_view = {}
	_cases.clear()
	_talk = null
	_remote_talk = null
	role = Role.OFFLINE
	level = null


func _on_connected() -> void:
	_hello.rpc_id(1, Controls.local_seats().size(), build())
	joined_game.emit()


var _build := 0

## This build's fingerprint: every script's class, functions and plain constants (where the rules and
## the balance live). The same from the editor or an export; a guest on another one is turned away.
func build() -> int:
	if _build == 0:
		var parts: Array = []
		var classes := ProjectSettings.get_global_class_list()
		classes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["class"]) < String(b["class"]))
		for c: Dictionary in classes:
			var script := load(String(c.path)) as Script
			if script == null:
				continue
			var names: Array = script.get_script_method_list().map(func(m: Dictionary) -> String: return String(m.name))
			names.sort()
			var plain := {}
			var constants := script.get_script_constant_map()
			for key: String in constants:
				if not constants[key] is Object:
					plain[key] = constants[key]
			parts.append([String(c["class"]), names, var_to_str(plain).hash()])
		_build = absi(hash(parts)) % 1000000
	return _build


func _drop(reason: String) -> void:
	var was := role
	leave()
	if was == Role.GUEST:
		left_game.emit(reason)


func _on_peer_left(id: int) -> void:
	if not is_host() or not guests.has(id):
		return
	guests.erase(id)
	if _talk and not _talk.over and _talk.seat.peer == id:
		_talk.walk_away()
	for key: String in _cases.keys():
		if key.begins_with("%d:" % id):
			_case_lost(key)
	Controls.set_remote_seats(id, 0)
	guests_changed.emit()


## A guest says hello with how many of them are playing there.
@rpc("any_peer", "call_remote", "reliable")
func _hello(seats: int, their_build := 0) -> void:
	if not is_host():
		return
	var id := multiplayer.get_remote_sender_id()
	if their_build != build():
		_refused.rpc_id(id, "The host is on another version of the game (build %d; yours is %d). You both need the same build." % [build(), their_build])
		(func() -> void:
			if multiplayer.multiplayer_peer:
				multiplayer.multiplayer_peer.disconnect_peer(id)).call_deferred()
		return
	guests[id] = clampi(seats, 1, 4)
	Controls.set_remote_seats(id, guests[id])
	guests_changed.emit()
	if level and level.ready_to_play and _mirrored(level):
		_send_enter(id)
	else:
		_wait.rpc_id(id, "The host is on their way. You'll join them in the next place they go.")
		if is_instance_valid(_shown):
			_view.focus = _shown_focus
			_screen.rpc_id(id, _view)


# --- Levels ---

## Every place is played online: dungeons, the road's legs and camps, and towns.
static func _mirrored(l: NodeLevel) -> bool:
	return l != null


## Call before the level enters the tree, so everything in it is counted in the same order.
func begin_level(l: NodeLevel) -> void:
	if not online():
		return
	level = l
	fighters.clear()
	props.clear()
	_next_fighter = 0
	_next_prop = 0
	_sent_enter = false
	_road_sent = {}


## Host: the level is over. Guests wait for the next.
func end_level(text := "The host is choosing the way on.") -> void:
	for key: String in _cases.keys():
		_case_lost(key)
	if is_host() and level and not guests.is_empty():
		_wait.rpc(text)
	if is_host():
		level = null


func register_fighter(f: Fighter) -> void:
	if not is_host() or level == null or not f.is_inside_tree() or not level.is_ancestor_of(f):
		return
	f.net_id = _next_fighter
	fighters[f.net_id] = f
	_next_fighter += 1
	if _sent_enter and not guests.is_empty():
		_spawned.rpc(_roster_entry(f))


func register_prop(p: Interactable) -> void:
	if not online() or level == null or not level.is_ancestor_of(p):
		return
	if p.net_id >= 0:
		props[p.net_id] = p  # a guest's copy of something the host made: the host's number
		return
	p.net_id = _next_prop
	props[p.net_id] = p
	_next_prop += 1


func _id_of(node: Node3D) -> int:
	return node.net_id if node is Fighter else -1


func fighter(id: int) -> Fighter:
	var f: Fighter = fighters.get(id)
	return f if is_instance_valid(f) else null


func _roster_entry(f: Fighter) -> Array:
	return [f.net_id, f.id, f.data, f.faction, f.display_name, f.global_position, f.rotation.y, level.heroes.find(f)]


func _send_enter(peer := 0) -> void:
	var entries: Array = []
	for id: int in fighters:
		var f := fighter(id)
		if f:
			entries.append(_roster_entry(f))
	_shown = null
	_view = {}
	var piles: Array = level.piles().map(func(p: TreasurePile) -> Array: return [p.net_id, p.global_position])
	var message := {"info": level.info, "run": Run.net_snapshot(), "tension": Tension.value, "phase": level.phase, "roster": entries, "piles": piles,
		"place": "node", "journey": Run.journey.to_net() if Run.journey else {}}
	if level is TownLevel:
		message.place = "town"
		message.town = (level as TownLevel).town
	elif level is JourneyLevel:
		message.place = "leg"
		message.card = (level as JourneyLevel).card
	if peer:
		_enter.rpc_id(peer, message)
	else:
		_enter.rpc(message)


@rpc("authority", "call_remote", "reliable")
func _enter(message: Dictionary) -> void:
	roster = message.roster
	_piles_waiting = message.get("piles", [])
	enter_requested.emit(message)


## Guest: the host won't have us, and says why.
@rpc("authority", "call_remote", "reliable")
func _refused(reason: String) -> void:
	_drop(reason)


@rpc("authority", "call_remote", "reliable")
func _wait(text: String) -> void:
	level = null
	_remote_talk = null
	wait_requested.emit(text)


## Guest: the level is built. Out with what it spawned, in with the host's fighters.
func mirror(l: NodeLevel) -> void:
	for f: Fighter in l.get_tree().get_nodes_in_group("fighters"):
		if l.is_ancestor_of(f):
			f.remove_from_group("fighters")
			f.queue_free()
	l.heroes.clear()
	l.beasts.clear()
	l.packs.clear()
	fighters.clear()
	var heroes := {}
	for entry: Array in roster:
		var f := _puppet(entry)
		if entry[7] >= 0:
			heroes[entry[7]] = f
	var order: Array = heroes.keys()
	order.sort()
	for i: int in order:
		l.heroes.append(heroes[i])
	roster = []
	for pile: Array in _piles_waiting:
		l.show_pile(pile[0], pile[1])
	_piles_waiting = []


func _puppet(entry: Array) -> Fighter:
	var f := Fighter.spawn(entry[1], entry[2], entry[3])
	f.display_name = entry[4]
	f.puppet = true
	f.net_id = entry[0]
	level.add_child(f)
	f.global_position = entry[5]
	f.rotation.y = entry[6]
	f.net_to = entry[5]
	f.net_yaw = entry[6]
	fighters[f.net_id] = f
	return f


@rpc("authority", "call_remote", "reliable")
func _spawned(entry: Array) -> void:
	if level and level.ready_to_play:
		_puppet(entry)


# --- Every frame ---

## Host: a menu or the chart just went up. Guests watch it while the host chooses: on its own between
## places, or over the level they're in.
func share_screen(screen: Control) -> void:
	if not is_host():
		return
	var view := {}
	if screen is MenuScreen:
		var menu := screen as MenuScreen
		view = {"kind": "menu", "heading": menu.heading, "lines": menu.lines, "dim": menu.dim, "focus": menu.focus,
			"labels": menu.buttons.map(func(b: Array) -> String: return str(b[0])),
			"details": menu.buttons.map(func(b: Array) -> String: return str(b[2]) if b.size() > 2 else ""),
			"headings": range(menu.buttons.size()).filter(func(i: int) -> bool: return MenuScreen.is_heading(menu.buttons[i]))}
	elif screen is BlueprintScreen:  # the host lays out the land; guests wait on word of it
		view = {"kind": "menu", "heading": "The blueprint table", "dim": 1.0, "focus": -1, "labels": [], "details": [], "headings": [],
			"lines": ["The host is at the blueprint table, laying out %s: what goes up, and where." % Estate.title(Run.estate),
				"What they stake out is built by a Term of Estate Management, and the land is redrawn when they're done."]}
	elif screen is MapScreen:
		view = {"kind": "map", "run": Run.net_snapshot(), "nodes": Run.map.nodes, "depth": Run.map.depth,
			"current": Run.current_id, "tension": Tension.value}
	else:
		return
	_shown = screen
	_shown_focus = -2
	_view = view
	if not guests.is_empty():
		_screen.rpc(view)


## Guests aren't in a level with the host: between places, on the road or in town.
func _guests_out() -> bool:
	return level == null or not is_instance_valid(level) or not _mirrored(level)


func _process(_delta: float) -> void:
	if not is_host() or _view.is_empty():
		return
	if not is_instance_valid(_shown) or not _shown.is_inside_tree() or _shown.is_queued_for_deletion():
		# Gone, and nothing new in its place: back to waiting, unless they're in the level now.
		_shown = null
		_view = {}
		if not guests.is_empty():
			if _guests_out():
				_wait.rpc("The host is on their way.")
			else:
				_unshare.rpc()
		return
	var at := (_shown as MenuScreen).focused() if _shown is MenuScreen else (_shown as MapScreen).selected() if _shown is MapScreen else -1
	if at != _shown_focus and Engine.get_process_frames() % 6 == 0:
		_shown_focus = at
		if not guests.is_empty():
			_screen_focus.rpc(at)


@rpc("authority", "call_remote", "reliable")
func _screen(view: Dictionary) -> void:
	screen_shared.emit(view)


## The host's screen over the level has gone.
@rpc("authority", "call_remote", "reliable")
func _unshare() -> void:
	screen_unshared.emit()


@rpc("authority", "call_remote", "reliable")
func _screen_focus(index: int) -> void:
	screen_focus.emit(index)


func _physics_process(_delta: float) -> void:
	if not online() or level == null or not is_instance_valid(level) or not level.ready_to_play:
		return
	_frame += 1
	if is_host():
		if not _mirrored(level):
			return
		if not _sent_enter:
			_sent_enter = true
			if not guests.is_empty():
				_send_enter()
		if guests.is_empty():
			return
		if _frame % SNAPSHOT_EVERY == 0:
			var world := _world()
			var rows: Array = world.f
			world.f = rows.slice(0, ROWS_PER_PACKET)
			for id: int in guests:
				_snapshot.rpc_id(id, world, _yours(id))
			for i in range(ROWS_PER_PACKET, rows.size(), ROWS_PER_PACKET):
				_rows.rpc(rows.slice(i, i + ROWS_PER_PACKET))
		if _frame % PROPS_EVERY == 0:
			_props.rpc(_prop_rows())
			var road: Dictionary = Run.journey.to_net() if Run.journey else {}
			if road != _road_sent:
				_road_sent = road
				_road.rpc(road)
	else:
		for i in level.players.size():
			var p := level.players[i]
			_buttons.rpc_id(1, i, p.seat.held_bits(), p.presses, p.seat.move_vector(), p.seat.aim_vector(),
				p.camera.yaw, p.camera.pitch, p.flicks, p.flick_dir, p.seat.is_pad())


## Guest: one seat's buttons.
@rpc("any_peer", "call_remote", "unreliable_ordered", 2)
func _buttons(slot: int, held: int, presses: PackedInt32Array, move: Vector2, aim: Vector2, yaw: float, pitch: float, flicks: int, flick_dir: int, pad: bool) -> void:
	if not is_host():
		return
	var peer := multiplayer.get_remote_sender_id()
	for seat in Controls.remote_seats():
		if seat.peer == peer and seat.slot == slot:
			seat.receive(held, presses, move, aim, yaw, pitch, flicks, flick_dir, pad)


func _world() -> Dictionary:
	var rows: Array = []
	for id: int in fighters:
		var f := fighter(id)
		if f:
			rows.append(_fighter_row(f))
	return {"f": rows, "t": [Tension.value, Tension.fighting], "ph": level.phase, "obj": level.objective(),
		"run": [Run.coins, Run.light, Run.light_left, Run.bearer]}


## What each of a guest's players sees of their own: who they drive or watch, their prompts,
## and their hero's pools for the HUD (the shield's guard, mana, and what the class has spent).
func _yours(peer: int) -> Array:
	var out: Array = []
	for p in level.players:
		if p.seat.is_remote() and p.seat.peer == peer:
			var risk := {}
			for friend: Fighter in p.at_risk:
				risk[friend.net_id] = p.at_risk[friend]
			out.append([p.seat.slot, _id_of(p.fighter) if is_instance_valid(p.fighter) else -1,
				_id_of(p.watching) if p.watching else -1, p.away, p.prompt, p.hold_progress, risk,
				pools(p.fighter) if is_instance_valid(p.fighter) else []])
	return out


static func _fighter_row(f: Fighter) -> Array:
	var swing: Array = []
	if f.attack:
		var a := f.attack
		swing = [a.dir, a.heavy, a.windup, a.recover, a.arc, a.unblockable, a.ranged, a.reach, a.special_name]
	var flags := int(f.ranged_mode) | int(f.crouched) << 1 | int(f.holds_torch) << 2 | int(f.escaped) << 3 \
		| int(f.stable) << 4 | int(f.exhausted) << 5 | int(f.visible) << 6 | int(f.pacified) << 7 | int(f.lurking) << 8 | int(f.sprinting) << 9
	var mood := 0
	var aware := 0.0
	if f.brain is EnemyBrain:
		mood = f.brain.mood
		aware = f.brain.awareness
	return [f.net_id, f.global_position, f.rotation.y, f.state, f.state_time, f.guard, swing, f.hp, f.max_hp, f.stamina,
		flags, f.target.net_id if is_instance_valid(f.target) else -1, f.effects, mood, aware, f.exhaustion, f.dread,
		f.dread_meter, f.bleed_out, f.carrying.net_id if is_instance_valid(f.carrying) else -1,
		f.carried_by.net_id if is_instance_valid(f.carried_by) else -1]


func _prop_rows() -> Array:
	var rows: Array = []
	for id: int in props:
		var p: Interactable = props[id]
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			rows.append([id, p.visible, p.enabled, p.net_extra()])
		else:
			rows.append([id, false, false, []])
	return rows


@rpc("authority", "call_remote", "unreliable_ordered", 1)
func _rows(rows: Array) -> void:
	if level == null or not is_instance_valid(level) or not level.ready_to_play:
		return
	for row: Array in rows:
		var f := fighter(row[0])
		if f:
			_apply_row(f, row)


@rpc("authority", "call_remote", "unreliable_ordered", 1)
func _snapshot(world: Dictionary, yours: Array) -> void:
	if level == null or not is_instance_valid(level) or not level.ready_to_play:
		return
	for row: Array in world.f:
		var f := fighter(row[0])
		if f:
			_apply_row(f, row)
	Tension.value = world.t[0]
	Tension.fighting = world.t[1]
	if level.phase != world.ph:
		level.phase = world.ph
		level.phase_changed.emit(level.phase)
	level.net_objective = world.obj
	Run.coins = world.run[0]
	Run.light = world.run[1]
	Run.light_left.assign(world.run[2])
	Run.bearer = world.run[3]
	for mine: Array in yours:
		if mine[0] >= level.players.size():
			continue
		var p := level.players[mine[0]]
		var hero := fighter(mine[1])
		var watched := fighter(mine[2])
		if watched and p.watching != watched:
			p.watch(watched)
		elif watched == null and hero and (p.fighter != hero or p.watching):
			p.watching = null
			p.fighter = hero
			p.camera.driving = true
			p.camera.follow(hero)
		p.away = mine[3]
		p.prompt = mine[4]
		p.hold_progress = mine[5]
		var risk := {}
		for id: int in mine[6]:
			var friend := fighter(id)
			if friend:
				risk[friend] = mine[6][id]
		p.at_risk = risk
		if hero and mine.size() > 7:
			apply_pools(hero, mine[7])


## A hero's pools, for its player's HUD: only the host spends them.
static func pools(f: Fighter) -> Array:
	return [f.shield_guard, f.mana_dice, f.mana_sides, f.mana_tapped, f.spent.duplicate(), Luck.points(f)]


static func apply_pools(f: Fighter, row: Array) -> void:
	if row.size() < 5:
		return
	f.shield_guard = row[0]
	f.mana_dice = row[1]
	f.mana_sides = row[2]
	f.mana_tapped = row[3]
	f.spent = row[4]
	if row.size() > 5:
		f.luck_box = {"luck": row[5]}  # shown, not spent: only the host spends it


func _apply_row(f: Fighter, row: Array) -> void:
	f.net_to = row[1]
	f.net_yaw = row[2]
	if f.state != row[3] or absf(f.state_time - row[4]) > 0.15:
		f.state_time = row[4]
	f.state = row[3]
	f.guard = row[5]
	var swing: Array = row[6]
	if swing.is_empty():
		f.attack = null
	else:
		if f.attack == null:
			f.attack = Attack.new()
		var a := f.attack
		a.dir = swing[0]
		a.heavy = swing[1]
		a.windup = swing[2]
		a.recover = swing[3]
		a.arc = swing[4]
		a.unblockable = swing[5]
		a.ranged = swing[6]
		a.reach = swing[7]
		a.special_name = swing[8]
	f.hp = row[7]
	f.max_hp = row[8]
	f.stamina = row[9]
	var flags: int = row[10]
	f.ranged_mode = flags & 1 != 0
	f.crouched = flags & 2 != 0
	f.holds_torch = flags & 4 != 0
	f.escaped = flags & 8 != 0
	f.stable = flags & 16 != 0
	f.exhausted = flags & 32 != 0
	f.visible = flags & 64 != 0
	f.pacified = flags & 128 != 0
	f.lurking = flags & 256 != 0
	f.sprinting = flags & 512 != 0
	f.target = fighter(row[11])
	f.effects = row[12]
	f.net_mood = row[13]
	f.net_awareness = row[14]
	f.exhaustion = row[15]
	f.dread = row[16]
	f.dread_meter = row[17]
	f.bleed_out = row[18]
	f.carrying = fighter(row[19])
	f.carried_by = fighter(row[20])


## The caravan's state changed: supplies, the hour, what's been done here.
@rpc("authority", "call_remote", "reliable")
func _road(road: Dictionary) -> void:
	Run.journey = Journey.from_net(road) if not road.is_empty() else null


@rpc("authority", "call_remote", "reliable")
func _props(rows: Array) -> void:
	if level == null or not is_instance_valid(level):
		return
	for row: Array in rows:
		var p: Interactable = props.get(row[0])
		if not is_instance_valid(p):
			continue
		if p.enabled and not row[2]:
			p.restore_used()
		p.enabled = row[2]
		p.visible = row[1]
		if not row[3].is_empty():
			p.net_apply_extra(row[3])


# --- Shots and piles ---

## Host: something was loosed or thrown. Guests draw it flying.
func shot(p: Projectile) -> void:
	if not _relaying() or not _mirrored(level) or not level.is_ancestor_of(p):
		return
	p.net_id = _next_shot
	_next_shot += 1
	_shot.rpc(p.net_id, p.global_position, p.direction, p.look())


func shot_done(p: Projectile) -> void:
	if p.net_id >= 0 and _relaying():
		_shot_done.rpc(p.net_id)


@rpc("authority", "call_remote", "reliable")
func _shot(id: int, at: Vector3, direction: Vector3, look: Dictionary) -> void:
	if level == null or not is_instance_valid(level) or not level.ready_to_play:
		return
	var p := Projectile.new()
	p.ghost = true
	p.spec = look
	p.direction = direction
	p.net_id = id
	level.add_child(p)
	p.global_position = at
	p.look_at(at + direction, Vector3.BACK if absf(direction.y) > 0.95 else Vector3.UP)
	_shots[id] = p
	p.tree_exited.connect(func() -> void: _shots.erase(id))


## It struck something, or burst.
@rpc("authority", "call_remote", "reliable")
func _shot_done(id: int) -> void:
	var p: Projectile = _shots.get(id)
	if is_instance_valid(p):
		p.queue_free()


## Host: a new pile on the floor. Guests get one in the same spot, under the same number.
func pile_dropped(pile: TreasurePile) -> void:
	if _relaying() and _mirrored(level) and _sent_enter and level.is_ancestor_of(pile):
		_pile.rpc(pile.net_id, pile.global_position)


@rpc("authority", "call_remote", "reliable")
func _pile(id: int, at: Vector3) -> void:
	if level and is_instance_valid(level) and level.ready_to_play and not props.has(id):
		level.show_pile(id, at)


# --- A guest's own screens ---

## Host: a guest's player speaks for the party. The rules stay here; their screen gets the words.
func open_parley(session: ParleySession) -> void:
	if not is_host() or not guests.has(session.seat.peer):
		return
	_talk = session
	var peer := session.seat.peer
	session.updated.connect(func() -> void:
		if guests.has(peer):
			_parley_state.rpc_id(peer, session.to_net()))
	session.ended.connect(func(how: String) -> void:
		if _talk == session:
			_talk = null
		if guests.has(peer):
			_parley_end.rpc_id(peer, how))
	_parley_open.rpc_id(peer, session.seat.slot, session.to_net())


@rpc("authority", "call_remote", "reliable")
func _parley_open(slot: int, state: Dictionary) -> void:
	var mine := Controls.local_seats()
	_remote_talk = RemoteParley.new()
	_remote_talk.seat = mine[slot] if slot < mine.size() else mine[0]
	_remote_talk.apply(state)
	parley_opened.emit(_remote_talk)


@rpc("authority", "call_remote", "reliable")
func _parley_state(state: Dictionary) -> void:
	if _remote_talk:
		_remote_talk.apply(state)


@rpc("authority", "call_remote", "reliable")
func _parley_end(how: String) -> void:
	if _remote_talk:
		_remote_talk.over = true
		_remote_talk.ended.emit(how)
		_remote_talk = null


## Guest: an approach, or empty to walk away.
func parley_say(kind: String) -> void:
	if is_guest():
		_parley_say.rpc_id(1, kind)


@rpc("any_peer", "call_remote", "reliable")
func _parley_say(kind: String) -> void:
	if not is_host() or _talk == null or _talk.over or _talk.seat.peer != multiplayer.get_remote_sender_id():
		return
	if kind.is_empty():
		_talk.walk_away()
	else:
		_talk.choose(kind)


## Host: a guest's player opens their backpack. They get the party's packs and the piles at their
## feet; their hero stands still until the packs come back.
func open_case(p: PlayerController) -> void:
	var key := "%d:%d" % [p.seat.peer, p.seat.slot]
	if not is_host() or level == null or not guests.has(p.seat.peer) or _cases.has(key) or not is_instance_valid(p.fighter):
		return
	if Time.get_ticks_msec() - int(_case_closed.get(key, -100000)) < 600:
		return
	var me := level.heroes.find(p.fighter)
	if me < 0:
		return
	var ground := Backpack.grid(CaseScreen.GROUND_COLS, CaseScreen.GROUND_ROWS)
	CaseScreen.gather(level, p.fighter.global_position, ground)
	var cases: Array = Run.party.map(func(m: Dictionary) -> Dictionary: return (m.case as Backpack).to_net())
	_cases[key] = {"sent": cases, "ground": ground.items(), "player": p}
	p.enabled = false
	_case_open.rpc_id(p.seat.peer, p.seat.slot, me, cases, ground.to_net())


## Host: nobody is coming back with what was lent out. It goes back on the floor.
func _case_lost(key: String) -> void:
	var open: Dictionary = _cases[key]
	_cases.erase(key)
	var p: PlayerController = open.player
	if is_instance_valid(p):
		p.enabled = true
		if level and is_instance_valid(level) and is_instance_valid(p.fighter) and not open.ground.is_empty():
			level.drop_pile(open.ground, p.fighter.global_position)


@rpc("authority", "call_remote", "reliable")
func _case_open(slot: int, me: int, cases: Array, ground: Dictionary) -> void:
	for i in mini(cases.size(), Run.party.size()):
		Run.party[i].case = Backpack.from_net(cases[i])
	case_opened.emit(slot, me, Backpack.from_net(ground))


## Guest: the backpack is shut. Every pack goes back, with what was left on the ground.
func case_shut(slot: int, dropped: Array) -> void:
	if is_guest():
		_case_shut.rpc_id(1, slot, Run.party.map(func(m: Dictionary) -> Dictionary: return (m.case as Backpack).to_net()), dropped)


@rpc("any_peer", "call_remote", "reliable")
func _case_shut(slot: int, cases: Array, dropped: Array) -> void:
	var key := "%d:%d" % [multiplayer.get_remote_sender_id(), slot]
	if not is_host() or not _cases.has(key):
		return
	var open: Dictionary = _cases[key]
	_cases.erase(key)
	_case_closed[key] = Time.get_ticks_msec()
	var p: PlayerController = open.player
	if is_instance_valid(p):
		p.enabled = true
	if level == null or not is_instance_valid(level):
		return
	# Only the packs they changed: anyone else's pickups since stay put.
	for i in mini(cases.size(), Run.party.size()):
		if i < open.sent.size() and cases[i] != open.sent[i]:
			Run.party[i].case = Backpack.from_net(cases[i])
	for i in level.heroes.size():
		level.dress(i)
	if not dropped.is_empty() and is_instance_valid(p) and is_instance_valid(p.fighter):
		level.drop_pile(dropped, p.fighter.global_position)


## Host: one of a guest's players chooses their hero, on their own screen.
func ask_hero(seat: Seat, taken: Array, lines: Array) -> void:
	if is_host() and guests.has(seat.peer):
		_ask_hero.rpc_id(seat.peer, seat.slot, taken, lines)


@rpc("authority", "call_remote", "reliable")
func _ask_hero(slot: int, taken: Array, lines: Array) -> void:
	hero_asked.emit(slot, taken, lines)


## Guest: the hero chosen, or empty to leave it to the companions.
func send_hero(slot: int, sheet: Dictionary) -> void:
	if is_guest():
		_send_hero.rpc_id(1, slot, sheet)


@rpc("any_peer", "call_remote", "reliable")
func _send_hero(slot: int, sheet: Dictionary) -> void:
	if is_host():
		hero_chosen.emit(multiplayer.get_remote_sender_id(), slot, sheet)


## Host, as a run ends: every hero's sheet as they came back, and the ids of those dead for good or lost.
## Each guest keeps the ones on its own roster (Roster.update and remove leave anyone else's alone).
## A guest who left before the end doesn't hear: their hero stays as it was when they set out.
func roster_news(news: Array, gone: Array) -> void:
	if is_host() and not guests.is_empty() and not (news.is_empty() and gone.is_empty()):
		_roster_news.rpc(news, gone)


@rpc("authority", "call_remote", "reliable")
func _roster_news(news: Array, gone: Array) -> void:
	apply_roster_news(news, gone)


## Guest: what the host said of the heroes, onto our own roster.
static func apply_roster_news(news: Array, gone: Array) -> void:
	for entry: Variant in news:
		if entry is Dictionary and Roster.has(str(entry.get("id", ""))):
			var sheet := CharacterSheet.from_dict(entry)
			sheet.tidy()
			Roster.update(sheet)
	for id: Variant in gone:
		Roster.remove(str(id))


# --- Things to see and hear, passed on ---

@rpc("authority", "call_remote", "reliable")
func _toast(text: String, color: Color) -> void:
	Events.say(text, color)


@rpc("authority", "call_remote", "reliable")
func _words(race: String, words: Array) -> void:
	Events.words_learned.emit(race, words)


@rpc("authority", "call_remote", "reliable")
func _feature(user: int, victim: int, text: String, color: Color) -> void:
	if fighter(user) and fighter(victim):
		Events.feature_used.emit(fighter(user), fighter(victim), text, color)


@rpc("authority", "call_remote", "reliable")
func _mana(caster: int, roll: Dictionary) -> void:
	if fighter(caster):
		Events.mana_rolled.emit(fighter(caster), roll)


@rpc("authority", "call_remote", "reliable")
func _hit_dice(hero: int, roll: Dictionary) -> void:
	if fighter(hero):
		Events.hit_dice_rolled.emit(fighter(hero), roll)


@rpc("authority", "call_remote", "unreliable")
func _hit(attacker: int, victim: int, result: int, at: Vector3) -> void:
	Events.hit_resolved.emit(fighter(attacker), fighter(victim), result, at)


## Guests: a blow's damage, for the number by the hero's reticle. Each guest's HUD shows only its own.
@rpc("authority", "call_remote", "unreliable")
func _damage(attacker: int, victim: int, amount: float, heavy: bool) -> void:
	if fighter(attacker) and fighter(victim):
		Events.damage_dealt.emit(fighter(attacker), fighter(victim), amount, heavy)


@rpc("authority", "call_remote", "reliable")
func _tension_note(delta: float, reason: String) -> void:
	Tension.changed.emit(Tension.value, delta, reason)


## Host: a sound, for everyone. Guests play it at the fighter it came from, if any.
func sound(id: String, at: Node3D, volume_db: float) -> void:
	if _relaying():
		_sound.rpc(id, _id_of(at) if at else -1, volume_db)


@rpc("authority", "call_remote", "unreliable")
func _sound(id: String, at: int, volume_db: float) -> void:
	Sfx.play(id, fighter(at), volume_db)


func rumble(seat: Seat, weak: float, strong: float, seconds: float) -> void:
	if is_host() and guests.has(seat.peer):
		_rumble.rpc_id(seat.peer, seat.slot, weak, strong, seconds)


@rpc("authority", "call_remote", "unreliable")
func _rumble(slot: int, weak: float, strong: float, seconds: float) -> void:
	var mine := Controls.local_seats()
	if slot < mine.size():
		mine[slot].rumble(weak, strong, seconds)
