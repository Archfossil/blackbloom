class_name WarPaths
## The Fighter's subclasses in a duel (Feats.SUBCLASSES): the Warmonger's War Dice, the Champion's
## criticals, the Guardian's shield, the Exalted's light and the Kensei's blades. Numbers come from
## HeroKits.fighter_features; the hooks are in Fighter, ClassFeatures and Spells.

const WAR := Color("c2562f")
const LIGHT := Color("ffe08a")
const STEEL := Color("b8c4cc")


## Weapons in the Fighter Arsenal: what a Kensei can choose from.
static func arsenal() -> Array[String]:
	var out: Array[String] = []
	var gear: Dictionary = Rulebook.classes().get("Fighter", {}).get("gear", {})
	for name: String in gear:
		if Catalog.is_weapon(gear[name]):
			out.append(name)
	return out


## Every few seconds, once: true and the clock starts again, or false while it runs.
static func ready(f: Fighter, key: String, every: float) -> bool:
	if float(f.war_waits.get(key, 0.0)) > 0.0:
		return false
	f.war_waits[key] = every
	return true


## Each frame: the clocks run down, a Survivor knits, an Ascendant's light heals.
static func tick(f: Fighter, delta: float) -> void:
	for key: String in f.war_waits.keys():
		f.war_waits[key] = float(f.war_waits[key]) - delta
	if not f.is_up():
		return
	if f.feature("survivor") > 0.0 and f.hp <= f.max_hp * 0.5 and ready(f, "survivor", Spells.TURN):
		f.heal(f.feature("survivor"))
		Events.feature_used.emit(f, f, "SURVIVOR", WAR)
	if f.has_effect("ascendant") and ready(f, "ascendant", Spells.TURN):
		for friend in AbilityRunner.friends_within(f, Feats.ASCENDANT_REACH):
			if friend.is_up():
				friend.heal(Feats.ASCENDANT_HEAL * HeroKits.HP_SCALE)


# --- The Warmonger ---

static func war_left(f: Fighter) -> int:
	return maxi(int(f.feature("war_dice")) - int(f.spent.get("war_dice", 0)), 0)


static func spend_war(f: Fighter, dice := 1) -> bool:
	if war_left(f) < dice:
		return false
	f.spent["war_dice"] = int(f.spent.get("war_dice", 0)) + dice
	return true


## A node secured: War Dice back, and the once-a-node uses.
static func secured(f: Fighter) -> void:
	f.spent.erase("war_dice")
	f.spent.erase("fresh_fury")
	f.spent.erase("unbroken")


## A feat strike landed. Press the Attack and Break Their Will: a War Die adds the Superiority Die
## again, and the foe is frightened.
static func feat_landed(f: Fighter, victim: Fighter, swing: Attack) -> void:
	if f.feature("war_dice") <= 0.0 or not f.is_hostile_to(victim) or not spend_war(f):
		return
	Events.feature_used.emit(f, victim, "BREAK THEIR WILL", WAR)
	victim.take_damage(f.feature("war_die") * f.vigour(), f, swing.type)
	if victim.is_up():
		victim.commanded_by = f
		victim.add_effect("frightened", Feats.WAR_FEAR * Spells.control_share(victim))


## Fresh Fury: Action Surge spent, 2 War Dice use it again, once a node.
static func fury_ready(f: Fighter) -> bool:
	return f.feature("war_dice") > 0.0 and not f.spent.has("fresh_fury") and war_left(f) >= 2


static func fresh_fury(f: Fighter) -> void:
	spend_war(f, 2)
	f.spent["fresh_fury"] = 1
	Events.feature_used.emit(f, f, "FRESH FURY", WAR)


## Grim Endurance: Second Wind spends a War Die to heal its value more.
static func grim_endurance(f: Fighter) -> float:
	if f.feature("war_dice") > 0.0 and spend_war(f):
		Events.feature_used.emit(f, f, "GRIM ENDURANCE", WAR)
		return f.feature("war_die")
	return 0.0


## A foe fell to this hero. Turn the Tide: a War Die back, and friends near hit harder for a moment.
static func on_kill(f: Fighter, _victim: Fighter) -> void:
	if f.feature("turn_tide") <= 0.0 or not f.is_up():
		return
	f.spent["war_dice"] = maxi(int(f.spent.get("war_dice", 0)) - 1, 0)
	for friend in AbilityRunner.friends_within(f, 9.0):
		if friend != f:
			friend.add_effect("tide", Feats.TIDE_FOR)
	Events.feature_used.emit(f, f, "TURN THE TIDE", WAR)


# --- What a blow that lands does ---

## A melee blow landed on this victim: double for a Champion's critical, more after Turn the Tide.
static func blow_mult(source: Fighter, victim: Fighter) -> float:
	var mult := 1.0
	if not source.is_hostile_to(victim):
		return mult
	if source.has_effect("tide"):
		source.effects.erase("tide")
		mult *= Feats.TIDE
	var chance := (Feats.CRIT_CHANCE if source.feature("champion") > 0.0 else 0.0) + Talents.crit_chance(source)  # Critical Training
	if chance > 0.0 and source.rng.randf() < chance:
		Events.feature_used.emit(source, victim, "CRITICAL", WAR)
		mult *= 2.0
		Talents.critical(source)  # Heavy Weapon Mastery
	return mult


## Extra damage on a hit: Exalted Strike, and a Kensei's blade.
static func extra_damage(f: Fighter, victim: Fighter) -> float:
	var out := 0.0
	if f.feature("exalted") > 0.0 and (f.has_effect("ascendant") or ready(f, "exalted", Spells.TURN)):
		var kind := ClassFeatures.kind_of(victim.data)
		out += f.feature("superiority") * (2.0 if kind in ["Undead", "Demon"] else 1.0)
		Events.feature_used.emit(f, victim, "EXALTED STRIKE", LIGHT)
	if f.feature("kensei") > 0.0 and f.gear_tags.get("kensei", false) and ready(f, "kensei", Spells.TURN):
		out += f.feature("superiority")
	return out


## Any melee blow that landed. Hold the Line: a foe moving away is rooted a moment.
static func landed(f: Fighter, victim: Fighter) -> void:
	if f.feature("hold_line") <= 0.0 or not f.gear_tags.get("shield", false) or not f.is_hostile_to(victim):
		return
	var away := (victim.global_position - f.global_position) * Vector3(1, 0, 1)
	if victim.velocity.dot(away.normalized()) > 1.0:
		victim.add_effect("rooted", Feats.HOLD_ROOT * Spells.control_share(victim))
		Events.feature_used.emit(f, victim, "HOLD THE LINE", STEEL)


## One with the Blade: a Kensei blow that's blocked still lands for half, every few seconds.
static func through_guard(source: Fighter, victim: Fighter, swing: Attack, part: float) -> void:
	if source.feature("one_with_blade") > 0.0 and source.gear_tags.get("kensei", false) and source.is_hostile_to(victim) \
			and ready(source, "blade", Spells.TURN):
		victim.take_damage(swing.damage * part * 0.5, source, swing.type)
		Events.feature_used.emit(source, victim, "ONE WITH THE BLADE", STEEL)


# --- The Guardian ---

static var _interposing := false


## A friend with their shield raised within reach, who steps in front of this blow.
static func interposer(victim: Fighter, source: Fighter) -> Fighter:
	if _interposing or source == null or not source.is_hostile_to(victim):
		return null
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if other != victim and other.faction == victim.faction and other.feature("interpose") > 0.0 and other.is_up() \
				and other.has_effect("shield_up") and other.flat_distance(victim) <= Feats.GUARD_REACH:
			return other
	return null


## Interpose: the guardian takes the blow, the Superiority Die less; once a node, at level 5, half.
static func interpose(guard: Fighter, source: Fighter, swing: Attack) -> void:
	var was := swing.damage
	swing.damage = maxf(was - guard.feature("superiority") - guard.feature("bulwark"), 0.0)  # the Paladin's Unbreakable Bulwark
	if guard.feature("unbroken") > 0.0 and not guard.spent.has("unbroken"):
		guard.spent["unbroken"] = 1
		swing.damage *= 0.5
	Events.feature_used.emit(guard, guard, "AEGIS" if guard.feature("aegis") > 0.0 else "INTERPOSE", STEEL)
	if guard.feature("aegis") > 0.0 and source.is_up():
		ClassFeatures.single_out(guard, source, "challenged")  # the attacker answers the Divine Challenge
	_interposing = true
	var result := guard.receive_attack(source, swing)
	_interposing = false
	swing.damage = was
	Events.hit_resolved.emit(source, guard, result, guard.chest())


## Defense from friends and stances: a Guardian's Shield Wall beside you, and Agile Parry.
static func defense(f: Fighter) -> float:
	var out := Feats.AGILE_DEFENSE if f.has_effect("agile_parry") else 0.0
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.feature("guardian") > 0.0 and other.is_up() \
				and other.gear_tags.get("shield", false) and other.flat_distance(f) <= Feats.GUARD_REACH:
			return out + Feats.WALL_DEFENSE
	return out


## Unbroken: a Guardian with a shield, and friends beside them, can't be pushed.
static func steadfast(f: Fighter) -> bool:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.feature("unbroken") > 0.0 and other.is_up() \
				and other.gear_tags.get("shield", false) and other.flat_distance(f) <= Feats.GUARD_REACH:
			return true
	return false
