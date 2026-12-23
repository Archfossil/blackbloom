class_name RangerPaths
## The Ranger's subclasses past the Monster Slayer (Spells.HUNTS), in a duel: Hunter, Stargazer,
## Witch Hunter and Bounty Hunter. The Master of Hounds is in Beasts. Numbers come from HeroKits.ranger_features, the choices
## (Hunter's Prey, Defensive Tactics, Constellation, Imbued Arrow) from fighter_data; the hooks are in
## Fighter, ClassFeatures, Spells, NodeLevel and main.

const SUBCLASS_AT := 2
const TACTICS_AT := 4
const PREYS: Array[String] = ["Giant Killer", "Horde Breaker", "Wounding Shot"]
const TACTICS: Array[String] = ["Escape the Horde", "Steel Will", "Hard to Pin"]
const CONSTELLATIONS: Array[String] = ["The Archer", "The Chalice", "The Lantern"]
const IMBUES: Array[String] = ["Silvered", "Grasping", "Seeking"]
## Each subclass's choice: [sheet field, options, label, from level].
const CHOICES := {"Hunter": [["prey", PREYS, "Hunter's Prey", 2], ["tactic", TACTICS, "Defensive Tactics", 4]],
	"Stargazer": [["constellation", CONSTELLATIONS, "Constellation", 2]],
	"Witch Hunter": [["imbue", IMBUES, "Imbued Arrow", 2]]}
const LARGE := ["Large", "Huge", "Gargantuan"]
const HORDE_REACH := 1.5            ## Horde Breaker: another foe this close to the quarry
const HORDE_EVERY := 4.0
const CROWD_REACH := 2.0            ## Escape the Horde: two foes this close
const STEEL_WILL := 0.5             ## what of the Dread a Steel Will lets in
const PIN_DEFENSE := 2.0            ## Hard to Pin
const PIN_FOR := 4.0
const ARCHER := 1.0                 ## The Archer: tabletop damage on ranged blows
const STARFALL_REACH := 36.0
const STARFALL_RADIUS := 3.0
const STARFALL_DICE := 13.5         ## 3d8
const IMBUE_FOR := 30.0             ## a loaded arrow keeps this long
const SILVER_DIE := 3.5
const GRASP_FOR := 4.0
const SEEK_FOR := 4.0
const SENSE_REACH := 9.0            ## Witch Sense
const SENSE_EVERY := 0.5
const OMEN_REACH := 36.0            ## Spellbreaking Shot
const CHASE_REACH := 18.0           ## No Escape
const STAR := Color("bcd4ff")
const HUNT := Color("9fc08a")


static func subclasses() -> Array[String]:
	var out: Array[String] = []
	out.assign(Spells.HUNTS.keys())
	return out


## A node secured: Starfall and Spellbreaking Shot come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("starfall")
	f.spent.erase("spellbreaker")


static func _choice(f: Fighter, key: String) -> String:
	return String(f.data.get(key, ""))


# --- The Quarry Die ---

## Giant Killer: a size larger against a Large quarry or bigger.
static func die_bonus(f: Fighter, victim: Fighter) -> float:
	if _choice(f, "prey") != "Giant Killer":
		return 0.0
	var size := String(Rulebook.monsters().get(String(victim.data.get("monster", "")), {}).get("size", ""))
	return HeroKits.HP_SCALE if size in LARGE else 0.0


## Wounding Shot: twice on a quarry below half. Starlit Mark: Radiant, twice on a foe weak to it.
static func die_mult(f: Fighter, victim: Fighter) -> float:
	var mult := 1.0
	if _choice(f, "prey") == "Wounding Shot" and victim.hp < victim.max_hp * 0.5:
		mult *= 2.0
	if f.feature("starlit") > 0.0 and "Radiant" in victim.data.get("vulnerable", []):
		mult *= 2.0
	return mult


## Horde Breaker: hitting the quarry hurts another foe beside it too, once every few seconds.
static func horde_breaker(f: Fighter, victim: Fighter, die: float) -> void:
	if _choice(f, "prey") != "Horde Breaker":
		return
	for foe in AbilityRunner.foes_within(f, 40.0):
		if foe != victim and foe.flat_distance(victim) <= HORDE_REACH:
			if WarPaths.ready(f, "horde_breaker", HORDE_EVERY):
				Events.feature_used.emit(f, foe, "HORDE BREAKER", HUNT)
				foe.take_damage(die * f.vigour(), f, "")
			return


## Hunter's Eye: the quarry fell, and the nearest foe is marked at once.
static func fallen(victim: Fighter) -> void:
	for f: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if f.singled_out != victim or f.feature("hunters_eye") <= 0.0 or not f.is_up():
			continue
		var next: Fighter = null
		for foe in AbilityRunner.foes_within(f, ClassFeatures.QUARRY_REACH):
			if foe != victim and not foe.pacified and (next == null or f.flat_distance(foe) < f.flat_distance(next)):
				next = foe
		if next:
			ClassFeatures.single_out(f, next, "quarry")
			Events.feature_used.emit(f, next, "HUNTER'S EYE", HUNT)


## Starlit Mark: the quarry can't lurk or hide.
static func marked(f: Fighter, foe: Fighter) -> void:
	if f.feature("starlit") > 0.0:
		foe.lurking = false
		foe.add_effect("starlit", INF)


# --- Defensive Tactics ---

## Escape the Horde: hemmed in by two or more, a dodge can't be caught at all.
static func escapes_horde(f: Fighter) -> bool:
	return f.feature("escape_horde") > 0.0 and AbilityRunner.foes_within(f, CROWD_REACH).size() >= 2


## Hard to Pin: a foe that just hit you finds you harder to hit again. Armour share.
static func pinned(f: Fighter, source: Fighter) -> float:
	if source == null or f.pinned_by != source or not f.has_effect("hard_to_pin"):
		return 0.0
	return PIN_DEFENSE * HeroKits.ARMOUR_PER_DEFENSE


static func was_hit(f: Fighter, source: Fighter) -> void:
	if f.feature("hard_to_pin") > 0.0 and source and f.is_hostile_to(source):
		f.pinned_by = source
		f.add_effect("hard_to_pin", PIN_FOR)


# --- Starfall ---

static func starfall(f: Fighter) -> String:
	if f.spent.has("starfall"):
		return "Starfall is spent until a node is secured"
	var spot := Spells._spot(f, STARFALL_REACH)
	f.spent["starfall"] = 1
	var hurt := STARFALL_DICE * HeroKits.HP_SCALE * f.vigour()
	for foe in AbilityRunner.foes_within(f, STARFALL_REACH + STARFALL_RADIUS):
		if foe.global_position.distance_to(spot) <= STARFALL_RADIUS + 0.5:
			Spells.glow(f, foe, func(victim: Fighter) -> void: victim.take_damage(hurt, f, "Radiant"),
				func(victim: Fighter) -> void: victim.take_damage(hurt * 0.5, f, "Radiant"))
	Events.feature_used.emit(f, f, "STARFALL", STAR)
	return ""


# --- Witch Hunter ---

## Imbued Arrows: load the next arrow. It spends a mana die when it lands.
static func imbue_arrow(f: Fighter) -> String:
	if Spells.ready_dice(f) <= 0:
		return "No mana dice ready"
	f.add_effect("imbued", IMBUE_FOR)
	Events.feature_used.emit(f, f, _choice(f, "imbue").to_upper(), STAR)
	return ""


## A shot landed: if it was imbued, the die is spent, and what it does. Returns damage to add.
static func imbued_hit(f: Fighter, victim: Fighter, swing: Attack) -> float:
	if f == null or not swing.ranged or not f.has_effect("imbued") or not f.is_hostile_to(victim):
		return 0.0
	f.effects.erase("imbued")
	if Spells.ready_dice(f) <= 0:
		return 0.0
	Spells.spend(f, 1)
	var kind := _choice(f, "imbue")
	Events.feature_used.emit(f, victim, kind.to_upper(), STAR)
	match kind:
		"Silvered":
			victim.add_effect("silvered", 0.1)  # past its resistances, this once
			if ClassFeatures.kind_of(victim.data) == "Bloomspawn":
				return SILVER_DIE * HeroKits.HP_SCALE
		"Grasping":
			victim.add_effect("rooted", GRASP_FOR * Spells.control_share(victim))
		"Seeking":
			victim.add_effect("sought", SEEK_FOR)
	return 0.0


## Witch Sense: wards near are spotted. Each frame, with No Escape's chase.
static func tick(f: Fighter, _delta: float) -> void:
	if f.feature("witch_sense") > 0.0 and f.is_up() and WarPaths.ready(f, "witch_sense", SENSE_EVERY):
		for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
			if trap.armed and not trap.spotted and trap.is_ward() and trap.global_position.distance_to(f.global_position) <= SENSE_REACH:
				trap.spot()
				Events.feature_used.emit(f, f, "WITCH SENSE", STAR)
	if f.feature("starlit") > 0.0 and is_instance_valid(f.singled_out) and f.singled_out.lurking:
		f.singled_out.lurking = false  # Starlit Mark: no lurking
	if f.feature("no_escape") > 0.0 and f.is_up() and ClassFeatures.has_mark(f):
		var quarry := f.singled_out
		var away := (quarry.global_position - f.global_position) * Vector3(1, 0, 1)
		if away.length() <= CHASE_REACH and quarry.velocity.dot(away.normalized()) > 1.0:
			quarry.add_effect("slowed", 0.3)  # No Escape


## Spellbreaking Shot: a foe's Omen move near a Witch Hunter is shot down, once a node.
static func breaks_omen(member: Fighter) -> bool:
	for f: Fighter in member.get_tree().get_nodes_in_group("fighters"):
		if f.feature("spellbreaker") > 0.0 and f.is_up() and not f.spent.has("spellbreaker") \
				and f.is_hostile_to(member) and f.flat_distance(member) <= OMEN_REACH:
			f.spent["spellbreaker"] = 1
			Events.feature_used.emit(f, member, "SPELLBREAKING SHOT", STAR)
			return true
	return false


# --- Bounty Hunter ---

## Bring Them In: a Person quarry dropped by the Bounty Hunter kneels instead, and its purse pays double.
static func takes_alive(source: Fighter, victim: Fighter) -> bool:
	if source == null or source.feature("bring_in") <= 0.0 or source.singled_out != victim \
			or ClassFeatures.kind_of(victim.data) != "Person" or victim.faction == source.faction:
		return false
	var brain := victim.brain as EnemyBrain
	victim.hp = 1.0
	if brain:
		brain.pacify()
	else:
		victim.pacified = true
		victim.target = null
	victim.add_effect("kneeling", INF)
	Oaths.spared(victim)
	Run.coins += int(2 * victim.rng.randi_range(1, 4) * int(victim.data.get("cost", 1)) * Tension.loot_mult())
	Events.feature_used.emit(source, victim, "TAKEN ALIVE", HUNT)
	Events.say("%s yields to %s" % [victim.display_name, source.display_name], HUNT)
	fallen(victim)
	if brain and brain.pack:
		brain.pack.member_resolved(victim)
	return true
