class_name Nerve
## Nobody but the dead and the Bloom-taken fights to the last. A pack's nerve is tested once for each of:
## its first death, half of it down, its leader falling, and a stern word (CHA (Poise)).
## Broken, people with no way out kneel; everyone else runs. Swarms at half have their own rule (Grit.fell).

## Those who can be spoken to, and so can give up.
const TALKERS: Array[String] = ["goblin", "bandit"]
## The dead, the Bloom's own, and those under orders never break.
const NEVER: Array[String] = ["undead", "ooze", "orc", "wight", "keeper", "nemesis", "workings", "crypt", "wildwood", "watch", "house", "hound", "horse"]
const STEADY := 0.85              ## courage at or past this never breaks: hobgoblins, captains
const LEADER := 0.2               ## a leader still standing is worth this much to the rest
const CAUSES := {"first": 0.5, "half": 1.0, "leader": 1.0, "word": 1.0}
const MOST := 0.8

const WORD := "CHA (Poise)"
const WORD_DC := 12
const WORD_REACH := 10.0
const FEARS: Array[String] = ["frightened", "charmed", "commanded_flee", "dominated"]


static func wavers(f: Fighter) -> bool:
	return float(f.data.get("courage", 0.5)) < STEADY and not f.data.get("elite", false) and not f.data.get("mute", false)


## How likely a pack is to break, for a cause. 0 if it can't.
static func chance(pack: Pack, cause: String) -> float:
	if pack.bloodthirsty or pack.race in NEVER or pack.bout:
		return 0.0
	var up := pack.active_members()
	var shaky := up.filter(wavers)
	if shaky.is_empty():
		return 0.0
	var courage := 0.0
	for member: Fighter in shaky:
		courage += float(member.data.get("courage", 0.5))
	var held := courage / shaky.size() + (LEADER if up.any(func(m: Fighter) -> bool: return m.data.get("elite", false)) else 0.0)
	return clampf((1.0 - held) * float(CAUSES[cause]), 0.0, MOST)


## One of them fell. Only an open fight counts: a quiet kill nobody saw shakes nobody.
static func fell(pack: Pack, body: Fighter, rng: RandomNumberGenerator) -> void:
	if pack.state != Pack.State.HOSTILE or pack.active_members().is_empty():
		return
	if body.data.get("elite", false) and test(pack, "leader", rng):
		return
	if Grit.is_swarm(pack):
		return
	var down := pack.members.filter(func(m: Fighter) -> bool: return not m.is_up()).size()
	if down * 2 >= pack.members.size():
		test(pack, "half", rng)
	elif down == 1:
		test(pack, "first", rng)


## True if they broke.
static func test(pack: Pack, cause: String, rng: RandomNumberGenerator) -> bool:
	if pack.tested.has(cause):
		return false
	pack.tested[cause] = true
	if rng.randf() >= chance(pack, cause):
		return false
	break_pack(pack)
	return true


static func break_pack(pack: Pack) -> void:
	var up := pack.active_members()
	var shaky := up.filter(wavers)
	var heroes := pack.level.party_fighters().filter(func(h: Fighter) -> bool: return h.is_up()).size()
	var people: String = Enemies.PEOPLE.get(pack.race, "pack")
	for member: Fighter in shaky:
		Oaths.spared(member)
	if pack.race in TALKERS and shaky.size() == up.size() and up.size() <= heroes:
		pack.yield_up()
		Events.say("The %s throw down their weapons and kneel" % people, Color("9fc08a"))
		return
	for member: Fighter in shaky:
		member.brain.flee()
	Events.say("The %s lose their nerve and run" % people, Color("9fc08a"))


# --- Stern Word: the Poise move ---

static func trained(f: Fighter) -> bool:
	return f.data.has("sheet") and CharacterSheet.from_dict(f.data.sheet).skill_tier(WORD) > 0


## Friends in earshot shake off fear and charm. Foes in earshot, on a good roll, have their nerve tested.
static func stern_word(f: Fighter) -> String:
	var level := RoomReading.level_of(f)
	if level == null:
		return "Nobody to hear it"
	var freed := 0
	for friend in level.party_fighters():
		if not friend.is_up() or friend.flat_distance(f) > WORD_REACH:
			continue
		for fear in FEARS:
			if friend.has_effect(fear):
				friend.effects.erase(fear)
				freed += 1
	var facing := level.packs.filter(func(p: Pack) -> bool:
		return p.state == Pack.State.HOSTILE and not p.tested.has("word") and chance(p, "word") > 0.0 \
			and p.active_members().any(func(m: Fighter) -> bool: return m.flat_distance(f) < WORD_REACH))
	if freed == 0 and facing.is_empty():
		return "Nobody here it would shake, or steady"
	Events.noise.emit(f.global_position, 14.0, f)
	if freed:
		Events.feature_used.emit(f, f, "STEADY", Color("d8b65a"))
	if facing.is_empty():
		return ""
	var total := Beasts.roll(f.data, WORD, f.rng)
	Events.feature_used.emit(f, f, "STERN WORD (%d of %d)" % [total, WORD_DC], Color("d8b65a"))
	for pack: Pack in facing:
		if total >= WORD_DC:
			if not test(pack, "word", f.rng):
				Events.say("The %s waver, and hold" % Enemies.PEOPLE.get(pack.race, "pack"), Color("c9a24b"))
		else:
			pack.tested["word"] = true
	return ""
