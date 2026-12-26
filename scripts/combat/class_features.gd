class_name ClassFeatures
## What the level 1 class features do. How strong they are, and who has them, is HeroKits.FEATURES.

const CHALLENGE_REACH := 10.0
const CHALLENGE_EVERY := 6.0      ## seconds before the same foe can be burned again
const CHALLENGE_HOLDS := 3.0      ## seconds a challenged foe goes straight for the paladin
const TOUCH := 2.2
const QUARRY_REACH := 27.0
const LIGHT_SHARE := 0.5          ## of the quarry's extra damage, for light blows
const SNEAK_EVERY := Spells.TURN
const BESIDE := 2.5               ## a friend this close to the foe opens it to a sneak attack
const QUICK_WIND := 0.67          ## share of Second Wind's time a fighter needs
const CURE := 5.0 * HeroKits.HP_SCALE  ## Lay on Hands: what curing poison, bleeding or burning takes from the pool
const AILMENTS := ["poison", "bleed", "burn"]

const HOLY := Color("ffe08a")
const HUNT := Color("8fd07a")
const KNIFE := Color("e8574a")


# --- Passive: what a clean hit adds ---

## Extra damage for this blow, before the victim's armour.
## unaware: hasn't seen the attacker, or a Guiding Bolt guides the blow. ranged: a shot or a thrown blade.
static func extra_damage(f: Fighter, victim: Fighter, heavy: bool, unaware: bool, ranged := false) -> float:
	if not f.is_hostile_to(victim):
		return 0.0
	var extra := 0.0
	if victim == f.menaced:
		extra += f.feature("superiority")  # Villain's Menace
	if f.has_effect("crushing"):
		extra += f.feature("crushing")  # Crushing Blow: the CON die and the Superiority Die
	if f.feature("sacred_strike") > 0.0 and f.sacred_wait <= 0.0:
		f.sacred_wait = Spells.SACRED_EVERY
		extra += f.feature("sacred_strike")  # the Cleric's Sacred Strike
		Events.feature_used.emit(f, victim, "SACRED STRIKE", HOLY)
	if f.has_effect("retribution") and f.singled_out == victim:
		f.effects.erase("retribution")
		extra += f.feature("retribution")  # the Avenger's Retribution
		Events.feature_used.emit(f, victim, "RETRIBUTION", HOLY)
	if f.feature("quarry") > 0.0 and f.singled_out == victim:
		extra += quarry_die(f, victim) * (1.0 if heavy or ranged else LIGHT_SHARE)
		RangerPaths.horde_breaker(f, victim, quarry_die(f, victim))
	if ranged:
		extra += f.feature("archer")  # the Stargazer's Archer
	if f.feature("sneak_attack") > 0.0 and f.sneak_wait <= 0.0 and (ranged or f.gear_tags.get("sneaky", false)) \
			and (unaware or victim.has_effect("guided") or victim.has_effect("blinded") or _beset(f, victim) or RoguePaths.untouched(f, victim)):
		f.sneak_wait = SNEAK_EVERY  # a Finesse, Precision or ranged weapon only
		extra += RoguePaths.sneak(f, victim, unaware)
		Events.feature_used.emit(f, victim, "SNEAK ATTACK", KNIFE)
	extra += Exploits.exposed(f, victim)
	extra += WarPaths.extra_damage(f, victim)
	extra += Oaths.sacred_edge(f, victim, heavy)
	return extra


## The Avenger's Oath of Enmity: more against the challenged foe, while no other foe is close.
static func enmity(f: Fighter, victim: Fighter) -> float:
	if not is_instance_valid(f) or f.feature("enmity") <= 0.0 or f.singled_out != victim:
		return 1.0
	for foe in AbilityRunner.foes_within(f, Spells.ENMITY_ALONE):
		if foe != victim:
			return 1.0
	return Spells.ENMITY


## The Avenger's Retribution: the challenged foe hurt one of the Paladin's friends.
static func wronged(source: Fighter, victim: Fighter) -> void:
	if not is_instance_valid(source) or source.challenger == null or source.challenger == victim:
		return
	var paladin := source.challenger
	if paladin.feature("retribution") > 0.0 and paladin.faction == victim.faction and paladin.is_up():
		paladin.add_effect("retribution", Spells.TURN)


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
	foe.take_damage(paladin.feature("challenge") * paladin.vigour(), paladin, "Radiant")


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
	RangerPaths.marked(f, foe)
	Events.say("%s hunts the %s" % [f.display_name, foe.display_name], HUNT)
	if f.feature("slayer") > 0.0:
		Events.say(lore(foe), HUNT)  # Monster Lore
	return ""


## The Quarry Die, and a size larger for a Monster Slayer against what they hunt.
static func quarry_die(f: Fighter, victim: Fighter) -> float:
	return (f.feature("quarry") + (HeroKits.HP_SCALE if slays(f, victim) else 0.0) + RangerPaths.die_bonus(f, victim)) * RangerPaths.die_mult(f, victim)


## Slayer's Mark: the Monster Slayer's quarry is a Bloomspawn, Demon, Dragon, Spirit or Undead.
static func slays(f: Fighter, victim: Fighter) -> bool:
	return f.feature("slayer") > 0.0 and kind_of(victim.data) in Spells.SLAYS


## Beast, Bloomspawn, Person, Undead and so on, from the monster's entry; "" for a hero.
static func kind_of(data: Dictionary) -> String:
	return String(Rulebook.monsters().get(String(data.get("monster", "")), {}).get("type", ""))


## Monster Lore: what a marked foe resists, and what it fears.
static func lore(foe: Fighter) -> String:
	var parts: Array[String] = []
	for pair: Array in [["immune", "unharmed by"], ["resists", "resists"], ["vulnerable", "weak to"]]:
		var types: Array = foe.data.get(pair[0], [])
		if not types.is_empty():
			parts.append("%s %s" % [pair[1], ", ".join(types)])
	if not Array(foe.data.get("resists_mundane", [])).is_empty():
		parts.append("shrugs off ordinary weapons (magic gets through%s)" % (", and silver" if foe.data.get("silver_bites", false) else ""))
	var kind := kind_of(foe.data)
	return "%s%s: %s." % [foe.display_name, " (%s)" % kind if kind else "", "; ".join(parts) if parts else "nothing it shrugs off, nothing it fears"]


## The fallen first, then whoever has lost the most, then whoever is poisoned, bleeding or burning.
## Curing those takes CURE from the pool; the rest heals.
static func lay_on_hands(f: Fighter) -> String:
	var patient := f
	for hero in AbilityRunner.to_heal(f, TOUCH):
		if hero.needs_help() and not patient.needs_help() or hero.max_hp - hero.hp > patient.max_hp - patient.hp:
			patient = hero
	if patient.max_hp - patient.hp < 1.0 and not patient.needs_help():
		for hero in AbilityRunner.to_heal(f, TOUCH):
			if _ailing(hero):
				patient = hero
	var cured := false
	if _ailing(patient) and pool(f) >= CURE:
		for ailment: String in AILMENTS:
			patient.effects.erase(ailment)
		Disease.cure(patient)  # a disease too
		f.use_up("lay_on_hands", CURE)
		cured = true
		Events.feature_used.emit(f, patient, "CURED", HOLY)
	var amount := minf(patient.max_hp - patient.hp, pool(f))
	if amount < 1.0 and not (patient.needs_help() and pool(f) >= 1.0):
		return "" if cured else "Nobody beside you is hurt"
	amount = maxf(amount, 1.0)
	patient.heal(amount)
	f.use_up("lay_on_hands", amount)
	Events.feature_used.emit(f, patient, "+%d" % roundi(amount), HOLY)
	return ""


static func _ailing(hero: Fighter) -> bool:
	return AILMENTS.any(func(a: String) -> bool: return hero.has_effect(a)) or not hero.disease.is_empty() and not Disease.is_curse(hero.disease)


static func pool(f: Fighter) -> float:
	return f.feature("lay_on_hands") - float(f.spent.get("lay_on_hands", 0.0))


# --- The Fighter ---

static func action_surge(f: Fighter) -> String:
	if not has_left(f, "action_surge"):
		return "Action Surge is spent until you camp"
	if f.spent.has("action_surge"):
		WarPaths.fresh_fury(f)  # the Warmonger: 2 War Dice
	else:
		f.use_up("action_surge", 1.0)
	if f.feature("ascendant") > 0.0:
		f.add_effect("ascendant", Feats.ASCENDANT_FOR)
		Events.feature_used.emit(f, f, "ASCENDANT", WarPaths.LIGHT)
	f.stamina = f.max_stamina
	f.exhausted = false
	f.add_effect("surging", Feats.SURGE_FOR)
	Events.feature_used.emit(f, f, "ACTION SURGE", Color("e0913a"))
	return ""


static func unstoppable(f: Fighter) -> String:
	f.temp_hp = maxf(f.temp_hp, f.feature("unstoppable"))
	Events.feature_used.emit(f, f, "UNSTOPPABLE", Color("e0913a"))
	return ""


## The friend in most trouble, pulled to your side.
static func get_over_here(f: Fighter) -> String:
	var friend: Fighter = null
	for other in AbilityRunner.friends_within(f, Feats.PULL_REACH):
		if other == f or other.carried_by:
			continue
		if friend == null or other.hp / other.max_hp < friend.hp / friend.max_hp:
			friend = other
	if friend == null:
		return "Nobody near enough to pull over"
	var spot := f.global_position + f.global_basis.x * 1.2
	spot.y = friend.global_position.y
	friend.create_tween().tween_property(friend, "global_position", spot, 0.25)
	Events.say("%s hauls %s over" % [f.display_name, friend.display_name], Color("e0913a"))
	return ""


## Is there anything left of this until the next camp?
static func has_left(f: Fighter, id: String) -> bool:
	match id:
		"lay_on_hands": return pool(f) >= 1.0
		"action_surge": return not f.spent.has(id) or WarPaths.fury_ready(f)
		"rally": return float(f.spent.get(id, 0.0)) < f.feature("rally_uses")
		"destroy_the_profane", "warmth_of_home", "preserve_life", "guided_strike", "radiance_of_the_dawn", "channel_divinity": return Spells.channel_left(f)
	return Heritage.has_left(f, id)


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
