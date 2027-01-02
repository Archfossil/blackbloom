class_name Doings
## What a resident pack is in the middle of when you find it. It sets how sharply they're watching, how
## a talk opens, and what they want. Chosen with its own RNG, so the place around them never changes.

## notice: how fast they make you out, against standing watch. lean: what it does to how a talk starts.
## mood: what their first line comes from. heard: what carries into the next room. seen: what it is.
const DATA := {
	"watch": {"notice": 1.0, "lean": 0.0, "mood": "", "heard": "", "seen": "on watch"},
	"sleep": {"notice": 1.0, "lean": -10.0, "mood": "nervous", "heard": "slow, heavy breathing", "seen": "asleep"},
	"eat": {"notice": 0.6, "lean": 8.0, "mood": "", "heard": "something being gnawed to the bone", "seen": "eating"},
	"argue": {"notice": 0.55, "lean": -5.0, "mood": "greedy", "heard": "raised voices, and something thrown down", "seen": "squabbling over a find"},
	"dig": {"notice": 0.65, "lean": 0.0, "mood": "nervous", "heard": "iron scraping on stone", "seen": "digging"},
}
## What each people gets up to. Anyone not here stands watch.
const BY_RACE := {
	"goblin": ["watch", "sleep", "eat", "argue", "dig"],
	"bandit": ["watch", "sleep", "eat", "argue"],
	"rat": ["watch", "sleep", "eat"],
	"wolf": ["watch", "sleep", "eat"],
}
const KEEN := 0.5                 ## in a place that favours sneaking, this share of packs stand watch whatever else
const LOOKOUT_FROM := 3           ## a sleeping pack this big leaves one awake
const WAKES := 0.5                ## noise wakes a sleeper within this share of how far it carries

## What they'd take to let you by, for those who can be asked.
const WANTS := {
	"toll": "They want paying.",
	"food": "They're hungry. Meat, or anything to eat.",
	"healing": "One of theirs is hurt, and getting worse.",
	"ground": "They want you gone, and nothing of theirs touched.",
	"revenge": "They want the %s here dead.",
}
const FOOD: Array[String] = ["Raw Meat", "Grain Cake"]
const KEPT_WORD := 10.0           ## standing for a want met, or a promise kept
const BROKEN_WORD := -12.0


static func of(pack: Pack) -> Dictionary:
	return DATA[pack.doing]


## Settles a pack into what it's doing, gathered about one spot. Call once it's placed in its room.
static func settle(level: NodeLevel, pack: Pack, rng: RandomNumberGenerator, leader_here: bool) -> void:
	pack.want = pick_want(level, pack, rng)
	var choices: Array = BY_RACE.get(pack.race, [])
	if leader_here or choices.is_empty() or pack.members.is_empty() or level.leans_to_stealth() and rng.randf() < KEEN:
		return
	begin(level, pack, choices[rng.randi_range(0, choices.size() - 1)])


static func begin(level: NodeLevel, pack: Pack, what: String) -> void:
	pack.doing = what
	if what == "watch":
		return
	var centre := pack.members[0].global_position
	var count := pack.members.size()
	for i in count:
		var foe := pack.members[i]
		if what == "sleep" and count >= LOOKOUT_FROM and i == count - 1:
			continue  # the lookout keeps to its beat
		foe.brain.patrol.clear()
		if count > 1:
			var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / count) * (0.9 + 0.1 * count)
			var spot := level.ground_at(centre + out)
			if absf(spot.y - centre.y) < 0.5 and spot.distance_to(centre) < 3.0:
				foe.global_position = spot + Vector3.UP * 0.05
		var inward := centre - foe.global_position
		inward.y = 0.0
		if inward.length() > 0.3:
			foe.look_at(foe.global_position + inward, Vector3.UP)
			foe.brain.post_facing = inward.normalized()
		if what == "sleep":
			foe.effects["sleep"] = INF
			foe.set_meta("dozing", true)


## Somebody raised the alarm, or kicked them.
static func wake(pack: Pack) -> void:
	for member in pack.members:
		if is_instance_valid(member) and member.has_meta("dozing"):
			member.remove_meta("dozing")
			member.effects.erase("sleep")


static func pick_want(level: NodeLevel, pack: Pack, rng: RandomNumberGenerator) -> String:
	if not pack.race in Nerve.TALKERS:
		return ""
	var pool: Array[String] = ["toll", "food", "healing", "ground"]
	if enemy_of(level, pack) != null:
		pool.append("revenge")
	return pool[rng.randi_range(0, pool.size() - 1)]


## Another people under the same roof, still standing.
static func enemy_of(level: NodeLevel, pack: Pack) -> Pack:
	if level == null:
		return null
	for other in level.packs:
		if other != pack and other.race != pack.race and not other.active_members().is_empty() and other.race != "nemesis":
			return other
	return null


static func want_text(pack: Pack) -> String:
	if pack.want == "revenge":
		var foe := enemy_of(pack.level, pack)
		return WANTS.revenge % (Enemies.PEOPLE[foe.race] if foe else "others")
	return WANTS.get(pack.want, "")


## Whose pack, and which piece, would feed them. [] if nobody carries food.
static func food_in_hand() -> Array:
	for member: Dictionary in Run.party:
		if not member.alive or member.get("case") == null:
			continue
		for item: Dictionary in member.case.items():
			if item.get("name", "") in FOOD:
				return [member.case, item]
	return []


## They were squabbling over something. It's left on the floor once they've other things to think about.
static func drop_spoils(pack: Pack, rng: RandomNumberGenerator) -> void:
	if pack.doing != "argue" or pack.spoils_dropped or pack.members.is_empty() or not is_instance_valid(pack.members[0]):
		return
	pack.spoils_dropped = true
	pack.level.drop_pile([Items.treasure(Treasure.roll(rng, Tension.value, "", Run.loot_step()))], pack.members[0].global_position)
	Events.say("They leave what they were squabbling over where it lies.", Color("d8b65a"))
