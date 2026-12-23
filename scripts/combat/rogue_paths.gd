class_name RoguePaths
## The Rogue's subclasses past the Thief (Exploits.CALLINGS), in a duel: Assassin, Scout,
## Chirurgeon and Saboteur. Numbers come from HeroKits.rogue_features; the hooks are in Fighter,
## ClassFeatures, Exploits, Journey and main.

const SUBCLASS_AT := 2
const ASSASSIN_DIE := 3.5           ## Assassinate: one more Sneak Attack die on the unaware
const SKIRMISH_REACH := 2.0
const SKIRMISH_EVERY := 4.0
const SKIRMISH_FAR := 1.5           ## Skirmisher: a dodge goes this much further
const MOBILITY := 0.15              ## Superior Mobility: this much quicker on foot
const MEDIC_CAST := 0.5             ## Field Medic: First Aid's cast time, this share
const ANATOMY_CHANCE := 0.1
const SHAPELESS := ["ooze"]          ## no body a Chirurgeon understands: oozes (spirits and constructs, once there are any)
const BLEED_FOR := 4.0              ## Vivisection
const TENDED := 0.5                 ## Vivisection: a fallen friend beside the Chirurgeon bleeds out this fast
const TEND_REACH := 2.0
const SABOTAGED_ARMOUR := 0.015     ## Sabotage: one point of Defense (HeroKits.ARMOUR_PER_DEFENSE)
const SABOTAGED_WEAPON := 0.95
const CHARGE_REACH := 9.0
const CHARGE_RADIUS := 3.0
const CHARGE_DICE := 7.0            ## 2d6
const WRECK_EVERY := 4.0
const COLOR := Color("e8574a")


## The Rogue's subclasses at level 2, Thief first.
static func subclasses() -> Array[String]:
	var out: Array[String] = []
	out.assign(Exploits.CALLINGS.keys())
	return out


## A node secured: Killing Blow, Field Medic's bonus and the charges come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("killing_blow")
	f.spent.erase("field_medic")
	f.spent.erase("charges")


# --- Sneak Attack ---

## Assassinate: Sneak Attack is open against a foe that hasn't swung at anyone yet.
static func untouched(f: Fighter, victim: Fighter) -> bool:
	return f.feature("assassinate") > 0.0 and not victim.swung


## What Sneak Attack does, with the Assassin's and the Chirurgeon's additions.
static func sneak(f: Fighter, victim: Fighter, unaware: bool) -> float:
	var dice := f.feature("sneak_attack")
	var extra := dice
	if f.feature("assassinate") > 0.0 and unaware:
		extra += ASSASSIN_DIE * HeroKits.HP_SCALE  # Assassinate
	if f.feature("killing_blow") > 0.0 and (unaware or not victim.swung) and not f.spent.has("killing_blow"):
		f.spent["killing_blow"] = 1
		extra += dice  # Killing Blow
		Events.feature_used.emit(f, victim, "KILLING BLOW", COLOR)
	if f.feature("anatomy") > 0.0 and not String(victim.data.get("race", "")) in SHAPELESS and f.rng.randf() < ANATOMY_CHANCE:
		extra *= 2.0  # Anatomy
		Events.feature_used.emit(f, victim, "ANATOMY", COLOR)
	if f.feature("vivisection") > 0.0:
		Spells.glow(f, victim, func(foe: Fighter) -> void:
			if foe.has_effect("bleed"):
				foe.stagger(0.6 * Spells.control_share(foe))
			else:
				foe.add_effect("bleed", BLEED_FOR)
			Events.feature_used.emit(f, foe, "VIVISECTION", COLOR))
	return extra


# --- Scout ---

## Skirmisher: a dodge away from a foe close by is free and goes further, once every few seconds.
static func skirmish(f: Fighter, away: Vector3) -> bool:
	if f.feature("skirmisher") <= 0.0:
		return false
	var near := AbilityRunner.foes_within(f, SKIRMISH_REACH).filter(func(foe: Fighter) -> bool:
		return away.dot(f.global_position.direction_to(foe.global_position) * Vector3(1, 0, 1)) < -0.3)
	if near.is_empty() or not WarPaths.ready(f, "skirmisher", SKIRMISH_EVERY):
		return false
	Events.feature_used.emit(f, f, "SKIRMISHER", COLOR)
	return true


static func speed(f: Fighter) -> float:
	return 1.0 + f.feature("mobility")


## Survivalist and Superior Mobility on the road. data: a fighter_data.
static func scout(data: Dictionary) -> bool:
	return data.get("sheet", {}).get("calling", "") == "Scout"


static func scouts_ahead(data: Dictionary) -> bool:
	return scout(data) and int(data.get("sheet", {}).get("level", 1)) >= 4


# --- Chirurgeon ---

## Field Medic: once a node, First Aid adds the Sneak Attack dice.
static func field_medic(f: Fighter) -> float:
	if f.feature("field_medic") <= 0.0 or f.spent.has("field_medic"):
		return 0.0
	f.spent["field_medic"] = 1
	return f.feature("sneak_attack")


## Vivisection: how fast a fallen hero bleeds out; slower with a Chirurgeon beside them.
static func tended(f: Fighter) -> float:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.feature("vivisection") > 0.0 and other.is_up() \
				and other.flat_distance(f) <= TEND_REACH:
			return TENDED
	return 1.0


# --- Saboteur ---

## Sabotage: cut its armour, or if it wears none, its weapon, for the rest of the node.
static func sabotage(victim: Fighter) -> void:
	if float(victim.data.get("armor", 0.0)) - victim.armor_lost > 0.0:
		victim.armor_lost += SABOTAGED_ARMOUR
		Events.feature_used.emit(victim, victim, "STRAPS CUT", COLOR)
	elif not victim.has_effect("sabotaged"):
		victim.add_effect("sabotaged", INF)
		victim.damage_mult *= SABOTAGED_WEAPON
		Events.feature_used.emit(victim, victim, "WEAPON JAMMED", COLOR)


static func charges_left(f: Fighter) -> int:
	return maxi(int(f.feature("charges")) - int(f.spent.get("charges", 0)), 0)


## Demolitionist: throw a charge where you aim. Wrecker: one foe it hurts takes the Sneak Attack dice.
static func throw_charge(f: Fighter) -> String:
	if charges_left(f) <= 0:
		return "No charges left until a node is secured"
	f.spent["charges"] = int(f.spent.get("charges", 0)) + 1
	var spot := Spells._spot(f, CHARGE_REACH)
	var hurt := CHARGE_DICE * HeroKits.HP_SCALE * f.vigour()
	var wrecked := false
	for foe in AbilityRunner.foes_within(f, CHARGE_REACH + CHARGE_RADIUS):
		if foe.global_position.distance_to(spot) > CHARGE_RADIUS + 0.5:
			continue
		var more := 0.0
		if not wrecked and f.feature("wrecker") > 0.0 and WarPaths.ready(f, "wrecker", WRECK_EVERY):
			wrecked = true
			more = f.feature("sneak_attack")
		Spells.glow(f, foe, func(victim: Fighter) -> void: victim.take_damage(hurt + more, f, "Heat"),
			func(victim: Fighter) -> void: victim.take_damage(hurt * 0.5 + more, f, "Heat"))
	Events.noise.emit(spot, 16.0, f)
	Events.feature_used.emit(f, f, "CHARGE", COLOR)
	return ""
