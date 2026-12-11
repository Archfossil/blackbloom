class_name Weapons
## Weapon catalogue. An attack = weapon numbers x direction modifiers.

## low: "thrust" = long, narrow stab. "sweep" = wide ankle-breaker for weapons that can't stab.
## side_space: metres of clear air a side swing needs. Less than that and it clangs off the wall.
const DATA := {
	"sword_shield": {
		"name": "Arming Sword & Shield", "reach": 2.3, "side_space": 1.0, "low": "thrust", "block_cost": 0.6,
		"light": {"damage": 15.0, "windup": 0.40, "recover": 0.36, "stamina": 10.0},
		"heavy": {"damage": 33.0, "windup": 0.80, "recover": 0.58, "stamina": 22.0},
	},
	"twin_daggers": {
		"name": "Twin Daggers", "reach": 1.9, "side_space": 0.6, "low": "thrust", "block_cost": 1.2,
		"light": {"damage": 11.0, "windup": 0.28, "recover": 0.28, "stamina": 8.0},
		"heavy": {"damage": 24.0, "windup": 0.62, "recover": 0.46, "stamina": 18.0},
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
}

const TOP_MOD := {"damage": 1.15, "windup": 1.06, "reach": 1.0, "arc": 40.0, "targets": 1, "wide": false}
const SIDE_MOD := {"damage": 1.0, "windup": 1.0, "reach": 0.97, "arc": 105.0, "targets": 3, "wide": true}
const THRUST_MOD := {"damage": 0.9, "windup": 0.92, "reach": 1.22, "arc": 26.0, "targets": 1, "wide": false}
const SWEEP_MOD := {"damage": 0.8, "windup": 1.05, "reach": 0.95, "arc": 130.0, "targets": 3, "wide": true}


static func mod_for(weapon: Dictionary, dir: int) -> Dictionary:
	match dir:
		Dir.TOP: return TOP_MOD
		Dir.LOW: return THRUST_MOD if weapon.low == "thrust" else SWEEP_MOD
		_: return SIDE_MOD
