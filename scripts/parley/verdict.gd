class_name Verdict
extends ParleySession
## They've thrown down their weapons. What happens to them is the party's to say, on the same wheel a
## talk uses: let them go, take what they have, or ask what's ahead. Walk away and they stay on their knees.

const DC := 12
const MERCY := 6.0                ## standing with their people for letting them go
const ROBBED := -4.0
const PURSE := Vector2i(2, 5)     ## coin each, by their cost
const TOLD_WITHIN := 45.0         ## how far off the traps and hidden doors they know about can be


func _init(p_pack: Pack = null, p_hero: Fighter = null, rng: RandomNumberGenerator = null) -> void:
	if p_pack == null:
		return
	pack = p_pack
	hero = p_hero
	race = pack.race
	disposition = pack.disposition
	_rng = rng
	patience = 1
	_read_skills()
	mood = "nervous"


func slots() -> Array:
	return [{"kind": "release", "angle": -38.0}, {"kind": "rob", "angle": 38.0}, {"kind": "question", "angle": 180.0}]


func speaker_name() -> String:
	return String(Enemies.PEOPLE[race]).capitalize()


func said() -> String:
	return "They kneel, and wait to hear what you'll do."


func verdict() -> bool:
	return true


func cut_short() -> String:
	if pack.state != Pack.State.PACIFIED:
		return "blood"
	return "" if hero.is_up() else "down"


func abort() -> void:
	walk_away()


func can_choose(_kind: String) -> bool:
	return true


## Poise makes them talk, and Insight catches them lying: whichever this hero is better at.
func skill() -> String:
	return "CHA (Poise)" if _poise >= _insight else "PER (Insight)"


func label(kind: String) -> String:
	var text: String = ParleyLines.APPROACH[kind][0]
	return text + " (%s, DC %d)" % [skill(), DC] if kind == "question" else text


func choose(kind: String) -> void:
	if over:
		return
	match kind:
		"release":
			Run.shift_standing(race, MERCY)
			Tension.add(Tension.PARLEY, "Mercy shown")
			Run.crew.moved("mercy")
			_settle("released")
		"rob":
			var coins := 0
			for member in pack.kneeling():
				coins += _rng.randi_range(PURSE.x, PURSE.y) * int(member.data.get("cost", 1))
			Run.coins += coins
			Sfx.play("coin")
			Run.shift_standing(race, ROBBED)
			Events.say("%d coin, turned out of their pockets" % coins, Color("d8b65a"))
			_settle("robbed")
		"question":
			_question(Beasts.roll(hero.data, skill(), hero.rng))
			_settle("questioned")


func _question(total: int) -> void:
	if total < DC:
		Events.say("%s asks (%d against %d). They swear they know nothing." % [hero.display_name, total, DC], Color("c9a24b"))
		return
	Events.say("%s asks (%d against %d), and they talk." % [hero.display_name, total, DC], Color("9fc08a"))
	pack.level.read_around(hero.global_position, {"seer": TOLD_WITHIN, "scholar": TOLD_WITHIN}, "What they told you")
	for other in pack.level.packs:
		if other != pack and other.room >= 0 and other.state == Pack.State.CALM:
			other.signed = true
			var people: String = String(Enemies.PEOPLE.get(other.race, "others")).trim_prefix("the ")
			Events.say("\"%s. %s of them, %s, last we saw.\"" % [people.left(1).to_upper() + people.substr(1),
				Signs.how_many(other.active_members().size()).capitalize(), Doings.of(other).seen], Signs.INK)
			break


func walk_away() -> void:
	if not over:
		over = true
		ended.emit("left_kneeling")


func _settle(how: String) -> void:
	over = true
	pack.send_off()
	ended.emit(how)
