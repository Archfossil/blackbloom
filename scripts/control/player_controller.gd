class_name PlayerController
extends Node
## Turns one human's input into Intent for one fighter, and owns that human's camera and lock-on.
## Sharing a screen, there's one of these per player, each with its own seat and its own camera.

signal case_requested(player: PlayerController)
## A player asked for the road chart: M, or Menu with the modifier held.
signal chart_wanted(player: PlayerController)

const LOCK_RANGE := 15.0
const PARLEY_RANGE := 8.0
const MOUSE_GUARD_FLICK := 14.0
const TAP_TIME := 0.25            ## let go of B sooner than this and it was a tap: next target
const SHIELD_HOLD := 0.2          ## with a shield on, hold X this long and it's raised; a tap still bashes

var level: NodeLevel
var seat: Seat = Controls.seats[0]
## Who you drive right now: your own hero, or whoever leads the marching order while all is quiet.
var fighter: Fighter
## The hero you are. Every fight starts with you as them.
var own: Fighter
## Driving the one in front of the marching order, not your own hero.
var leading := false
var _calm := 0.0
var _told_lead := false
## Any of these, pressed while someone else leads, hands you back your own hero at once.
const SNAP_BACK: Array[String] = ["light", "heavy", "special_1", "special_2", "lock_on", "lock_toggle",
	"ability_up", "ability_right", "ability_down", "ability_left"]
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
## Searching: seconds of keeping still, crouched, before the search turns things up.
var _search_left := 0.0
const SEARCH_TIME := 1.5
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
var _soothing: Pack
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


## as_point: walking the one in front for a while, as yourself still.
func take(next: Fighter, as_point := false) -> void:
	if is_instance_valid(fighter) and fighter.brain is AllyBrain and fighter != next:
		fighter.brain.active = true
	fighter = next
	if not as_point:
		own = next
		leading = false
	camera.wide = as_point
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


## The marching order: out of a fight, the one in front leads and you walk them. A fight, a blow,
## or reaching for a weapon or a move gives you back your own hero.
func _march(delta: float) -> void:
	if leading:
		var pressed := SNAP_BACK.any(func(action: String) -> bool: return seat.just_pressed(action)) \
			or seat.just_pressed("swap_hero")
		if pressed or not level.calm() or not is_instance_valid(own) or not own.is_up() or not fighter.is_up() \
				or level.point_man(self) != fighter:
			stop_leading()
		return
	if not enabled or not level.ready_to_play or fighter != own or not own.is_up() or not level.calm():
		_calm = 0.0
		return
	_calm += delta
	var point := level.point_man(self)
	if _calm >= NodeLevel.CALM_TO_LEAD and point and point != own:
		var me := own
		take(point, true)
		own = me
		leading = true
		level._update_leaders()
		if not _told_lead:
			_told_lead = true
			Events.say("%s walks first. A fight gives you back %s." % [point.display_name, own.display_name], Color("d8b65a"))


func stop_leading() -> void:
	if not leading:
		return
	leading = false
	_calm = 0.0
	if is_instance_valid(own):
		take(own)
	level._update_leaders()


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
	_march(delta)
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
	elif enabled and level.ready_to_play and (seat.just_pressed("road_chart") or seat.is_pad() and seat.pressed("modifier") and seat.just_pressed("pause")):
		chart_wanted.emit(self)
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
	if prompt.is_empty() and not locked and not ordering() and level is JourneyLevel:
		prompt = (level as JourneyLevel).orders_prompt(self)  # a tap of B at the wagon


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


## Seconds the light button is held to douse the light, or light it again.
const DOUSE_HOLD := 0.4
var _light_held := -1.0


func _move() -> void:
	var stick := seat.move_vector()
	var move := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, camera.heading())
	if seat.just_pressed("light_swap") or (seat.just_pressed("crouch") and seat.pressed("modifier")):
		_light_held = 0.0  # a tap switches the light on letting go; a hold douses it or lights it again
	elif _light_held >= 0.0:
		if seat.pressed("light_swap") or (seat.pressed("crouch") and seat.pressed("modifier")):
			_light_held += get_physics_process_delta_time()
			if _light_held >= DOUSE_HOLD:
				_light_held = -1.0
				Run.douse_or_relight(level.heroes.find(fighter))
		else:
			_light_held = -1.0
			Run.switch_light(level.heroes.find(fighter))
	elif seat.just_pressed("crouch"):
		crouching = not crouching
		sprinting = false
		# Crouching with no fight on is a search, if you keep still for it.
		_search_left = SEARCH_TIME if crouching and not Tension.fighting else 0.0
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
	_search(stick)


func _search(stick: Vector2) -> void:
	if _search_left <= 0.0:
		return
	if not crouching or stick.length() > 0.2 or Tension.fighting:
		_search_left = 0.0
		return
	_search_left -= get_physics_process_delta_time()
	if _search_left <= 0.0:
		level.search(fighter)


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
	elif not locked and not _focus_used and _focus_time > 0.0 and _focus_time <= TAP_TIME and level is JourneyLevel:
		(level as JourneyLevel).ask_orders(self)  # a tap of B at the wagon: the Caravan's orders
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
		prompt = ("[%s] Wake the %s, and talk" if pack.leader().has_meta("dozing") else "[%s] Parley with the %s") % [key, Enemies.PEOPLE[pack.race]]
		if pressed:
			level.start_parley(pack, fighter)
		return
	var beaten := _kneeling_candidate() if not dying and not Tension.fighting else null
	if beaten:
		_claimed = true
		prompt = "[%s] Decide what becomes of the %s" % [key, Enemies.PEOPLE[beaten.race]]
		if pressed:
			level.start_verdict(beaten, fighter)
		return
	if _ride_prompt(key, delta):
		return
	if not dying and fighter.carrying == null and _beast_prompt(key, pressed, delta):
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
	if fallen and fallen.state == Fighter.State.DOWNED and not Alchemy.for_fallen(fighter).is_empty():
		_claimed = true
		prompt = "[%s] Hold to pour a %s into %s" % [key, Alchemy.for_fallen(fighter).name, fallen.display_name]
		_hold_for(delta, Alchemy.DRINK_SECONDS, func() -> void: Alchemy.pour(fighter, fallen))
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
	var body := _harvest_candidate()
	if body:
		_claimed = true
		prompt = "[%s] Hold to harvest the %s (%s)" % [key, body.display_name, Alchemy.HARVEST_SKILL]
		if body != _harvesting:
			hold_progress = 0.0
			_harvesting = body
		_hold_for(delta, Alchemy.HARVEST_SECONDS, func() -> void: Alchemy.harvest(fighter, body))
		return
	hold_progress = 0.0


## A slain monster within reach that can be cut for Affinity Materials, once the fight is over (Alchemy).
var _harvesting: Fighter = null


func _harvest_candidate() -> Fighter:
	if Tension.fighting or not fighter.is_up() or fighter.carrying != null or Mounts.riding(fighter):
		return null
	var best: Fighter = null
	for other: Fighter in level.get_tree().get_nodes_in_group("fighters"):
		if Alchemy.harvestable(other) and fighter.flat_distance(other) < Alchemy.HARVEST_REACH \
				and (best == null or fighter.flat_distance(other) < fighter.flat_distance(best)):
			best = other
	return best


## Horses (Mounts): hold beside your own to get up, and hold in the saddle to get down. Anything else in
## reach is used from the saddle instead.
func _ride_prompt(key: String, delta: float) -> bool:
	if Mounts.riding(fighter):
		if _nearest_interactable() != null:
			return false
		_claimed = true
		prompt = "[%s] Hold to get down from %s" % [key, fighter.mount.display_name]
		return _ride_hold(delta, func() -> void: Mounts.dismount(fighter))
	var horse := fighter.horse
	if not is_instance_valid(horse) or not horse.is_up() or fighter.carrying != null or not fighter.is_up() \
			or fighter.flat_distance(horse) > Mounts.MOUNT_REACH:
		return false
	_claimed = true
	prompt = "[%s] Hold to get up on %s" % [key, horse.display_name]
	return _ride_hold(delta, func() -> void: Mounts.mount_up(fighter, horse))


func _ride_hold(delta: float, done: Callable) -> bool:
	return _hold_for(delta, Mounts.MOUNT_SECONDS, done)


## Holding interact for this long does it. Being hit starts you over.
func _hold_for(delta: float, seconds: float, done: Callable) -> bool:
	if fighter.state == Fighter.State.STAGGER:
		hold_progress = 0.0
	elif seat.pressed("interact") and not _used_hold:
		hold_progress += delta / seconds
		if hold_progress >= 1.0:
			hold_progress = 0.0
			_used_hold = true
			done.call()
	else:
		hold_progress = 0.0
	return true


## Beasts and treats (Beasts): a Ranger holds to soothe a pack, a Master of Hounds bonds with one that
## was, and anyone can throw a treat to keep beasts busy. True if one of them has the button.
func _beast_prompt(key: String, pressed: bool, delta: float) -> bool:
	var soothe := _soothe_candidate()
	if soothe:
		_claimed = true
		var treat := Beasts.treat_for(soothe.race)
		prompt = "[%s] Hold to kneel and offer %s to the %s (%s, DC %d)" % [key, treat, Enemies.PEOPLE[soothe.race], Beasts.SKILL, Beasts.dc(soothe)]
		if fighter.state == Fighter.State.STAGGER or soothe != _soothing:
			hold_progress = 0.0
		_soothing = soothe
		if seat.pressed("interact") and not _used_hold:
			fighter.intent.crouch = true
			hold_progress += delta / Beasts.SOOTHE_TIME
			if hold_progress >= 1.0:
				hold_progress = 0.0
				_used_hold = true
				_soothing = null
				var why := level.soothe(soothe, fighter)
				if not why.is_empty():
					Events.say(why, Color("c9a24b"))
		else:
			hold_progress = 0.0
		return true
	_soothing = null
	var friend := _bond_candidate()
	if friend:
		_claimed = true
		hold_progress = 0.0
		prompt = "[%s] Bond with the %s: it walks with you%s" % [key, friend.display_name.to_lower(),
			", and %s goes to the stable" % fighter.beast.display_name if is_instance_valid(fighter.beast) and fighter.beast.state != Fighter.State.DEAD else ""]
		if pressed:
			level.bond(friend, fighter)
		return true
	var hungry := _toss_candidate()
	if hungry:
		_claimed = true
		hold_progress = 0.0
		prompt = "[%s] Throw %s to the %s" % [key, Beasts.treat_for(hungry.race), Enemies.PEOPLE[hungry.race]]
		if pressed:
			level.toss_treat(hungry, fighter)
		return true
	return false


## A beast pack that hasn't come to blows, that this Ranger has the treat for and can see.
func _soothe_candidate() -> Pack:
	if not Beasts.is_ranger(fighter):
		return null
	for pack in level.packs:
		if pack.parley_spent or not pack.state in [Pack.State.CALM, Pack.State.WARY] or not Beasts.soothable(pack) \
				or not Beasts.has_treat(fighter, pack.race):
			continue
		var head := pack.leader()
		if not head.lurking and fighter.flat_distance(head) < Beasts.SOOTHE_RANGE and fighter.can_see(head.chest()) and _in_view(head.global_position):
			return pack
	return null


## A soothed beast beside a Master of Hounds, while its pack hasn't given one up yet.
func _bond_candidate() -> Fighter:
	if not Beasts.is_master(fighter.data):
		return null
	for pack in level.packs:
		if not pack.soothed or pack.bonded:
			continue
		for member in pack.members:
			if member.is_up() and member.visible and Beasts.bondable(member) and fighter.flat_distance(member) < Beasts.BOND_REACH:
				return member
	return null


## Beasts that would stop for a treat in your pack: any but the soothed, in throwing range.
func _toss_candidate() -> Pack:
	for pack in level.packs:
		if pack.soothed or pack.state in [Pack.State.PACIFIED, Pack.State.GONE] or not Beasts.soothable(pack) or not Beasts.has_treat(fighter, pack.race):
			continue
		for member in pack.active_members():
			if not member.lurking and not member.has_effect("eating") and fighter.flat_distance(member) < Beasts.TOSS_RANGE \
					and fighter.can_see(member.chest()) and _in_view(member.global_position):
				return pack
	return null


func _parley_candidate() -> Pack:
	for pack in level.packs:
		if not pack.will_talk():
			continue
		var head := pack.leader()
		if fighter.flat_distance(head) < PARLEY_RANGE and fighter.can_see(head.chest()) \
				and _in_view(head.global_position):
			return pack
	return null


## A pack on its knees, within arm's reach of a word.
func _kneeling_candidate() -> Pack:
	for pack in level.packs:
		if pack.yielded and pack.kneeling().any(func(m: Fighter) -> bool: return fighter.flat_distance(m) < 3.0):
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
		if hero != fighter and (hero.needs_help() and not (hero.is_beast() and hero.stable) or hero.body_left()) and fighter.flat_distance(hero) < 2.0 \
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
		if d < thing.radius and d + thing.yields < best_d:
			best = thing
			best_d = d + thing.yields
	return best
