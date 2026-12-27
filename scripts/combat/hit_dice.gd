class_name HitDice
extends RefCounted
## Hit Dice: one a level, of the class's die. A short rest (a node secured, a hungry night) spends them by
## itself, one at a time, while the hero is missing at least an average die's worth; each heals the roll
## plus CON (at least 1), ×8. Camp, town and a fed night give them all back (they live in `spent`).

const COLOR := Color("d9746a")
const KNEEL := 1.5               ## seconds a hero kneels to bind their wounds


## The die's sides, or 0 for a fighter without Hit Dice (not a hero, a Follower).
static func sides(f: Fighter) -> int:
	return int(f.data.get("hit_die", 0)) if f.faction == Fighter.Faction.PARTY else 0


static func total(f: Fighter) -> int:
	return int(f.data.get("level", 1)) if sides(f) > 0 else 0


static func left(f: Fighter) -> int:
	return maxi(total(f) - int(f.spent.get("hit_dice", 0)), 0)


## What one die heals on average, in duel health.
static func average(f: Fighter) -> float:
	return maxf((sides(f) + 1) / 2.0 + float(f.data.get("con_value", 0)), 1.0) * HeroKits.HP_SCALE


## The short rest. Spends what the wounds call for, says so, and returns the health healed.
static func short_rest(f: Fighter) -> float:
	if sides(f) <= 0 or f.state == Fighter.State.DEAD or f.escaped:
		return 0.0
	if not f.is_up() and not (f.state == Fighter.State.DOWNED and f.stable):
		return 0.0  # still dying: someone has to stabilize them first
	if f.has_effect("festering"):
		return 0.0  # Void Lash: nothing heals
	var con := int(f.data.get("con_value", 0))
	var patchwork := Heritage.has(f, "Patchwork Frame")
	var rolls: Array[int] = []
	var rerolled := 0
	var healed := 0.0
	while left(f) > 0 and (not f.is_up() or f.max_hp - f.hp >= average(f)):
		var face := f.rng.randi_range(1, sides(f))
		if Run.journey and Run.journey.has("medical") and f.get_parent() is JourneyLevel:
			face = sides(f)  # Medical Supplies in the wagon
		if face == 1 and patchwork:
			rerolled += 1
			face = f.rng.randi_range(1, sides(f))
		rolls.append(face)
		f.spent["hit_dice"] = int(f.spent.get("hit_dice", 0)) + 1
		var amount := maxf(face + con, 1.0) * HeroKits.HP_SCALE
		var before := f.hp if f.is_up() else 0.0
		f.heal(amount)
		healed += f.hp - before
	if rolls.is_empty():
		return 0.0
	if f.is_up():
		f.add_effect("kneeling", KNEEL)  # binding their wounds
	Events.hit_dice_rolled.emit(f, {"rolls": rolls, "sides": sides(f), "con": con, "healed": roundi(healed / HeroKits.HP_SCALE),
		"left": left(f), "rerolled": rerolled})
	return healed
