class_name EnemyBrain
extends Brain
## A denizen: wanders, notices, challenges, fights, runs.
## Most groups would rather shout a challenge than die. That pause is the player's window to parley.

enum Mood { IDLE, SUSPICIOUS, WARY, COMBAT, FLEEING, PACIFIED }

const SIGHT_RANGE := 17.0
const FOV_DOT := 0.3
const NOTICE_RATE := 1.5
const FORGET_RATE := 0.18
const LOSE_AFTER := 5.0
const YIELD_CHANCE := 0.6         ## a badly hurt bandit gives up, unless their leader stands
const MERCY := 1.5                ## seconds after the last hero falls before the killing starts
const KILLING_REACH := 1.3
const CHARGE_RANGE := Vector2(3.5, 9.0)
## Keeps Its Distance: a Skeleton Archer backs off from anyone this near before it shoots...
const KEEP_AWAY := 2.5
const BACK_OFF_MOST := 1.5        ## ...for this many seconds, then draws its knife until there's room again
const ROOM_AGAIN := 4.0
const BRIGHT := 4.5        ## a lit lantern's bright light, which the light-shy Bloom-taken won't step into...
const BALK_MOST := 4.0     ## ...for this many seconds, or once they're hurt
const TORCH_BRIGHT := 7.0  ## a held torch throws it further
const HURL_FROM := 7.0     ## a hurler throws at anyone further off than this, and clubs anyone nearer

var pack: Pack
var mood := Mood.IDLE
var awareness := 0.0             ## 0-1. At 1 you have been made.
var patrol: Array[Vector3] = []

var _focus: Fighter
var _last_seen := Vector3.ZERO
var _unseen := 0.0
var _taunted_by: Fighter
var _taunt_time := 0.0
var _patrol_index := 0
var _wait := 0.0
var _perceive := 0.0
var _flee_time := 0.0
var _home := Vector3.ZERO
var _look := Vector3.ZERO
var _nerve_tested := false
var _charge_wait := 0.0
var _backing := 0.0
var _balked := 0.0
var _mercy := MERCY
## The Fallen Saint: who it's sworn against, and who has hurt it how much (the Vow passes to the worst).
var sworn: Fighter
var hurt_by := {}
## The Stone Warden: how long its foe has been out of sight or far off.
var _walled := 0.0
var _gnaw := 0.0
const GNAW_EVERY := 2.0           ## seconds between a beast's blows on the wagon

const WAKES_WITHIN := {false: 2.0, true: 3.2}   ## how near a dormant one lets you come; true: a lurker
const WAKING_NOISE := 12.0        ## footsteps don't wake it. Fights, bells and falling stone do.
var dormant := false:            ## stands still until disturbed
	set(value):
		dormant = value
		fighter.lurking = value and fighter.data.get("lurks", false)


func _init(p_fighter: Fighter, p_level: NodeLevel, p_pack: Pack) -> void:
	super(p_fighter, p_level)
	pack = p_pack
	var d := p_fighter.data
	block_chance = d.block
	parry_chance = d.parry
	react_time = d.react
	heavy_chance = d.heavy
	rest_range = Vector2(d.rest[0], d.rest[1])
	dir_weights = d.dirs
	dormant = d.get("dormant", false)


func _ready() -> void:
	_home = fighter.global_position
	_wait = rng.randf_range(1.0, 5.0)
	_perceive = rng.randf() * 0.1
	Events.noise.connect(_on_noise)
	fighter.attacked_by.connect(_on_attacked)


func is_unaware() -> bool:
	return mood == Mood.IDLE or mood == Mood.SUSPICIOUS


func _physics_process(delta: float) -> void:
	if not fighter.is_up() or fighter.has_effect("sleep"):
		return
	_taunt_time -= delta
	if dormant:
		_wait_for_you()
		return
	if (fighter.has_effect("commanded_flee") or fighter.has_effect("frightened")) and is_instance_valid(fighter.commanded_by):
		# Command: Flee, or Destroy the Profane. It runs from whoever said so.
		fighter.target = null
		var away := fighter.global_position - fighter.commanded_by.global_position
		away.y = 0.0
		fighter.intent.move = away.normalized()
		fighter.intent.sprint = true
		return
	if fighter.has_effect("calmed"):
		# Heady Scent, Calming Presence: it holds back until someone hurts it.
		fighter.target = null
		fighter.intent.move = Vector3.ZERO
		return
	if fighter.has_effect("eating"):
		# A thrown treat (Beasts.toss): nothing else matters for a few seconds.
		fighter.target = null
		var at: Vector3 = fighter.get_meta("treat_at", fighter.global_position)
		if steer_to(at, 0.7):
			fighter.intent.face = at - fighter.global_position
		return
	if pack.state == Pack.State.PARLEY:
		fighter.target = null
		if pack.speaker:
			fighter.intent.face = pack.speaker.global_position - fighter.global_position
		return
	if mood < Mood.COMBAT:
		_perceive -= delta
		if _perceive <= 0.0:
			_perceive = 0.1
			_look_around(0.1)
	match mood:
		Mood.IDLE: _idle(delta)
		Mood.SUSPICIOUS: _investigate(delta)
		Mood.WARY: _stand_off()
		Mood.COMBAT: _combat(delta)
		Mood.FLEEING: _run(delta)
		Mood.PACIFIED:
			fighter.target = null
			if not fighter.has_effect("kneeling"):
				steer_to(_home, 0.8)


# --- Senses ---

## Anyone who comes too close wakes it. Someone sharp-eyed sees a lurker first, as they would a trap.
func _wait_for_you() -> void:
	for hero in level.party_fighters():
		if not hero.is_up():
			continue
		var gap := fighter.flat_distance(hero)
		if gap < WAKES_WITHIN[fighter.lurking] and not hero.has_effect("vanish"):
			if fighter.lurking:
				Events.say("The floor moves!", Color("c2452d"))
			pack.turn_hostile(hero)
			return
		if fighter.lurking and (gap < Heritage.senses(hero) or Trap.looks_out(hero) and gap < Trap.sight(hero) and hero.can_see(fighter.global_position + Vector3.UP * 0.4)):  # Keensense, Tremorsense
			Events.say("%s sees the stain on the floor breathe" % hero.display_name, Color("9a6cc0"))
			dormant = false
			_wait = 30.0
			return


func _look_around(step: float) -> void:
	var best := 0.0
	for hero in level.party_fighters():
		if not hero.is_up() and not (pack.state == Pack.State.HOSTILE and _is_prey(hero)):
			continue
		var gain := _sight_gain(hero)
		if gain > best:
			best = gain
			_focus = hero
	if best > 0.0:
		awareness += best * step
		_last_seen = _focus.global_position
		if awareness > 0.45 and mood == Mood.IDLE:
			_become_suspicious(_focus.global_position)
		if awareness >= 1.0:
			awareness = 1.0
			if mood != Mood.WARY:
				pack.notice(self, _focus)
	elif mood != Mood.WARY:
		awareness = maxf(awareness - FORGET_RATE * step, 0.0)


func _sight_gain(hero: Fighter) -> float:
	var visible := hero.visibility()
	if visible <= 0.0:
		return 0.0
	var to := hero.global_position - fighter.global_position
	to.y = 0.0
	var distance := to.length()
	var sight_range := SIGHT_RANGE * clampf(visible * 1.15, 0.2, 1.0)
	if distance > sight_range:
		return 0.0
	if distance > 1.6 and fighter.forward().dot(to / distance) < FOV_DOT:
		return 0.0
	if not fighter.can_see(hero.chest()):
		return 0.0
	var gain := NOTICE_RATE * (1.15 - distance / sight_range) * (0.4 + visible)
	if pack.state == Pack.State.CALM and mood == Mood.IDLE:
		gain *= float(Doings.of(pack).notice)  # their minds on something else
	return gain * (0.7 if level.phase == NodeLevel.Phase.CASING else 1.2)


func _on_noise(at: Vector3, radius: float, source: Node3D) -> void:
	if not fighter.is_up() or mood >= Mood.WARY or fighter.has_effect("sleep") and not fighter.has_meta("dozing"):
		return
	if source is Fighter and source.faction == fighter.faction and source.state != Fighter.State.RECOVER:
		return
	var distance := at.distance_to(fighter.global_position)
	if distance > radius or dormant and (radius < WAKING_NOISE or fighter.lurking):
		return
	if distance > radius * 0.6 and not fighter.can_see(at + Vector3.UP):
		return  # stone muffles it
	if fighter.has_meta("dozing"):
		if distance > radius * Doings.WAKES:
			return  # they turn over, and sleep on
		Doings.wake(pack)
	dormant = false
	awareness = minf(awareness + 0.25 * (1.2 - distance / radius), 0.9)
	_become_suspicious(at)


func _on_attacked(source: Fighter) -> void:
	fighter.effects.erase("eating")
	# Wait for the damage to land: a clean kill raises no alarm by itself.
	_after_attack.call_deferred(source)


func _after_attack(source: Fighter) -> void:
	if fighter.is_up() and is_instance_valid(source):
		pack.turn_hostile(source)
		_focus = source
		_test_nerve()
		_test_surrender()


## Not Paid to Die: the first time they're at half health.
func _test_nerve() -> void:
	if _nerve_tested or not fighter.data.get("yields", false) or fighter.hp > fighter.max_hp * 0.5:
		return
	_nerve_tested = true
	if pack.active_members().any(func(m: Fighter) -> bool: return m.data.get("elite", false)):
		return
	if rng.randf() < YIELD_CHANCE:
		Events.say("%s has had enough, and runs" % fighter.display_name, Color("9fc08a"))
		Oaths.spared(fighter)
		flee()


## The watch is paid to bring you in, not to die: beaten down, a watchman kneels.
func _test_surrender() -> void:
	if not fighter.data.get("surrenders", false) or fighter.pacified or fighter.hp > fighter.max_hp * Towns.SURRENDERS_AT:
		return
	pacify()
	fighter.add_effect("kneeling", INF)
	Oaths.spared(fighter)
	Events.say("%s throws down his spear and kneels" % fighter.display_name, Lexicon.COLOR.watch)
	pack.member_resolved(fighter)


func _become_suspicious(at: Vector3) -> void:
	_last_seen = at
	_wait = rng.randf_range(2.5, 4.0)
	if mood == Mood.IDLE:
		mood = Mood.SUSPICIOUS


# --- Orders from the pack, the level and abilities ---

func become_wary(hero: Fighter) -> void:
	_focus = hero
	mood = Mood.WARY
	fighter.effects.erase("sleep")


func engage(hero: Fighter) -> void:
	if mood == Mood.FLEEING or mood == Mood.PACIFIED:
		return
	dormant = false
	fighter.effects.erase("kneeling")
	_focus = hero
	if hero:
		_last_seen = hero.global_position
	_unseen = 0.0
	awareness = 1.0
	mood = Mood.COMBAT
	fighter.effects.erase("sleep")


func calm() -> void:
	awareness = 0.0
	fighter.target = null
	mood = Mood.IDLE


func pacify() -> void:
	mood = Mood.PACIFIED
	fighter.pacified = true
	fighter.target = null
	_end_turn()


func flee() -> void:
	if mood == Mood.FLEEING or mood == Mood.PACIFIED:
		return
	mood = Mood.FLEEING
	fighter.pacified = true
	fighter.target = null
	_flee_time = 0.0
	_home = level.flee_point(fighter.global_position)
	_end_turn()
	pack.member_resolved(fighter)


func taunt(hero: Fighter, seconds: float) -> void:
	if mood == Mood.FLEEING or mood == Mood.PACIFIED:
		return
	_taunted_by = hero
	_taunt_time = seconds
	pack.turn_hostile(hero)


func lose_track_of(hero: Fighter) -> void:
	if _focus != hero or fighter.data.has("nemesis"):
		return
	fighter.target = null
	_focus = null
	_taunt_time = 0.0
	if mood == Mood.COMBAT or mood == Mood.WARY:
		_unseen = LOSE_AFTER - 1.0
	else:
		awareness *= 0.4


# --- Behaviours ---

## A guard's post: the way it watches, mostly. ZERO: it looks about at random.
var post_facing := Vector3.ZERO
const GLANCE := 0.3               ## chance a guard looks away from its post for a while


func _idle(delta: float) -> void:
	fighter.target = null
	if pack.passing:
		_pass_through()
		return
	_wait -= delta
	if _wait > 0.0:
		if _look != Vector3.ZERO:
			fighter.intent.face = _look
		return
	if patrol.is_empty() or steer_to(patrol[_patrol_index], 0.7):
		if not patrol.is_empty():
			_patrol_index = (_patrol_index + 1) % patrol.size()
		_wait = rng.randf_range(2.5, 6.0)
		_look = Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)
		if post_facing != Vector3.ZERO and patrol.is_empty() and rng.randf() > GLANCE:
			_look = post_facing
	else:
		fighter.intent.move *= 0.5


## A patrol: in by one door, through every room, out by the other.
func _pass_through() -> void:
	if _patrol_index >= patrol.size():
		mood = Mood.PACIFIED
		fighter.pacified = true
		fighter.retire()
		pack.member_resolved(fighter)
	elif steer_to(patrol[_patrol_index], 1.6):
		_patrol_index += 1
	else:
		fighter.intent.move *= 0.6


func _investigate(delta: float) -> void:
	fighter.target = null
	if steer_to(_last_seen, 1.2):
		_wait -= delta
		fighter.intent.face = Vector3.FORWARD.rotated(Vector3.UP, sin(_wait * 1.7) * 2.0 + fighter.rotation.y)
		if _wait <= 0.0 and awareness < 0.4:
			mood = Mood.IDLE
			_wait = 1.0
	else:
		fighter.intent.move *= 0.65


func _stand_off() -> void:
	if not is_instance_valid(_focus) or not _focus.is_up():
		return
	fighter.target = _focus
	_last_seen = _focus.global_position


func _combat(delta: float) -> void:
	if MonsterMoves.steer(fighter, self):  # Scatter, Form Up
		return
	if _loose_volley():
		return
	var cart := level.wagon_prey(fighter)  # on the road, an unguarded wagon
	if cart != Vector3.INF:
		fighter.target = null
		if steer_to(cart, 0.6):
			_gnaw -= delta
			if _gnaw <= 0.0:
				_gnaw = GNAW_EVERY
				level.worry_wagon(fighter)
		return
	var foe := _pick_target(delta)
	if fighter.has_effect("howling"):
		return  # a swarm's howl: it holds its ground a moment before it rushes
	if foe and Wings.fly(fighter, foe, delta):  # a griffon circling, or diving
		_last_seen = foe.global_position
		return
	if foe:
		_last_seen = foe.global_position
		if _through_the_wall(foe, delta):
			return
		var move := MonsterMoves.pick(fighter, foe, rng, delta)
		if not move.is_empty():
			fighter.monster_cast(move, foe)
			return
		if fighter.data.get("keeps_distance", false) and fighter.can_shoot():
			_keep_distance(foe, delta)
			return
		if fighter.data.get("hurls", false) and fighter.can_shoot() and _hurl(foe, delta):
			return
		if _balks(foe, delta):
			return
		fight(foe, delta)
		_charge(foe, delta)
		return
	fighter.target = null
	if _finish_the_fallen(delta):
		return
	# Search where you were last seen, but give up if there is no way to get there.
	if _unseen > LOSE_AFTER and (steer_to(_last_seen, 1.5, true) or _unseen > LOSE_AFTER * 2.5):
		mood = Mood.SUSPICIOUS
		awareness = 0.6
		_wait = 6.0
		_end_turn()


## With no hero standing, those on the ground are next. Until then nobody wastes time on them.
func _is_prey(hero: Fighter) -> bool:
	return hero.needs_help() and not level.anyone_up() and not level.is_rising(hero)


func _finish_the_fallen(delta: float) -> bool:
	if fighter.data.get("spares", false):
		return false  # the watch drags you off; it doesn't cut your throat
	if level.anyone_up():
		_mercy = MERCY
		return false
	var prey: Fighter = null
	for hero in level.party_fighters():
		if _is_prey(hero) and hero.visibility() > 0.0 and (prey == null or fighter.flat_distance(hero) < fighter.flat_distance(prey)) \
				and (fighter.flat_distance(hero) < 3.0 or fighter.can_see(hero.global_position + Vector3.UP * 0.5)):
			prey = hero
	if prey == null:
		return false
	_unseen = 0.0
	_last_seen = prey.global_position
	fighter.intent.face = prey.global_position - fighter.global_position
	_mercy -= delta
	if _mercy <= 0.0 and fighter.state == Fighter.State.FREE and steer_to(prey.global_position, KILLING_REACH) \
			and fighter._faces(prey, 50.0):
		fighter.finish_off(prey)
	return true


## Keeps Its Distance: shoot from afar, step back from anyone who closes, and draw the knife if they stay close.
## An ogre or a giant: rocks at anyone out of reach, the club for anyone close. True if it threw.
## The light-shy (Enemies `lightshy`) hang at the edge of a lamp's bright light round the one they're
## after, a few seconds, unless they've been hurt or are already swinging.
func _balks(foe: Fighter, delta: float) -> bool:
	if not fighter.data.get("lightshy", false) or _balked >= BALK_MOST or fighter.hp < fighter.max_hp \
			or fighter.state != Fighter.State.FREE:
		return false
	var lamp := lamp_over(foe)
	if lamp == null:
		return false
	_balked += delta
	fighter.target = foe
	var reach := bright_reach(lamp)
	var from := fighter.global_position - lamp.global_position
	from.y = 0.0
	fighter.intent.face = -from
	fighter.intent.move = from.normalized() if from.length() < reach else Vector3.ZERO
	return true


## A friend of the foe's carrying light whose bright ring takes the foe in, if there is one.
static func lamp_over(foe: Fighter) -> Fighter:
	for other: Fighter in foe.get_tree().get_nodes_in_group("fighters"):
		if other.faction == foe.faction and other.is_up() and (other.holds_torch or other.lit_lantern()) \
				and other.flat_distance(foe) < bright_reach(other):
			return other
	return null


static func bright_reach(lamp: Fighter) -> float:
	return (TORCH_BRIGHT if lamp.holds_torch else BRIGHT) * Nemeses.light_share(lamp)


func _hurl(foe: Fighter, delta: float) -> bool:
	if fighter.state == Fighter.State.FREE:
		fighter.ranged_mode = fighter.flat_distance(foe) > HURL_FROM
	if not fighter.ranged_mode:
		return false
	fight_at_range(foe, delta)
	return true


func _keep_distance(foe: Fighter, delta: float) -> void:
	var gap := fighter.flat_distance(foe)
	if fighter.state == Fighter.State.FREE:
		if gap < KEEP_AWAY:
			_backing += delta
		elif gap > ROOM_AGAIN:
			_backing = 0.0
		fighter.ranged_mode = _backing < BACK_OFF_MOST
	if not fighter.ranged_mode:
		fight(foe, delta)
		return
	if gap < KEEP_AWAY and fighter.state == Fighter.State.FREE:
		fighter.target = foe
		var away := fighter.global_position - foe.global_position
		away.y = 0.0
		fighter.intent.move = away.normalized()
		fighter.intent.face = -away
		return
	fight_at_range(foe, delta)


## Volley (Pack._volley): a hobgoblin told to loose draws, waits for the word, shoots once and puts the bow away.
func _loose_volley() -> bool:
	if not fighter.has_effect("volley"):
		if fighter.ranged_mode and fighter.data.get("volley", false) and fighter.state == Fighter.State.FREE:
			fighter.ranged_mode = false
		return false
	var mark: Fighter = fighter.get_meta("volley_at", null)
	if not is_instance_valid(mark) or not mark.is_up():
		fighter.effects.erase("volley")
		return false
	if fighter.get_meta("volley_loosed", false):
		if fighter.state == Fighter.State.FREE:
			fighter.effects.erase("volley")
			fighter.ranged_mode = false
		return true
	fighter.ranged_mode = true
	fighter.target = mark
	fighter.intent.face = mark.global_position - fighter.global_position
	if float(fighter.effects.volley) <= Pack.VOLLEY_DRAW - Pack.VOLLEY_WORD and fighter.state == Fighter.State.FREE \
			and fighter._faces(mark, 20.0):
		fighter.guard = Dir.TOP
		fighter.intent.heavy = true
		fighter.set_meta("volley_loosed", true)
	return true


## Orcs close the distance in a rush, and the Hound pounces.
func _charge(foe: Fighter, delta: float) -> void:
	_charge_wait -= delta
	var gap := fighter.flat_distance(foe)
	_howl(gap)
	if not (pack.race == "orc" or fighter.data.get("pounces", false)) or _charge_wait > 0.0 or fighter.state != Fighter.State.FREE \
			or gap < CHARGE_RANGE.x or gap > CHARGE_RANGE.y or not fighter.can_see(foe.chest()):
		return
	_charge_wait = rng.randf_range(7.0, 11.0)
	fighter.add_effect("rushing", 1.3)


## Once a fight: every hero who hears it feels the dark close in. Sharp wits shrug off some of it.
var _howled := false


func _howl(gap: float) -> void:
	if _howled or gap > Nemeses.HOWL_REACH * 0.5 or not fighter.data.get("howls", false):
		return
	_howled = true
	Events.say("%s %s" % [fighter.display_name, fighter.data.get("howl_word", "howls")], Lexicon.COLOR.nemesis)
	Sfx.play("alarm", fighter, -4.0)
	for hero in level.party_fighters():
		if hero.is_up() and hero.flat_distance(fighter) < Nemeses.HOWL_REACH:
			hero.add_dread_meter(maxf(Nemeses.HOWL - 0.1 * float(hero.data.get("wits", 0)), 0.2) * Heritage.dread_share(hero))  # advantage against fear


func _pick_target(delta: float) -> Fighter:
	if fighter.data.get("vow", false):
		var vowed := _vow()
		if vowed:
			_focus = vowed
			_unseen = 0.0
			return vowed
	if _taunt_time > 0.0 and is_instance_valid(_taunted_by) and _taunted_by.is_up():
		_focus = _taunted_by
		_unseen = 0.0
		return _focus
	var best: Fighter = null
	var best_score := INF
	for hero in level.party_fighters():
		var knows := fighter.data.has("nemesis")  # light, pace and stealth don't hide you from it
		if not hero.is_up() or (hero.visibility() <= 0.0 and not knows) or fighter.rival and fighter.rival != hero:
			continue
		var distance := fighter.flat_distance(hero)
		if distance > 3.0 and not knows and not fighter.can_see(hero.chest()):
			continue
		var score := distance - (2.0 if hero == _focus else 0.0) - (3.0 if hero == fighter.challenger else 0.0) \
			+ (50.0 if hero.has_effect("sanctuary") else 0.0)  # anyone else first
		if score < best_score:
			best_score = score
			best = hero
	if best:
		_focus = best
		_unseen = 0.0
		return best
	_unseen += delta
	# Hunt the last known position for a while before giving up.
	if _unseen < LOSE_AFTER and is_instance_valid(_focus) and _focus.is_up() and _focus.visibility() > 0.0:
		return _focus
	return null


func _run(delta: float) -> void:
	_flee_time += delta
	fighter.target = null
	if steer_to(_home, 1.5, true) or _flee_time > 12.0:
		if _flee_time > 1.5:
			fighter.retire()


## The Vow: it always goes for its sworn foe. When they fall, the Vow passes to whoever has hurt it most.
func _vow() -> Fighter:
	if is_instance_valid(sworn) and sworn.is_up():
		return sworn
	var worst: Fighter = null
	for hero: Fighter in hurt_by:
		if is_instance_valid(hero) and hero.is_up() and (worst == null or float(hurt_by[hero]) > float(hurt_by[worst])):
			worst = hero
	if worst == null:
		worst = level.nearest_hero(fighter.global_position)
	if worst and worst != sworn:
		sworn = worst
		Events.say("%s swears itself against %s" % [fighter.display_name, worst.display_name], Lexicon.COLOR.nemesis)
	return sworn


## Through the Walls: kept from its foe a while, the Stone Warden comes straight through the stone.
func _through_the_wall(foe: Fighter, delta: float) -> bool:
	if not fighter.data.get("through_walls", false) or fighter.state != Fighter.State.FREE:
		return false
	if fighter.flat_distance(foe) < MonsterMoves.BURST_FAR and fighter.can_see(foe.chest()):
		_walled = 0.0
		return false
	_walled += delta
	if _walled < MonsterMoves.BURST_AFTER:
		return false
	_walled = 0.0
	var from := foe.global_position.direction_to(fighter.global_position)
	from.y = 0.0
	fighter.global_position = level.ground_at(foe.global_position + from.normalized() * MonsterMoves.BURST_NEAR) + Vector3.UP * 0.05
	level.rubble_at(fighter.global_position)
	Events.say("The wall bursts apart. %s comes through it" % fighter.display_name, Lexicon.COLOR.nemesis)
	return true
