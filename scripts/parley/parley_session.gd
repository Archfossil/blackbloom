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

## PER (Insight): what they'd take to let you by, once it's been worked out.
var want_known := false
const INSIGHT_DC := 12
const ORATION_LEAN := 5.0        ## a talk starts this much friendlier for each tier of the speaker's CHA (Oration)...
const ORATION_ASK := 0.04        ## ...and asking for passage is this much likelier
const POISE_THREAT := 0.08       ## a threat is this much likelier for each tier of CHA (Poise)
var _oration := 0
var _poise := 0
var _insight := 0
var _read := false                ## this line's mood has been read by Insight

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
	_read_skills()
	if not pack.has_meta("first_word"):
		pack.set_meta("first_word", true)
		pack.disposition = clampf(pack.disposition + ORATION_LEAN * _oration + float(Doings.of(pack).lean), -100.0, 100.0)
	disposition = pack.disposition
	_rng = rng
	patience = 4 + int(hero.data.charisma) / 2
	_next_line(String(Doings.of(pack).mood))


## The speaker's own Oration and Poise, and the best Insight among whoever is listening.
func _read_skills() -> void:
	_oration = _tier(hero, "CHA (Oration)")
	_poise = _tier(hero, "CHA (Poise)")
	_insight = _tier(hero, "PER (Insight)")
	if pack.level:
		for friend in pack.level.party_fighters():
			if friend.is_up():
				_insight = maxi(_insight, _tier(friend, "PER (Insight)"))


static func _tier(f: Fighter, skill_name: String) -> int:
	return CharacterSheet.from_dict(f.data.sheet).skill_tier(skill_name) if f.data.has("sheet") else 0


## The wheel: right side moves things on, left side digs in, and the top is what they want.
func slots() -> Array:
	return [{"kind": "flatter", "angle": -38.0}, {"kind": "passage", "angle": 0.0}, {"kind": "threaten", "angle": 38.0},
		{"kind": "tribute", "angle": 90.0}, {"kind": "story", "angle": 142.0}, {"kind": "learn", "angle": 180.0},
		{"kind": "reassure", "angle": 218.0}] + ([{"kind": "grant" if want_known else "read", "angle": -90.0}] if wants() else [])


func wants() -> bool:
	return pack != null and pack.want != ""


## True when they've surrendered and this is what becomes of them (Verdict).
func verdict() -> bool:
	return false


func want_line() -> String:
	return Doings.want_text(pack) if wants() and want_known else ""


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
	for slot: Dictionary in slots():
		kinds[slot.kind] = [label(slot.kind), can_choose(slot.kind)]
	return {"race": race, "name": speaker_name(), "disposition": disposition, "patience": patience, "mood": mood,
		"clear": mood_is_clear(), "reply": reply, "said": said(), "fluency": fluency(), "kinds": kinds,
		"slots": slots(), "verdict": verdict(), "want": want_line()}


func grasp() -> float:
	return Run.lexicon.grasp(race, line)


## You can read their mood once you follow about half of what they said. Wits fill gaps.
func mood_is_clear() -> bool:
	return _read or hero.has_effect("tongues") or grasp() + Talents.grasp_bonus(hero) + float(hero.data.wits) * 0.04 >= 0.5


## How well your words come across: the language barrier working in the other direction.
func clarity() -> float:
	return clampf(0.4 + Run.lexicon.fluency(race) * 0.6 + float(hero.data.wits) * 0.03 + (0.25 if hero.has_effect("tongues") else 0.0), 0.0, 1.0)


func tribute_cost() -> int:
	return int((TRIBUTE_BASE + pack.active_members().size() * 4) * (1.0 + Tension.value * 0.01))


func passage_chance() -> float:
	return clampf(0.5 + (disposition - PASSAGE_AT) / 60.0 + (float(hero.data.charisma) - 2.0) * 0.08 - hero.strain() * 0.01 + ORATION_ASK * _oration, 0.0, 0.97)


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
	fear += POISE_THREAT * _poise
	return clampf(0.5 + fear - nerve, 0.03, 0.9)


func can_choose(kind: String) -> bool:
	match kind:
		"tribute": return Run.coins >= tribute_cost()
		"learn": return grasp() < 1.0
		"read": return not want_known
		"grant": return can_grant()
		_: return true


func label(kind: String) -> String:
	var text: String = ParleyLines.approach(race, kind)[0]
	match kind:
		"tribute": text += " (%d coin)" % tribute_cost()
		"passage": text += " (%s)" % odds(passage_chance())
		"threaten": text += " (%s)" % odds(threat_chance())
		"read": text += " (PER (Insight), DC %d)" % INSIGHT_DC
		"grant": text = grant_label()
	if kind == best_kind():
		text += " - fits"
	return text


## Someone Trained in PER (Insight) among you puts a number on it. Everyone else has a feeling.
func odds(chance: float) -> String:
	if _insight > 0:
		return "%d%%" % roundi(chance * 100.0)
	return "a long shot" if chance < 0.3 else ("could go either way" if chance < 0.65 else "likely")


## What suits the mood they're in, for an Adept in Insight to see.
func best_kind() -> String:
	if _insight < 2 or mood == "" or not mood_is_clear():
		return ""
	return {"proud": "flatter", "greedy": "tribute", "nervous": "reassure", "curious": "story"}[mood]


func grant_label() -> String:
	match pack.want:
		"toll": return "Pay what they're after (%d coin)" % tribute_cost()
		"food": return "Feed them"
		"healing": return "See to their wounded"
		"ground": return "Promise to touch nothing here"
		"revenge":
			var foe := Doings.enemy_of(pack.level, pack)
			return "Promise to deal with the %s" % (Enemies.PEOPLE[foe.race] if foe else "others")
	return ""


func can_grant() -> bool:
	match pack.want:
		"toll": return Run.coins >= tribute_cost()
		"food": return not Doings.food_in_hand().is_empty() or Run.journey != null and Run.journey.supplies > 0
		"healing": return _tier(hero, "INT (Medicine)") > 0 or not Alchemy.for_fallen(hero).is_empty()
		"revenge": return Doings.enemy_of(pack.level, pack) != null
	return pack.want == "ground"


## Nothing to roll: it's what they wanted.
func _grant() -> void:
	match pack.want:
		"toll":
			Run.coins -= tribute_cost()
			Sfx.play("coin")
		"food":
			var food := Doings.food_in_hand()
			if food.is_empty():
				Run.journey.supplies -= 1
			else:
				(food[0] as Backpack).remove(food[1])
		"healing":
			if _tier(hero, "INT (Medicine)") <= 0:
				hero.pack.remove(Alchemy.for_fallen(hero))
		"ground":
			pack.promise = "ground"
			Events.say("You've given your word: nothing in this room is yours.", Color("c9a24b"))
		"revenge":
			pack.promise = "revenge"
			pack.promised_on = Doings.enemy_of(pack.level, pack)
			Events.say("You've given your word: the %s here are yours to deal with." % Enemies.PEOPLE[pack.promised_on.race], Color("c9a24b"))
	disposition = maxf(disposition, PASSAGE_AT)
	Tension.add(Tension.PARLEY, "They have what they wanted")
	if pack.promise == "":
		Run.shift_standing(race, Doings.KEPT_WORD)  # a promise earns its standing when it's kept
	_finish("passage")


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
		"grant":
			_grant()
			return
		"read":
			var total := Beasts.roll(hero.data, "PER (Insight)", hero.rng)
			if total >= INSIGHT_DC:
				want_known = true
				_read = true
				reply = Doings.want_text(pack)
			else:
				reply = "You can't make them out. (%d of %d)" % [total, INSIGHT_DC]
			_check_end()
			updated.emit()
			return  # same line: you were watching, not talking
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


## first: the mood what they were doing puts them in, for how a talk opens.
func _next_line(first := "") -> void:
	_read = false
	var moods: Array = ParleyLines.LINES[race].keys()
	if not mood.is_empty():
		moods.erase(mood)
	mood = moods[_rng.randi_range(0, moods.size() - 1)]
	if ParleyLines.LINES[race].has(first):
		mood = first
	var options: Array = ParleyLines.LINES[race][mood].filter(func(l: String) -> bool: return not l in _recent)
	if options.is_empty():
		options = ParleyLines.LINES[race][mood]
	line = options[_rng.randi_range(0, options.size() - 1)]
	_recent.append(line)
