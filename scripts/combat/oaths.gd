class_name Oaths
## The Paladin's Oaths past the Avenger (Spells.OATHS), in a duel: Glory, Aegis, Virtue and Blade.
## Numbers come from HeroKits.paladin_features; the hooks are in Fighter, ClassFeatures, Spells,
## WarPaths (the Aegis reuses the Guardian's Interpose) and Journey.

const GLORY_REACH := 9.0
const ALACRITY := 0.15            ## Aura of Alacrity: this much quicker on foot
const ALACRITY_REACH := 2.0
const REBUKE_REACH := 9.0
const DEVOTION_REACH := 3.0
const SACRED_FOR := 30.0
const SACRED_PER := 0.05            ## Sacred Weapon: per ATT Mod Value, at least one
const HOLY := Color("ffe08a")


## "Oath of Glory", "Oath of the Aegis".
static func title(oath: String) -> String:
	return ("Oath of %s" if oath in ["Glory", "Virtue"] else "Oath of the %s") % oath


## A node secured: the once-a-node uses come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("sacred_weapon")
	f.spent.erase("rebuke")
	f.spent.erase("techniques")


# --- Glory ---

## Glorious Deeds: a kill shares temporary health among friends near; Blade Saint: a smiting kill
## gives a technique back.
static func on_kill(f: Fighter, _victim: Fighter) -> void:
	if f.feature("glorious") > 0.0 and f.is_up():
		var friends := AbilityRunner.friends_within(f, GLORY_REACH).filter(func(o: Fighter) -> bool: return o != f and o.is_up())
		for friend: Fighter in friends:
			friend.temp_hp = maxf(friend.temp_hp, f.feature("glorious") / friends.size())
		if not friends.is_empty():
			Events.feature_used.emit(f, f, "GLORIOUS DEEDS", HOLY)
	if f.feature("blade_saint") > 0.0 and f.attack and f.attack.feat == "divine_smite":
		f.spent["techniques"] = maxi(int(f.spent.get("techniques", 0)) - 1, 0)


## Aura of Alacrity: how much quicker this hero's steps are.
static func alacrity(f: Fighter) -> float:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.feature("alacrity") > 0.0 and other.is_up() \
				and (other == f or other.flat_distance(f) <= ALACRITY_REACH):
			return 1.0 + other.feature("alacrity")
	return 1.0


## Peerless Athlete and Emissary of Peace: road and town tests with advantage. data: a fighter_data.
static func advantage(data: Dictionary, skill: String) -> bool:
	var features: Dictionary = data.get("features", {})
	return features.get("peerless", 0.0) > 0.0 and skill in ["STR (Athletics)", "DEX (Agility)"] \
		or features.get("emissary", 0.0) > 0.0 and skill == "CHA (Oration)"


# --- Virtue ---

static func sacred_weapon(f: Fighter) -> String:
	if f.spent.has("sacred_weapon"):
		return "Sacred Weapon is spent until a node is secured"
	f.spent["sacred_weapon"] = 1
	f.add_effect("sacred_weapon", SACRED_FOR)
	Events.feature_used.emit(f, f, "SACRED WEAPON", HOLY)
	return ""


## What this hero's blows are worth: more under a Sacred Weapon.
static func blow_mult(source: Fighter) -> float:
	return 1.0 + source.feature("sacred_weapon") if source.has_effect("sacred_weapon") else 1.0


## Rebuke the Violent: a foe hurt a friend. The first time a node, a Paladin near burns it for as much.
static func rebuke(victim: Fighter, source: Fighter, amount: float) -> void:
	if source == null or amount <= 0.0 or not source.is_hostile_to(victim) or not source.is_up():
		return
	for paladin: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if paladin != victim and paladin.faction == victim.faction and paladin.feature("rebuke") > 0.0 and paladin.is_up() \
				and not paladin.spent.has("rebuke") and paladin.flat_distance(source) <= REBUKE_REACH:
			paladin.spent["rebuke"] = 1
			Events.feature_used.emit(paladin, source, "REBUKE THE VIOLENT", HOLY)
			Spells.glow(paladin, source, func(foe: Fighter) -> void: foe.take_damage(amount, paladin, "Radiant"),
				func(foe: Fighter) -> void: foe.take_damage(amount * 0.5, paladin, "Radiant"))
			return


## Aura of Devotion: a foe near a Paladin gave up. Lay on Hands comes back.
static func spared(foe: Fighter) -> void:
	for paladin: Fighter in foe.get_tree().get_nodes_in_group("fighters"):
		if paladin.feature("devotion") > 0.0 and paladin.is_up() and paladin.flat_distance(foe) <= DEVOTION_REACH:
			paladin.spent["lay_on_hands"] = maxf(float(paladin.spent.get("lay_on_hands", 0.0)) - paladin.feature("devotion"), 0.0)
			Events.feature_used.emit(paladin, paladin, "AURA OF DEVOTION", HOLY)


# --- Blade ---

static func techniques_left(f: Fighter) -> int:
	return maxi(int(f.feature("techniques")) - int(f.spent.get("techniques", 0)), 0)


static func _use_technique(f: Fighter) -> bool:
	if techniques_left(f) <= 0:
		return false
	f.spent["techniques"] = int(f.spent.get("techniques", 0)) + 1
	return true


## Riposte: a parry spends a technique to open the quick counter.
static func riposte(f: Fighter) -> bool:
	return f.feature("blade_riposte") > 0.0 and _use_technique(f)


## Sacred Edge: a heavy blow that lands spends a technique to add the die in holy light.
static func sacred_edge(f: Fighter, victim: Fighter, heavy: bool) -> float:
	if not heavy or f.feature("sacred_edge") <= 0.0 or not _use_technique(f):
		return 0.0
	Events.feature_used.emit(f, victim, "SACRED EDGE", HOLY)
	return f.feature("superiority")
