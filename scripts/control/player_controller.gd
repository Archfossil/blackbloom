class_name PlayerController
extends Node
## Turns one human's input into Intent for one fighter, and owns that human's camera and lock-on.
## Co-op later = one of these per player.

const LOCK_RANGE := 15.0
const PARLEY_RANGE := 8.0
const MOUSE_GUARD_FLICK := 14.0

var level: NodeLevel
var fighter: Fighter
var camera := CameraRig.new()
var enabled := true              ## off while a menu or a conversation has the player's attention
var locked := false
var crouching := false
var sprinting := false

## What the interact button would do right now; the HUD reads this.
var prompt := ""
var hold_progress := 0.0

var _lock_toggled := false
var _mouse_guard := Vector2.ZERO
var _interactable: Interactable
var _used_hold := false


func _ready() -> void:
	add_child(camera)


func take(next: Fighter) -> void:
	if is_instance_valid(fighter) and fighter.brain is AllyBrain:
		fighter.brain.active = true
	fighter = next
	if fighter.brain is AllyBrain:
		fighter.brain.active = false
	fighter.target = null
	_lock_toggled = false
	locked = false
	crouching = fighter.crouched
	sprinting = false
	camera.follow(fighter)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not event is InputEventMouseMotion or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if locked:
		# Flick the mouse to set your guard.
		_mouse_guard = (_mouse_guard + event.relative).limit_length(60.0)
	else:
		camera.turn(-event.relative.x * Controls.mouse_sensitivity, -event.relative.y * Controls.mouse_sensitivity)


func _physics_process(delta: float) -> void:
	prompt = ""
	if not is_instance_valid(fighter):
		return
	if not enabled:
		fighter.intent.crouch = crouching
		locked = false
		fighter.target = null
		return
	if not fighter.is_up():
		locked = false
		return
	_update_lock()
	_move()
	_guard(delta)
	_attack()
	_interact(delta)


func _move() -> void:
	var stick := Controls.move_vector()
	var move := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, camera.yaw)
	if Input.is_action_just_pressed("crouch"):
		crouching = not crouching
		sprinting = false
	if Input.is_action_just_pressed("sprint"):
		sprinting = true
		crouching = false
	# L3 is a click, so sprint sticks until you stop. Shift is a hold.
	if stick.length() < 0.4 or (not Controls.using_pad and not Input.is_action_pressed("sprint")):
		sprinting = false
	if locked:
		crouching = false
	fighter.intent.move = move
	fighter.intent.sprint = sprinting
	fighter.intent.crouch = crouching


func _guard(delta: float) -> void:
	var aim := Controls.aim_vector()
	if locked:
		var dir := Dir.from_vector(aim)
		if _mouse_guard.length() > MOUSE_GUARD_FLICK:
			dir = Dir.from_vector(_mouse_guard, MOUSE_GUARD_FLICK)
			_mouse_guard = Vector2.ZERO
		_mouse_guard = _mouse_guard.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * delta))
		fighter.intent.guard = dir
	else:
		camera.turn(-aim.x * Controls.stick_sensitivity * delta, -aim.y * Controls.stick_sensitivity * 0.7 * delta)


func _attack() -> void:
	fighter.intent.light = Input.is_action_just_pressed("light")
	fighter.intent.heavy = Input.is_action_just_pressed("heavy")
	fighter.intent.dodge = Input.is_action_just_pressed("dodge")
	if Input.is_action_just_pressed("special_1"):
		fighter.intent.special = 0
	elif Input.is_action_just_pressed("special_2"):
		fighter.intent.special = 1
	fighter.intent.ability = Controls.ability_pressed()
	if locked:
		return
	fighter.intent.aim = camera.aim_point(fighter)
	var loosing := fighter.state == Fighter.State.WINDUP and fighter.attack.ranged
	if loosing or fighter.intent.light or fighter.intent.heavy or fighter.intent.special >= 0 or fighter.intent.ability >= 0:
		# Unlocked attacks go where you're looking.
		fighter.intent.face = Vector3.FORWARD.rotated(Vector3.UP, camera.yaw)


# --- Lock-on ---

func _update_lock() -> void:
	if Input.is_action_just_pressed("lock_toggle") or (Controls.lock_is_toggle and Input.is_action_just_pressed("lock_on")):
		_lock_toggled = not _lock_toggled
	var want := _lock_toggled or (not Controls.lock_is_toggle and Input.is_action_pressed("lock_on"))
	if not want:
		fighter.target = null
		locked = false
		camera.look_target = null
		return
	if not _lock_is_good(fighter.target):
		fighter.target = _best_target()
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


## Cycle left to right across the screen, so repeated presses are predictable.
func swap_target() -> void:
	var list := _candidates()
	if list.size() < 2:
		return
	var look := Vector3.FORWARD.rotated(Vector3.UP, camera.yaw)
	list.sort_custom(func(a: Fighter, b: Fighter) -> bool:
		var pa := look.signed_angle_to(a.global_position - fighter.global_position, Vector3.UP)
		var pb := look.signed_angle_to(b.global_position - fighter.global_position, Vector3.UP)
		return pa > pb)
	fighter.target = list[(list.find(fighter.target) + 1) % list.size()]
	camera.look_target = fighter.target
	Sfx.play("tick")


# --- Interact ---

func _interact(delta: float) -> void:
	var key := Controls.label("interact")
	var pressed := Input.is_action_just_pressed("interact")
	if not Input.is_action_pressed("interact"):
		_used_hold = false
	# Talking comes first: it is the one thing on a timer.
	var pack := _parley_candidate()
	if pack:
		prompt = "[%s] Parley with the %s" % [key, "goblins" if pack.race == "goblin" else "orcs"]
		if pressed:
			level.start_parley(pack, fighter)
		return
	if locked:
		if pressed:
			swap_target()
		if _nearest_interactable() is DungeonDoor:
			prompt = "Let go of lock-on to use the door"
		return
	var fallen := _fallen_ally()
	if fallen:
		prompt = "[%s] Hold to raise %s" % [key, fallen.display_name]
		if Input.is_action_pressed("interact"):
			fallen.revive_progress += delta / 2.5
			hold_progress = fallen.revive_progress
			if fallen.revive_progress >= 1.0:
				fallen.revive()
				hold_progress = 0.0
		else:
			fallen.revive_progress = 0.0
			hold_progress = 0.0
		return
	var before := _interactable
	_interactable = _nearest_interactable()
	if _interactable:
		prompt = "[%s] %s" % [key, _interactable.prompt_for(fighter)]
		var seconds := _interactable.seconds_for(fighter)
		if fighter.state == Fighter.State.STAGGER or _interactable != before:
			hold_progress = 0.0  # being hit, or moving to another thing, starts you over
		if seconds <= 0.0:
			if pressed:
				_interactable.use(fighter)
		elif Input.is_action_pressed("interact") and not _used_hold:
			hold_progress += delta / seconds
			if hold_progress >= 1.0:
				hold_progress = 0.0
				_used_hold = true
				_interactable.use(fighter)
		else:
			hold_progress = 0.0
		return
	hold_progress = 0.0
	if pressed:
		level.signal_partner()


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


func _fallen_ally() -> Fighter:
	for hero in level.party_fighters():
		if hero != fighter and hero.state == Fighter.State.DOWNED and fighter.flat_distance(hero) < 2.0:
			return hero
	return null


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
