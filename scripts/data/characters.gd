class_name Characters
## Bodies for heroes to wear: weapon, abilities and baseline numbers. A created character
## replaces the baselines with their own (see HeroKits); tests and AI runs use them as they are.
## Attributes run 1-5. Wits = language learning, Charisma = parley.
## disarm = seconds to disarm a [tripwire, spike plate, ward] by hand. Always safe, always silent.
## abilities: D-Pad [up, right, down, left], then the same four with LB held.

const DATA := {
	"warrior": {
		"name": "Warrior", "hp": 130.0, "stamina": 110.0, "speed": 1.0, "weapon": "sword_shield",
		"might": 4, "finesse": 2, "wits": 1, "charisma": 2,
		"noise": 1.35, "spot_traps": 2.5, "disarm": [3.2, 3.2, 3.6], "armor": 0.12,
		"specials": ["shield_bash", "reaping_arc"],
		"abilities": ["war_cry", "second_wind", "brace", "hand_axe", "rescue", "earthshaker", "intimidate", "smash_trap"],
		"look": {"body": Color("5b6470"), "trim": Color("8f2f2a"), "skin": Color("b98d6f"), "scale": 1.05, "bulk": 1.15, "helm": true, "eyes": Color(0, 0, 0), "calling": "Fighter"},
		"blurb": "Holds the line. Loud, hard to kill, frightening up close.",
	},
	"scout": {
		"name": "Scout", "hp": 90.0, "stamina": 120.0, "speed": 1.13, "weapon": "twin_daggers",
		"might": 2, "finesse": 4, "wits": 4, "charisma": 3,
		"noise": 0.55, "spot_traps": 8.0, "disarm": [0.9, 0.9, 1.1], "armor": 0.0,
		"specials": ["viper_lunge", "cutthroat"],
		"abilities": ["mark", "disarm", "vanish", "pebble", "sleep_dart", "snare", "smoke", "throwing_knife"],
		"look": {"body": Color("37423a"), "trim": Color("6b5a3a"), "skin": Color("a87c5d"), "scale": 0.97, "bulk": 0.9, "helm": false, "eyes": Color(0, 0, 0), "calling": "Rogue"},
		"blurb": "Cases the node, disarms the traps, talks to the locals.",
	},
	"mage": {
		"name": "Mage", "hp": 78.0, "stamina": 130.0, "speed": 0.98, "weapon": "battle_staff",
		"might": 1, "finesse": 2, "wits": 5, "charisma": 3,
		"noise": 0.8, "spot_traps": 4.0, "disarm": [3.0, 3.0, 1.0], "armor": 0.0,
		"specials": ["channel", "force_wave"],
		"abilities": ["dispel", "mend", "blink", "fireball", "tongues", "glyph", "hush", "frost_ring"],
		"look": {"body": Color("3a2f55"), "trim": Color("8a7436"), "skin": Color("c9a184"), "scale": 1.0, "bulk": 0.88, "helm": false, "hood": true, "robe": true, "eyes": Color(0, 0, 0), "calling": "Wizard"},
		"blurb": "Four kinds of magic, one per direction. Unmakes wards. Breaks easily.",
	},
	"ranger": {
		"name": "Ranger", "hp": 100.0, "stamina": 118.0, "speed": 1.08, "weapon": "war_bow",
		"might": 2, "finesse": 4, "wits": 3, "charisma": 2,
		"noise": 0.6, "spot_traps": 6.0, "disarm": [1.5, 1.5, 2.6], "armor": 0.03,
		"specials": ["draw_bow", "piercing_shot"],
		"abilities": ["read_tracks", "field_dressing", "camouflage", "volley", "whistler", "snare", "barbed_arrow", "pinning_shot"],
		"look": {"body": Color("3f4a2c"), "trim": Color("5a4128"), "skin": Color("9c7355"), "scale": 1.02, "bulk": 0.95, "helm": false, "hood": true, "quiver": true, "eyes": Color(0, 0, 0), "calling": "Ranger"},
		"blurb": "Finds them first, shoots them first. Head, legs, or quick from the hip.",
	},
	"cleric": {
		"name": "Cleric", "hp": 104.0, "stamina": 112.0, "speed": 0.97, "weapon": "mace_shield",
		"might": 3, "finesse": 1, "wits": 2, "charisma": 3,
		"noise": 1.2, "spot_traps": 3.0, "disarm": [3.0, 3.0, 1.6], "armor": 0.12,
		"specials": ["shield_bash", "force_wave"],
		"abilities": ["dispel", "mend", "brace", "war_cry", "tongues", "rescue", "hush", "second_wind"],
		"look": {"body": Color("7a6a4f"), "trim": Color("d2b45c"), "skin": Color("b98d6f"), "scale": 1.04, "bulk": 1.12, "helm": false, "hood": true, "eyes": Color(0, 0, 0), "calling": "Cleric"},
		"blurb": "Keeps everyone else standing. Unmakes wards, and can take a blow.",
	},
}
