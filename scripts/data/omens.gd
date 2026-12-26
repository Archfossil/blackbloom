class_name Omens
## How the dungeon spends the Omen you gave it at shrines. It spends when you first enter a
## node, up to LIMIT at a time, and keeps the rest for later.

const LIMIT := 3

const DATA := {
	"swarm": {"name": "Gathered Host", "cost": 1, "text": "More denizens than there should be."},
	"snares": {"name": "Laid Snares", "cost": 1, "text": "Far more traps."},
	"frenzy": {"name": "Bloodlust", "cost": 1, "text": "Denizens who see one of their own die hit harder for a while."},
	"champion": {"name": "Champion", "cost": 2, "text": "One pack has its leader with it."},
}

const SWARM_BUDGET := 3
const SNARE_CHANCE := 0.35
const FRENZY_TIME := 8.0
const FRENZY_DAMAGE := 1.3


## What it buys with this much Omen. Never the same thing twice in one node.
## limit: LIMIT, or after a Reckoning everything it holds.
static func buy(omen: int, rng: RandomNumberGenerator, limit := LIMIT) -> Array[String]:
	var out: Array[String] = []
	var left := mini(omen, limit)
	while true:
		var options := DATA.keys().filter(func(id: String) -> bool: return not id in out and DATA[id].cost <= left)
		if options.is_empty():
			return out
		var pick: String = options[rng.randi_range(0, options.size() - 1)]
		out.append(pick)
		left -= DATA[pick].cost
	return out


static func price(bought: Array[String]) -> int:
	var total := 0
	for id in bought:
		total += int(DATA[id].cost)
	return total
