class_name Pack
extends RefCounted
## A group of denizens who think together: one disposition, one spokesperson, one decision.

enum State { CALM, WARY, PARLEY, HOSTILE, PACIFIED, GONE, DUEL }

## Above this they challenge you instead of attacking on sight.
const CHALLENGE_FLOOR := -55.0
const STANDOFF_TIME := 9.0
const PERSONAL_SPACE := 2.6
## In a duel of honour, how far the champion may be from the foe before it counts as running.
const DUEL_GROUND := 14.0
const HEARD_WITHIN := 18.0

var race := "goblin"
var members: Array[Fighter] = []
var disposition := 0.0           ## -100 murderous to 100 friendly
var state := State.CALM
var speaker: Fighter             ## the hero talking to them
var parley_spent := false        ## one conversation per pack, or one treat offered to beasts
var soothed := false             ## beasts a Ranger calmed with a treat (Beasts)
var bonded := false              ## and a Master of Hounds took one of them home
var bloodthirsty := false        ## Bloom-touched. Never talks.
var strikes_first := false       ## see you before you hail them, and they come at you (prowlers, bandits at their camp)
var level: NodeLevel

var passing := false             ## a patrol on its way through: it walks its route once and leaves

var champion: Fighter            ## the hero fighting this pack's leader alone
var bout := false                ## a prize fight in the Arena: a lost duel ends there, nobody turns on anyone
var omen_spent := false          ## each pack gets one Omen move
var broken := false              ## a swarm that has lost half its number, and had its chance to run (Grit)
var frenzy := false              ## the orcs' Blood Frenzy, bought with Omen: whoever sees one fall swings at once
var fought := 0.0                ## seconds since it came to blows

## Volley: every so often the hobgoblins shout, draw and loose at one hero together.
const VOLLEY_EVERY := 15.0
const VOLLEY_REACH := 9.0         ## of the one who calls it
const VOLLEY_DRAW := 3.0          ## seconds a hobgoblin keeps to its bow...
const VOLLEY_WORD := 0.8          ## ...the first of them waiting for the word
const IN_MELEE := 2.5             ## a hobgoblin with a hero this near keeps to its sword
var _volley_in := VOLLEY_EVERY * 0.5

## What they're in the middle of, and what would buy you past (Doings). Which tile they live in, or -1.
var doing := "watch"
var want := ""
var room := -1
var signed := false              ## the party has had its warning of them (Signs)
var spoils_dropped := false
var tested := {}                 ## what has tried their nerve already (Nerve)
var yielded := false             ## on their knees, waiting to hear what you'll do (Verdict)
var promise := ""                ## what the party gave its word on: "ground" or "revenge"
var promised_on: Pack            ## and who the revenge is for

var _standoff := 0.0
var _mimic_in := 4.0


func leader() -> Fighter:
	for member in members:
		if is_instance_valid(member) and member.is_up() and not member.pacified:
			return member
	return null


func active_members() -> Array[Fighter]:
	var out: Array[Fighter] = []
	for member in members:
		if is_instance_valid(member) and member.is_up() and not member.pacified:
			out.append(member)
	return out


func will_talk() -> bool:
	return not bloodthirsty and not race in Enemies.SPEECHLESS and not parley_spent \
		and (state == State.CALM or state == State.WARY) and leader() != null and not leader().data.get("mute", false) \
		and (Tension.parley_possible() or race in ParleyLines.ALWAYS_TALK)


func tick(delta: float) -> void:
	if state == State.HOSTILE:
		fought += delta
		_volley(delta)
	elif state == State.DUEL:
		_watch_duel()
	if state == State.CALM and race == "orc":
		_mimic(delta)
	if state != State.WARY:
		return
	_standoff -= delta
	var head := leader()
	if head == null:
		return
	if head.has_effect("eating"):
		_standoff += delta  # busy with a treat: the wait holds, and you can slip by
		return
	var seen := false
	for hero in level.party_fighters():
		if not hero.is_up():
			continue
		var distance := head.flat_distance(hero)
		if distance < PERSONAL_SPACE:
			turn_hostile(hero)
			return
		if distance < 18.0 and hero.visibility() > 0.0 and head.can_see(hero.chest()):
			seen = true
	if _standoff <= 0.0:
		if seen:
			turn_hostile(null)
		else:
			# You backed off. They let it go, this time.
			state = State.CALM
			for member in active_members():
				member.brain.calm()


## Volley: the hobgoblin nearest a hero calls it, and every other in reach that isn't in melee draws on the same one.
func _volley(delta: float) -> void:
	_volley_in -= delta
	if _volley_in > 0.0:
		return
	_volley_in = VOLLEY_EVERY
	var archers := active_members().filter(func(m: Fighter) -> bool:
		return m.data.get("volley", false) and m.can_shoot() and m.brain.mood == EnemyBrain.Mood.COMBAT and m.state == Fighter.State.FREE)
	if archers.is_empty():
		return
	var caller: Fighter = archers[0]
	var mark := level.nearest_hero(caller.global_position)
	if mark == null:
		return
	var loosing: Array[Fighter] = []
	for hob: Fighter in archers:
		if hob.flat_distance(caller) <= VOLLEY_REACH and AbilityRunner.foes_within(hob, IN_MELEE).is_empty() and hob.can_see(mark.chest()):
			loosing.append(hob)
	if loosing.is_empty():
		return
	for hob in loosing:
		hob.set_meta("volley_at", mark)
		hob.set_meta("volley_loosed", false)
		hob.add_effect("volley", VOLLEY_DRAW)
	Sfx.cry(caller, "spot")
	Events.say("\"Bows!\" The hobgoblins draw on %s" % mark.display_name, Color("e0913a"))


## Voices of the dead, from somewhere ahead: the warning that orcs are near.
func _mimic(delta: float) -> void:
	_mimic_in -= delta
	if _mimic_in > 0.0 or leader() == null:
		return
	var hero := level.nearest_hero(leader().global_position)
	if hero and hero.flat_distance(leader()) < HEARD_WITHIN:
		_mimic_in = randf_range(25.0, 45.0)
		Events.say("A voice in the dark: \"%s\"" % ParleyLines.LAST_WORDS.pick_random(), Lexicon.COLOR[race])


## 1 = plenty of time left to talk, 0 = they attack.
func standoff_share() -> float:
	return clampf(_standoff / STANDOFF_TIME, 0.0, 1.0)


## A member has made one of the heroes out.
func notice(_who: EnemyBrain, hero: Fighter) -> void:
	Doings.wake(self)
	if strikes_first and state == State.CALM:
		turn_hostile(hero)
		return
	if state == State.CALM and will_talk() and disposition > CHALLENGE_FLOOR:
		state = State.WARY
		_standoff = STANDOFF_TIME + maxf(disposition, 0.0) * 0.1
		for member in active_members():
			member.brain.become_wary(hero)
		_cry()
		Events.pack_challenged.emit(self)
	elif Beasts.wary(self):
		# Beasts don't talk, but they stop and watch a moment: time for a treat, or to back off.
		state = State.WARY
		_standoff = Beasts.WARY_TIME
		for member in active_members():
			member.brain.become_wary(hero)
		_cry()
		Events.pack_challenged.emit(self)
	else:
		turn_hostile(hero)


func turn_hostile(hero: Fighter) -> void:
	if state == State.DUEL:
		if hero == champion and champion.is_up():
			return
		_end_duel()
		Events.say("The duel is broken. They all come for you.", Color("c2452d"))
	Doings.wake(self)
	yielded = false
	if state == State.PACIFIED or state == State.GONE:
		# Striking people who let you pass has consequences.
		if hero == null:
			return
		Run.shift_standing(race, -20.0)
		for member in members:
			if is_instance_valid(member) and member.is_up() and member.brain.mood == EnemyBrain.Mood.PACIFIED:
				member.pacified = false
				member.brain.mood = EnemyBrain.Mood.IDLE
	var first := state != State.HOSTILE
	state = State.HOSTILE
	if hero == null:
		hero = level.nearest_hero(leader().global_position if leader() else Vector3.ZERO)
	for member in active_members():
		if first or member.brain.mood != EnemyBrain.Mood.COMBAT:
			member.brain.engage(hero)
	if first:
		_cry()
		Talents.fight_starts(level.party_fighters())  # Covert
		Grit.howl(self)
		Events.pack_alerted.emit(self)


## Whoever leads it cries out on seeing you.
func _cry() -> void:
	var who := leader()
	if who == null and not active_members().is_empty():
		who = active_members()[0]
	if who:
		Sfx.cry(who, "spot")


## Weapons down. They stay where they are until somebody decides what becomes of them.
func yield_up() -> void:
	var those := active_members()
	state = State.PACIFIED
	yielded = true
	for member in those:
		member.brain.pacify()
		member.add_effect("kneeling", INF)
	Events.pack_resolved.emit(self, "surrendered")


func kneeling() -> Array[Fighter]:
	var out: Array[Fighter] = []
	out.assign(members.filter(func(m: Fighter) -> bool: return is_instance_valid(m) and m.is_up() and m.pacified and m.has_effect("kneeling")))
	return out


## Whatever you decided, they don't wait for you to change your mind.
func send_off() -> void:
	yielded = false
	for member in kneeling():
		member.effects.erase("kneeling")
		member.brain.mood = EnemyBrain.Mood.IDLE
		member.brain.flee()


func begin_parley(hero: Fighter) -> void:
	Doings.wake(self)  # a word, and they're on their feet
	state = State.PARLEY
	speaker = hero


# --- A duel of honour ---

## The leader against one hero, while everybody else on both sides stands still.
func begin_duel(hero: Fighter) -> void:
	var king := leader()
	champion = hero
	state = State.DUEL
	king.rival = hero
	for member in active_members():
		if member != king:
			member.brain.pacify()
	king.brain.engage(hero)
	Events.say("%s against %s, alone. Nobody else may strike." % [hero.display_name, king.display_name], Color("d8b65a"))


func _end_duel() -> void:
	for member in members:
		member.rival = null
		if member.is_up() and member.pacified:
			member.pacified = false
			member.brain.mood = EnemyBrain.Mood.IDLE
	champion = null
	state = State.WARY


## He yields at half health. If the champion falls or runs, there's no more honour in it.
func _watch_duel() -> void:
	var king := leader()
	if king == null:
		return
	if king.hp <= king.max_hp * 0.5:
		var winner := champion
		king.rival = null
		champion = null
		state = State.PACIFIED
		king.brain.pacify()
		king.add_effect("kneeling", INF)
		Events.say("%s kneels to %s" % [king.display_name, winner.display_name], Color("9fc08a"))
		Events.pack_resolved.emit(self, "bout_won" if bout else "yielded")
	elif not champion.is_up() or champion.flat_distance(king) > DUEL_GROUND:
		if bout:
			var loser := champion
			king.rival = null
			champion = null
			state = State.PACIFIED
			king.brain.pacify()
			Events.say("%s is beaten. The crowd roars for %s" % [loser.display_name, king.display_name], Color("c2452d"))
			Events.pack_resolved.emit(self, "bout_lost")
			return
		turn_hostile(null)


## A Ranger's treat worked: the beasts settle and let you by.
func soothe() -> void:
	soothed = true
	state = State.PACIFIED
	for member in active_members():
		member.brain.pacify()
	Events.pack_resolved.emit(self, "soothed")


## how: "passage", "duel", "fled", "walked_away", "hostile"
func end_parley(how: String) -> void:
	parley_spent = true
	match how:
		"passage":
			state = State.PACIFIED
			for member in active_members():
				member.brain.pacify()
			Events.pack_resolved.emit(self, how)
		"duel":
			begin_duel(speaker)
		"fled":
			for member in active_members():
				member.brain.flee()
		"walked_away":
			state = State.WARY
			_standoff = 12.0
			for member in active_members():
				member.brain.become_wary(speaker)
		_:
			turn_hostile(speaker)
	speaker = null


func member_resolved(_member: Fighter) -> void:
	if active_members().is_empty() and state != State.GONE and state != State.PACIFIED:
		state = State.GONE
		Events.pack_resolved.emit(self, "gone")
