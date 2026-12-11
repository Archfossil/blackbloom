class_name Enemies
## Denizens. block/parry = chance to answer a swing it sees coming. react = seconds to read it.
## cost = how much of a pack's threat budget one of these uses.

const DATA := {
	"goblin_cutter": {
		"name": "Goblin Cutter", "race": "goblin", "hp": 42.0, "stamina": 70.0, "speed": 1.08, "weapon": "rusty_cleaver",
		"block": 0.25, "parry": 0.0, "react": 0.3, "heavy": 0.25, "feint": 0.0, "rest": [1.1, 2.2], "cost": 1, "armor": 0.0, "noise": 0.7,
		"dirs": [1.0, 1.4, 0.4, 1.4], "courage": 0.35,
		"look": {"body": Color("4a4327"), "trim": Color("6d3f22"), "skin": Color("5f7a3a"), "scale": 0.78, "bulk": 0.85, "helm": false, "eyes": Color("e8c93c")},
	},
	"goblin_spear": {
		"name": "Goblin Gutter", "race": "goblin", "hp": 38.0, "stamina": 70.0, "speed": 1.0, "weapon": "gutting_spear",
		"block": 0.2, "parry": 0.0, "react": 0.32, "heavy": 0.3, "feint": 0.1, "rest": [1.3, 2.4], "cost": 1, "armor": 0.0, "noise": 0.7,
		"dirs": [0.5, 0.4, 3.0, 0.4], "courage": 0.4,
		"look": {"body": Color("3b3a30"), "trim": Color("7c6a3d"), "skin": Color("6f8443"), "scale": 0.8, "bulk": 0.8, "helm": true, "eyes": Color("e8c93c")},
	},
	"orc_raider": {
		"name": "Orc Raider", "race": "orc", "hp": 95.0, "stamina": 100.0, "speed": 0.95, "weapon": "orc_axe",
		"block": 0.45, "parry": 0.08, "react": 0.26, "heavy": 0.4, "feint": 0.12, "rest": [0.9, 1.9], "cost": 2, "armor": 0.08, "noise": 1.1,
		"dirs": [1.3, 1.0, 0.7, 1.0], "courage": 0.85,
		"look": {"body": Color("3d3230"), "trim": Color("5c5c60"), "skin": Color("53644f"), "scale": 1.12, "bulk": 1.3, "helm": false, "eyes": Color("e2552f")},
	},
	"orc_captain": {
		"name": "Orc Gatewarden", "race": "orc", "hp": 180.0, "stamina": 130.0, "speed": 0.92, "weapon": "war_maul",
		"block": 0.55, "parry": 0.18, "react": 0.22, "heavy": 0.5, "feint": 0.22, "rest": [0.7, 1.5], "cost": 4, "armor": 0.15, "noise": 1.3,
		"dirs": [1.4, 1.0, 1.0, 1.0], "courage": 1.0, "elite": true,
		"look": {"body": Color("2b2427"), "trim": Color("9b7a35"), "skin": Color("47584a"), "scale": 1.25, "bulk": 1.45, "helm": true, "eyes": Color("ff5a2a")},
	},
}

const BY_RACE := {"goblin": ["goblin_cutter", "goblin_spear"], "orc": ["orc_raider"]}


## Spend a threat budget on one race. Returns enemy ids, strongest first.
static func compose(race: String, budget: int, boss: bool, rng: RandomNumberGenerator) -> Array[String]:
	var out: Array[String] = []
	if boss:
		out.append("orc_captain")
		budget -= DATA["orc_captain"].cost
	var pool: Array = BY_RACE[race]
	while budget > 0:
		var id: String = pool[rng.randi_range(0, pool.size() - 1)]
		if DATA[id].cost > budget:
			# Orcs keep goblins around for the jobs they don't want.
			id = "goblin_cutter"
		out.append(id)
		budget -= DATA[id].cost
	return out
