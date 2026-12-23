class_name Domains
## The Cleric's Domains past the Hearth (Spells.DOMAINS), in a duel: Life, War, Solar and Forge.
## Numbers come from HeroKits.cleric_features; the hooks are in Fighter, Spells, AbilityRunner and main.

const REACH := 9.0                  ## Preserve Life, War God's Blessing, Warding Flare, Radiance of the Dawn
const WAR_EVERY := 4.0              ## War Priest: at most one more blow this often
const GUIDED_FOR := 4.0             ## Guided Strike: seconds to land the guided blow
const FLARE := 0.5                  ## Warding Flare: what a dazzled heavy blow keeps
const PROTECTION_FOR := 300.0       ## Elemental Protection: "1 hour" is five minutes here
const PROTECTION_REACH := 3.0
const ELEMENTS: Array[String] = ["Cold", "Heat", "Shock", "Toxic"]
const REKINDLE_WITHIN := 30.0       ## Rekindle Life: "the last minute"
const REKINDLE_HEALTH := 0.1
## Foes with nothing metal to heat: Overheat finds no purchase.
const BARE := ["dead_hands", "ghoul_claws", "pseudopod", "rat_teeth", "spider_fangs", "wolf_teeth"]
const LIFE := Color("9fdc6a")
const WAR := Color("ff8a3d")
const SUN := Color("ffe08a")
const FORGE := Color("7fb0ff")


## A node secured: War Priest and Warding Flare come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("war_priest")
	f.spent.erase("warding_flare")


static func uses_left(f: Fighter, key: String) -> int:
	return maxi(int(f.feature(key)) - int(f.spent.get(key, 0)), 0)


# --- Life ---

## Disciple of Life: a healing spell heals (2 + its level) more.
static func disciple(f: Fighter, id: String) -> float:
	return (2.0 + Spells.cost(id)) * HeroKits.HP_SCALE if f.feature("disciple") > 0.0 else 0.0


## Blessed Healer: healing someone else heals you (2 + the spell's level).
static func blessed_healer(f: Fighter, patient: Fighter, id: String) -> void:
	if f.feature("blessed_healer") > 0.0 and patient != f and f.is_up():
		f.heal((2.0 + Spells.cost(id)) * HeroKits.HP_SCALE)


## Preserve Life, a Channel: health shared among hurt friends near, none past half their own.
static func preserve_life(f: Fighter) -> String:
	if not Spells.channel_left(f):
		return "Channel Divinity is spent until you rest"
	var hurt := AbilityRunner.friends_within(f, REACH).filter(func(o: Fighter) -> bool: return o.is_up() and o.hp < o.max_hp * 0.5)
	if hurt.is_empty():
		return "Nobody near is badly hurt"
	f.use_up("channel", 1.0)
	hurt.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.hp / a.max_hp < b.hp / b.max_hp)
	var pool := f.feature("preserve")
	for friend: Fighter in hurt:
		var given := minf(friend.max_hp * 0.5 - friend.hp, pool)
		if given <= 0.0:
			continue
		pool -= given
		friend.heal(given)
		Events.feature_used.emit(f, friend, "+%d" % roundi(given), LIFE)
	Events.say("%s preserves life" % f.display_name, LIFE)
	return ""


## Rekindle Life: a friend dead within the last half a minute, beside you, gets back up.
static func rekindle_target(f: Fighter, reach: float) -> Fighter:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.state == Fighter.State.DEAD and not other.escaped \
				and other.visible and other.state_time <= REKINDLE_WITHIN and f.flat_distance(other) <= reach:
			return other
	return null


static func rekindle(f: Fighter, friend: Fighter) -> void:
	friend.rise(friend.max_hp * REKINDLE_HEALTH)
	friend.bleed_out = Fighter.BLEED_OUT
	if friend.lantern:
		friend.lantern.visible = true
	Events.feature_used.emit(f, friend, "REKINDLED", LIFE)
	Events.say("%s breathes again" % friend.display_name, LIFE)


# --- War ---

## War Priest: a blow that lands strikes again at once, a few times a node.
static func landed(f: Fighter, victim: Fighter, swing: Attack) -> void:
	if f.feature("war_priest") <= 0.0 or swing.ranged or uses_left(f, "war_priest") <= 0 or not victim.is_up():
		return
	if not WarPaths.ready(f, "war_priest", WAR_EVERY):
		return
	f.spent["war_priest"] = int(f.spent.get("war_priest", 0)) + 1
	Events.feature_used.emit(f, victim, "WAR PRIEST", WAR)
	victim.take_damage(swing.damage, f, swing.type)


## Guided Strike, a Channel: the next blow, within a few seconds, can't be blocked, parried or
## dodged. War God's Blessing: friends near are guided too.
static func guided_strike(f: Fighter) -> String:
	if not Spells.channel_left(f):
		return "Channel Divinity is spent until you rest"
	f.use_up("channel", 1.0)
	var guided: Array[Fighter] = [f]
	if f.feature("war_blessing") > 0.0:
		guided = AbilityRunner.friends_within(f, REACH).filter(func(o: Fighter) -> bool: return o.is_up())
	for friend: Fighter in guided:
		friend.add_effect("guided_strike", GUIDED_FOR)
		Events.feature_used.emit(f, friend, "GUIDED STRIKE", WAR)
	return ""


## Is this blow guided past every defence? Spends the guidance.
static func true_strike(source: Fighter, victim: Fighter, swing: Attack) -> bool:
	if source == null or swing.ranged or not source.has_effect("guided_strike") or not source.is_hostile_to(victim):
		return false
	source.effects.erase("guided_strike")
	return true


# --- Solar ---

## Warding Flare: a heavy blow at a Solar Cleric, or a friend near one, is dazzled and lands for half.
static func flare(victim: Fighter, source: Fighter, swing: Attack) -> float:
	if source == null or not swing.heavy or not source.is_hostile_to(victim):
		return 1.0
	for cleric: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if cleric.faction == victim.faction and cleric.is_up() and uses_left(cleric, "warding_flare") > 0 \
				and (cleric == victim or cleric.flat_distance(victim) <= REACH):
			cleric.spent["warding_flare"] = int(cleric.spent.get("warding_flare", 0)) + 1
			Events.feature_used.emit(cleric, source, "WARDING FLARE", SUN)
			return FLARE
	return 1.0


## Radiance of the Dawn, a Channel: magical darkness near ends, and every foe near glows, then burns.
static func radiance(f: Fighter) -> String:
	if not Spells.channel_left(f):
		return "Channel Divinity is spent until you rest"
	f.use_up("channel", 1.0)
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.has_effect("shroud") and f.flat_distance(other) <= REACH:
			Spells.lose_focus(other)
			other.effects.erase("shroud")
	var hurt := f.feature("radiance") * f.vigour()
	for foe in AbilityRunner.foes_within(f, REACH):
		Spells.glow(f, foe, func(victim: Fighter) -> void: victim.take_damage(hurt, f, "Radiant"),
			func(victim: Fighter) -> void: victim.take_damage(hurt * 0.5, f, "Radiant"))
	Events.say("The dawn breaks around %s" % f.display_name, SUN)
	return ""


## Sunlit Soul: what a Radiant or Heat cantrip adds.
static func sunlit(f: Fighter) -> float:
	return f.feature("sunlit")


# --- Forge ---

## Soul of the Forge and Elemental Protection, on damage taken.
static func soak(f: Fighter, amount: float, type: String) -> float:
	if type == "Heat" and f.feature("forge_soul") > 0.0:
		amount = maxf(amount - f.feature("forge_soul"), 0.0)
	if type in ELEMENTS and f.has_effect("protected_" + type.to_lower()):
		amount *= 0.5
	return amount


## Elemental Protection: the element the foes here deal most, or Heat.
static func element(f: Fighter) -> String:
	var counts := {}
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		var type := String(other.data.get("attack_type", ""))
		if f.is_hostile_to(other) and other.is_up() and type in ELEMENTS:
			counts[type] = int(counts.get(type, 0)) + 1
	var best := "Heat"
	for type: String in counts:
		if int(counts[type]) > int(counts.get(best, 0)):
			best = type
	return best


static func protect(f: Fighter, id: String) -> void:
	var type := element(f)
	var shielded: Array[Fighter] = [f]
	var near := AbilityRunner.friends_within(f, PROTECTION_REACH).filter(func(o: Fighter) -> bool: return o != f and o.is_up())
	near.sort_custom(func(a: Fighter, b: Fighter) -> bool: return f.flat_distance(a) < f.flat_distance(b))
	shielded.append_array(near.slice(0, 2))
	var effect := "protected_" + type.to_lower()
	for friend in shielded:
		friend.add_effect(effect, PROTECTION_FOR)
	Spells.focus(f, id, shielded, effect)
	Events.say("%s wards %d against %s" % [f.display_name, shielded.size(), type], FORGE)


## Overheat: a foe's metal glows. It burns now, and again every few seconds while you hold it.
static func overheat_target(f: Fighter, reach: float) -> Fighter:
	var foe := ClassFeatures._pick(f, reach)
	if foe == null or String(foe.data.get("weapon", "")) in BARE:
		return null
	return foe


static func overheat(f: Fighter, foe: Fighter, roll: int) -> void:
	foe.take_damage((9.0 + roll) * HeroKits.HP_SCALE * f.vigour(), f, "Heat")
	foe.add_effect("overheated", INF)
	Spells.focus(f, "overheat", [foe] as Array[Fighter], "overheated")
	Events.feature_used.emit(f, foe, "OVERHEAT", Spells.RED)
	_keep_burning(f, foe)


static func _keep_burning(f: Fighter, foe: Fighter) -> void:
	foe.get_tree().create_timer(Spells.TURN, false, true).timeout.connect(func() -> void:
		if not is_instance_valid(f) or not is_instance_valid(foe) or not Spells.holding(f, "overheat") or not foe.is_up() \
				or not foe.has_effect("overheated"):
			return
		foe.take_damage(9.0 * HeroKits.HP_SCALE * f.vigour(), f, "Heat")
		_keep_burning(f, foe))
