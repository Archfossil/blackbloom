class_name Crew
extends RefCounted
## The support crew: Soldiers (a number) and Followers (named, with posts and Loyalty).
## The heroes are the vanguard. Wherever the party rests in a dungeon, the crew moves up and makes it a
## Checkpoint: the Soldiers hold it against patrols, and the Officers do their posts' work there.
## Moving on to a new Checkpoint leaves 1 Soldier at the last one, so the supply line stays open.
## See docs/DESIGN.md (Support crew) and docs/SMGS.md (the rulings).

var soldiers := 0
## {name, template, archetype (index into Followers.ARCHETYPES), level, loyalty, post ("" for none)}.
## A Scion also has scion_of (their hero's id). A retired hero is kept here too, with retired, hero (their id)
## and job: no wages, no room taken, and only the Estate's posts.
var followers: Array[Dictionary] = []
var recruited := 0
## This delve's Checkpoints, oldest first: {node, held, qualities}. The last is the one the party holds
## now, or last held; it has every Soldier the others don't. held: the Soldiers left at an earlier one.
var checkpoints: Array[Dictionary] = []
## A Checkpoint on the line was left with nobody: no porters, and no Packmaster's runs.
var cut := false
## Rests at Checkpoints this delve. Past the first, every Follower likes it less.
var rests := 0
## What the Seer and the Scholar read at the last Checkpoint, waiting for the next place:
## {seer: metres, scholar: metres}, either -1.
var foresight := {}
var rng := RandomNumberGenerator.new()
## Devoted Followers who have already thrown themselves in front of a blow this delve, by name.
var deeds: Array[String] = []
## Triggers already heard this scene: each moves Loyalty at most once a scene.
var _scene := {}


func start(run_seed: int, endless: bool) -> void:
	soldiers = Followers.ENDLESS_SOLDIERS if endless else 0
	followers.clear()
	recruited = 0
	rng.seed = hash([run_seed, "crew"])
	new_delve()


## A new dungeon, or home again: the line comes in, and everyone walks with the party.
func new_delve() -> void:
	checkpoints.clear()
	cut = false
	rests = 0
	foresight = {}
	deeds.clear()


func new_scene() -> void:
	_scene.clear()


## Anyone to make a Checkpoint with.
func any() -> bool:
	return soldiers > 0 or followers.any(func(f: Dictionary) -> bool: return not str(f.post).is_empty() and f.post != Followers.SIDE and not at_home(f))


## Everyone who rides with the wagon: not the Estate's Officers, who stay on the land, or the retired.
func people() -> int:
	return soldiers + followers.filter(func(f: Dictionary) -> bool: return not at_home(f) and not f.get("retired", false)).size()


## An Officer of the Estate (Steward, Sage, Cartographer, Spy) stays home.
static func at_home(f: Dictionary) -> bool:
	return String(f.post) in Estate.OFFICERS


## Soldiers left behind on the line.
func on_the_line() -> int:
	var total := 0
	for i in checkpoints.size() - 1:
		total += int(checkpoints[i].held)
	return total


## Soldiers with the party, or at the Checkpoint it holds.
func at_hand() -> int:
	return maxi(soldiers - on_the_line(), 0)


func here() -> Dictionary:
	return checkpoints[-1] if not checkpoints.is_empty() else {}


# --- Officers ---

func officer(post: String) -> Dictionary:
	for f in followers:
		if f.post == post:
			return f
	return {}


## The level a Follower works their post at: +1 if their template suits it, +1 Devoted, -1 Restless.
## -1 at Breaking: they won't do it.
static func works_at(f: Dictionary) -> int:
	var mood := Followers.state(int(f.loyalty))
	if mood == "Breaking":
		return -1
	var at := int(f.level)
	if f.post in Followers.TEMPLATES[f.template].suits:
		at += 1
	if mood == "Devoted":
		at += 1
	elif mood == "Restless":
		at -= 1
	return maxi(at, 0)


## The post's level, or -1 if nobody does it.
func post_level(post: String) -> int:
	var f := officer(post)
	if f.is_empty():
		return -1
	return works_at(f) + (Estate.ATLAS if post in Estate.ATLAS_POSTS and Estate.has(Run.estate, "atlas_guild") else 0)


## How far out the Seer reads, or the Scholar spots runes. -1: nobody does.
func reach(post: String) -> float:
	var at := post_level(post)
	return -1.0 if at < 0 else Followers.SIGHT_STEP * (1 + at / 2)


func packmaster_slots() -> int:
	return 0 if cut or checkpoints.is_empty() else maxi(post_level("Packmaster"), 0) * 2


# --- Checkpoints ---

## The crew moves up to where the party rests. node: the place, as a chart id. Hands back the
## Checkpoint, or {} with nobody to hold one. An Engineer fortifies a new one.
func hold(node: int, qualities: Array[String]) -> Dictionary:
	if not any():
		return {}
	if not checkpoints.is_empty() and int(here().node) == node:
		return here()
	if not checkpoints.is_empty():
		here().held = 1 if at_hand() > 0 else 0
		if here().held == 0:
			cut = true
	var made := {"node": node, "held": 0, "qualities": qualities.duplicate(), "fortified": []}
	checkpoints.append(made)
	var works := post_level("Engineer")
	for i in (0 if works < 0 else (2 if works >= 3 else 1)):
		_fortify(made)
	return made


func _fortify(at: Dictionary) -> void:
	var q: Array = at.qualities
	var done := ""
	if "Exposed" in q:
		q.erase("Exposed")
		done = "no longer Exposed"
	elif not "Chokepoint" in q:
		q.append("Chokepoint")
		done = "Chokepoint"
	elif not "Vantage" in q:
		q.append("Vantage")
		done = "Vantage"
	if done:
		at.fortified.append(done)


func reinforcement(at := here()) -> int:
	if at.is_empty():
		return 0
	var total := at_hand() + maxi(post_level("Captain"), 0)
	for q: String in at.qualities:
		total += int(Followers.QUALITY.get(q, 0))
		if q == "Enchanted":
			total += maxi(post_level("Scholar"), 0)
	return total


## Which row of a patrol roster comes, capped by the Tension tier as patrols in a place are.
func draw(roster: Array, tier: int) -> int:
	return rng.randi_range(0, mini(tier + 1, roster.size() - 1))


## A patrol reaches the Checkpoint. Hands back {outcome: "quiet", "driven", "held" or "broke", danger,
## reinforcement, lost, lines}. Losses come from the Soldiers here.
func meet(danger: float) -> Dictionary:
	var hold_with := reinforcement()
	var out := {"outcome": "quiet", "danger": danger, "reinforcement": hold_with, "lost": 0, "lines": [] as Array[String]}
	var lines: Array[String] = out.lines
	if danger <= 0.0:
		lines.append("Nothing comes near the Checkpoint while you rest.")
		return out
	var show := "Danger %s against Reinforcement %d" % [_num(danger), hold_with]
	if danger < hold_with:
		out.outcome = "driven"
		lines.append("A patrol finds the Checkpoint, and the Soldiers drive it off (%s). The noise carries." % show)
		Tension.add(1.0, "Fighting at the Checkpoint")
	elif is_equal_approx(danger, float(hold_with)):
		out.outcome = "held"
		out.lost = _lose(1)
		lines.append("A patrol hits the Checkpoint hard (%s). It's driven off%s." % [show, ", but a Soldier falls" if out.lost else ""])
	else:
		out.outcome = "broke"
		out.lost = _lose(rng.randi_range(1, 4))
		lines.append("A patrol breaks through the Checkpoint (%s)%s. It's on you." % [show,
			", and %d Soldier%s die holding it" % [out.lost, "" if out.lost == 1 else "s"] if out.lost else ""])
	return out


func _lose(count: int) -> int:
	var lost := mini(count, at_hand())
	soldiers -= lost
	return lost


static func _num(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else "%.2f" % value


## After a rest at a Checkpoint: Loyalty for the rest, the Chirurgeon's mending, and what the Seer
## and Scholar read. Lines to tell.
func rested() -> Array[String]:
	var lines: Array[String] = []
	rests += 1
	if rests == 1:
		moved("first_rest")
	elif not followers.is_empty():
		moved("extra_rest")
		lines.append("Another rest down here. The Followers like it less each time.")
	var mends := post_level("Chirurgeon")
	if mends >= 0:
		var count := 2 if mends >= 3 else 1
		var mended := 0
		for member in Run.party:
			var sheet: Dictionary = member.data.get("sheet", {})
			if member.alive and int(sheet.get("injuries", 0)) > 0:
				sheet.injuries = maxi(int(sheet.injuries) - count, 0)
				member.exhaustion = Run.lasting(member.data)
				mended += 1
		if mended:
			lines.append("%s stitches up old wounds: Injuries mend." % officer("Chirurgeon").name)
	foresight = {"seer": reach("Seer"), "scholar": reach("Scholar")}
	if foresight.seer >= 0.0:
		lines.append("%s reads the way ahead: traps nearby will be marked." % officer("Seer").name)
	if foresight.scholar >= 0.0:
		lines.append("%s looks for old runes: hidden doors nearby will be found." % officer("Scholar").name)
	return lines


## Lines about the crew, for the chart.
func summary() -> Array[String]:
	var lines: Array[String] = []
	if soldiers == 0 and followers.is_empty():
		return lines
	var line := "Soldiers %d" % soldiers
	if on_the_line() > 0:
		line += " (%d holding the line)" % on_the_line()
	if not checkpoints.is_empty():
		line += "   Supply line %s" % ("CUT" if cut else "open")
	lines.append(line)
	if not checkpoints.is_empty() and int(here().node) == Run.current_id:
		var q: Array = here().qualities
		lines.append("Checkpoint here: Reinforcement %d%s" % [reinforcement(), (" (%s)" % ", ".join(q)) if not q.is_empty() else ""])
	var posted := followers.filter(func(f: Dictionary) -> bool: return not str(f.post).is_empty() and f.post != Followers.SIDE)
	if not posted.is_empty():
		lines.append("   ".join(posted.map(func(f: Dictionary) -> String:
			return "%s %s %d%s" % [f.post, f.name, maxi(works_at(f), 0), " (won't work)" if works_at(f) < 0 else ""])))
	if not at_side().is_empty():
		lines.append("At your side: %s" % ", ".join(at_side().map(func(f: Dictionary) -> String: return f.name)))
	return lines


# --- Followers who fight ---

## Who walks with the party into a place: at its side, and not Breaking (they refuse to come at all).
func at_side() -> Array[Dictionary]:
	return followers.filter(func(f: Dictionary) -> bool: return f.post == Followers.SIDE)


func coming() -> Array[Dictionary]:
	return at_side().filter(func(f: Dictionary) -> bool: return Followers.state(int(f.loyalty)) != "Breaking")


## Officers at the Checkpoint who'll stand and fight a patrol that broke through.
func on_post() -> Array[Dictionary]:
	return followers.filter(func(f: Dictionary) -> bool:
		return not str(f.post).is_empty() and f.post != Followers.SIDE and Followers.state(int(f.loyalty)) != "Breaking")


## Room for another at the party's side, not counting this one.
func side_room(f: Dictionary = {}) -> bool:
	return at_side().filter(func(g: Dictionary) -> bool: return g != f).size() < Followers.SIDE_MOST


func deed_left(f: Dictionary) -> bool:
	return not str(f.name) in deeds


## You stabilized them as they bled: +2.
func saved(f: Dictionary) -> void:
	_shift(f, int(Followers.EVENTS.saved))


## Gone in a fight: off the books, and every other Follower likes it less.
func died(f: Dictionary) -> void:
	followers.erase(f)
	for other in followers:
		_shift(other, int(Followers.EVENTS.follower_died))


## The party left while they lay there: they crawl out after it, and don't forget it.
func left_behind(f: Dictionary) -> void:
	_shift(f, int(Followers.EVENTS.left_behind))


func _shift(f: Dictionary, by: int) -> void:
	f.loyalty = clampi(int(f.loyalty) + by, 0, Followers.MOST_LOYALTY)


# --- Loyalty ---

## Something happened that Followers care about: see Followers.EVENTS and each Archetype's triggers.
## Each trigger moves a Follower at most once a scene. Hands back who changed, for telling.
func moved(trigger: String) -> Array[Dictionary]:
	var changed: Array[Dictionary] = []
	if _scene.has(trigger) or followers.is_empty():
		return changed
	_scene[trigger] = true
	for f in hired():
		var by := int(Followers.EVENTS.get(trigger, 0))
		var kind: Dictionary = Followers.ARCHETYPES[f.archetype]
		if trigger in kind.rises:
			by += 1
		elif trigger in kind.falls:
			by -= 1
		if by != 0:
			f.loyalty = clampi(int(f.loyalty) + by, 0, Followers.MOST_LOYALTY)
			changed.append(f)
	return changed


# --- Town ---

func capacity() -> int:
	var room := 0
	for member in Run.party:
		if member.alive and not member.lost:
			var saved: Dictionary = member.data.get("sheet", {})
			room += CharacterSheet.from_dict(saved).follower_capacity() if not saved.is_empty() else 3
	return room


## Follower levels, +1 for each Follower: what they take of the party's capacity. Not the retired.
func used() -> int:
	var total := 0
	for f in followers:
		if not f.get("retired", false):
			total += int(f.level) + 1
	return total


func highest_hero() -> int:
	var best := 1
	for member in Run.party:
		if member.alive and not member.lost:
			best = maxi(best, int(member.data.get("level", 1)))
	return best


## Followers who work for wages: everyone but the retired, who are family.
func hired() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(followers.filter(func(f: Dictionary) -> bool: return not f.get("retired", false)))
	return out


## A hero's Scion, by the hero's id: {} if they have none.
func scion_of(hero_id: String) -> Dictionary:
	for f in followers:
		if hero_id and str(f.get("scion_of", "")) == hero_id:
			return f
	return {}


func recruit(template: String) -> Dictionary:
	var f := {"name": _new_name(), "template": template, "archetype": rng.randi_range(0, Followers.ARCHETYPES.size() - 1),
		"level": 0, "loyalty": Followers.START_LOYALTY, "post": ""}
	recruited += 1
	followers.append(f)
	return f


func _new_name() -> String:
	var taken := followers.map(func(f: Dictionary) -> String: return f.name)
	var free := Followers.NAMES.filter(func(n: String) -> bool: return not n in taken)
	return free[rng.randi_range(0, free.size() - 1)] if not free.is_empty() else "Follower %d" % (recruited + 1)


func assign(f: Dictionary, post: String) -> void:
	if post == Followers.SIDE:
		if side_room(f):
			f.post = post
		return
	var holder := officer(post)
	if not holder.is_empty():
		holder.post = ""
	f.post = post


func wages() -> int:
	var total := 0
	for f in hired():
		total += Followers.wage(int(f.level))
	return total


## The end of a Term: wages, paid from the purse while it lasts. Lines to tell.
func pay_wages() -> Array[String]:
	var lines: Array[String] = []
	if hired().is_empty():
		return lines
	var paid := 0
	var short: Array[String] = []
	for f in hired():
		var owed := Followers.wage(int(f.level))
		if Run.coins >= owed:
			Run.coins -= owed
			paid += owed
		else:
			short.append(f.name)
			f.loyalty = clampi(int(f.loyalty) + int(Followers.EVENTS.missed_wages)
				- (1 if "missed_wages" in Followers.ARCHETYPES[f.archetype].falls else 0), 0, Followers.MOST_LOYALTY)
	for f in hired():
		if not f.name in short and "paid" in Followers.ARCHETYPES[f.archetype].rises:
			f.loyalty = mini(int(f.loyalty) + 1, Followers.MOST_LOYALTY)
	if paid:
		lines.append("Wages for the Followers: %d coin." % paid)
	if not short.is_empty():
		lines.append("You can't pay %s. Loyalty falls." % ", ".join(short))
	return lines


func give_bonus(f: Dictionary) -> bool:
	var owed := Followers.wage(int(f.level))
	if Run.coins < owed:
		return false
	Run.coins -= owed
	f.loyalty = mini(int(f.loyalty) + Followers.BONUS_LOYALTY + (1 if "bonus" in Followers.ARCHETYPES[f.archetype].rises else 0), Followers.MOST_LOYALTY)
	return true


## Into town: anyone at Loyalty 0 leaves, and a Ruthless Scoundrel takes a share of the purse.
func arrive_in_town() -> Array[String]:
	var lines: Array[String] = []
	for f in followers.duplicate():
		if int(f.loyalty) > 0:
			continue
		followers.erase(f)
		if Followers.ARCHETYPES[f.archetype].get("breaks", "") == "rob" and Run.coins > 0:
			var took := Run.coins / 4
			Run.coins -= took
			lines.append("%s is gone, and so are %d coin from the wagon." % [f.name, took])
		else:
			lines.append("%s has had enough, and leaves your service." % f.name)
	return lines


func to_dict() -> Dictionary:
	return {"soldiers": soldiers, "followers": followers, "checkpoints": checkpoints, "cut": cut}


func from_dict(d: Dictionary) -> void:
	soldiers = int(d.get("soldiers", 0))
	followers.assign(d.get("followers", []))
	checkpoints.assign(d.get("checkpoints", []))
	cut = bool(d.get("cut", false))
