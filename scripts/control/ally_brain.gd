class_name AllyBrain
extends Brain
## The partner, until a second human takes the seat. Switched off while the player drives this hero.

const MAX_LEAD := 11.0            ## metres ahead of the player before the front stops to wait
const ACT_RANGE := 6.5            ## how near the front gets before it talks, or charges
const SHIELD_KEEP := 0.4          ## seconds the shield stays up after the danger passes
const SHIELD_LOW := 0.25          ## below this share of its guard, the shield comes down to mend
const SHOT_SEEN := 9.0            ## metres off an incoming shot is seen
const HELP_STALL := 8.0           ## seconds stuck in place before giving up on reaching someone fallen
const HELP_AGAIN := 30.0          ## and how long before trying them again
const THROW_REACH := Vector2(4.0, 14.0)  ## metres a spare Thrown weapon is thrown from
const THROW_CHANCE := 0.4
const GUIDE_GUARD := 7.0          ## how far from the wagon a guide goes after a foe
const FETCH_REACH := 12.0         ## metres a companion walks, once the fight is over, for what they threw

var active := true
var leader: Fighter
var order := Squad.Order.FOLLOW
var firm := false
var helping := false              ## busy with someone who fell
var by_hand := false              ## the player gave this order, so giving it again firms it up

var _hold_at := Vector3.ZERO
var _ability_wait := 2.0
var _heeding: Object            ## the friend or falling volley being avoided
var _heed_in := 0.0              ## seconds before noticing it
var _heed_roll := false          ## whether to dive clear at the last moment
var _shield_for := 0.0           ## seconds left behind the raised shield
var _help_goal: Fighter           ## the fallen being reached or carried, and where the helper last got going
var _help_from := Vector3.INF
var _help_stall := 0.0
var _gave_up := {}                ## fallen -> seconds before trying to reach them again
var _no_room: Array[TreasurePile] = []   ## piles whose throw wouldn't fit back in the pack


func _init(p_fighter: Fighter, p_level: NodeLevel) -> void:
	super(p_fighter, p_level)
	block_chance = 0.6
	parry_chance = 0.12
	react_time = 0.22
	heavy_chance = 0.35
	rest_range = Vector2(0.5, 1.3)


func obey(p_order: Squad.Order, p_firm := false, p_by_hand := false) -> void:
	order = p_order
	firm = p_firm
	by_hand = p_by_hand
	_hold_at = fighter.global_position
	_end_turn()


func _physics_process(delta: float) -> void:
	helping = false
	if not active:
		return
	fighter.intent.shield = false
	if fighter.state == Fighter.State.DOWNED:
		_crawl()
		return
	if not fighter.is_up():
		return
	if fighter.has_effect("grabbed") and rng.randf() < delta * 3.0:
		fighter.intent.dodge = true  # held: wriggle
	_ability_wait -= delta
	helping = _help_the_fallen(delta)
	if helping:
		_heed_friends(delta)
		return
	var guiding := level.guide_spot(fighter)
	if guiding != Vector3.INF and order != Squad.Order.RETREAT:
		_guide(guiding, delta)
		_heed_friends(delta)
		_raise_shield(delta)
		return
	match order:
		Squad.Order.HOLD: _hold(delta)
		Squad.Order.FORWARD: _go_ahead(delta)
		Squad.Order.REGROUP: _regroup(delta)
		Squad.Order.RETREAT: _fall_back(delta)
		_: _follow(delta)
	_heed_friends(delta)
	_raise_shield(delta)


## A hero with a shield raises it when a blow is coming at them, or a shot, and lowers it to swing,
## cast or dodge, or when the guard is nearly spent and wants mending.
func _raise_shield(delta: float) -> void:
	_shield_for -= delta
	if fighter.shield.is_empty() or fighter.ranged_mode or fighter.hand_on_torch() or fighter.carrying:
		return
	var intent := fighter.intent
	if intent.light or intent.heavy or intent.dodge or intent.special >= 0 or intent.ability >= 0 or intent.sprint:
		_shield_for = 0.0
		return
	if fighter.shield_guard < float(fighter.shield.capacity) * SHIELD_LOW:
		return
	if _in_danger():
		_shield_for = SHIELD_KEEP
	intent.shield = _shield_for > 0.0


func _in_danger() -> bool:
	for foe: Fighter in fighter.get_tree().get_nodes_in_group("fighters"):
		if foe.state == Fighter.State.WINDUP and not foe.attack.ranged and foe.is_hostile_to(fighter) \
				and fighter.flat_distance(foe) < foe.attack.reach + 1.2 and foe._faces(fighter, 60.0):
			return true
	for shot: Projectile in fighter.get_tree().get_nodes_in_group("projectiles"):
		if is_instance_valid(shot.source) and shot.source.is_hostile_to(fighter) and not shot.ghost:
			var to_me := fighter.chest() - shot.global_position
			if to_me.length() < SHOT_SEEN and shot.direction.dot(to_me.normalized()) > 0.9:
				return true
	return false


## Away from whoever is close. With nobody left to help, for the nearest way out.
func _crawl() -> void:
	if fighter.carried_by:
		return
	if not level.anyone_up():
		steer_to(level.way_out(fighter.global_position), 0.5)
		return
	var near: Fighter = null
	for foe in AbilityRunner.foes_within(fighter, 6.0):
		if near == null or fighter.flat_distance(foe) < fighter.flat_distance(near):
			near = foe
	if near:
		var away := fighter.global_position - near.global_position
		away.y = 0.0
		fighter.intent.move = away.normalized()


## Stop the bleeding first. The carrying waits until the fight is over or you call a retreat.
func _help_the_fallen(delta: float) -> bool:
	if (firm and order in [Squad.Order.HOLD, Squad.Order.RETREAT]) or _threat(3.5):
		return false
	for who: Fighter in _gave_up.keys():
		_gave_up[who] -= delta
		if _gave_up[who] <= 0.0:
			_gave_up.erase(who)
	if fighter.carrying:
		fighter.target = null
		fighter.intent.crouch = false
		var out := level.way_out(fighter.global_position)
		if _stalled(fighter.carrying, fighter.global_position.distance_to(out), delta):
			fighter.put_down()  # no way through with them: they wait for someone else, or the porters
			return false
		steer_to(out, 1.0)
		return true
	var fallen := level.casualty_for(fighter)
	if fallen == null:
		return false
	if _stalled(fallen, fighter.global_position.distance_to(fallen.global_position), delta):
		return false
	var lying := fallen.carriable()
	if lying and Tension.fighting and order != Squad.Order.RETREAT:
		return false
	fighter.target = null
	fighter.intent.crouch = false
	if steer_to(fallen.global_position, 1.2, not lying):
		if lying:
			fighter.pick_up(fallen)
		else:
			fallen.tend(delta, fighter)
	return true


## True once the helper has been stuck in one spot on the way to them, or out with them: then they're left
## a while. Standing over them to stop the bleeding isn't stuck.
func _stalled(fallen: Fighter, gap: float, delta: float) -> bool:
	if fallen != _help_goal or fighter.global_position.distance_to(_help_from) > 0.6 or gap < 1.6:
		_help_goal = fallen
		_help_from = fighter.global_position
		_help_stall = 0.0
	else:
		_help_stall += delta
	if _help_stall < HELP_STALL:
		return false
	_gave_up[fallen] = HELP_AGAIN
	_help_goal = null
	return true


func gave_up_on(fallen: Fighter) -> bool:
	return _gave_up.has(fallen)


## Heroes can hit each other, so step out of a friend's swing or spell. It takes a moment to
## notice, and nobody can step away from their own swing, so quick blows still catch them.
func _heed_friends(delta: float) -> void:
	var from := Vector3.INF
	var danger: Object = null
	var along := false            # a shot: get off the line. Otherwise get away from the middle.
	var left := INF
	for strike: AreaStrike in get_tree().get_nodes_in_group("area_strikes"):
		if strike.global_position.distance_to(fighter.global_position) < AreaStrike.RADIUS + 0.6:
			danger = strike
			from = strike.global_position
	for friend in AbilityRunner.friends_within(fighter, 30.0):
		if friend == fighter or not friend.state in [Fighter.State.WINDUP, Fighter.State.CAST]:
			continue
		if not FriendlyFire.at_risk(friend).has(fighter):
			continue
		danger = friend
		from = friend.global_position
		if friend.state == Fighter.State.WINDUP:
			along = friend.attack.ranged
			left = friend.time_to_impact()
		else:
			var id := friend.casting()
			along = FriendlyFire.THROWN.get(id, -1.0) == 0.0
			if FriendlyFire.THROWN.get(id, 0.0) > 0.0 or id == "volley":
				from = friend.target.global_position if is_instance_valid(friend.target) else from
	if danger == null:
		_heeding = null
		return
	if danger != _heeding:
		_heeding = danger
		_heed_in = react_time * rng.randf_range(0.8, 1.3)
		_heed_roll = rng.randf() < block_chance
	_heed_in -= delta
	if _heed_in > 0.0:
		return
	var away := fighter.global_position - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.05 else fighter.global_basis.x
	if danger is Fighter and (along or danger.state == Fighter.State.WINDUP):
		var side: Vector3 = danger.global_basis.x
		side *= 1.0 if side.dot(away) >= 0.0 else -1.0
		away = side if along else (away + side).normalized()
	fighter.intent.move = away
	fighter.intent.sprint = false
	if left < 0.25 and _heed_roll:
		_heed_roll = false
		fighter.intent.dodge = true


# --- Orders. "firm" is the second phase of each. ---

func _follow(delta: float) -> void:
	var foe := _pick_foe()
	if foe:
		_engage(foe, delta)
		return
	fighter.target = null
	if _tend():
		return
	if _fetch_thrown():
		return
	if not is_instance_valid(leader) or leader == fighter:
		return
	var in_trouble := level.phase == NodeLevel.Phase.LOUD and leader.is_up() and leader.in_stance()
	_walk_with(leader, 2.2, leader.crouched, in_trouble)


## Out of a fight, a healer has the moment: they go to the most hurt friend nearby and mend them,
## anyone under TEND_BELOW for a spell, under TEND_SPARING for what doesn't come back until camp
## (Lay on Hands, an Exploit Die's First Aid). True if they're busy with it.
const TEND_REACH := 14.0
const TEND_BELOW := 0.9
const TEND_SPARING := 0.5


func _tend(reach := TEND_REACH) -> bool:
	if fighter.state != Fighter.State.FREE or fighter.carrying:
		return false
	var patient: Fighter = null
	for friend in AbilityRunner.to_heal(fighter, reach):
		if friend.is_up() and friend.hp < friend.max_hp * TEND_BELOW and (patient == null or friend.hp / friend.max_hp < patient.hp / patient.max_hp):
			patient = friend
	if patient == null:
		return false
	var move := _heal_move(patient.hp / patient.max_hp)
	if move == "":
		return false
	if fighter.flat_distance(patient) > ClassFeatures.TOUCH * 0.8 and patient != fighter:
		_walk_with(patient, ClassFeatures.TOUCH * 0.5, false, false)
		return true
	if _ability_wait <= 0.0:
		_try(move)
		_ability_wait = rng.randf_range(0.6, 1.0)
	return true


## The heal this fighter could use now on someone at this share of their health, or "".
func _heal_move(share: float) -> String:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0 and Spells.affordable(fighter, id) and ClassFeatures.has_left(fighter, id)
	for id: String in ["mend_wounds", "natural_healing"]:
		if can.call(id):
			return id
	if share < TEND_SPARING:
		if fighter.feature("lay_on_hands") > 0.0 and ClassFeatures.pool(fighter) >= 1.0:
			return "lay_on_hands"
		if can.call("first_aid") and Exploits.dice_left(fighter) > 0:
			return "first_aid"
	return ""


## Waiting. Squad turns the soft kind into FOLLOW as soon as a fight starts, so all that is left
## here is minding yourself.
func _hold(delta: float) -> void:
	var foe := _threat(3.5)
	if foe and fighter.global_position.distance_to(_hold_at) < 3.0:
		_engage(foe, delta)
		return
	fighter.target = null
	if _tend(ClassFeatures.TOUCH + 1.0):
		return  # held: only someone close enough to reach without leaving the spot
	fighter.intent.crouch = true
	steer_to(_hold_at, 0.8)
	var far := _pick_foe()
	if far and _ability_wait <= 0.0 and fighter.state == Fighter.State.FREE and fighter.global_position.distance_to(_hold_at) < 3.0:
		fighter.target = far
		if _throw_spare(far):  # holding, but a spare javelin still flies from where they stand
			_ability_wait = rng.randf_range(0.8, 1.6)
		else:
			fighter.target = null


func _go_ahead(delta: float) -> void:
	if level.squad.is_talking(fighter):
		fighter.target = null
		return
	var foe := _pick_foe()
	if foe:
		_engage(foe, delta)
		return
	fighter.target = null
	if _fetch_thrown():
		return
	fighter.intent.crouch = not firm
	var front := level.squad.front(firm)
	if front != fighter:
		_walk_with(front, 3.0, not firm, false)
		return
	# Never out of the player's reach.
	if is_instance_valid(leader) and fighter.flat_distance(leader) > MAX_LEAD:
		return
	var pack := level.squad.mark(fighter)
	if pack == null:
		steer_to(level.exit_point(), 3.0)
		return
	var head := pack.leader()
	var close := fighter.flat_distance(head) < ACT_RANGE and fighter.can_see(head.chest())
	if firm:
		if close:
			pack.turn_hostile(fighter)
			return
	elif pack.state == Pack.State.PARLEY:
		return  # someone else has the floor
	elif not pack.will_talk():
		level.squad.give_up_on(pack)
		return
	elif close:
		level.squad.begin_talk(pack, fighter)
		return
	steer_to(head.global_position, 2.0)


func _regroup(delta: float) -> void:
	if not is_instance_valid(leader) or leader == fighter or fighter.flat_distance(leader) < 3.0:
		obey(Squad.Order.FOLLOW)
		return
	# At a walk they'll deal with whoever is on them. At a run they don't look back.
	var foe: Fighter = null if firm else _threat(4.0)
	if foe:
		_engage(foe, delta)
		return
	fighter.target = null
	fighter.intent.crouch = false
	steer_to(leader.global_position, 2.2, firm)


## Guiding the wagon: walk beside it, and fight whatever comes at it.
func _guide(spot: Vector3, delta: float) -> void:
	var foe := _threat(GUIDE_GUARD)
	if foe and foe.global_position.distance_to(spot) < GUIDE_GUARD + 4.0:
		_engage(foe, delta)
		return
	fighter.target = null
	fighter.intent.crouch = false
	var gap := fighter.global_position.distance_to(spot)
	steer_to(spot, 1.2, gap > 6.0)


func _fall_back(delta: float) -> void:
	var door := level.retreat_point(fighter.global_position)
	var there := fighter.global_position.distance_to(door) < 2.4
	fighter.intent.crouch = false
	if firm:
		fighter.target = null
		if there and level.retreat_leaves():
			level.escape(fighter)
		else:
			steer_to(door, 1.0, true)
		return
	var foe := _threat(3.5)
	if there and foe:
		_engage(foe, delta)
		return
	fighter.target = foe
	if foe:
		_defend(foe, delta)  # backing off, guard up
	if not there:
		steer_to(door, 1.5, foe == null and Tension.fighting)


func _walk_with(who: Fighter, stop: float, crouch: bool, hurry: bool) -> void:
	fighter.intent.crouch = crouch
	var gap := fighter.flat_distance(who)
	if not steer_to(who.global_position, stop, gap > 7.0 or (hurry and gap > 4.0)):
		if gap < stop + 1.0:
			fighter.intent.move *= 0.6


func _engage(foe: Fighter, delta: float) -> void:
	fighter.intent.crouch = false
	_use_abilities(foe)
	if fighter.can_shoot():
		var gap_to_foe := fighter.flat_distance(foe)
		var want_ranged := gap_to_foe > (2.4 if fighter.ranged_mode else 4.5)
		if want_ranged != fighter.ranged_mode:
			for ready: String in Thrown.READY:
				if fighter.has_move(ready):
					_try(ready)
					break
	if fighter.ranged_mode:
		fight_at_range(foe, delta)
	else:
		fight(foe, delta)


## The nearest foe who is after this hero in particular.
func _threat(radius: float) -> Fighter:
	var best: Fighter = null
	for foe in AbilityRunner.foes_within(fighter, radius):
		if foe.brain and foe.brain.mood == EnemyBrain.Mood.COMBAT and foe.target == fighter \
				and (best == null or fighter.flat_distance(foe) < fighter.flat_distance(best)):
			best = foe
	return best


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
	for friend in AbilityRunner.to_heal(fighter, 6.0):
		hurt = hurt or friend.hp < friend.max_hp * 0.5
	if _use_class_ability(foe) or _throw_spare(foe):
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Fighter":
		_fight_like_a_fighter(foe, distance, crowd)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Paladin":
		_fight_like_a_paladin(foe, distance, crowd, hurt)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Cleric":
		_fight_like_a_cleric(foe, distance, crowd)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Rogue":
		_fight_like_a_rogue(foe, distance, crowd, hurt)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Ranger":
		_fight_like_a_ranger(foe, distance, crowd, hurt)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
	if fighter.data.get("job", "") == "Wizard":
		_fight_like_a_wizard(foe, distance, crowd)
		_ability_wait = rng.randf_range(0.8, 1.6)
		return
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
		"cleric":
			if hurt:
				_try("mend")
			elif is_instance_valid(leader) and leader.hp < leader.max_hp * 0.4 and leader != fighter:
				_try("war_cry")
			elif crowd >= 3:
				_try("force_wave")
			elif distance < 2.4 and rng.randf() < 0.4:
				_try("shield_bash")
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


## A Fighter's Feats: breath when hurt, the big moves in a crowd, otherwise a strike now and then.
func _fight_like_a_fighter(foe: Fighter, distance: float, crowd: int) -> void:
	var has := func(id: String) -> bool: return id in fighter.abilities or id in fighter.special_list()
	if fighter.hp < fighter.max_hp * 0.45 and has.call("second_wind") and fighter.cooldown_left("second_wind") <= 0.0:
		_try("second_wind")
	elif fighter.hp < fighter.max_hp * 0.6 and has.call("unstoppable") and fighter.temp_hp <= 0.0:
		_try("unstoppable")
	elif crowd >= 2 and has.call("action_surge") and ClassFeatures.has_left(fighter, "action_surge") and fighter.stamina < fighter.max_stamina * 0.4:
		_try("action_surge")
	elif crowd >= 3 and has.call("rain_of_steel"):
		_try("rain_of_steel")
	elif crowd >= 2 and has.call("sweeping_blow") and fighter.has_feat("sweeping_blow"):
		_try("sweeping_blow")
	elif distance < 2.4 and rng.randf() < 0.45:
		var strikes: Array = (fighter.special_list() + fighter.abilities).filter(func(id: String) -> bool:
			return Abilities.DATA[id].has("attack") and fighter.cooldown_left(id) <= 0.0 and (not Feats.known(id) or fighter.has_feat(id)) \
				and not (id == "villains_menace" and fighter.menaced == foe))
		if not strikes.is_empty():
			_try(strikes[rng.randi_range(0, strikes.size() - 1)])
	elif has.call("crushing_blow") and fighter.has_feat("crushing_blow") and distance < 3.0:
		_try("crushing_blow")


## A Ranger's spells: mend the hurt, hold a crowd in roots or spikes, throw back what gets close.
## Mana is short, so the bow does most of the work.
func _fight_like_a_ranger(foe: Fighter, distance: float, crowd: int, hurt: bool) -> void:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0 and Spells.affordable(fighter, id)
	var held := not fighter.concentrating.is_empty()
	if hurt and can.call("natural_healing") and not AbilityRunner.to_heal(fighter, ClassFeatures.TOUCH).is_empty():
		_try("natural_healing")
	elif fighter.mana_tapped > 0 and Spells.ready_dice(fighter) == 0 and distance > 6.0 and can.call("refocus"):
		_try("refocus")
	elif distance < 3.0 and crowd >= 2 and can.call("ground_tremor"):
		_try("ground_tremor")
	elif distance < 4.0 and crowd >= 1 and can.call("gale_burst") and rng.randf() < 0.5:
		_try("gale_burst")
	elif not held and crowd >= 2 and can.call("grasping_roots"):
		_try("grasping_roots")
	elif not held and crowd >= 2 and can.call("spike_growth"):
		_try("spike_growth")
	elif not held and foe.data.get("elite", false) and can.call("glowmoss_dust"):
		_try("glowmoss_dust")
	elif not held and can.call("natures_resilience") and fighter.hp < fighter.max_hp * 0.6:
		_try("natures_resilience")
	elif distance < 4.0 and can.call("mold_earth") and rng.randf() < 0.3:
		_try("mold_earth")
	elif can.call("guidance") and distance < 2.4 and rng.randf() < 0.3:
		_try("guidance")


## A Wizard's spells: a ward or a blink when pressed, fire and thunder on a crowd if no friend is
## in it, then bolts and hexes from where they stand.
func _fight_like_a_wizard(foe: Fighter, distance: float, crowd: int) -> void:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0 and Spells.affordable(fighter, id)
	var clear := func(centre: Vector3, radius: float, ahead: bool) -> bool:
		return not Spells.caught(fighter, centre, radius, ahead).any(func(other: Fighter) -> bool: return other.faction == fighter.faction)
	var held := not fighter.concentrating.is_empty()
	var pressed := fighter.hp < fighter.max_hp * 0.5 and distance < 2.5
	var seen := fighter.can_see(foe.chest())
	if fighter.mana_tapped > 0 and Spells.ready_dice(fighter) == 0 and distance > 6.0 and can.call("refocus"):
		_try("refocus")
	elif pressed and can.call("blink_step"):
		fighter.intent.move = (fighter.global_position - foe.global_position).normalized()
		_try("blink_step")
	elif pressed and can.call("mirror_self") and fighter.mirrors <= 0:
		_try("mirror_self")
	elif distance < 2.5 and can.call("ward") and not fighter.has_effect("warding"):
		_try("ward")
	elif crowd >= 2 and distance < 3.0 and can.call("thunder_clap") and clear.call(fighter.global_position, Spells.DIVINE.thunder_clap.range, true):
		_try("thunder_clap")
	elif crowd >= 2 and distance < 4.0 and can.call("burning_fan") and clear.call(fighter.global_position, Spells.DIVINE.burning_fan.range, true):
		_try("burning_fan")
	elif seen and can.call("fireburst") and clear.call(foe.global_position, 6.0, false):
		_try("fireburst")
	elif seen and can.call("shatter_note") and clear.call(foe.global_position, 3.0, false):
		_try("shatter_note")
	elif seen and crowd >= 2 and can.call("lull"):
		_try("lull")
	elif not held and seen and foe.data.get("elite", false) and can.call("hushing_word"):
		_try("hushing_word")
	elif not held and can.call("quickening"):
		_try("quickening")
	elif seen and can.call("grip_of_shadow") and distance > 4.0:
		_try("grip_of_shadow")
	elif seen and can.call("scorching_rays"):
		_try("scorching_rays")
	elif seen and can.call("arcane_darts"):
		_try("arcane_darts")
	elif seen and distance > 3.0:
		for id: String in ["spark_lance", "frost_needle", "void_lash"]:
			if can.call(id) and rng.randf() < 0.6:
				_try(id)
				return
	elif distance < 2.4 and can.call("charged_edge") and not fighter.has_effect("charged"):
		_try("charged_edge")


## A Rogue's tricks: out of a crowd when it's going badly, grit and feints up close, a dagger
## from afar. Exploit Dice run short, so they're spent with some care.
func _fight_like_a_rogue(foe: Fighter, distance: float, crowd: int, hurt: bool) -> void:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0
	var dice := Exploits.dice_left(fighter)
	if fighter.hp < fighter.max_hp * 0.35 and crowd >= 2 and can.call("smoke_pellet"):
		_try("smoke_pellet")
	elif fighter.hp < fighter.max_hp * 0.35 and crowd >= 1 and can.call("cunning_action"):
		_try("cunning_action")
	elif hurt and dice > 0 and can.call("first_aid") and not AbilityRunner.to_heal(fighter, ClassFeatures.TOUCH).is_empty():
		_try("first_aid")
	elif crowd >= 2 and distance < 3.0 and can.call("caltrops") and rng.randf() < 0.3:
		_try("caltrops")
	elif distance < Exploits.GRIT_REACH and dice > 0 and can.call("throw_grit") and not foe.has_effect("blinded") and rng.randf() < 0.4:
		_try("throw_grit")
	elif distance < Exploits.FEINT_REACH and dice > 1 and can.call("feint") and rng.randf() < 0.3:
		_try("feint")
	elif distance < 2.4 and rng.randf() < 0.45:
		var strikes: Array = fighter.special_list().filter(func(id: String) -> bool:
			return Abilities.DATA[id].has("attack") and fighter.cooldown_left(id) <= 0.0)
		if not strikes.is_empty() and (dice > 0 or rng.randf() < 0.3):
			_try(strikes[rng.randi_range(0, strikes.size() - 1)])
	elif distance > 4.0 and distance < 14.0 and can.call("throw_dagger") and fighter.can_see(foe.chest()) and rng.randf() < 0.4:
		_try("throw_dagger")


## A Paladin's spells: mend the hurt, bless the line, smite what's close, light up what isn't.
## Mana runs short, so the plain blows do most of the work.
func _fight_like_a_paladin(foe: Fighter, distance: float, crowd: int, hurt: bool) -> void:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0 and Spells.affordable(fighter, id)
	var mana := Spells.ready_dice(fighter)
	if hurt and can.call("mend_wounds") and not AbilityRunner.to_heal(fighter, ClassFeatures.TOUCH).filter(func(h: Fighter) -> bool:
			return h.hp < h.max_hp * 0.5).is_empty():
		_try("mend_wounds")
	elif fighter.mana_tapped > 0 and mana == 0 and distance > 6.0 and can.call("refocus"):
		_try("refocus")
	elif fighter.concentrating.is_empty() and crowd >= 1 and can.call("bless") and rng.randf() < 0.5:
		_try("bless")
	elif fighter.concentrating.is_empty() and can.call("searing_smite") and distance < 4.0 and rng.randf() < 0.4:
		_try("searing_smite")
	elif distance < 2.4 and crowd >= 2 and can.call("word_of_radiance"):
		_try("word_of_radiance")
	elif distance < 2.4 and mana > 0 and can.call("divine_smite") and rng.randf() < 0.5:
		_try("divine_smite")
	elif distance > 4.0 and fighter.can_see(foe.chest()):
		for id: String in ["spirit_weapon", "guiding_bolt", "holy_flame", "hearthflame"]:
			if can.call(id) and (Spells.cost(id) == 0 or rng.randf() < 0.35):
				_try(id)
				break


## A Cleric keeps everyone standing first, turns the dead, and lights up whoever's further off.
func _fight_like_a_cleric(foe: Fighter, distance: float, crowd: int) -> void:
	var can := func(id: String) -> bool:
		return fighter.has_move(id) and fighter.cooldown_left(id) <= 0.0 \
			and Spells.affordable(fighter, id) and ClassFeatures.has_left(fighter, id)
	var near := AbilityRunner.to_heal(fighter, 9.0)
	var hurt := near.filter(func(h: Fighter) -> bool: return h.hp < h.max_hp * 0.5 or h.needs_help())
	var touch := AbilityRunner.to_heal(fighter, ClassFeatures.TOUCH).filter(func(h: Fighter) -> bool: return h.hp < h.max_hp * 0.5 or h.needs_help())
	var dead := AbilityRunner.foes_within(fighter, 9.0).filter(func(f: Fighter) -> bool: return String(f.data.get("race", "")) in Spells.UNHOLY)
	if hurt.size() >= 2 and can.call("warmth_of_home"):
		_try("warmth_of_home")
	elif not touch.is_empty() and can.call("mend_wounds"):
		_try("mend_wounds")
	elif dead.size() >= 2 and can.call("destroy_the_profane"):
		_try("destroy_the_profane")
	elif fighter.mana_tapped > 0 and Spells.ready_dice(fighter) == 0 and distance > 6.0 and can.call("refocus"):
		_try("refocus")
	elif fighter.concentrating.is_empty() and crowd >= 2 and can.call("guardian_spirits"):
		_try("guardian_spirits")
	elif fighter.concentrating.is_empty() and crowd >= 1 and can.call("bless") and rng.randf() < 0.5:
		_try("bless")
	elif distance < 2.4 and crowd >= 2 and can.call("word_of_radiance"):
		_try("word_of_radiance")
	elif distance > 4.0 and fighter.can_see(foe.chest()):
		for id: String in ["spirit_weapon", "guiding_bolt", "holy_flame", "hearthflame"]:
			if can.call(id) and (Spells.cost(id) == 0 or rng.randf() < 0.35):
				_try(id)
				break


func _use_class_ability(foe: Fighter) -> bool:
	if fighter.feature("lay_on_hands") > 0.0 and ClassFeatures.pool(fighter) >= 8.0:
		for friend in AbilityRunner.to_heal(fighter, ClassFeatures.TOUCH):
			if friend.hp < friend.max_hp * 0.45 or not friend.disease.is_empty() and not Disease.is_curse(friend.disease) and ClassFeatures.pool(fighter) >= ClassFeatures.CURE:
				_try("lay_on_hands")  # wounds, or a disease to cure
				return true
	# Lesser foes die too fast to be worth naming.
	var worthy: bool = not ClassFeatures.has_mark(fighter) and not foe.data.get("minion", false)
	if worthy and fighter.feature("challenge") > 0.0 and foe.challenger == null and fighter.flat_distance(foe) < ClassFeatures.CHALLENGE_REACH:
		_try("challenge")
		return true
	if worthy and fighter.feature("quarry") > 0.0 and fighter.can_see(foe.chest()):
		_try("quarry")
		return true
	return _use_heritage(foe)


## Heritage buttons: the breath into a crowd, a bolt or acid at range, claws and horn up close.
func _use_heritage(foe: Fighter) -> bool:
	var known := func(id: String) -> bool:
		return (id in fighter.abilities or id in fighter.special_list()) and fighter.cooldown_left(id) <= 0.0 and ClassFeatures.has_left(fighter, id)
	var distance := fighter.flat_distance(foe)
	if known.call("draconic_breath") and Spells.caught(fighter, fighter.global_position, Heritage.BREATH_REACH, true).filter(
			func(other: Fighter) -> bool: return fighter.is_hostile_to(other)).size() >= 2:
		_try("draconic_breath")
		return true
	if known.call("psychic_lance") and distance > 3.0 and distance < Heritage.LANCE_REACH and fighter.can_see(foe.chest()) and rng.randf() < 0.4:
		_try("psychic_lance")
		return true
	if known.call("acid_spit") and distance < Heritage.ACID_REACH and rng.randf() < 0.3:
		_try("acid_spit")
		return true
	var near := AbilityRunner.foes_within(fighter, Heritage.PARTY_REACH).size()
	if known.call("storm_trumpet") and Spells.caught(fighter, fighter.global_position, Heritage.BREATH_REACH, true).filter(
			func(other: Fighter) -> bool: return fighter.is_hostile_to(other)).size() >= 2:
		_try("storm_trumpet")
		return true
	for id: String in ["roar", "warning_colours", "calming_presence", "heady_scent"]:
		if known.call(id) and near >= 2:
			_try(id)
			return true
	if known.call("eat_honey") and fighter.hp < fighter.max_hp * 0.4:
		_try("eat_honey")
		return true
	if known.call("drink") and Alchemy.wants_drink(fighter):
		_try("drink")  # below a third, or poisoned with the cure
		return true
	if known.call("steady_ally") and AbilityRunner.to_heal(fighter, Spells.STEADY_REACH).any(
			func(friend: Fighter) -> bool: return friend != fighter and friend.is_up() and friend.mana_tapped > 0 and Spells.ready_dice(friend) <= 1):
		_try("steady_ally")  # a friend beside them is running dry
		return true
	if known.call("war_howl") and near >= 1 and fighter.hp < fighter.max_hp * 0.6:
		_try("war_howl")
		return true
	if known.call("field_surgeon") and AbilityRunner.friends_within(fighter, Heritage.BESIDE + 0.7).any(
			func(friend: Fighter) -> bool: return friend.is_up() and friend.hp < friend.max_hp * 0.5):
		_try("field_surgeon")
		return true
	var worthy: bool = foe.data.get("elite", false) or foe.data.has("nemesis") or foe.data.get("boss", false)
	for id: String in ["mind_grip", "darkfire"]:
		if known.call(id) and worthy and distance < Heritage.FAR_REACH and fighter.can_see(foe.chest()):
			_try(id)
			return true
	if known.call("grapple") and distance < Grapple.REACH and Grapple.can_hold(foe) and not Grapple.grappled(foe) \
			and float(fighter.war_waits.get("grapple", 0.0)) <= 0.0 and foe.target is Fighter and foe.target != fighter \
			and (not (foe.target as Fighter).is_up() or (foe.target as Fighter).hp < (foe.target as Fighter).max_hp * 0.5):
		_try("grapple")  # a foe going for a hurt or fallen friend
		return true
	if known.call("death_roll") and distance < 2.2 and (foe.has_effect("rooted") or Grapple.grappled(foe)):
		_try("death_roll")
		return true
	if known.call("raptor_pounce") and distance > 1.8 and distance < Heritage.POUNCE_REACH + 1.0 and rng.randf() < 0.3:
		_try("raptor_pounce")
		return true
	for id: String in ["horn", "claws", "natural_weapons", "mutant_claws", "bite", "tusks", "jaws", "fangs"]:
		if known.call(id) and distance < 2.0 and rng.randf() < 0.25:
			_try(id)
			return true
	return false


## A spare Thrown weapon from the pack, at a foe in sight and in range. Never the one in hand.
func _throw_spare(foe: Fighter) -> bool:
	if not "throw_weapon" in fighter.abilities or fighter.ranged_mode or order == Squad.Order.RETREAT or Thrown.spares(fighter) <= 0:
		return false
	var distance := fighter.flat_distance(foe)
	if distance < THROW_REACH.x or distance > THROW_REACH.y or not fighter.can_see(foe.chest()) or rng.randf() >= THROW_CHANCE:
		return false
	_try("throw_weapon")  # holds it if a friend is in the line
	return fighter.intent.ability >= 0


## The fight over: walk to whatever they threw and pick it up. Only their own. True while busy at it.
func _fetch_thrown() -> bool:
	if fighter.thrown_items.is_empty() or order in [Squad.Order.HOLD, Squad.Order.RETREAT] or _threat(FETCH_REACH):
		return false
	for pile in level.piles_near(fighter.global_position, FETCH_REACH):
		if pile in _no_room or not pile.pieces.any(_threw):
			continue
		var gap := pile.global_position - fighter.global_position
		if Vector2(gap.x, gap.z).length() > 1.2:
			steer_to(pile.global_position, 0.6)
			return true
		for i in range(pile.pieces.size() - 1, -1, -1):
			var piece: Dictionary = pile.pieces[i]
			if not _threw(piece):
				continue
			pile.pieces.remove_at(i)
			if not Thrown.take_back(fighter, piece):
				pile.pieces.append(piece)
				fighter.thrown_items.append(piece)
				_no_room.append(pile)
		if pile.pieces.is_empty():
			pile.enabled = false
			pile.visible = false
		Sfx.play("coin", fighter)
		return true
	return false


func _threw(piece: Dictionary) -> bool:
	return fighter.thrown_items.any(func(t: Dictionary) -> bool: return is_same(t, piece))


func _try(id: String) -> void:
	if id in Spells.CHANNELS and "channel_divinity" in fighter.abilities:
		id = "channel_divinity"  # one button: AbilityRunner.channel_pick chooses
	if id in fighter.cantrips and fighter.loaded_cantrip() != id:
		if fighter.cooldown_left(id) > 0.0 or not FriendlyFire.caught_by_ability(fighter, id, CLEAR_LANE).is_empty():
			return
		fighter.intent.cantrip = fighter.cantrips.find(id)
		fighter.intent.special = fighter.special_list().find(fighter.loaded_cantrip())
		return
	if fighter.cooldown_left(id) > 0.0 or not fighter.hands_free_for(id) or not FriendlyFire.caught_by_ability(fighter, id, CLEAR_LANE).is_empty():
		return
	if id in fighter.special_list():
		fighter.intent.special = fighter.special_list().find(id)
	elif id in fighter.abilities:
		fighter.intent.ability = fighter.abilities.find(id)
