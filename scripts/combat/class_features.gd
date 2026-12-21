class_name ClassFeatures
## What the level 1 class features do. How strong they are, and who has them, is HeroKits.FEATURES.

const CHALLENGE_REACH := 10.0
const CHALLENGE_EVERY := 6.0      ## seconds before the same foe can be burned again
const CHALLENGE_HOLDS := 3.0      ## seconds a challenged foe goes straight for the paladin
const TOUCH := 2.2
const STANCH_COST := 8.0          ## what stopping someone's bleeding takes from the pool
const QUARRY_REACH := 27.0
const LIGHT_SHARE := 0.5          ## of the quarry's extra damage, for light blows
const SNEAK_EVERY := 6.0
const BESIDE := 2.5               ## a friend this close to the foe opens it to a sneak attack
const QUICK_WIND := 0.67          ## share of Second Wind's time a fighter needs

const HOLY := Color("ffe08a")
const HUNT := Color("8fd07a")
const KNIFE := Color("e8574a")


# --- Passive: what a clean hit adds ---

## Extra damage for this blow, before the victim's armour.
static func extra_damage(f: Fighter, victim: Fighter, heavy: bool, unaware: bool) -> float:
	if not f.is_hostile_to(victim):
		return 0.0
	var extra := 0.0
	if f.feature("quarry") > 0.0 and f.singled_out == victim:
		extra += f.feature("quarry") * (1.0 if heavy else LIGHT_SHARE)
	if f.feature("sneak_attack") > 0.0 and f.sneak_wait <= 0.0 and (unaware or _beset(f, victim)):
		f.sneak_wait = SNEAK_EVERY
		extra += f.feature("sneak_attack")
		Events.feature_used.emit(f, victim, "SNEAK ATTACK", KNIFE)
	return extra


## Has one of f's friends got their attention?
static func _beset(f: Fighter, victim: Fighter) -> bool:
	return AbilityRunner.friends_within(f, 30.0).any(func(friend: Fighter) -> bool:
		return friend != f and friend.flat_distance(victim) < BESIDE)


# --- Singling someone out: the challenge and the quarry ---

static func single_out(f: Fighter, foe: Fighter, how: String) -> void:
	forget(f)
	f.singled_out = foe
	foe.add_effect(how, INF)
	if how == "challenged":
		if foe.challenger and foe.challenger != f:
			foe.challenger.singled_out = null
		foe.challenger = f


static func forget(f: Fighter) -> void:
	var foe := f.singled_out
	f.singled_out = null
	if not is_instance_valid(foe):
		return
	if foe.challenger == f:
		foe.challenger = null
		foe.effects.erase("challenged")
	elif f.feature("quarry") > 0.0 and not foe.get_tree().get_nodes_in_group("fighters").any(func(o: Fighter) -> bool: return o != f and o.singled_out == foe and o.feature("quarry") > 0.0):
		foe.effects.erase("quarry")


static func has_mark(f: Fighter) -> bool:
	return is_instance_valid(f.singled_out) and f.singled_out.is_up() and not f.singled_out.pacified


## A challenged foe has just attacked, landed or not. Anyone but the paladin, and it burns.
static func answer_for(foe: Fighter, aimed_at: Fighter) -> void:
	var paladin := foe.challenger
	if paladin == null or aimed_at == null or aimed_at == paladin or foe.challenge_wait > 0.0 or not foe.is_up() or not paladin.is_up():
		return
	foe.challenge_wait = CHALLENGE_EVERY
	Events.feature_used.emit(paladin, foe, "CHALLENGED", HOLY)
	foe.take_damage(paladin.feature("challenge") * paladin.vigour(), paladin)


# --- Abilities. "" when it worked, or why it didn't. ---

static func challenge(f: Fighter) -> String:
	var foe := _pick(f, CHALLENGE_REACH)
	if foe == null:
		return "Nobody there to challenge"
	single_out(f, foe, "challenged")
	Events.say("%s challenges the %s" % [f.display_name, foe.display_name], HOLY)
	if foe.brain:
		foe.brain.taunt(f, CHALLENGE_HOLDS)
	return ""


static func quarry(f: Fighter) -> String:
	var foe := _pick(f, QUARRY_REACH)
	if foe == null:
		return "Nobody there to hunt"
	single_out(f, foe, "quarry")
	Events.say("%s hunts the %s" % [f.display_name, foe.display_name], HUNT)
	return ""


## Bleeding first, then whoever has lost the most.
static func lay_on_hands(f: Fighter) -> String:
	var patient := f
	for hero: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if hero.faction != f.faction or f.flat_distance(hero) > TOUCH:
			continue
		if hero.needs_help() and not hero.stable:
			f.use_up("lay_on_hands", minf(STANCH_COST, pool(f)))
			hero.stabilize()
			return ""
		if hero.is_up() and hero.max_hp - hero.hp > patient.max_hp - patient.hp:
			patient = hero
	var amount := minf(patient.max_hp - patient.hp, pool(f))
	if amount < 1.0:
		return "Nobody beside you is hurt"
	patient.heal(amount)
	f.use_up("lay_on_hands", amount)
	Events.feature_used.emit(f, patient, "+%d" % roundi(amount), HOLY)
	return ""


static func pool(f: Fighter) -> float:
	return f.feature("lay_on_hands") - float(f.spent.get("lay_on_hands", 0.0))


static func arcane_recovery(f: Fighter) -> String:
	if f.cooldowns.keys().all(func(id: String) -> bool: return id == "arcane_recovery"):
		return "You haven't spent anything yet"
	f.cooldowns.clear()
	f.stamina = f.max_stamina
	f.exhausted = false
	f.use_up("arcane_recovery", 1.0)
	Events.say("%s's spells come back" % f.display_name, Color("9fb4ff"))
	return ""


## Is there anything left of this until the next camp?
static func has_left(f: Fighter, id: String) -> bool:
	match id:
		"lay_on_hands": return pool(f) >= 1.0
		"arcane_recovery": return not f.spent.has(id)
	return true


## The foe you're locked onto, or the one nearest your line of sight.
static func _pick(f: Fighter, reach: float) -> Fighter:
	if is_instance_valid(f.target) and f.is_hostile_to(f.target) and f.flat_distance(f.target) <= reach:
		return f.target
	var best: Fighter = null
	var best_angle := deg_to_rad(30.0)
	var look := f.aim_direction()
	for foe in AbilityRunner.foes_within(f, reach):
		var angle := look.angle_to(f.chest().direction_to(foe.chest()))
		if angle < best_angle and f.can_see(foe.chest()):
			best = foe
			best_angle = angle
	return best
