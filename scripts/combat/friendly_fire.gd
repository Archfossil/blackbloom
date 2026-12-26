class_name FriendlyFire
## Heroes can hurt each other. This works out who a blow, shot or spell would catch, both when it
## lands and beforehand: AI heroes use it to hold back or step clear, the player's view to warn.
## Denizens never hit their own.

const SHARE := 0.5                ## how much of the damage, stagger and effects a friend takes
const BODY := 0.5                 ## a projectile passing this close to a foe hits
const FRIEND_BODY := 0.32         ## friends get the benefit of the doubt: only a real hit counts
const FRIEND_ARC := 0.75          ## share of a swing's arc that catches them, and no extra reach
const LEEWAY := 0.2              ## metres added when predicting: attackers step in as they swing

enum Risk { NONE, IN_REACH, COMING }

## Abilities that hit everyone round the caster.
const BURST := {"earthshaker": 5.0, "frost_ring": 5.0, "draconic_breath": Heritage.BREATH_REACH, "storm_trumpet": Heritage.BREATH_REACH}
## Abilities that throw something, and how wide it bursts.
const THROWN := {"hand_axe": 0.0, "throwing_knife": 0.0, "sleep_dart": 0.0, "fireball": 3.0, "barbed_arrow": 0.0, "pinning_shot": 0.0,
	"psychic_lance": 0.0, "acid_spit": 0.0, "throw_weapon": 0.0}


static func between(source: Fighter, other: Fighter) -> bool:
	return source != other and source.faction == other.faction and source.faction == Fighter.Faction.PARTY


## Can anything `source` does hurt `other` at all?
static func can_hurt(source: Fighter, other: Fighter) -> bool:
	return source.is_hostile_to(other) or between(source, other)


static func share(source: Fighter, other: Fighter) -> float:
	return SHARE if between(source, other) else 1.0


static func body(source: Fighter, other: Fighter) -> float:
	return FRIEND_BODY if between(source, other) else BODY


static func everyone_within(source: Fighter, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in source.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and can_hurt(source, other) and source.flat_distance(other) <= radius:
			out.append(other)
	return out


## Damage from anything that can't be blocked or dodged: bursts, blasts, throws.
static func hurt(source: Fighter, victim: Fighter, damage: float, stagger: float, effects := {}, type := "") -> void:
	var part := share(source, victim)
	victim.take_damage(damage * part * source.vigour(), source, type)
	if victim.is_up():
		victim.stagger(stagger * part)
		for effect: String in effects:
			victim.add_effect(effect, effects[effect] * part)
		victim.attacked_by.emit(source)
	Events.hit_resolved.emit(source, victim, Fighter.Result.HIT, victim.chest())


# --- Looking ahead ---

## Friends this attack would hit if it landed now.
static func caught_by_attack(f: Fighter, swing: Attack, lane := 0.1) -> Array[Fighter]:
	if swing.ranged:
		return _friends(f, _on_line(f, swing.reach, swing.shot.get("pierce", false), lane))
	return _friends(f, f.victims_of(swing, LEEWAY))


static func caught_by_ability(f: Fighter, id: String, lane := 0.1) -> Array[Fighter]:
	var spec: Dictionary = Abilities.DATA[id]
	if spec.has("attack"):
		return caught_by_attack(f, Attack.from_special(spec.attack, f.guard), lane)
	if BURST.has(id):
		return _friends(f, everyone_within(f, BURST[id] + LEEWAY))
	if id == "volley":
		return _friends_near(f, AbilityRunner.volley_spot(f), AreaStrike.RADIUS + 0.3 + LEEWAY)
	if THROWN.has(id):
		var line := _on_line(f, 24.0, false, lane)
		var blast: float = THROWN[id]
		if blast <= 0.0:
			return _friends(f, line)
		var lands := line[0].global_position if not line.is_empty() else _reach_end(f, 24.0)
		return _friends_near(f, lands, blast + 0.6 + LEEWAY)
	return []


## Friends in danger from what `f` is doing (COMING) or could do from here (IN_REACH).
static func at_risk(f: Fighter) -> Dictionary:
	var caught: Array[Fighter] = []
	var risk := Risk.COMING
	if f.is_up():
		match f.state:
			Fighter.State.WINDUP:
				caught = caught_by_attack(f, f.attack)
			Fighter.State.CAST:
				caught = caught_by_ability(f, f.casting())
			_:
				risk = Risk.IN_REACH
				if f.ranged_mode:
					caught = caught_by_attack(f, Attack.from_shot(f.weapon, f.guard, false))
				elif f.in_stance():
					caught = caught_by_attack(f, Attack.from_weapon(f.weapon, f.guard, false))
	var out := {}
	for friend in caught:
		out[friend] = risk
	return out


static func _friends(f: Fighter, list: Array[Fighter]) -> Array[Fighter]:
	return list.filter(func(other: Fighter) -> bool: return between(f, other))


static func _friends_near(f: Fighter, spot: Vector3, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other in _friends(f, everyone_within(f, 80.0)):
		if Vector2(other.global_position.x - spot.x, other.global_position.z - spot.z).length() < radius:
			out.append(other)
	return out


## Everyone a shot from here would reach, nearest first. Without `pierce` it stops at the first.
## `lane` is extra room to leave beside friends.
static func _on_line(f: Fighter, reach: float, pierce: bool, lane := 0.1) -> Array[Fighter]:
	var from := f.chest()
	var end := _reach_end(f, reach)
	var out: Array[Fighter] = []
	for other in everyone_within(f, reach + 1.0):
		var line := other.body_line()
		var near := Geometry3D.get_closest_points_between_segments(from, end, line[0], line[1])
		if near[0].distance_to(near[1]) < body(f, other) + (lane if between(f, other) else 0.0):
			out.append(other)
	out.sort_custom(func(a: Fighter, b: Fighter) -> bool: return f.flat_distance(a) < f.flat_distance(b))
	return out if pierce else out.slice(0, 1)


## Where a shot stops if it meets nobody.
static func _reach_end(f: Fighter, reach: float) -> Vector3:
	var from := f.chest()
	var end := from + f.aim_direction() * reach
	var hit := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, end, 1))
	return hit.position if hit else end
