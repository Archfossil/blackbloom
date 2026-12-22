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

var _next_fighter := 0
var _next_prop := 0
var _frame := 0
var _sent_enter := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(func(_id: int) -> void: pass)
	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(func() -> void: _drop("Couldn't reach the host."))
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
	Events.hit_resolved.connect(func(attacker: Node3D, victim: Node3D, result: int, at: Vector3) -> void:
		if _relaying():
			_hit.rpc(_id_of(attacker), _id_of(victim), result, at))
	Tension.changed.connect(func(_value: float, delta: float, reason: String) -> void:
		if _relaying() and not reason.is_empty():
			_tension_note.rpc(delta, reason))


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
	role = Role.OFFLINE
	level = null


func _on_connected() -> void:
	_hello.rpc_id(1, Controls.local_seats().size())
	joined_game.emit()


func _drop(reason: String) -> void:
	var was := role
	leave()
	if was == Role.GUEST:
		left_game.emit(reason)


func _on_peer_left(id: int) -> void:
	if not is_host() or not guests.has(id):
		return
	guests.erase(id)
	Controls.set_remote_seats(id, 0)
	guests_changed.emit()


## A guest says hello with how many of them are playing there.
@rpc("any_peer", "call_remote", "reliable")
func _hello(seats: int) -> void:
	if not is_host():
		return
	var id := multiplayer.get_remote_sender_id()
	guests[id] = clampi(seats, 1, 4)
	Controls.set_remote_seats(id, guests[id])
	guests_changed.emit()
	if level and level.ready_to_play and _mirrored(level):
		_send_enter(id)
	else:
		_wait.rpc_id(id, "The host is on their way. You'll join them in the next dungeon.")


# --- Levels ---

## Only dungeons are played online, for now: the road and the towns are the host's.
static func _mirrored(l: NodeLevel) -> bool:
	return not l is JourneyLevel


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


## Host: the level is over. Guests wait for the next.
func end_level(text := "The host is choosing the way on.") -> void:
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
	var message := {"info": level.info, "run": Run.net_snapshot(), "tension": Tension.value, "phase": level.phase, "roster": entries}
	if peer:
		_enter.rpc_id(peer, message)
	else:
		_enter.rpc(message)


@rpc("authority", "call_remote", "reliable")
func _enter(message: Dictionary) -> void:
	roster = message.roster
	enter_requested.emit(message)


@rpc("authority", "call_remote", "reliable")
func _wait(text: String) -> void:
	level = null
	wait_requested.emit(text)


## Guest: the level is built. Out with what it spawned, in with the host's fighters.
func mirror(l: NodeLevel) -> void:
	for f: Fighter in l.get_tree().get_nodes_in_group("fighters"):
		if l.is_ancestor_of(f):
			f.remove_from_group("fighters")
			f.queue_free()
	l.heroes.clear()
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


## What each of a guest's players sees of their own: who they drive or watch, and their prompts.
func _yours(peer: int) -> Array:
	var out: Array = []
	for p in level.players:
		if p.seat.is_remote() and p.seat.peer == peer:
			var risk := {}
			for friend: Fighter in p.at_risk:
				risk[friend.net_id] = p.at_risk[friend]
			out.append([p.seat.slot, _id_of(p.fighter) if is_instance_valid(p.fighter) else -1,
				_id_of(p.watching) if p.watching else -1, p.away, p.prompt, p.hold_progress, risk])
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


@rpc("authority", "call_remote", "unreliable")
func _hit(attacker: int, victim: int, result: int, at: Vector3) -> void:
	Events.hit_resolved.emit(fighter(attacker), fighter(victim), result, at)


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
