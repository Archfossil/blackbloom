class_name Squad
extends RefCounted
## Orders for the AI heroes, all together or one at a time. Giving the same order again takes it to its second, firmer phase.
## This decides what the party is told; AllyBrain decides how one hero carries it out.

enum Order { FOLLOW, HOLD, FORWARD, REGROUP, RETREAT }

## D-Pad up, right, down, left.
const MENU: Array[Order] = [Order.FORWARD, Order.REGROUP, Order.RETREAT, Order.HOLD]
## For each phase: [menu label, status beside the hero's name, what is said of whoever got it].
const TEXT := {
	Order.FOLLOW: [["Follow", "", ""], ["Follow", "", ""]],
	Order.HOLD: [["Hold", "holding", "%s holds, ready to come running"], ["Hold fast", "holding fast", "%s holds, whatever happens"]],
	Order.FORWARD: [["Move forward", "scouting", "%s creeps ahead"], ["Push on", "pushing on", "%s pushes on, weapons out"]],
	Order.REGROUP: [["Regroup", "coming back", "%s walks back to you"], ["To me!", "running back", "%s runs to you"]],
	Order.RETREAT: [["Retreat!", "falling back", "%s falls back to the entrance"], ["Run for it", "fleeing", "%s runs for it!"]],
}
const EVERYONE := "The party"
const TALK_PACE := 1.6            ## seconds between an AI speaker's lines

var level: NodeLevel
## The one hero your orders go to, or null for everyone. Stays until you pick again.
var selected: Fighter
## What everyone is doing, when they are all doing the same. FOLLOW if they aren't.
var order: Order:
	get:
		var all := members()
		if all.is_empty() or all.any(func(h: Fighter) -> bool: return h.brain.order != all[0].brain.order):
			return Order.FOLLOW
		return all[0].brain.order
var firm: bool:
	get: return not members().is_empty() and members().all(func(h: Fighter) -> bool: return h.brain.firm)

var _in_fight := false            ## a soft hold ends when a fight starts, not because one is already on
var _marks := {}                  ## firm -> the pack those going ahead are heading for
var _talk: ParleySession
var _talk_wait := 0.0


func _init(p_level: NodeLevel) -> void:
	level = p_level


## Every AI hero still on their feet.
func members() -> Array[Fighter]:
	return level.heroes.filter(func(h: Fighter) -> bool:
		return h.is_up() and level.driver(h) == null)


# --- Who the orders are for ---

## The picker, in D-Pad order: up, right, down, left. Party order runs left, up, right.
## Down is always null: everyone. So is a place nobody fills.
func slots() -> Array[Fighter]:
	var others := level.heroes.filter(func(h: Fighter) -> bool: return level.driver(h) == null)
	var out: Array[Fighter] = [null, null, null, null]
	var places: Array[int] = [3, 0, 1]
	for i in mini(others.size(), places.size()):
		out[places[i]] = others[i]
	return out


## True if that settled who you're talking to.
func pick(slot: int) -> bool:
	var hero := slots()[slot]
	if slot != 2 and hero == null:
		return false
	if hero and not hero in members():
		Events.say("%s can't answer you" % hero.display_name)
		return false
	selected = hero
	Sfx.play("tick")
	return true


## Checked as you start giving orders, never halfway through: an order meant for one hero
## must not land on everyone because that hero just fell.
func refresh_selected() -> void:
	if selected and not selected in members():
		selected = null
		Events.say("Your orders go to everyone again")


func recipients(who: Fighter) -> Array[Fighter]:
	return members().filter(func(h: Fighter) -> bool: return who == null or h == who)


# --- Giving them ---

## Would this order be its second phase, for whoever would get it?
func is_repeat(next: Order) -> bool:
	var who := recipients(selected)
	if next == Order.REGROUP:
		# Those already back with you don't count against it.
		return who.any(func(h: Fighter) -> bool: return h.brain.order == next) \
			and who.all(func(h: Fighter) -> bool: return h.brain.order in [next, Order.FOLLOW])
	return not who.is_empty() and who.all(func(h: Fighter) -> bool: return h.brain.order == next and h.brain.by_hand)


func give(next: Order) -> void:
	var who := recipients(selected)
	if who.is_empty():
		Events.say("%s can't answer you" % selected.display_name if selected else "Nobody is left to hear you")
		return
	var again := is_repeat(next)
	if next == Order.RETREAT and again:
		if who.any(func(h: Fighter) -> bool: return not h.brain.firm):
			level.rout_requested.emit(selected)
		return
	command(next, again, selected, true)
	Sfx.play("tick")
	Events.say(TEXT[next][int(again)][2] % (selected.display_name if selected else EVERYONE))


## The second phase of Retreat, once the player has confirmed it. Null means every man for himself.
func rout(who: Fighter = null) -> void:
	command(Order.RETREAT, true, who, true)
	Events.say("Every man for himself!" if who == null else TEXT[Order.RETREAT][1][2] % who.display_name, Color("c2452d"))


## by_hand: false when the game does it, so the hold you arrive with isn't your first.
func command(next: Order, p_firm := false, who: Fighter = null, by_hand := false) -> void:
	for hero in recipients(who):
		hero.brain.obey(next, p_firm, by_hand)
	if who == null:
		for follower in _followers():
			follower.brain.obey(next if next != Order.FORWARD else Order.FOLLOW, p_firm, by_hand)  # they never go first
	_marks.clear()


## Followers who fight (Followers) hear orders given to everyone. They never lead, so they never go ahead.
func _followers() -> Array[Fighter]:
	return level.followers.filter(func(f: Fighter) -> bool: return f.is_up())


## The alarm, or the end of the fight, frees anyone who was only waiting.
func stand_easy() -> void:
	for hero in members() + _followers():
		if hero.brain.order == Order.HOLD and not hero.brain.firm:
			hero.brain.obey(Order.FOLLOW)


## The hero you just stopped driving does what the others are doing, if they agree on anything.
func enlist(hero: Fighter) -> void:
	var others := level.heroes.filter(func(h: Fighter) -> bool: return h != hero and h.is_up())
	var example: AllyBrain = others[0].brain if not others.is_empty() else null
	if example and example.order != Order.REGROUP and others.all(func(h: Fighter) -> bool:
			return h.brain.order == example.order and h.brain.firm == example.firm):
		hero.brain.obey(example.order, example.firm, example.by_hand)
	else:
		hero.brain.obey(Order.FOLLOW)


func tick(delta: float) -> void:
	if Tension.fighting and not _in_fight:
		stand_easy()
	_in_fight = Tension.fighting
	_tick_talk(delta)


# --- Going ahead ---

func _going_ahead(p_firm: bool) -> Array[Fighter]:
	return members().filter(func(h: Fighter) -> bool: return h.brain.order == Order.FORWARD and h.brain.firm == p_firm)


## Of those sent ahead, who leads: the best talker when creeping, the hardest to kill when pushing on.
func front(p_firm: bool) -> Fighter:
	var best: Fighter = null
	var best_score := -INF
	for hero in _going_ahead(p_firm):
		var score: float = hero.max_hp / (1.0 - float(hero.data.get("armor", 0.0))) if p_firm \
			else float(hero.data.charisma) + float(hero.data.wits) - 2.0 * float(hero.data.noise)
		if score > best_score:
			best_score = score
			best = hero
	return best


## The nearest pack not yet dealt with, kept until it is. Null when the way is clear.
func mark(from: Fighter) -> Pack:
	var best: Pack = _marks.get(from.brain.firm)
	if best and _unresolved(best):
		return best
	best = null
	for pack in level.packs:
		if _unresolved(pack) and (best == null or from.flat_distance(pack.leader()) < from.flat_distance(best.leader())):
			best = pack
	_marks[from.brain.firm] = best
	return best


func _unresolved(pack: Pack) -> bool:
	return pack.state != Pack.State.PACIFIED and pack.state != Pack.State.GONE and pack.leader() != null


# --- An AI hero doing the talking ---

func is_talking(hero: Fighter) -> bool:
	return _talk != null and _talk.hero == hero


func begin_talk(pack: Pack, hero: Fighter) -> void:
	if _talk:
		return
	pack.begin_parley(hero)
	_talk = ParleySession.new(pack, hero, level._rng)
	_talk.ended.connect(_on_talk_ended.bind(pack, hero))
	_talk_wait = TALK_PACE
	Events.say("%s speaks to the %s" % [hero.display_name, Enemies.PEOPLE[pack.race]], Color("c9a24b"))


## They won't listen, so the choice goes back to you.
func give_up_on(pack: Pack) -> void:
	var scouts := _going_ahead(false)
	var who := scouts[0].display_name if scouts.size() == 1 else EVERYONE
	Events.say("The %s ahead won't talk. %s comes back to you." % [Enemies.PEOPLE[pack.race], who], Color("c9a24b"))
	for hero in scouts:
		hero.brain.obey(Order.REGROUP)


func _tick_talk(delta: float) -> void:
	if _talk == null:
		return
	if _talk.pack.state != Pack.State.PARLEY:
		_talk = null  # somebody drew blood mid-sentence
		return
	if not _talk.hero.is_up():
		_talk.abort()
		return
	if level.driver(_talk.hero) != null or _talk.hero.brain.order != Order.FORWARD:
		_talk.walk_away()
		return
	_talk_wait -= delta
	if _talk_wait <= 0.0:
		_talk_wait = TALK_PACE
		_talk.choose(_talk.sensible_choice(level._rng))


func _on_talk_ended(how: String, pack: Pack, hero: Fighter) -> void:
	_talk = null
	match how:
		"passage":
			Events.say("%s has talked you past them" % hero.display_name, Color("9fc08a"))
		"duel":
			Events.say("%s has been accepted as champion" % hero.display_name, Color("d8b65a"))
		"hostile":
			Events.say("%s's words go badly" % hero.display_name, Color("c2452d"))
		"walked_away":
			if hero.brain.order == Order.FORWARD and level.driver(hero) == null:
				give_up_on(pack)
