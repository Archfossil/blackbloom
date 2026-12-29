class_name Weapons
## Weapon catalogue. An attack = weapon numbers x direction modifiers.

## low: "thrust" = long, narrow stab. "sweep" = wide ankle-breaker for weapons that can't stab.
## ranged: optional second mode, switched with a special. Each direction is a different shot.
##   In ranged mode you cannot block or parry. blockable = a matching guard stops the shot.
## one_handed: what's left of it with a torch in the other hand. lost = abilities that need both hands.
##   Anything with a ranged mode can't use it.
## type: the damage its swings do. thrust_type: the same for a Low thrust, if it differs.
## side_space: metres of clear air a side swing needs. Less than that and it clangs off the wall.
const DATA := {
	"sword_shield": {
		"type": "Slash", "thrust_type": "Pierce",
		"name": "Arming Sword & Shield", "reach": 2.3, "side_space": 1.0, "low": "thrust", "block_cost": 0.6,
		"one_handed": {"text": "no shield", "damage": 1.0, "block_cost": 1.5, "lost": ["shield_bash", "brace"]},
		"light": {"damage": 15.0, "windup": 0.40, "recover": 0.36, "stamina": 10.0},
		"heavy": {"damage": 33.0, "windup": 0.80, "recover": 0.58, "stamina": 22.0},
	},
	"mace_shield": {
		"type": "Crush",
		"name": "Mace & Shield", "reach": 2.2, "side_space": 1.0, "low": "sweep", "block_cost": 0.6,
		"one_handed": {"text": "no shield", "damage": 1.0, "block_cost": 1.5, "lost": ["shield_bash", "brace"]},
		"light": {"damage": 15.0, "windup": 0.40, "recover": 0.36, "stamina": 10.0},
		"heavy": {"damage": 33.0, "windup": 0.80, "recover": 0.58, "stamina": 22.0},
	},
	"twin_daggers": {
		"type": "Slash", "thrust_type": "Pierce",
		"name": "Twin Daggers", "reach": 1.9, "side_space": 0.6, "low": "thrust", "block_cost": 1.2,
		"one_handed": {"text": "one dagger", "damage": 0.8, "block_cost": 1.5, "lost": []},
		"light": {"damage": 11.0, "windup": 0.28, "recover": 0.28, "stamina": 8.0},
		"heavy": {"damage": 24.0, "windup": 0.62, "recover": 0.46, "stamina": 18.0},
	},
	"battle_staff": {
		"type": "Crush",
		"name": "Battle Staff", "reach": 2.3, "side_space": 1.1, "low": "thrust", "block_cost": 1.0,
		"one_handed": {"text": "no magic stance, weak blows", "damage": 0.7, "block_cost": 1.5, "lost": ["channel"]},
		"light": {"damage": 11.0, "windup": 0.40, "recover": 0.38, "stamina": 9.0},
		"heavy": {"damage": 24.0, "windup": 0.82, "recover": 0.60, "stamina": 20.0},
		"ranged": {
			"label": "Magic", "range": 18.0, "speed": 19.0, "noise": 9.0, "blockable": false,
			"light": {"damage": 12.0, "windup": 0.50, "recover": 0.42, "stamina": 11.0},
			"heavy": {"damage": 27.0, "windup": 1.00, "recover": 0.55, "stamina": 24.0},
			"dirs": {
				Dir.TOP: {"name": "Fire", "type": "Heat", "color": Color("ff7a2e"), "damage": 1.0, "effects": {"burn": 3.0}},
				Dir.RIGHT: {"name": "Lightning", "type": "Shock", "color": Color("b9a5ff"), "damage": 0.85, "chain": 1},
				Dir.LOW: {"name": "Stone", "type": "Crush", "color": Color("b08d5e"), "damage": 0.9, "stagger": 0.45},
				Dir.LEFT: {"name": "Frost", "type": "Cold", "color": Color("8fd6f0"), "damage": 0.8, "effects": {"slowed": 3.5}},
			},
		},
	},
	"war_bow": {
		"type": "Crush",
		"name": "War Bow", "reach": 1.9, "side_space": 0.9, "low": "sweep", "block_cost": 1.3,
		"one_handed": {"text": "no shooting, weak blows", "damage": 0.7, "block_cost": 1.5,
			"lost": ["draw_bow", "piercing_shot", "volley", "whistler", "barbed_arrow", "pinning_shot"]},
		"light": {"damage": 10.0, "windup": 0.36, "recover": 0.36, "stamina": 9.0},
		"heavy": {"damage": 20.0, "windup": 0.75, "recover": 0.55, "stamina": 18.0},
		"ranged": {
			"label": "Bow", "range": 26.0, "speed": 30.0, "noise": 4.0, "blockable": true,
			"light": {"damage": 13.0, "windup": 0.50, "recover": 0.40, "stamina": 9.0},
			"heavy": {"damage": 29.0, "windup": 0.95, "recover": 0.50, "stamina": 20.0},
			"dirs": {
				Dir.TOP: {"name": "Head shot", "color": Color("d9cfc0"), "damage": 1.35, "windup": 1.15},
				Dir.RIGHT: {"name": "Snap shot", "color": Color("d9cfc0"), "damage": 0.85, "windup": 0.75},
				Dir.LOW: {"name": "Leg shot", "color": Color("d9cfc0"), "damage": 0.8, "effects": {"slowed": 3.0}},
				Dir.LEFT: {"name": "Snap shot", "color": Color("d9cfc0"), "damage": 0.85, "windup": 0.75},
			},
		},
	},
	"light_crossbow": {
		"type": "Crush",
		"name": "Light Crossbow", "reach": 1.7, "side_space": 0.8, "low": "thrust", "block_cost": 1.4,
		"one_handed": {"text": "no shooting, weak blows", "damage": 0.7, "block_cost": 1.5, "lost": ["draw_crossbow"]},
		"light": {"damage": 8.0, "windup": 0.40, "recover": 0.40, "stamina": 9.0},
		"heavy": {"damage": 16.0, "windup": 0.80, "recover": 0.60, "stamina": 18.0},
		"ranged": {
			"label": "Crossbow", "range": 28.0, "speed": 34.0, "noise": 4.0, "blockable": true,
			"light": {"damage": 18.0, "windup": 0.75, "recover": 0.55, "stamina": 9.0},
			"heavy": {"damage": 34.0, "windup": 1.25, "recover": 0.65, "stamina": 20.0},
			"dirs": {
				Dir.TOP: {"name": "Aimed bolt", "color": Color("c8c0b0"), "damage": 1.3, "windup": 1.15},
				Dir.RIGHT: {"name": "Quick bolt", "color": Color("c8c0b0"), "damage": 0.85, "windup": 0.8},
				Dir.LOW: {"name": "Leg bolt", "color": Color("c8c0b0"), "damage": 0.8, "effects": {"slowed": 3.0}},
				Dir.LEFT: {"name": "Quick bolt", "color": Color("c8c0b0"), "damage": 0.85, "windup": 0.8},
			},
		},
	},
	# A hobgoblin's sword, and the bow it looses a Volley with (Pack._volley).
	"hob_sword": {
		"name": "Soldier's Sword & Shield", "reach": 2.3, "side_space": 1.0, "low": "thrust", "block_cost": 0.7,
		"light": {"damage": 17.0, "windup": 0.60, "recover": 0.55, "stamina": 11.0},
		"heavy": {"damage": 34.0, "windup": 1.0, "recover": 0.8, "stamina": 23.0},
		"ranged": {
			"label": "Longbow", "range": 22.0, "speed": 26.0, "noise": 4.0, "blockable": true,
			"light": {"damage": 15.0, "windup": 0.7, "recover": 0.5, "stamina": 9.0},
			"heavy": {"damage": 28.0, "windup": 1.1, "recover": 0.6, "stamina": 18.0},
			"dirs": {
				Dir.TOP: {"name": "Volley", "color": Color("c8c0b0")},
				Dir.RIGHT: {"name": "Volley", "color": Color("c8c0b0")},
				Dir.LOW: {"name": "Volley", "color": Color("c8c0b0")},
				Dir.LEFT: {"name": "Volley", "color": Color("c8c0b0")},
			},
		},
	},
	"rusty_cleaver": {
		"name": "Rusty Cleaver", "reach": 1.9, "side_space": 0.7, "low": "thrust", "block_cost": 1.2,
		"light": {"damage": 12.0, "windup": 0.58, "recover": 0.55, "stamina": 10.0},
		"heavy": {"damage": 22.0, "windup": 0.95, "recover": 0.75, "stamina": 20.0},
	},
	"gutting_spear": {
		"name": "Gutting Spear", "reach": 2.5, "side_space": 1.3, "low": "thrust", "block_cost": 1.1,
		"light": {"damage": 13.0, "windup": 0.62, "recover": 0.6, "stamina": 11.0},
		"heavy": {"damage": 25.0, "windup": 1.0, "recover": 0.8, "stamina": 22.0},
	},
	"soldier_sword": {
		"name": "Soldier's Sword & Shield", "reach": 2.3, "side_space": 1.0, "low": "thrust", "block_cost": 0.7,
		"light": {"damage": 17.0, "windup": 0.60, "recover": 0.55, "stamina": 11.0},
		"heavy": {"damage": 34.0, "windup": 1.0, "recover": 0.8, "stamina": 23.0},
	},
	"orc_axe": {
		"name": "Bearded Axe", "reach": 2.4, "side_space": 1.1, "low": "thrust", "block_cost": 0.9,
		"light": {"damage": 19.0, "windup": 0.66, "recover": 0.6, "stamina": 13.0},
		"heavy": {"damage": 38.0, "windup": 1.05, "recover": 0.85, "stamina": 26.0},
	},
	"war_maul": {
		"name": "War Maul", "reach": 2.7, "side_space": 1.4, "low": "sweep", "block_cost": 0.8,
		"light": {"damage": 22.0, "windup": 0.72, "recover": 0.65, "stamina": 15.0},
		"heavy": {"damage": 46.0, "windup": 1.15, "recover": 0.95, "stamina": 30.0},
	},
	# --- Followers (Followers.FIGHT) ---
	"open_hands": {
		"type": "Crush",
		"name": "Open Hands", "reach": 1.7, "side_space": 0.4, "low": "sweep", "block_cost": 1.2,
		"light": {"damage": 10.0, "windup": 0.3, "recover": 0.3, "stamina": 7.0},
		"heavy": {"damage": 20.0, "windup": 0.62, "recover": 0.5, "stamina": 15.0},
	},
	"thorn_staff": {
		"type": "Crush",
		"name": "Thorn Staff", "reach": 2.2, "side_space": 1.0, "low": "thrust", "block_cost": 1.1,
		"light": {"damage": 11.0, "windup": 0.42, "recover": 0.4, "stamina": 9.0},
		"heavy": {"damage": 22.0, "windup": 0.85, "recover": 0.6, "stamina": 19.0},
		"ranged": {
			"label": "Thorns", "range": 9.0, "speed": 20.0, "noise": 3.0, "blockable": true,
			"light": {"damage": 11.0, "windup": 0.55, "recover": 0.45, "stamina": 9.0},
			"heavy": {"damage": 22.0, "windup": 1.0, "recover": 0.55, "stamina": 18.0},
			"dirs": {
				Dir.TOP: {"name": "Thorns", "type": "Pierce", "color": Color("8fae5a")},
				Dir.RIGHT: {"name": "Thorns", "type": "Pierce", "color": Color("8fae5a"), "damage": 0.9},
				Dir.LOW: {"name": "Thorns", "type": "Pierce", "color": Color("8fae5a"), "damage": 0.85, "effects": {"slowed": 2.0}},
				Dir.LEFT: {"name": "Thorns", "type": "Pierce", "color": Color("8fae5a"), "damage": 0.9},
			},
		},
	},
	"rune_rod": {
		"type": "Crush",
		"name": "Rune Rod", "reach": 1.9, "side_space": 0.7, "low": "thrust", "block_cost": 1.2,
		"light": {"damage": 11.0, "windup": 0.4, "recover": 0.4, "stamina": 9.0},
		"heavy": {"damage": 22.0, "windup": 0.8, "recover": 0.6, "stamina": 18.0},
		"ranged": {
			"label": "Spark", "range": 18.0, "speed": 24.0, "noise": 6.0, "blockable": true,
			"light": {"damage": 11.0, "windup": 0.5, "recover": 0.42, "stamina": 9.0},
			"heavy": {"damage": 22.0, "windup": 0.95, "recover": 0.55, "stamina": 18.0},
			"dirs": {
				Dir.TOP: {"name": "Spark", "type": "Disruption", "color": Color("9fd0ff")},
				Dir.RIGHT: {"name": "Spark", "type": "Disruption", "color": Color("9fd0ff"), "damage": 0.9},
				Dir.LOW: {"name": "Spark", "type": "Disruption", "color": Color("9fd0ff"), "damage": 0.9, "stagger": 0.3},
				Dir.LEFT: {"name": "Spark", "type": "Disruption", "color": Color("9fd0ff"), "damage": 0.9},
			},
		},
	},
	# The Hex is a slow curse: no guard stops it, but it can be dodged (it stands in for the target's save).
	"hex_hand": {
		"type": "Crush",
		"name": "Bare Hands", "reach": 1.6, "side_space": 0.4, "low": "sweep", "block_cost": 1.4,
		"light": {"damage": 8.0, "windup": 0.4, "recover": 0.4, "stamina": 8.0},
		"heavy": {"damage": 16.0, "windup": 0.75, "recover": 0.6, "stamina": 16.0},
		"ranged": {
			"label": "Hex", "range": 9.0, "speed": 11.0, "noise": 2.0, "blockable": false,
			"light": {"damage": 12.0, "windup": 0.85, "recover": 0.5, "stamina": 10.0},
			"heavy": {"damage": 24.0, "windup": 1.3, "recover": 0.6, "stamina": 20.0},
			"dirs": {
				Dir.TOP: {"name": "Hex", "type": "Eldritch", "color": Color("b05ad0")},
				Dir.RIGHT: {"name": "Hex", "type": "Eldritch", "color": Color("b05ad0")},
				Dir.LOW: {"name": "Hex", "type": "Eldritch", "color": Color("b05ad0")},
				Dir.LEFT: {"name": "Hex", "type": "Eldritch", "color": Color("b05ad0")},
			},
		},
	},
	# --- The Harrow Barrow ---
	"rat_teeth": {
		"name": "Teeth", "reach": 1.5, "side_space": 0.3, "low": "thrust", "block_cost": 1.0,
		"light": {"damage": 14.0, "windup": 0.5, "recover": 0.5, "stamina": 8.0},
		"heavy": {"damage": 20.0, "windup": 0.8, "recover": 0.7, "stamina": 14.0},
	},
	"horse_hooves": {
		"name": "Hooves", "reach": 1.6, "side_space": 0.5, "low": "thrust", "block_cost": 1.0, "type": "Crush",
		"light": {"damage": 14.0, "windup": 0.5, "recover": 0.5, "stamina": 8.0},
		"heavy": {"damage": 20.0, "windup": 0.8, "recover": 0.7, "stamina": 14.0},
	},
	"wolf_teeth": {
		"name": "Teeth", "reach": 1.8, "side_space": 0.4, "low": "thrust", "block_cost": 1.0, "type": "Pierce",
		"light": {"damage": 14.0, "windup": 0.45, "recover": 0.45, "stamina": 8.0},
		"heavy": {"damage": 20.0, "windup": 0.75, "recover": 0.65, "stamina": 14.0},
	},
	"spider_fangs": {
		"name": "Fangs", "reach": 2.2, "side_space": 0.8, "low": "thrust", "block_cost": 1.1, "type": "Pierce",
		"light": {"damage": 15.0, "windup": 0.5, "recover": 0.5, "stamina": 8.0},
		"heavy": {"damage": 24.0, "windup": 0.85, "recover": 0.75, "stamina": 14.0},
	},
	"hound_jaws": {
		"name": "Jaws", "reach": 2.3, "side_space": 0.6, "low": "thrust", "block_cost": 1.2, "type": "Pierce",
		"light": {"damage": 16.0, "windup": 0.45, "recover": 0.45, "stamina": 8.0},
		"heavy": {"damage": 26.0, "windup": 0.75, "recover": 0.7, "stamina": 14.0},
	},
	"grave_blade": {
		"name": "Rusted Blade", "reach": 2.2, "side_space": 1.0, "low": "thrust", "block_cost": 1.1,
		"light": {"damage": 15.0, "windup": 0.62, "recover": 0.6, "stamina": 10.0},
		"heavy": {"damage": 28.0, "windup": 1.0, "recover": 0.85, "stamina": 20.0},
	},
	# A Skeleton Archer: a longbow, and a rusted knife for anyone who gets close.
	"grave_bow": {
		"name": "Rusted Knife", "reach": 1.7, "side_space": 0.6, "low": "thrust", "block_cost": 1.3,
		"light": {"damage": 12.0, "windup": 0.5, "recover": 0.5, "stamina": 8.0},
		"heavy": {"damage": 20.0, "windup": 0.9, "recover": 0.75, "stamina": 16.0},
		"ranged": {
			"label": "Longbow", "range": 24.0, "speed": 26.0, "noise": 4.0, "blockable": true,
			"light": {"damage": 14.0, "windup": 0.7, "recover": 0.5, "stamina": 8.0},
			"heavy": {"damage": 22.0, "windup": 1.1, "recover": 0.6, "stamina": 16.0},
			"dirs": {
				Dir.TOP: {"name": "Aimed shot", "color": Color("cfc6ae"), "damage": 1.2, "windup": 1.15},
				Dir.RIGHT: {"name": "Shot", "color": Color("cfc6ae")},
				Dir.LOW: {"name": "Pinning Shot", "color": Color("cfc6ae"), "damage": 0.8, "effects": {"slowed": 3.0}},
				Dir.LEFT: {"name": "Shot", "color": Color("cfc6ae")},
			},
		},
	},
	"dead_hands": {
		"name": "Slam", "reach": 1.9, "side_space": 0.6, "low": "sweep", "block_cost": 1.3,
		"light": {"damage": 20.0, "windup": 0.85, "recover": 0.8, "stamina": 10.0},
		"heavy": {"damage": 34.0, "windup": 1.3, "recover": 1.05, "stamina": 18.0},
	},
	# --- The Goathorns ---
	# An ogre's or a giant's club, and the rocks it hurls at anyone out of reach (EnemyBrain._hurl).
	"ogre_club": {
		"name": "Greatclub", "reach": 3.0, "side_space": 1.6, "low": "sweep", "block_cost": 0.8, "type": "Crush",
		"light": {"damage": 22.0, "windup": 0.8, "recover": 0.75, "stamina": 15.0},
		"heavy": {"damage": 46.0, "windup": 1.25, "recover": 1.0, "stamina": 30.0},
		"ranged": {
			"label": "Hurl Rock", "range": 22.0, "speed": 18.0, "noise": 6.0, "blockable": true,
			"light": {"damage": 16.0, "windup": 1.1, "recover": 0.8, "stamina": 12.0},
			"heavy": {"damage": 30.0, "windup": 1.5, "recover": 1.0, "stamina": 22.0},
			"dirs": {
				Dir.TOP: {"name": "Hurled rock", "type": "Crush", "color": Color("8a4a34"), "stagger": 0.5},
				Dir.RIGHT: {"name": "Hurled rock", "type": "Crush", "color": Color("8a4a34")},
				Dir.LOW: {"name": "Rolled rock", "type": "Crush", "color": Color("8a4a34"), "effects": {"slowed": 2.5}},
				Dir.LEFT: {"name": "Hurled rock", "type": "Crush", "color": Color("8a4a34")},
			},
		},
	},
	"giant_club": {
		"name": "Giant's Club", "reach": 3.8, "side_space": 2.0, "low": "sweep", "block_cost": 0.6, "type": "Crush",
		"light": {"damage": 24.0, "windup": 0.95, "recover": 0.85, "stamina": 15.0},
		"heavy": {"damage": 50.0, "windup": 1.4, "recover": 1.1, "stamina": 30.0},
		"ranged": {
			"label": "Hurl Boulder", "range": 28.0, "speed": 16.0, "noise": 8.0, "blockable": true,
			"light": {"damage": 18.0, "windup": 1.3, "recover": 0.9, "stamina": 12.0},
			"heavy": {"damage": 34.0, "windup": 1.8, "recover": 1.1, "stamina": 22.0},
			"dirs": {
				Dir.TOP: {"name": "Hurled boulder", "type": "Crush", "color": Color("8a3e2a"), "stagger": 0.6},
				Dir.RIGHT: {"name": "Hurled boulder", "type": "Crush", "color": Color("8a3e2a")},
				Dir.LOW: {"name": "Rolled boulder", "type": "Crush", "color": Color("8a3e2a"), "effects": {"slowed": 3.0}},
				Dir.LEFT: {"name": "Hurled boulder", "type": "Crush", "color": Color("8a3e2a")},
			},
		},
	},
	# --- The Deep Workings ---
	"miner_pick": {
		"name": "Miner's Pick", "reach": 2.3, "side_space": 1.0, "low": "thrust", "block_cost": 1.1, "type": "Pierce",
		"light": {"damage": 15.0, "windup": 0.62, "recover": 0.6, "stamina": 10.0},
		"heavy": {"damage": 30.0, "windup": 1.0, "recover": 0.85, "stamina": 20.0},
	},
	"stone_fists": {
		"name": "Stone Fists", "reach": 2.6, "side_space": 1.2, "low": "sweep", "block_cost": 0.7, "type": "Crush",
		"light": {"damage": 22.0, "windup": 0.85, "recover": 0.8, "stamina": 14.0},
		"heavy": {"damage": 44.0, "windup": 1.3, "recover": 1.0, "stamina": 28.0},
	},
	"wyvern_sting": {
		"name": "Stinger", "reach": 2.8, "side_space": 0.8, "low": "thrust", "block_cost": 1.2, "type": "Pierce",
		"light": {"damage": 16.0, "windup": 0.5, "recover": 0.5, "stamina": 9.0},
		"heavy": {"damage": 28.0, "windup": 0.85, "recover": 0.75, "stamina": 16.0},
	},
	"ghoul_claws": {
		"name": "Claws", "reach": 1.9, "side_space": 0.5, "low": "thrust", "block_cost": 1.2,
		"light": {"damage": 14.0, "windup": 0.46, "recover": 0.45, "stamina": 9.0},
		"heavy": {"damage": 27.0, "windup": 0.95, "recover": 0.8, "stamina": 20.0},
	},
	"pseudopod": {
		"name": "Pseudopod", "reach": 2.4, "side_space": 0.4, "low": "sweep", "block_cost": 1.0,
		"light": {"damage": 16.0, "windup": 0.95, "recover": 0.9, "stamina": 10.0},
		"heavy": {"damage": 34.0, "windup": 1.45, "recover": 1.1, "stamina": 18.0},
	},
	"barrow_sword": {
		"name": "Barrow Sword", "reach": 2.6, "side_space": 1.1, "low": "thrust", "block_cost": 0.7,
		"light": {"damage": 18.0, "windup": 0.58, "recover": 0.52, "stamina": 11.0},
		"heavy": {"damage": 36.0, "windup": 1.0, "recover": 0.75, "stamina": 22.0},
	},
}

const TOP_MOD := {"damage": 1.15, "windup": 1.06, "reach": 1.0, "arc": 40.0, "targets": 1, "wide": false}
const SIDE_MOD := {"damage": 1.0, "windup": 1.0, "reach": 0.97, "arc": 105.0, "targets": 3, "wide": true}
const THRUST_MOD := {"damage": 0.9, "windup": 0.92, "reach": 1.22, "arc": 26.0, "targets": 1, "wide": false}
const SWEEP_MOD := {"damage": 0.8, "windup": 1.05, "reach": 0.95, "arc": 130.0, "targets": 3, "wide": true}


static func type_for(weapon: Dictionary, dir: int) -> String:
	var usual: String = weapon.get("type", "")
	return weapon.get("thrust_type", usual) if dir == Dir.LOW else usual


static func mod_for(weapon: Dictionary, dir: int) -> Dictionary:
	match dir:
		Dir.TOP: return TOP_MOD
		Dir.LOW: return THRUST_MOD if weapon.low == "thrust" else SWEEP_MOD
		_: return SIDE_MOD


## How hard each way of swinging lands, by what the weapon in hand does: [top, side, down].
## A blade that cuts and stabs is even all round; a cutting edge thrusts weakly, a head that crushes
## barely at all; a point is weak in a chop or a cut and strong in a thrust. Reach, arc and how many
## it hits still come from the direction (TOP_MOD and the rest).
const PROFILE := {
	"blade": [1.1, 1.0, 0.9],
	"slash": [1.2, 1.0, 0.4],
	"crush": [1.2, 1.0, 0.3],
	"pierce": [0.6, 0.7, 1.2],
}
## Every blow lands somewhere between (1 - SPREAD) and (1 + SPREAD) of its usual weight, evenly.
const SPREAD := 0.25
## Off in the tests, so numbers come out the same every time; a test that wants rolls turns it on.
static var rolling := true


## A blow's roll: a multiplier between 1 - SPREAD and 1 + SPREAD.
static func roll(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(1.0 - SPREAD, 1.0 + SPREAD) if rolling else 1.0


## The profile for a weapon's damage text ("1d10 Slash or Pierce"): {profile, types}, types in the
## order the text gives them. Empty if it does nothing a profile knows.
static func profile_of(text: String) -> Dictionary:
	var found := []
	for type: String in ["Slash", "Pierce", "Crush", "Rend"]:
		var at := text.find(type)
		if at >= 0:
			found.append([at, type])
	if found.is_empty():
		return {}
	found.sort()
	var types: Array[String] = []
	for f: Array in found:
		types.append(String(f[1]))
	var name: String = "blade" if types.size() > 1 else {"Slash": "slash", "Rend": "slash", "Crush": "crush", "Pierce": "pierce"}[types[0]]
	return {"profile": name, "types": types}


## Which column of a profile a direction uses: top 0, either side 1, down 2.
static func profile_index(dir: int) -> int:
	match dir:
		Dir.TOP: return 0
		Dir.LOW: return 2
		_: return 1


## The weight and type of a plain swing this way with this in hand: {damage, type}. The weight is the
## direction's share of the kit's light or heavy blow, before anything the hero adds.
## hand: Fighter.hand (it carries profile and types when a catalogue weapon is held).
static func swing(weapon: Dictionary, hand: Dictionary, dir: int, heavy: bool) -> Dictionary:
	var base: Dictionary = weapon.heavy if heavy else weapon.light
	if not hand.has("profile"):
		return {"damage": float(base.damage) * float(mod_for(weapon, dir).damage), "type": type_for(weapon, dir)}
	var types: Array = hand.types
	return {"damage": float(base.damage) * float(PROFILE[hand.profile][profile_index(dir)]),
		"type": String(types[1] if dir == Dir.LOW and types.size() > 1 else types[0])}
