class_name Luck
extends RefCounted
## Luck: every hero's, 0 to 5, kept on the sheet between runs. A blow blocked, parried or dodged, or a
## condition landing (a failed save), gives 1, once a round. Spent by itself: on a check it could save
## (each point adds the WIS modifier die, a flat 1 without one; 3 buy a reroll), and in a fight to halve a
## condition that stops you acting. Over 5 it resets to a d4.
##
## It lives in a "box": the party member's dictionary (`Run.party[i]`), which the level hands each hero as
## `Fighter.luck_box`, so a fight and a check on the road spend the same Luck. A hero spawned alone (a test)
## keeps their own.

const MOST := 5
const ROUND := 6.0               ## a round: Luck from failing comes once in this long
const REROLL := 3                ## Luck a reroll of the d20 costs
const HALVED := 0.5              ## a condition that stops you acting, with a Luck spent on it
const COLOR := Color("e3c35a")
## Conditions that stop a hero acting: Luck is spent to halve them.
const CONTROLS: Array[String] = ["held", "root", "rooted", "frightened", "blinded", "muddled", "webbed", "grabbed"]


## Heroes have Luck; Followers, beasts and foes don't.
static func has_luck(f: Fighter) -> bool:
	return f.faction == Fighter.Faction.PARTY and f.data.has("luck_die")


static func points(f: Fighter) -> int:
	return int(f.luck_box.get("luck", 0))


## What one Luck adds at most: the WIS modifier die's sides, or 1 (a flat +1).
static func most_per(data: Dictionary) -> int:
	return maxi(int(data.get("luck_die", 0)), 1)


static func talent(data: Dictionary, id: String) -> bool:
	for entry: String in data.get("talents", []):
		if Talents.id_of(entry) == id:
			return true
	return false


## Luck comes in. `failed`: from a failed blow or save, which Touch of Luck doubles.
## Over 5 it resets to a d4 (+1 with Touch of Luck; Bountiful Luck rolls twice and keeps the better).
static func gain(box: Dictionary, data: Dictionary, amount: int, rng: RandomNumberGenerator, why := "", failed := false) -> void:
	if failed and talent(data, "touch_of_luck"):
		amount *= 2
	var now := int(box.get("luck", 0)) + amount
	var said := "%s gains %d Luck%s" % [data.get("name", "?"), amount, " (%s)" % why if not why.is_empty() else ""]
	if now > MOST:
		var reset := rng.randi_range(1, 4)
		if talent(data, "bountiful_luck"):
			reset = maxi(reset, rng.randi_range(1, 4))
		if talent(data, "touch_of_luck"):
			reset += 1
		now = reset
		said += ": over 5, it rolls over to %d" % now
	box["luck"] = now
	Events.say(said + ".", COLOR)


## A fighter's failure: once a round, 1 Luck (Lucky Break once between short rests adds 1).
static func failed(f: Fighter, why: String) -> void:
	if not has_luck(f) or f.state == Fighter.State.DEAD or not WarPaths.ready(f, "luck", ROUND):
		return
	var amount := 1
	if Heritage.has(f, "Lucky Break") and not f.luck_box.has("lucky_break"):
		f.luck_box["lucky_break"] = true
		amount += 1
	gain(f.luck_box, f.data, amount, f.rng, why, true)


## A blow of this hero's that didn't land: blocked, parried or dodged.
static func blow_result(attacker: Fighter, result: int) -> void:
	if attacker and result in [Fighter.Result.BLOCKED, Fighter.Result.PARRIED, Fighter.Result.DODGED]:
		failed(attacker, "a blow turned aside")


## A condition is landing on a hero (`Fighter.add_effect`): a failed save. Luck halves one that stops them
## acting, then the failure gives Luck. Returns the seconds it will last.
static func save_failed(f: Fighter, effect: String, seconds: float) -> float:
	if not has_luck(f) or f.has_effect(effect) or seconds <= 0.0:
		return seconds
	if not effect in CONTROLS and Talents.kind_of(effect).is_empty() and not effect in Spells.HARMFUL:
		return seconds  # not a condition: a buff, a pose, a clock
	if effect in CONTROLS and points(f) > 0:
		f.luck_box["luck"] = points(f) - 1
		seconds *= HALVED
		Events.feature_used.emit(f, f, "LUCK", COLOR)
		Events.say("%s spends 1 Luck: %s for half as long." % [f.display_name, effect], COLOR)
	failed(f, "a failed save")
	return seconds


## Each frame: the Fortitudes' Luck, a point every round spent under a condition of their kind
## (any condition for Physical Fortitude).
static func tick(f: Fighter) -> void:
	if not has_luck(f) or not f.is_up():
		return
	var spirit := talent(f.data, "spiritual_fortitude")
	var body := talent(f.data, "physical_fortitude")
	if not spirit and not body:
		return
	for effect: String in f.effects:
		if not f.has_effect(effect):
			continue
		var kind := Talents.kind_of(effect)
		if kind.is_empty() and not effect in CONTROLS:
			continue
		if body or kind == "spirit":
			if WarPaths.ready(f, "fortitude_luck", ROUND):
				gain(f.luck_box, f.data, 1, f.rng, "Fortitude")
			return


## A hero's own check in the field (soothing a beast): Luck spent by itself if it could save it, and
## Lucky Break if it fails anyway. Returns the new total.
static func push(f: Fighter, total: int, dc: int) -> int:
	if not has_luck(f) or total >= dc:
		return total
	var per := most_per(f.data)
	if points(f) * per >= dc - total:
		var spent := 0
		while total < dc and points(f) > 0:
			var die := int(f.data.get("luck_die", 0))
			total += f.rng.randi_range(1, die) if die > 0 else 1
			f.luck_box["luck"] = points(f) - 1
			spent += 1
		Events.say("%s spends %d Luck." % [f.display_name, spent], COLOR)
	if total < dc and Heritage.has(f, "Lucky Break") and not f.luck_box.has("lucky_break"):
		f.luck_box["lucky_break"] = true
		gain(f.luck_box, f.data, 1, f.rng, "Lucky Break")
	return total


## A short rest (a node secured): Lucky Break is back.
static func short_rest(f: Fighter) -> void:
	f.luck_box.erase("lucky_break")


## A long rest: the same, for a party member.
static func rested(box: Dictionary) -> void:
	box.erase("lucky_break")
