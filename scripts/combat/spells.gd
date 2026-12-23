class_name Spells
## Divine spells and the mana pool, as duel moves. The Paladin casts these; the Cleric will too.
##
## Mana: a hero's pool is dice (CharacterSheet.mana_pool). Casting rolls the dice it costs, and the
## total, the Mana Roll, adds to what the spell does. A die that rolls a 1 turns Corrupt. Casting
## while holding Corrupt dice rolls each of them again, and a 1 there is Mana Burn: hurt past armour,
## and the die is gone until camp. Spent dice come back once a fight is over; Corrupt and Burned at camp.
## Spent and Corrupt live on the fighter, Burned in `spent` so it lasts until camp.
##
## A spell attack is a bolt: dodged, blocked or parried as an arrow is. A spell with a save glows on
## its target for GLOW seconds first, and a foe that dodges in that time slips it.
## Concentration: one spell at a time. Going down, a broken guard or a heavy blow ends it.

const MINUTE := 30.0               ## seconds a "1 minute" spell lasts
const TURN := 4.0                  ## "until your next turn"
const GLOW := 0.5
const CALM_AFTER := 10.0           ## seconds with no foe aware of you before spent dice come back
const AWARE_REACH := 25.0
const SHRUG := 0.5                 ## share of a control effect elite foes and bosses suffer
const BLESS_DAMAGE := 1.15
const BLESS_EASE := 0.25           ## harmful effects wear off this much faster on the blessed
const FAITH_ARMOUR := 2.0          ## Shield of Faith: Defense
const BOND_ARMOUR := 1.0           ## Warding Bond: Defense
const BOND_REACH := 18.0
const DROPPED := 0.5               ## Command, Drop: what its blows keep
const PULL := 3.0                  ## Command, Approach: metres
const HOLD_EVERY := 3.0            ## Hold Fast: how often the held foe can try to break it
const HOLD_BREAKS := 0.5
const BLADE_EVERY := 1.5           ## Spirit Weapon: seconds between strikes
const SOURCE_PB := 2.0             ## the Divine Source's proficiency bonus: Trained
const SMITE_DIE := 4.5             ## a d8's average
const SEAR_DIE := 3.5              ## a d6's average
const ABLAZE := 4.0                ## seconds of burning from Ablaze 1

## Effects that count as harmful: Bless and the Aura of Protection make them wear off faster.
const HARMFUL := ["burn", "bleed", "slowed", "root", "rooted", "hobbled", "exposed", "dropped", "poison"]
## Who Hold Fast can bind without its augment.
const HUMANOID := ["goblin", "bandit", "orc", "keeper", "watch", "wight"]
## Who Divine Smite hurts more: the undead. There are no demons yet.
const UNHOLY := ["undead", "wight"]

const WHITE := Color("fff2c2")
const RED := Color("ff8a3d")
const MANA := Color("9fb4ff")

## level 0 is a cantrip. range in metres. focus: Concentration. oath: given by an Oath, not learned.
const DIVINE := {
	"holy_flame": {"name": "Holy Flame", "level": 0, "colour": "White", "range": 18.0,
		"text": "Light falls on a foe you can see: 36 Radiant unless it dodges in time."},
	"hearthflame": {"name": "Hearthflame", "level": 0, "colour": "Red", "range": 18.0,
		"text": "A bolt of fire. A friend beside the foe it hits gets a little health over their own."},
	"word_of_radiance": {"name": "Word of Radiance", "level": 0, "colour": "White", "range": 2.5,
		"text": "Light bursts around you: 28 Radiant to every foe close by that doesn't dodge."},
	"bless": {"name": "Bless", "level": 1, "colour": "White", "range": 9.0, "focus": true,
		"text": "You and two friends near you hit 15% harder, and shake off harm faster, for 30s."},
	"command": {"name": "Command", "level": 1, "colour": "White", "range": 18.0,
		"text": "One word, from the stick: forward Approach, back Grovel, left Drop, right Flee, none Halt."},
	"guiding_bolt": {"name": "Guiding Bolt", "level": 1, "colour": "White", "range": 36.0,
		"text": "A bolt of light: 56 Radiant and the Mana Roll. The next blow on it within 4s can't be parried."},
	"mend_wounds": {"name": "Mend Wounds", "level": 1, "colour": "White", "range": 2.2,
		"text": "Heal a friend beside you, or yourself: the Mana Roll and 2, eight times over."},
	"sanctuary": {"name": "Sanctuary", "level": 1, "colour": "White", "range": 9.0,
		"text": "Foes won't start on the friend most hurt near you for 30s, or until that friend attacks."},
	"shield_of_faith": {"name": "Shield of Faith", "level": 1, "colour": "White", "range": 18.0, "focus": true,
		"text": "+2 Defense for the friend most hurt near you, or you, for 30s."},
	"searing_smite": {"name": "Searing Smite", "level": 1, "colour": "Red", "range": 0.0, "focus": true, "oath": "Avenger",
		"text": "Your next melee hit within 30s burns: 28 Heat and the Mana Roll, and the foe catches fire."},
	"hold_fast": {"name": "Hold Fast", "level": 2, "colour": "White", "range": 18.0, "focus": true, "oath": "Avenger",
		"text": "Bands of light pin a foe of the peoples where it stands. Every 3s it may break free."},
	"spirit_weapon": {"name": "Spirit Weapon", "level": 2, "colour": "White", "range": 18.0,
		"text": "A blade of light fights your foe for 30s: 36 and the Mana Roll, then 52 a strike."},
	"warding_bond": {"name": "Warding Bond", "level": 2, "colour": "White", "range": 2.2,
		"text": "A friend beside you takes half of every blow and gains +1 Defense; you take what they take."},
}
## The order a new or AI Paladin learns them.
const PREFERRED: Array[String] = ["holy_flame", "bless", "guiding_bolt", "mend_wounds", "word_of_radiance",
	"shield_of_faith", "spirit_weapon", "command", "hearthflame", "sanctuary", "warding_bond"]

## Oaths: colour, text, and their spells by Paladin level. Only the Avenger so far.
const OATHS := {
	"Avenger": {"colour": "Red", "spells": {2: "searing_smite", 5: "hold_fast"},
		"text": "Oath of Enmity: 20% more to your challenged foe while no other foe is close. Pursuing Step: a dodge toward it goes twice as far. Retribution (level 4): when it hurts a friend, your next hit on it burns for 36 more."},
}
const STYLES := {
	"Defence": "+1 Defense while you wear armour.",
	"Duelling": "+16 damage a blow with a one-handed weapon and no weapon in the other hand. A shield is fine.",
	"Great Weapon Fighting": "Heavy weapons hit harder, as if 1s and 2s on their dice were rolled again.",
	"Protection": "Shield up, when a foe within 2m swings at a friend within 2m of you, the blow does half, and your shield's guard pays for it. Every 3s.",
}
const PROTECT_REACH := 2.0
const PROTECT_EVERY := 3.0
const ENMITY := 1.2
const ENMITY_ALONE := 2.0           ## no other foe this close, or the Oath of Enmity doesn't help
const AURA_REACH := 3.0
const AURA_PER := 0.1               ## per ATT Mod Value, at least 1

## The Paladin table, by level from 1: class mana dice, highest spell level, cantrips and spells known.
const PALADIN_MANA := [0, 1, 1, 1, 2]
const PALADIN_SPELL_LEVEL := [0, 1, 1, 1, 2]
const PALADIN_CANTRIPS := [0, 1, 1, 2, 2]
const PALADIN_KNOWN := [0, 2, 3, 3, 4]


static func known(id: String) -> bool:
	return DIVINE.has(id)


static func spell_name(id: String) -> String:
	return DIVINE[id].name


static func cost(id: String) -> int:
	return int(DIVINE[id].level)


## The spells a Paladin of this oath and level could know, best first: cantrips or levelled spells.
static func open_to(oath: String, level: int, cantrips: bool) -> Array[String]:
	var colours := ["White", String(OATHS.get(oath, {}).get("colour", ""))]
	var out: Array[String] = []
	for id in PREFERRED:
		var spell: Dictionary = DIVINE[id]
		if spell.has("oath") or not spell.colour in colours:
			continue
		if (int(spell.level) == 0) == cantrips and int(spell.level) <= PALADIN_SPELL_LEVEL[level - 1]:
			out.append(id)
	return out


static func oath_spells(oath: String, level: int) -> Array[String]:
	var out: Array[String] = []
	var given: Dictionary = OATHS.get(oath, {}).get("spells", {})
	for at: int in given:
		if level >= at:
			out.append(given[at])
	return out


# --- The pool ---

static func ready_dice(f: Fighter) -> int:
	return maxi(f.mana_dice - f.mana_tapped - corrupt(f) - burned(f), 0)


static func corrupt(f: Fighter) -> int:
	return int(f.spent.get("mana_corrupt", 0))


static func burned(f: Fighter) -> int:
	return int(f.spent.get("mana_burned", 0))


static func affordable(f: Fighter, id: String) -> bool:
	return not known(id) or ready_dice(f) >= cost(id)


## Spend this many Ready dice: churn the Corrupt ones first, then roll. Returns the Mana Roll.
static func spend(f: Fighter, dice: int) -> int:
	if dice <= 0:
		return 0
	for i in corrupt(f):
		if f.rng.randi_range(1, f.mana_sides) == 1:
			_burn(f)
	var total := 0
	var soured := 0
	for i in mini(dice, ready_dice(f)):
		var roll := f.rng.randi_range(1, f.mana_sides)
		total += roll
		if roll == 1:
			soured += 1
			f.spent["mana_corrupt"] = corrupt(f) + 1
		else:
			f.mana_tapped += 1
	f.calm = 0.0
	Events.feature_used.emit(f, f, "MANA %d%s" % [total, " (CORRUPT)" if soured else ""], Color("b98ad9") if soured else MANA)
	return total


## A Corrupt die burns: 2d10 + 10 - ESS, past armour and resistance, and it's gone until camp.
static func _burn(f: Fighter) -> void:
	f.spent["mana_corrupt"] = maxi(corrupt(f) - 1, 0)
	f.spent["mana_burned"] = burned(f) + 1
	var hurt := maxi(f.rng.randi_range(1, 10) + f.rng.randi_range(1, 10) + 10 - int(f.data.get("ess", 10)), 0)
	Events.feature_used.emit(f, f, "MANA BURN", Color("e0402c"))
	if hurt > 0:
		f.take_pure(hurt * HeroKits.HP_SCALE)


## Refocus: an ESS die's worth of spent dice back, or, with none spent, one Corrupt die cleaned.
static func refocus(f: Fighter) -> String:
	if f.mana_tapped > 0:
		var back := mini(f.rng.randi_range(1, f.mana_sides), f.mana_tapped)
		f.mana_tapped -= back
		Events.feature_used.emit(f, f, "+%d MANA" % back, MANA)
		return ""
	if corrupt(f) > 0:
		if f.rng.randi_range(1, f.mana_sides) == 1:
			_burn(f)
		else:
			f.spent["mana_corrupt"] = corrupt(f) - 1
			f.mana_tapped += 1
			Events.feature_used.emit(f, f, "PURGED", MANA)
		return ""
	return "Your mana is all there"


## Out of the fight for a while, spent dice come back.
static func settle(f: Fighter, delta: float) -> void:
	if f.mana_tapped <= 0 or not f.is_up():
		return
	f.calm_check -= delta
	if f.calm_check > 0.0:
		return
	f.calm_check = 0.5
	var watched := AbilityRunner.foes_within(f, AWARE_REACH).any(func(foe: Fighter) -> bool: return not foe.is_unaware())
	f.calm = 0.0 if watched else f.calm + 0.5
	if f.calm >= CALM_AFTER:
		f.mana_tapped = 0
		Events.feature_used.emit(f, f, "MANA BACK", MANA)


# --- Concentration ---

## Hold `id`, ending whatever was held: `effect` on each of `on`.
static func focus(f: Fighter, id: String, on: Array[Fighter], effect: String) -> void:
	lose_focus(f)
	f.concentrating = id
	f.focus_effect = effect
	f.focus_on = on
	f.add_effect("concentrating", MINUTE)


static func lose_focus(f: Fighter) -> void:
	if f.concentrating.is_empty():
		return
	for other in f.focus_on:
		if is_instance_valid(other):
			other.effects.erase(f.focus_effect)
	f.concentrating = ""
	f.focus_effect = ""
	f.focus_on = []
	f.effects.erase("concentrating")


static func holding(f: Fighter, id: String) -> bool:
	return f.concentrating == id and f.has_effect("concentrating")


# --- Casting ---

## "" when it worked, or why it didn't. Mana is spent only once there's someone to cast it on.
static func cast(f: Fighter, id: String) -> String:
	if not affordable(f, id):
		return "Not enough mana for %s" % spell_name(id)
	var spell: Dictionary = DIVINE[id]
	match id:
		"holy_flame":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to burn"
			glow(f, foe, func(victim: Fighter) -> void:
				victim.take_damage(SMITE_DIE * HeroKits.HP_SCALE * f.vigour(), f, "Radiant"))
		"word_of_radiance":
			var foes := AbilityRunner.foes_within(f, spell.range)
			if foes.is_empty():
				return "Nobody close enough"
			for foe in foes:
				glow(f, foe, func(victim: Fighter) -> void:
					victim.take_damage(3.5 * HeroKits.HP_SCALE * f.vigour(), f, "Radiant"))
		"hearthflame":
			_bolt(f, id, 4.5, "Heat", RED, 0)
		"guiding_bolt":
			_bolt(f, id, 7.0, "Radiant", WHITE, spend(f, 1))
		"bless":
			var blessed: Array[Fighter] = [f]
			var near := AbilityRunner.friends_within(f, spell.range).filter(func(o: Fighter) -> bool: return o != f)
			near.sort_custom(func(a: Fighter, b: Fighter) -> bool: return f.flat_distance(a) < f.flat_distance(b))
			blessed.append_array(near.slice(0, 2))
			spend(f, 1)
			for friend in blessed:
				friend.add_effect("blessed", MINUTE)
			focus(f, id, blessed, "blessed")
			Events.say("%s blesses %d" % [f.display_name, blessed.size()], WHITE)
		"command":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to command"
			var word := command_word(f)
			spend(f, 1)
			Events.feature_used.emit(f, foe, word.to_upper() + "!", WHITE)
			glow(f, foe, func(victim: Fighter) -> void: _obey(f, victim, word))
		"mend_wounds":
			var patient := _patient(f, spell.range, false)
			if patient == null:
				return "Nobody beside you is hurt"
			var amount := (spend(f, 1) + SOURCE_PB) * HeroKits.HP_SCALE
			patient.heal(amount)
			Events.feature_used.emit(f, patient, "+%d" % roundi(amount), WHITE)
		"sanctuary":
			var ward := _patient(f, spell.range, true)
			spend(f, 1)
			ward.add_effect("sanctuary", MINUTE)
			Events.feature_used.emit(f, ward, "SANCTUARY", WHITE)
		"shield_of_faith":
			var ward := _patient(f, spell.range, true)
			spend(f, 1)
			ward.add_effect("shield_of_faith", MINUTE)
			focus(f, id, [ward] as Array[Fighter], "shield_of_faith")
			Events.feature_used.emit(f, ward, "SHIELD OF FAITH", WHITE)
		"searing_smite":
			f.seared = spend(f, 1)
			f.add_effect("searing", MINUTE)
			focus(f, id, [f] as Array[Fighter], "searing")
		"hold_fast":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to hold"
			if not String(foe.data.get("race", "")) in HUMANOID:
				return "Hold Fast binds only the peoples"
			spend(f, 2)
			glow(f, foe, func(victim: Fighter) -> void:
				victim.add_effect("held", MINUTE)
				focus(f, id, [victim] as Array[Fighter], "held")
				_keep_holding(f, victim))
		"spirit_weapon":
			var foe := ClassFeatures._pick(f, spell.range)
			if foe == null:
				return "Nobody there to fight"
			SpiritWeapon.summon(f, foe, spend(f, 2))
			Events.feature_used.emit(f, foe, "SPIRIT WEAPON", WHITE)
		"warding_bond":
			var friend: Fighter = null
			for other in AbilityRunner.friends_within(f, spell.range):
				if other != f and (friend == null or other.hp / other.max_hp < friend.hp / friend.max_hp):
					friend = other
			if friend == null:
				return "Nobody beside you to bind"
			spend(f, 2)
			friend.bonded_to = f
			friend.add_effect("warded", INF)
			Events.feature_used.emit(f, friend, "WARDING BOND", WHITE)
	if id in ["holy_flame", "word_of_radiance", "hearthflame", "guiding_bolt", "command", "hold_fast", "spirit_weapon"]:
		f.effects.erase("sanctuary")  # a harmful spell ends your own
	return ""


## The word Command speaks, from the way the caster's stick leans.
static func command_word(f: Fighter) -> String:
	var lean := f.intent.move
	lean.y = 0.0
	if lean.length() < 0.3:
		return "Halt"
	lean = lean.normalized()
	var ahead := lean.dot(f.forward())
	var right := lean.dot(f.global_basis.x)
	if absf(ahead) >= absf(right):
		return "Approach" if ahead > 0.0 else "Grovel"
	return "Flee" if right > 0.0 else "Drop"


static func _obey(f: Fighter, foe: Fighter, word: String) -> void:
	var share := control_share(foe) * (SHRUG if String(foe.data.get("race", "")) in Enemies.SPEECHLESS else 1.0)
	match word:
		"Halt":
			foe.add_effect("rooted", 2.0 * share)
		"Grovel":
			foe.stagger(1.5 * share)
		"Drop":
			foe.add_effect("dropped", TURN * share)
		"Flee":
			foe.commanded_by = f
			foe.add_effect("commanded_flee", TURN * share)
		"Approach":
			var spot := foe.global_position + foe.global_position.direction_to(f.global_position) * minf(PULL, maxf(foe.flat_distance(f) - 1.2, 0.0))
			foe.create_tween().tween_property(foe, "global_position", spot, 0.3)


## Elite foes and bosses shake off control in half the time.
static func control_share(foe: Fighter) -> float:
	return SHRUG if foe.data.get("elite", false) or foe.data.has("nemesis") or foe.data.get("boss", false) else 1.0


## The fallen first, then whoever has lost most. With `anyone`, yourself if nobody's hurt.
static func _patient(f: Fighter, reach: float, anyone: bool) -> Fighter:
	var patient: Fighter = null
	for hero in AbilityRunner.to_heal(f, reach):
		if patient == null or hero.needs_help() and not patient.needs_help() or hero.max_hp - hero.hp > patient.max_hp - patient.hp:
			patient = hero
	if patient and (anyone or patient.needs_help() or patient.max_hp - patient.hp >= 1.0):
		return patient
	return f if anyone else null


## A save: the foe glows, and lands it unless it dodges first.
static func glow(f: Fighter, foe: Fighter, then: Callable) -> void:
	foe.add_effect("glowing", GLOW + 0.1)
	foe.effects.erase("slipped")
	foe.rig.flash()
	foe.get_tree().create_timer(GLOW, false, true).timeout.connect(func() -> void: land(f, foe, then))


static func land(f: Fighter, foe: Fighter, then: Callable) -> void:
	if not is_instance_valid(foe) or not foe.is_up() or not is_instance_valid(f):
		return
	foe.effects.erase("glowing")
	if foe.has_effect("slipped"):
		Events.feature_used.emit(f, foe, "SLIPS IT", Color("8d8a80"))
		return
	then.call(foe)


static func _bolt(f: Fighter, id: String, dice: float, type: String, color: Color, roll: int) -> void:
	var a := Attack.new()
	a.ranged = true
	a.dir = Dir.TOP
	a.damage = (dice + roll) * HeroKits.HP_SCALE * f.vigour()
	a.type = type
	a.stagger = 0.4
	a.reach = float(DIVINE[id].range)
	a.special_name = spell_name(id)
	a.shot = {"speed": 24.0, "range": a.reach, "noise": 6.0, "color": color, "effects": {}, "magic": true, "spell": id}
	Projectile.loose(f, a)


## A bolt found its mark.
static func bolt_hit(f: Fighter, victim: Fighter, id: String) -> void:
	match id:
		"guiding_bolt":
			victim.add_effect("guided", TURN)
		"hearthflame":
			for friend in AbilityRunner.friends_within(victim, 1.6):
				if friend.faction == f.faction:
					friend.temp_hp = maxf(friend.temp_hp, (2.0 if int(f.data.get("level", 1)) >= 5 else 1.0) * HeroKits.HP_SCALE)
					break


## Hold Fast: every few seconds the held foe may break it.
static func _keep_holding(f: Fighter, foe: Fighter) -> void:
	if not holding(f, "hold_fast") or not is_instance_valid(foe) or not foe.has_effect("held") or not foe.is_up():
		return
	foe.add_effect("rooted", HOLD_EVERY + 0.1)
	foe.get_tree().create_timer(HOLD_EVERY * control_share(foe), false, true).timeout.connect(func() -> void:
		if f.rng.randf() < HOLD_BREAKS:
			foe.effects.erase("rooted")
			lose_focus(f)
			Events.feature_used.emit(foe, foe, "BREAKS FREE", Color("8d8a80"))
		else:
			_keep_holding(f, foe))


## A melee blow landed: Divine Smite, and a held Searing Smite.
static func on_hit(f: Fighter, victim: Fighter, swing: Attack) -> void:
	if swing.ranged or not victim.is_up() and victim.state != Fighter.State.DOWNED:
		return
	if swing.feat == "divine_smite":
		var dice := mini(ready_dice(f), int(f.feature("smite_dice")))
		if dice > 0:
			var roll := spend(f, dice)
			var extra := SMITE_DIE * dice + roll + (SMITE_DIE if String(victim.data.get("race", "")) in UNHOLY else 0.0)
			Events.feature_used.emit(f, victim, "SMITE", WHITE)
			victim.take_damage(extra * HeroKits.HP_SCALE * f.vigour(), f, "Radiant")
	if f.has_effect("searing") and victim.is_up():
		Events.feature_used.emit(f, victim, "SEARING SMITE", RED)
		victim.take_damage((SEAR_DIE + f.seared) * HeroKits.HP_SCALE * f.vigour(), f, "Heat")
		victim.add_effect("burn", ABLAZE)
		lose_focus(f)


# --- What a hero's state changes about blows ---

## Armour from spells on this fighter: Shield of Faith, Warding Bond.
static func armour_bonus(f: Fighter) -> float:
	var defense := (FAITH_ARMOUR if f.has_effect("shield_of_faith") else 0.0) + (BOND_ARMOUR if f.has_effect("warded") else 0.0)
	return defense * HeroKits.ARMOUR_PER_DEFENSE


## How much faster harmful effects wear off on this hero: Bless, and a Paladin's Aura of Protection.
static func easing(f: Fighter) -> float:
	var ease := BLESS_EASE if f.has_effect("blessed") else 0.0
	if f.faction == Fighter.Faction.PARTY:
		ease += aura(f)
	return 1.0 + ease


## The best Aura of Protection over this hero, as a share.
static func aura(f: Fighter) -> float:
	var best := 0.0
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.feature("aura") > 0.0 and other.is_up() and not other.has_effect("sleep") \
				and other.flat_distance(f) <= AURA_REACH:
			best = maxf(best, other.feature("aura"))
	return best


## Protection: a Paladin with a shield up beside them both turns half the blow, and their shield's
## guard pays for it. What's left of the damage.
static func protect(source: Fighter, victim: Fighter, damage: float) -> float:
	if victim.faction != Fighter.Faction.PARTY or not is_instance_valid(source) or not source.is_hostile_to(victim):
		return damage
	for guard: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if guard == victim or guard.faction != victim.faction or not guard.protects or not guard.has_effect("shield_up") \
				or guard.protect_wait > 0.0 or not guard.is_up():
			continue
		if guard.flat_distance(victim) <= PROTECT_REACH and guard.flat_distance(source) <= PROTECT_REACH + 0.5:
			guard.protect_wait = PROTECT_EVERY
			guard.shield_guard = maxf(guard.shield_guard - damage * 0.5, 0.0)
			Events.feature_used.emit(guard, victim, "PROTECTED", WHITE)
			return damage * 0.5
	return damage
