class_name Falls
extends RefCounted
## Falling and plunging. A long fall costs 1d6 Crush for every whole 10 ft (19 ft is still 1d6),
## so a 2 m gallery is a free drop and a pit hurts. Swing while you drop and you land on whoever is
## under you: the plunge, a heavy blow made heavier by the fall, that knocks them down.

const TEN_FEET := 3.048
const PLUNGE_DROP := 1.2        ## how far you must fall for a swing to become a plunge
const PLUNGE_REACH := 1.8       ## how near the landing someone must be to take it
const PLUNGE_MULT := 2.5        ## times a heavy blow
const PLUNGE_STAGGER := 1.4     ## seconds knocked down
const AIRBORNE := 0.12          ## seconds off the ground before a swing counts as a plunge


## Whole 10 ft drops: the number of d6.
static func dice(drop: float) -> int:
	return int(floor(drop / TEN_FEET + 0.0001))


## What a fall of this many metres does, rolled.
static func damage(drop: float) -> float:
	var total := 0
	for i in dice(drop):
		total += randi_range(1, 6)
	return total * HeroKits.HP_SCALE


## The nearest foe standing where a plunging fighter lands.
static func under(f: Fighter) -> Fighter:
	var best: Fighter = null
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other == f or not other.is_up() or other.faction == f.faction or other.pacified:
			continue
		var d := other.flat_distance(f)
		if d <= PLUNGE_REACH and (best == null or d < best.flat_distance(f)):
			best = other
	return best


## A plunge lands: big damage and a knockdown on whoever is under you.
static func plunge(f: Fighter, drop: float) -> Fighter:
	var victim := under(f)
	if victim == null:
		return null
	var blow := Attack.from_weapon(f.weapon, Dir.TOP, true)
	var hit := blow.damage * f.damage_mult * float(f.hand.damage) * PLUNGE_MULT * (1.0 + 0.1 * maxf(0.0, drop - PLUNGE_DROP))
	victim.take_damage(hit, f, String(f.weapon.get("type", "Crush")))
	if victim.is_up():
		victim.stagger(PLUNGE_STAGGER)
	Events.say("%s drops onto %s." % [f.display_name, victim.display_name], Color("e8c070"))
	Sfx.play("hit_crush", victim, -2.0)
	Sfx.play("knockdown", victim, -6.0)
	return victim
