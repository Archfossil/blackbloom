class_name PlayerController
extends Node
## Turns one human's input into Intent for one fighter, and owns that human's camera and lock-on.
## Sharing a screen, there's one of these per player, each with its own seat and its own camera.

signal case_requested(player: PlayerController)

const LOCK_RANGE := 15.0
const PARLEY_RANGE := 8.0
const MOUSE_GUARD_FLICK := 14.0
const TAP_TIME := 0.25            ## let go of B sooner than this and it was a tap: next target
const SHIELD_HOLD := 0.2          ## with a shield on, hold X this long and it's raised; a tap still bashes

var level: NodeLevel
var seat: Seat = Controls.seats[0]
var fighter: Fighter
## Nobody left in here for you to drive: the camera follows someone else's hero.
var watching: Fighter
## Your controller dropped out: the AI has your hero until it's back.
var away := false
## Online, on a guest's machine: presses counted per action, and mouse flicks, for the host.
var presses := PackedInt32Array()
var flicks := 0
var flick_dir := -1
var camera := CameraRig.new()
var enabled := true              ## off while a menu or a conversation has the player's attention
var locked := false
var crouching := false
var sprinting := false

## What the interact button would do right now; the HUD reads this.
var prompt := ""
var hold_progress := 0.0
## Companions you could hit from here, or are about to: {Fighter: FriendlyFire.Risk}. The HUD reads this.
var at_risk := {}

var _lock_toggled := false
var _mouse_guard := Vector2.ZERO
var _interactable: Interactable
var _used_hold := false
## Everyone locked since you last locked on afresh. Changing target skips them.
var _indicated: Array[Fighter] = []
## How long B has been down, and whether this hold has given an order.
var _focus_time := 0.0
var _focus_used := false
var _picked := false             ## chose who, so LB no longer shows the picker until pressed again
## Something wants the interact button, which on a pad is also dodge.
var _claimed := false
## The press that closed a talk or a menu must not also dodge.
var _stale_press := false
var _x_held := -1.0               ## seconds X has been down, for someone with a shield; -1 when it's up
var _give_in := 0.0


func _ready() -> void:
	camera.seat = seat
	camera.shown = not seat.is_remote()
	presses.resize(Controls.BINDINGS.size())
	add_child(camera)


func take(next: Fighter) -> void:
	if is_instance_valid(fighter) and fighter.brain is AllyBrain and fighter != next:
		fighter.brain.active = true
	fighter = next
	watching = null
	if fighter.brain is AllyBrain:
		fighter.brain.active = false
	fighter.target = null
	_lock_toggled = false
	locked = false
	crouching = fighter.crouched
	sprinting = false
	camera.driving = true
	camera.follow(fighter)


## Watch another hero until you have one of your own again.
func watch(hero: Fighter) -> void:
	watching = hero
	locked = false
	at_risk = {}
	camera.driving = false
	camera.follow(hero)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not event is InputEventMouseMotion or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or not seat.owns_mouse():
		return
	if locked:
		# Flick the mouse to set your guard.
		_mouse_guard = (_mouse_guard + event.relative).limit_length(60.0)
	else:
		camera.turn(-event.relative.x * Controls.mouse_sensitivity, -event.relative.y * Controls.mouse_sensitivity)


## Your controller has gone: hand your hero to the AI.
func step_away() -> void:
	away = true
	locked = false
	at_risk = {}
	camera.look_target = null
	if is_instance_valid(fighter) and watching == null and fighter.brain is AllyBrain:
		fighter.brain.active = true


func _physics_process(delta: float) -> void:
	seat.poll()
	if level.mirror:
		_mirror(delta)
		return
	prompt = ""
	if away:
		prompt = "%s is disconnected. The AI has your hero until it's back" % PlayersScreen.device_name(seat.device)
		return
	if not is_instance_valid(fighter):
		return
	if watching:
		_watch(delta)
		return
	at_risk = FriendlyFire.at_risk(fighter) if enabled else {}
	for hero in level.party_fighters():
		if level.driver(hero) in [self, null]:
			hero.rig.risk = at_risk.get(hero, FriendlyFire.Risk.NONE)
	if enabled and level.ready_to_play and not _stale_press and seat.just_pressed("swap_hero"):
		if seat.pressed("modifier"):
			case_requested.emit(self)
		else:
			level.swap_hero(self)
	elif enabled and level.ready_to_play and seat.just_pressed("open_case"):
		case_requested.emit(self)
	if not enabled:
		_stale_press = true
		_focus_time = 0.0
		fighter.intent.crouch = crouching
		fighter.intent.shield = false
		_x_held = -1.0
		locked = false
		fighter.target = null
		return
	if not fighter.is_up():
		locked = false
		camera.look_target = null
		hold_progress = 0.0
		fighter.intent.shield = false
		_x_held = -1.0
		_crawl(delta)
		return
	_update_lock()
	_move()
	_guard(delta)
	_attack()
	if _stale_press:
		_stale_press = ["dodge", "interact", "focus"].any(func(a: String) -> bool: return seat.pressed(a))
		fighter.intent.dodge = false
		return
	_claimed = false
	_interact(delta)
	if _claimed and seat.just_pressed("interact"):
		fighter.intent.dodge = false
	_orders(delta)


## Online, on a guest's machine: the host runs the game. This steers your own camera and counts
## your presses; Net sends them, and the host's copy of this controller acts on them.
func _mirror(delta: float) -> void:
	var i := 0
	for action: String in Controls.BINDINGS:
		if seat.just_pressed(action):
			presses[i] += 1
		i += 1
	if watching or not is_instance_valid(fighter):
		var aim := seat.aim_vector()
		camera.turn(-aim.x * Controls.stick_sensitivity * delta, -aim.y * Controls.stick_sensitivity * 0.7 * delta)
		return
	locked = fighter.target != null
	camera.look_target = fighter.target
	if locked:
		if _mouse_guard.length() > MOUSE_GUARD_FLICK:
			flicks += 1
			flick_dir = Dir.from_vector(_mouse_guard, MOUSE_GUARD_FLICK)
			_mouse_guard = Vector2.ZERO
		_mouse_guard = _mouse_guard.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * delta))
	else:
		var aim := seat.aim_vector()
		camera.turn(-aim.x * Controls.stick_sensitivity * delta, -aim.y * Controls.stick_sensitivity * 0.7 * delta)


## Watching: swap moves on to the next hero still in here.
func _watch(delta: float) -> void:
	at_risk = {}
	var aim := seat.aim_vector()
	camera.turn(-aim.x * Controls.stick_sensitivity * delta, -aim.y * Controls.stick_sensitivity * 0.7 * delta)
	var still := level.heroes.filter(func(h: Fighter) -> bool: return not h.escaped and h.state != Fighter.State.DEAD)
	if still.is_empty():
		prompt = "Everyone is out"
		return
	if not watching in still:
		watch(still[0])
	var who := level.driver(watching)
	prompt = "Watching %s%s   [%s] someone else" % [watching.display_name, "" if who == null else " (player %d)" % (level.players.find(who) + 1), seat.label("swap_hero")]
	if enabled and seat.just_pressed("swap_hero"):
		watch(still[(still.find(watching) + 1) % still.size()])


## Down, but not out: drag yourself off, or take over someone still standing.
func _crawl(delta: float) -> void:
	if fighter.state != Fighter.State.DOWNED:
		return
	var stick := seat.move_vector()
	fighter.intent.move = Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, camera.heading())
	_guard(delta)
	if level.anyone_up():
		prompt = "Crawl clear, or [%s] take over another hero" % seat.label("swap_hero")
		return
	prompt = "Crawl for the door before they finish you. Hold [%s] to give in" % seat.label("interact")
	if not seat.pressed("interact"):
		_stale_press = false
		_give_in = 0.0
	elif not _stale_press:
		_give_in += delta / 1.5
		hold_progress = _give_in
		if _give_in >= 1.0:
			level.give_in()


func _move() -> void:
	var stick := seat.move_vector()
	var move := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, camera.heading())
	if seat.just_pressed("light_swap") or (seat.just_pressed("crouch") and seat.pressed("modifier")):
		Run.switch_light(level.heroes.find(fighter))
	elif seat.just_pressed("crouch"):
		crouching = not crouching
		sprinting = false
	if seat.just_pressed("sprint"):
		sprinting = true
		crouching = false
	# L3 is a click, so sprint sticks until you stop. Shift is a hold.
	if stick.length() < 0.4 or (not seat.is_pad() and not seat.pressed("sprint")):
		sprinting = false
	if locked:
		crouching = false
	fighter.intent.move = move
	fighter.intent.sprint = sprinting
	fighter.intent.crouch = crouching


func _guard(delta: float) -> void:
	var aim := seat.aim_vector()
	if locked:
		var dir := Dir.from_vector(aim)
		var flick := seat.take_flick() if seat.is_remote() else -1
		if flick >= 0:
			dir = flick
		if _mouse_guard.length() > MOUSE_GUARD_FLICK:
			dir = Dir.from_vector(_mouse_guard, MOUSE_GUARD_FLICK)
			_mouse_guard = Vector2.ZERO
		_mouse_guard = _mouse_guard.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * delta))
		fighter.intent.guard = dir
	elif seat.is_remote():
		camera.yaw = seat.yaw  # their camera, over there
		camera.pitch = seat.pitch
	else:
		camera.turn(-aim.x * Controls.stick_sensitivity * delta, -aim.y * Controls.stick_sensitivity * 0.7 * delta)


func _attack() -> void:
	fighter.intent.light = seat.just_pressed("light")
	fighter.intent.heavy = seat.just_pressed("heavy")
	fighter.intent.dodge = seat.just_pressed("dodge")
	if fighter.shield.is_empty():
		_x_held = -1.0
		if seat.just_pressed("special_1"):
			fighter.intent.special = 0
	else:
		_shield_button()
	if seat.just_pressed("special_2"):
		if seat.pressed("modifier") and fighter.cantrips.size() > 1:
			fighter.intent.cantrip = fighter.cantrip_at + 1  # LB + Y: the next cantrip on Y
		else:
			fighter.intent.special = 1
	fighter.intent.ability = -1 if ordering() else seat.ability_pressed()
	if locked:
		return
	fighter.intent.aim = camera.aim_point(fighter)
	var loosing := fighter.state == Fighter.State.WINDUP and fighter.attack.ranged
	if loosing or fighter.intent.light or fighter.intent.heavy or fighter.intent.special >= 0 or fighter.intent.ability >= 0:
		# Unlocked attacks go where you're looking.
		fighter.intent.face = Vector3.FORWARD.rotated(Vector3.UP, camera.yaw)


## X with a shield on: held, the shield is up; tapped, it's the special as ever.
func _shield_button() -> void:
	if seat.just_pressed("special_1"):
		_x_held = 0.0
	if _x_held >= 0.0:
		if seat.pressed("special_1"):
			_x_held += get_physics_process_delta_time()
		else:
			if _x_held < SHIELD_HOLD:
				fighter.intent.special = 0
			_x_held = -1.0
	fighter.intent.shield = _x_held >= SHIELD_HOLD


# --- Changing target and giving orders: both on B ---

## While B is down the D-Pad belongs to the party. The HUD reads this too.
func ordering() -> bool:
	return seat.pressed("focus") and not _stale_press


## With LB held as well, it picks who the orders are for.
func picking() -> bool:
	return ordering() and seat.pressed("modifier") and not _picked


func _orders(delta: float) -> void:
	if not seat.pressed("modifier"):
		_picked = false
	if ordering():
		if _focus_time == 0.0:
			level.squad.refresh_selected()
		_focus_time += delta
		for i in 4:
			if seat.just_pressed(Controls.ABILITY_ACTIONS[i]):
				_focus_used = true
				if picking():
					_picked = level.squad.pick(i)
				else:
					level.squad.give(Squad.MENU[i])
		return
	if locked and not _focus_used and _focus_time > 0.0 and _focus_time <= TAP_TIME:
		fighter.target = _next_target()
		camera.look_target = fighter.target
	_focus_time = 0.0
	_focus_used = false


# --- Lock-on ---

func _update_lock() -> void:
	if seat.just_pressed("lock_toggle") or (Controls.lock_is_toggle and seat.just_pressed("lock_on")):
		_lock_toggled = not _lock_toggled
	var want := _lock_toggled or (not Controls.lock_is_toggle and seat.pressed("lock_on"))
	if not want:
		fighter.target = null
		locked = false
		camera.look_target = null
		return
	if not locked:
		_indicated.clear()
	if not _lock_is_good(fighter.target):
		fighter.target = _best_target()
	if fighter.target and not fighter.target in _indicated:
		_indicated.append(fighter.target)
	if fighter.target == null:
		_lock_toggled = false
	locked = fighter.target != null
	camera.look_target = fighter.target


func _lock_is_good(foe: Fighter) -> bool:
	return is_instance_valid(foe) and foe.is_up() and not foe.pacified and fighter.flat_distance(foe) < LOCK_RANGE + 2.0


func _candidates() -> Array[Fighter]:
	var out: Array[Fighter] = []
	for foe in AbilityRunner.foes_within(fighter, LOCK_RANGE):
		if fighter.can_see(foe.chest()):
			out.append(foe)
	return out


func _best_target() -> Fighter:
	var look := Vector3.FORWARD.rotated(Vector3.UP, camera.yaw)
	var best: Fighter = null
	var best_score := INF
	for foe in _candidates():
		var to := foe.global_position - fighter.global_position
		to.y = 0.0
		var score := to.length() + look.angle_to(to) * 5.0
		if score < best_score:
			best_score = score
			best = foe
	return best


## The nearest foe you haven't locked yet. Once you've been round them all, it starts again.
func _next_target() -> Fighter:
	var now := fighter.target
	var others := _candidates().filter(func(f: Fighter) -> bool: return f != now)
	if others.is_empty():
		return now
	var fresh := others.filter(func(f: Fighter) -> bool: return not f in _indicated)
	if fresh.is_empty():
		_indicated = [now]
		fresh = others
	fresh.sort_custom(func(a: Fighter, b: Fighter) -> bool: return fighter.flat_distance(a) < fighter.flat_distance(b))
	Sfx.play("tick")
	return fresh[0]


# --- Interact ---

func _interact(delta: float) -> void:
	var key := seat.label("interact")
	var pressed := seat.just_pressed("interact")
	if not seat.pressed("interact"):
		_used_hold = false
	# A friend bleeding at your feet comes first, then talking: those are the things on a timer.
	var fallen := _fallen_ally() if fighter.carrying == null else null
	var dying := fallen != null and not fallen.stable and not locked
	var pack := _parley_candidate() if not dying else null
	if pack and not (locked and Tension.fighting):
		_claimed = true
		prompt = "[%s] Parley with the %s" % [key, Enemies.PEOPLE[pack.race]]
		if pressed:
			level.start_parley(pack, fighter)
		return
	if locked:
		if _nearest_interactable() is DungeonDoor:
			prompt = "Let go of lock-on to use the door"
		return
	if fighter.carrying and not _nearest_interactable() is DungeonDoor:
		_claimed = true
		hold_progress = 0.0
		prompt = "[%s] Put %s down (porters wait at the entrance)" % [key, fighter.carrying.display_name]
		if pressed:
			fighter.put_down()
		return
	if fallen and fallen.carriable():
		_claimed = true
		hold_progress = 0.0
		prompt = "[%s] Carry %s" % [key, fallen.display_name + ("'s body" if fallen.body_left() else "")]
		if pressed:
			fighter.pick_up(fallen)
		return
	if fallen:
		_claimed = true
		prompt = "[%s] Hold to stabilize %s" % [key, fallen.display_name]
		if seat.pressed("interact") and fighter.state != Fighter.State.STAGGER:
			fallen.tend(delta, fighter)
		else:
			fallen.tended = 0.0
		hold_progress = fallen.tended if not fallen.stable else 0.0
		return
	var before := _interactable
	_interactable = _nearest_interactable()
	if _interactable:
		_claimed = true
		prompt = "[%s] %s" % [key, _interactable.prompt_for(fighter)]
		var seconds := _interactable.seconds_for(fighter) * (fighter.feature("fast_hands") if fighter.feature("fast_hands") > 0.0 else 1.0)
		if fighter.state == Fighter.State.STAGGER or _interactable != before:
			hold_progress = 0.0  # being hit, or moving to another thing, starts you over
		if seconds <= 0.0:
			if pressed:
				_interactable.use(fighter)
		elif seat.pressed("interact") and not _used_hold:
			hold_progress += delta / seconds
			if hold_progress >= 1.0:
				hold_progress = 0.0
				_used_hold = true
				_interactable.use(fighter)
		else:
			hold_progress = 0.0
		return
	hold_progress = 0.0


func _parley_candidate() -> Pack:
	for pack in level.packs:
		if not pack.will_talk():
			continue
		var head := pack.leader()
		if fighter.flat_distance(head) < PARLEY_RANGE and fighter.can_see(head.chest()) \
				and _in_view(head.global_position):
			return pack
	return null


func _in_view(point: Vector3) -> bool:
	var to := point - fighter.global_position
	to.y = 0.0
	return Vector3.FORWARD.rotated(Vector3.UP, camera.yaw).dot(to.normalized()) > 0.5


## Whoever is still bleeding comes before whoever only needs carrying, and the living before the dead.
func _fallen_ally() -> Fighter:
	var best: Fighter = null
	for hero in level.party_fighters():
		if hero != fighter and (hero.needs_help() or hero.body_left()) and fighter.flat_distance(hero) < 2.0 \
				and (best == null or level._sooner(hero, best)):
			best = hero
	return best


func _nearest_interactable() -> Interactable:
	var best: Interactable = null
	var best_d := INF
	for thing: Interactable in get_tree().get_nodes_in_group("interactables"):
		if not thing.can_use(fighter):
			continue
		var d := thing.global_position.distance_to(fighter.global_position)
		if d < thing.radius and d < best_d:
			best = thing
			best_d = d
	return best
