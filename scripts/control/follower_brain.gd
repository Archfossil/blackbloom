class_name FollowerBrain
extends AllyBrain
## A Follower who fights (Followers): the companions' brain, with a mortal's slower hands and the
## template's own way of fighting. Never leads: they walk behind the last hero in the marching order,
## and take the party's orders when they go to everyone.

const MEND_TIME := 1.2            ## the Hedge Druid kneels this long over someone (3 AP)
const MEND_BELOW := 0.5           ## a friend under this share of their health gets mended

var _mending := 0.0
var _mend_for: Fighter
var _free_at := -10.0             ## when the Wanderer last had a free second strike (s)
var _strike := false              ## one waiting for the next tick: intent set mid-swing would be wiped


func _init(p_fighter: Fighter, p_level: NodeLevel) -> void:
	super(p_fighter, p_level)
	block_chance = 0.3
	parry_chance = 0.04
	react_time = 0.3
	heavy_chance = 0.3
	rest_range = Vector2(1.2, 2.4)  # slower to swing than an adventurer


func _ready() -> void:
	Events.hit_resolved.connect(_on_hit)


func _physics_process(delta: float) -> void:
	if _mending > 0.0 and fighter.is_up():
		_kneel(delta)
		return
	if active and fighter.is_up() and _go_mend():
		return
	super(delta)
	if _strike:
		_strike = false
		fighter.intent.light = true


## Mend: kneeling by them, then 1d6 + level back, eight times over. Once a rest.
func _kneel(delta: float) -> void:
	_mending -= delta
	fighter.target = null
	fighter.intent.crouch = true
	if not is_instance_valid(_mend_for) or fighter.flat_distance(_mend_for) > Followers.MEND_REACH + 0.6:
		_mending = 0.0
		return
	if _mending <= 0.0:
		var amount := float(rng.randi_range(1, 6) + int(fighter.follower.level)) * HeroKits.HP_SCALE
		_mend_for.heal(amount)
		fighter.follower.mended = true
		Events.say("%s mends %s" % [fighter.display_name, _mend_for.display_name], Color("9fc08a"))


## The Wanderer's second strike: once a light or heavy lands, another light at once.
func _on_hit(attacker: Node3D, _victim: Node3D, result: int, _at: Vector3) -> void:
	if attacker == fighter and result == Fighter.Result.HIT and fighter.data.get("follower", "") == "wanderer":
		var now := Time.get_ticks_msec() / 1000.0
		if now - _free_at > 1.0:  # the second one doesn't earn a third
			_free_at = now
			_strike = true


## The Hedge Druid goes to whoever nearby is worst hurt, or fallen. True while on the way or kneeling.
func _go_mend() -> bool:
	if fighter.data.get("knack", "") != "mend" or fighter.follower.get("mended", false) or fighter.state != Fighter.State.FREE \
			or fighter.carrying or (firm and order == Squad.Order.RETREAT):
		return false
	var worst: Fighter = null
	for friend in AbilityRunner.to_heal(fighter, 8.0):
		if friend != fighter and not friend.is_beast() and friend.hp < friend.max_hp * MEND_BELOW and (worst == null or friend.hp < worst.hp):
			worst = friend
	if worst == null:
		return false
	fighter.target = null
	fighter.intent.crouch = false
	if steer_to(worst.global_position, Followers.MEND_REACH, true):
		_mend_for = worst
		_mending = MEND_TIME
	return true


func _use_abilities(_foe: Fighter) -> void:
	pass


## Mortals hang back: they fight whoever comes at them, or gets close, and leave the rest to the heroes.
func _pick_foe() -> Fighter:
	var best: Fighter = null
	for foe in AbilityRunner.foes_within(fighter, 26.0):
		if foe.brain == null or foe.brain.mood != EnemyBrain.Mood.COMBAT:
			continue
		var gap := fighter.flat_distance(foe)
		if (foe.target == fighter or gap < Followers.HANG_BACK) and (best == null or gap < fighter.flat_distance(best)):
			best = foe
	return best


## Those with a ranged attack keep to it, and only come to blows with someone right on them. A Rune-Scribe
## below level 2 can't put the Spark through a weapon, so shoots even then.
func _engage(foe: Fighter, delta: float) -> void:
	fighter.intent.crouch = false
	if fighter.can_shoot():
		var gap := fighter.flat_distance(foe)
		var melee_ok := int(fighter.follower.level) >= int(fighter.data.get("melee_from", 0))
		if fighter.state == Fighter.State.FREE:
			fighter.ranged_mode = gap > 2.4 or not melee_ok
	if fighter.ranged_mode:
		fight_at_range(foe, delta)
	else:
		fight(foe, delta)
