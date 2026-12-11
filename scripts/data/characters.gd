class_name Characters
## Player heroes. Attributes run 1-5. Wits = language learning, Charisma = parley.
## abilities: D-Pad [up, right, down, left], then the same four with LB held.

const DATA := {
	"warrior": {
		"name": "Warrior", "hp": 130.0, "stamina": 110.0, "speed": 1.0, "weapon": "sword_shield",
		"might": 4, "finesse": 2, "wits": 1, "charisma": 2,
		"noise": 1.35, "spot_traps": 2.5, "armor": 0.12,
		"specials": ["shield_bash", "reaping_arc"],
		"abilities": ["war_cry", "second_wind", "brace", "hand_axe", "rescue", "earthshaker", "intimidate", "smash_trap"],
		"look": {"body": Color("5b6470"), "trim": Color("8f2f2a"), "skin": Color("b98d6f"), "scale": 1.05, "bulk": 1.15, "helm": true, "eyes": Color(0, 0, 0)},
		"blurb": "Holds the line. Loud, hard to kill, frightening up close.",
	},
	"scout": {
		"name": "Scout", "hp": 90.0, "stamina": 120.0, "speed": 1.13, "weapon": "twin_daggers",
		"might": 2, "finesse": 4, "wits": 4, "charisma": 3,
		"noise": 0.55, "spot_traps": 8.0, "armor": 0.0,
		"specials": ["viper_lunge", "cutthroat"],
		"abilities": ["mark", "disarm", "vanish", "pebble", "sleep_dart", "snare", "smoke", "throwing_knife"],
		"look": {"body": Color("37423a"), "trim": Color("6b5a3a"), "skin": Color("a87c5d"), "scale": 0.97, "bulk": 0.9, "helm": false, "eyes": Color(0, 0, 0)},
		"blurb": "Cases the node, disarms the traps, talks to the locals.",
	},
}
