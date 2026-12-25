class_name ParleySession
extends RefCounted
## One conversation with a pack. Pure rules, no UI, so tests and netcode can run it too.
##
## Each turn the spokesperson says a line driven by a hidden mood. Understand enough of the line
## and you can tell the mood; answer it well and they warm to you. Run out of patience and it's over.

signal updated
signal ended(how: String)

const PASSAGE_AT := 25.0         ## disposition where passage becomes likely
const TRIBUTE_BASE := 10

var pack: Pack
var hero: Fighter
## Whose controller picks the words: the speaker's player.
var seat: Seat = Controls.seats[0]
var race := "goblin"
var disposition := 0.0
## Rogue's Cant: with a Rogue in the party, these start a step friendlier, once.
const CANT := 15.0
const CANT_SPEAKERS: Array[String] = ["bandit"]
var patience := 5
var mood := ""
var line := ""
var reply := ""                  ## short English gloss of how the last approach landed
var over := false
var new_words: Array[String] = []

var _rng: RandomNumberGenerator
var _recent: Array[String] = []
var _answered := false           ## a good answer has landed already (Actor)


## A RemoteParley builds one with nothing: it only shows what the host sends.
func _init(p_pack: Pack = null, p_hero: Fighter = null, rng: RandomNumberGenerator = null) -> void:
	if p_pack == null:
		return
	pack = p_pack
	hero = p_hero
	race = pack.race
	if race in CANT_SPEAKERS and not pack.has_meta("cant") and Run.party.any(func(m: Dictionary) -> bool:
			return m.alive and m.data.get("job", "") == "Rogue"):
		pack.set_meta("cant", true)
		pack.disposition = clampf(pack.disposition + CANT, -100.0, 100.0)  # Rogue's Cant: one of their own
	if Heritage.trait_in(hero.data, "Borderlander") and not pack.has_meta("borderlander"):
		pack.set_meta("borderlander", true)
		pack.disposition = clampf(pack.disposition + Heritage.BORDERLANDER, -100.0, 100.0)  # at home among strangers
	disposition = pack.disposition
	_rng = rng
	patience = 4 + int(hero.data.charisma) / 2
	_next_line()


func speaker_name() -> String:
	return pack.leader().display_name if pack.leader() else "Denizen"


## The line as the party hears it: the words they know, and the ones they don't.
func said() -> String:
	return Run.lexicon.render(race, line)


func fluency() -> float:
	return Run.lexicon.fluency(race)


## Why the talk has to stop without a word from anyone, or empty if it can go on.
func cut_short() -> String:
	if pack.state != Pack.State.PARLEY:
		return "blood"  # somebody drew blood mid-sentence
	if not hero.is_up():
		return "down"
	return ""


## What a guest's screen needs to show the talk, worked out here where the rules are.
func to_net() -> Dictionary:
	var kinds := {}
	for kind: String in ["flatter", "passage", "threaten", "tribute", "story", "learn", "reassure"]:
		kinds[kind] = [label(kind), can_choose(kind)]
	return {"race": race, "name": speaker_name(), "disposition": disposition, "patience": patience, "mood": mood,
		"clear": mood_is_clear(), "reply": reply, "said": said(), "fluency": fluency(), "kinds": kinds}


func grasp() -> float:
	return Run.lexicon.grasp(race, line)


## You can read their mood once you follow about half of what they said. Wits fill gaps.
func mood_is_clear() -> bool:
	return hero.has_effect("tongues") or grasp() + Talents.grasp_bonus(hero) + float(hero.data.wits) * 0.04 >= 0.5


## How well your words come across: the language barrier working in the other direction.
func clarity() -> float:
	return clampf(0.4 + Run.lexicon.fluency(race) * 0.6 + float(hero.data.wits) * 0.03 + (0.25 if hero.has_effect("tongues") else 0.0), 0.0, 1.0)


func tribute_cost() -> int:
	return int((TRIBUTE_BASE + pack.active_members().size() * 4) * (1.0 + Tension.value * 0.01))


func passage_chance() -> float:
	return clampf(0.5 + (disposition - PASSAGE_AT) / 60.0 + (float(hero.data.charisma) - 2.0) * 0.08 - hero.strain() * 0.01, 0.0, 0.97)


## Fear works on the weak and the outnumbered, not on the proud.
func threat_chance() -> float:
	var head := pack.leader()
	if head == null:
		return 1.0
	if head.data.courage > 1.0:
		return 0.0
	var nerve: float = head.data.courage + pack.active_members().size() * 0.06
	var fear := 0.35 + float(hero.data.might) * 0.09 + (0.25 if mood == "nervous" else 0.0) - (0.2 if mood == "proud" else 0.0)
	if Heritage.trait_in(hero.data, "Velvet Glove") and pack.active_members().size() < pack.members.size():
		fear += Heritage.VELVET_GLOVE  # they've seen what you can do
	return clampf(0.5 + fear - nerve, 0.03, 0.9)


func can_choose(kind: String) -> bool:
	match kind:
		"tribute": return Run.coins >= tribute_cost()
		"learn": return grasp() < 1.0
		_: return true


func label(kind: String) -> String:
	var text: String = ParleyLines.approach(race, kind)[0]
	match kind:
		"tribute": text += " (%d coin)" % tribute_cost()
		"passage": text += " (%d%%)" % roundi(passage_chance() * 100.0)
		"threaten": text += " (%d%%)" % roundi(threat_chance() * 100.0)
	return text


func choose(kind: String) -> void:
	if over or not can_choose(kind):
		return
	new_words = []
	patience -= 1
	match kind:
		"passage":
			if _rng.randf() < passage_chance():
				Tension.add(Tension.PARLEY, "He accepts" if race == "wight" else "Passage granted")
				Run.shift_standing(race, 8.0)
				_finish("duel" if race == "wight" else "passage")
				return
			disposition -= 12.0
			reply = "He does not think you worthy. Not yet." if race == "wight" else "They shake their heads. Not yet."
		"threaten":
			if _rng.randf() < threat_chance():
				Tension.add(Tension.INTIMIDATE, "Foes driven off")
				Run.shift_standing(race, -5.0)
				_finish("fled")
				return
			_react(kind)
		"learn":
			new_words = Run.lexicon.learn(race, 1 + int(hero.data.wits) / 2, _rng, line)
			if not new_words.is_empty():
				Events.words_learned.emit(race, new_words)
				Sfx.play("learn")
				Run.save_lexicon()
			disposition += 3.0
			reply = "They say it again, slower."
			_check_end()
			updated.emit()
			return  # same line, now a little clearer
		"tribute":
			Run.coins -= tribute_cost()
			Sfx.play("coin")
			_react(kind)
		_:
			_react(kind)
	_check_end()
	if not over:
		_next_line()
		updated.emit()


## What an AI speaker says. It never spends your coin, so greedy packs are its weak spot.
func sensible_choice(rng: RandomNumberGenerator) -> String:
	if disposition >= PASSAGE_AT or patience <= 1:
		return "passage"
	var best := "learn"
	if mood_is_clear():
		best = {"proud": "flatter", "greedy": "learn", "nervous": "reassure", "curious": "story"}[mood]
	elif rng.randf() < 0.75:
		best = ["flatter", "reassure", "story"][rng.randi_range(0, 2)]
	return best if can_choose(best) else "flatter"


func walk_away() -> void:
	if not over:
		_finish("walked_away")


## The speaker went down mid-sentence.
func abort() -> void:
	if not over:
		_finish("hostile")


func _react(kind: String) -> void:
	var change := float(ParleyLines.REACTION[kind][mood])
	if change > 0.0:
		change = change * clarity() + (float(hero.data.charisma) - 2.0) * 2.0
		change *= float(ParleyLines.STUBBORN.get(race, 1.0))
		change *= Talents.parley_mult(hero, race, not _answered)  # Actor, Personality Mimic
		_answered = true
	elif kind != "threaten":
		change *= 1.3 - clarity() * 0.5  # a bad idea, badly phrased
	disposition = clampf(disposition + change, -100.0, 100.0)
	if change >= 18.0:
		reply = "That lands well."
	elif change >= 6.0:
		reply = "They ease a little."
	elif change > -4.0:
		reply = "It means little to them."
	else:
		reply = "That was the wrong thing to say."


func _check_end() -> void:
	if disposition <= -60.0:
		_finish("hostile")
	elif patience <= 0:
		# Out of time. Friendly enough and they let you go; otherwise it's steel.
		_finish("walked_away" if disposition > -15.0 else "hostile")


func _finish(how: String) -> void:
	over = true
	pack.disposition = disposition
	pack.end_parley(how)
	ended.emit(how)


func _next_line() -> void:
	var moods: Array = ParleyLines.LINES[race].keys()
	if not mood.is_empty():
		moods.erase(mood)
	mood = moods[_rng.randi_range(0, moods.size() - 1)]
	var options: Array = ParleyLines.LINES[race][mood].filter(func(l: String) -> bool: return not l in _recent)
	if options.is_empty():
		options = ParleyLines.LINES[race][mood]
	line = options[_rng.randi_range(0, options.size() - 1)]
	_recent.append(line)
