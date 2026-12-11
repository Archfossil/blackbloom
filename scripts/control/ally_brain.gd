class_name AllyBrain
extends Brain
## The partner, until a second human takes the seat. Switched off while the player drives this hero.

var active := true
var holding := false             ## wait where you are until called or the alarm goes up
var leader: Fighter

var _hold_at := Vector3.ZERO
var _ability_wait := 2.0


func _init(p_fighter: Fighter, p_level: NodeLevel) -> void:
	super(p_fighter, p_level)
	block_chance = 0.6
	parry_chance = 0.12
	react_time = 0.22
	heavy_chance = 0.35
	rest_range = Vector2(0.5, 1.3)


func hold_here() -> void:
	holding = true
	_hold_at = fighter.global_position


func _physics_process(delta: float) -> void:
	if not active or not fighter.is_up():
		return
	_ability_wait -= delta
	var foe := _pick_foe()
	if foe:
		holding = false
		fighter.intent.crouch = false
		_use_abilities(foe)
		if fighter.can_shoot():
			var gap_to_foe := fighter.flat_distance(foe)
			var want_ranged := gap_to_foe > (2.4 if fighter.ranged_mode else 4.5)
			if want_ranged != fighter.ranged_mode:
				_try(fighter.specials[0])
		if fighter.ranged_mode:
			fight_at_range(foe, delta)
		else:
			fight(foe, delta)
		return
	fighter.target = null
	if holding:
		fighter.intent.crouch = true
		steer_to(_hold_at, 0.8)
		return
	if not is_instance_valid(leader) or leader == fighter:
		return
	fighter.intent.crouch = leader.crouched
	var gap := fighter.flat_distance(leader)
	var in_trouble := level.phase == NodeLevel.Phase.LOUD and leader.is_up() and leader.in_stance()
	if not steer_to(leader.global_position, 2.2, gap > 7.0 or (in_trouble and gap > 4.0)):
		if gap < 3.2:
			fighter.intent.move *= 0.6


## Only ever joins fights that have already started: a partner must not blow your cover.
func _pick_foe() -> Fighter:
	var best: Fighter = null
	var best_score := INF
	for foe in AbilityRunner.foes_within(fighter, 26.0):
		if foe.brain == null or foe.brain.mood != EnemyBrain.Mood.COMBAT:
			continue
		var distance := fighter.flat_distance(foe)
		if distance > 12.0 and not (is_instance_valid(leader) and leader.flat_distance(foe) < 8.0) \
				and foe.target != fighter:
			continue
		var score := distance
		if foe.target == fighter:
			score -= 3.0
		if is_instance_valid(leader) and foe == leader.target:
			score += 1.5  # spread out rather than crowd the leader's duel
		if score < best_score:
			best_score = score
			best = foe
	return best


func _use_abilities(foe: Fighter) -> void:
	if _ability_wait > 0.0 or fighter.state != Fighter.State.FREE:
		return
	var distance := fighter.flat_distance(foe)
	var crowd := AbilityRunner.foes_within(fighter, 5.0).size()
	var hurt := false
	for friend in AbilityRunner.friends_within(fighter, 6.0):
		hurt = hurt or friend.hp < friend.max_hp * 0.5
	match fighter.id:
		"warrior":
			if fighter.hp < fighter.max_hp * 0.45:
				_try("second_wind")
			elif is_instance_valid(leader) and leader.hp < leader.max_hp * 0.4 and leader != fighter:
				_try("war_cry")
			elif crowd >= 3:
				_try("earthshaker")
			elif distance < 2.4 and rng.randf() < 0.4:
				_try("shield_bash")
			elif distance > 5.0:
				_try("hand_axe")
		"scout":
			if fighter.hp < fighter.max_hp * 0.35 and crowd >= 2:
				_try("smoke")
			elif foe.state == Fighter.State.STAGGER and distance < 2.2:
				_try("cutthroat")
			elif distance > 4.0:
				_try("throwing_knife")
			elif rng.randf() < 0.35:
				_try("viper_lunge")
		"mage":
			if hurt:
				_try("mend")
			elif distance < 3.0:
				_try("force_wave" if rng.randf() < 0.6 else "frost_ring")
			elif distance > 5.0 and fighter.can_see(foe.chest()):
				_try("fireball")
		"ranger":
			if hurt:
				_try("field_dressing")
			elif distance < 4.0:
				_try("pinning_shot")
			elif fighter.can_see(foe.chest()):
				_try(["volley", "barbed_arrow", "piercing_shot"][rng.randi_range(0, 2)])
	_ability_wait = rng.randf_range(0.8, 1.6)


func _try(id: String) -> void:
	if fighter.cooldown_left(id) > 0.0:
		return
	if id in fighter.specials:
		fighter.intent.special = fighter.specials.find(id)
	elif id in fighter.abilities:
		fighter.intent.ability = fighter.abilities.find(id)
