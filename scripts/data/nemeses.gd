class_name Nemeses
## The dungeon's hatred given a body: one hunter a party calls up at a shrine by pouring Tension into it.
## Rules from the wiki's Nemesis page: five shapes. Their moves in a fight are in MonsterMoves.
##
## Charge is in the tabletop's Tension points. The meter here runs to 100 where the tabletop's
## deadliest die runs to 20, so one point of Charge is PER_CHARGE on the meter.

const PER_CHARGE := 5.0
const CHARGES: Array[int] = [2, 4, 6]       ## what a shrine offers
const COIN_PER_CHARGE := 10                 ## the ritual's components
const RITUAL_TIME := 600.0                  ## ten minutes on your knees: the light burns all the while
const HUNT_DIE := 4                         ## it finds you if a d4 is at most the checks since it woke

## The Monster Index's baseline numbers by level: [HP, DEF, ATK, average damage per hit].
const BASELINE: Array = [
	[10, 13, 14, 4.5], [18, 14, 15, 6.5], [28, 15, 16, 9.0], [40, 16, 17, 11.0], [55, 17, 18, 14.0],
	[75, 18, 19, 16.5], [95, 19, 20, 19.5], [120, 20, 21, 22.0], [145, 21, 22, 26.0], [170, 22, 23, 32.5],
]

const SHAPES := {
	"hound": {
		"name": "The Hound Below", "ritual": "Call the Hound Below",
		"text": "A black hound the size of a cart, made of roots and smoke. It has your scent.",
		"weapon": "hound_jaws", "attack_type": "Pierce", "speed": 1.3, "stamina": 220.0,
		"scent": 1,                 ## added to the checks when it hunts: it can find you right after being put down
		"pounces": true, "howls": true, "pack_leader": true, "heavy_stagger": 1.2,
		"block": 0.0, "parry": 0.0, "react": 0.24, "heavy": 0.45, "rest": [0.5, 1.2], "dirs": [1.3, 1.0, 1.0, 1.0],
		"treasure": "Flora", "finds": ["A coil of black-root", "A cluster of deathcap", "A night-bloom, still closed"],
		"look": {"form": "hound", "model": "hound", "body": Color("161417"), "trim": Color("3a2a1c"), "skin": Color("231d1a"), "scale": 1.0, "eyes": Color("d9472b")},
	},
	"king": {
		"name": "The Hollow King", "ritual": "Raise the Hollow King",
		"text": "A crowned corpse on a throne of its own court, which walks.",
		"weapon": "barrow_sword", "attack_type": "Slash", "speed": 0.8, "stamina": 200.0,
		"court": true,              ## a zombie a point of Charge walks with it, and falls with it
		"crown": true,              ## undead near it won't talk, and shrug off half of any condition
		"rises": true,              ## what dies near it gets up in its court
		"block": 0.45, "parry": 0.15, "react": 0.26, "heavy": 0.4, "rest": [0.8, 1.6], "dirs": [1.2, 1.0, 0.9, 1.0],
		"treasure": "Memento Mori", "finds": ["A dead king's crown", "A fistful of grave-gold", "A bone reliquary"],
		"look": {"body": Color("3a3430"), "trim": Color("b08a3a"), "skin": Color("9a8f78"), "scale": 1.18, "bulk": 1.1, "helm": true, "eyes": Color("c9f0ff"),
			"people": "dead", "cloak": 1.1, "model": "king"},
	},
	"warden": {
		"name": "The Stone Warden", "ritual": "Wake the Stone Warden",
		"text": "The dungeon's own walls, stood up and walking.",
		"weapon": "war_maul", "attack_type": "Crush", "speed": 0.7, "stamina": 260.0,
		"scent": -1,                ## Slow to Wake
		"from_level": 3,            ## a boss for a seasoned party: no shrine offers it before this
		"resists": ["Slash", "Pierce"],
		"through_walls": true, "push": 8.0, "quakes": true, "steady": true,
		"block": 0.3, "parry": 0.0, "react": 0.34, "heavy": 0.5, "rest": [1.0, 1.9], "dirs": [1.4, 1.0, 0.8, 1.0],
		"treasure": "Vestiges", "finds": ["A rune-stone", "An engine fragment", "A warding nail"],
		"look": {"body": Color("57534c"), "trim": Color("3d3a35"), "skin": Color("6b665c"), "scale": 1.35, "bulk": 1.6, "helm": true, "eyes": Color("e0913a"),
			"stone": true, "hunch": 0.15, "arms": 1.15, "model": "warden"},
	},
	"saint": {
		"name": "The Fallen Saint", "ritual": "Name the Fallen Saint",
		"text": "A knight in blackened armour, weeping light, sworn to one of you.",
		"weapon": "barrow_sword", "attack_type": "Radiant", "speed": 1.05, "stamina": 220.0,
		"vow": true, "halo": true, "penance": true,
		"block": 0.55, "parry": 0.2, "react": 0.22, "heavy": 0.4, "rest": [0.7, 1.4], "dirs": [1.1, 1.0, 1.0, 1.0],
		"treasure": "Ornaments", "finds": ["A blackened censer", "A saint's finger-bone", "A broken halo"],
		"look": {"body": Color("1e1c22"), "trim": Color("d9cf9a"), "skin": Color("e8e0c0"), "scale": 1.12, "bulk": 1.2, "helm": true, "eyes": Color("fff6c8"),
			"cloak": 1.0, "model": "saint"},
	},
	"eater": {
		"name": "The Lantern-Eater", "ritual": "Feed the Lantern-Eater",
		"text": "A hole in the dark the shape of something hungry.",
		"weapon": "ghoul_claws", "attack_type": "Eldritch", "speed": 0.95, "stamina": 200.0,
		"eats_light": true, "shadow_body": true, "snuffs": true, "howls": true, "howl_word": "whispers",
		"block": 0.1, "parry": 0.0, "react": 0.26, "heavy": 0.35, "rest": [0.6, 1.3], "dirs": [1.0, 1.2, 1.0, 1.2],
		"treasure": "Enigmas", "finds": ["A lightless lens", "A shard of black glass", "A riddle in no language"],
		"look": {"body": Color("050507"), "trim": Color("0d0c10"), "skin": Color("08070a"), "scale": 1.2, "bulk": 0.8, "helm": false, "eyes": Color("6a5cff"),
			"robe": true, "hood": true, "cloak": 1.2, "hunch": 0.35, "arms": 1.35, "model": "eater"},
	},
}
## The order a shrine draws from, and Clerics and Wizards choose among.
const ORDER: Array[String] = ["hound", "king", "warden", "saint", "eater"]
## Those who learn Nemesis rituals as class rituals, so can perform any of them.
const RITUALISTS: Array[String] = ["Cleric", "Wizard"]
const COURT_MOST := 6               ## the Hollow King's zombies, one a point of Charge
const CROWN_REACH := 9.0            ## Crown of the Dead and Rise
const CROWN_SHARE := 0.5            ## of a condition's time, on the undead near it
const VOW_QUICK := 0.8              ## its wind-ups against its sworn foe
const HALO_REACH := 9.0
const EATS_REACH := 9.0
const EATS_SHARE := 0.5             ## how far light reaches near it
const SHADOW_SHARE := 0.5           ## of a hero's damage while it's out of the light
const SHADOW_LIT := 0.4             ## the brightness it needs to be in the light

const PACK_LEADER := 1.25          ## its bites on a staggered hero
const HOWL_REACH := 25.0
const HOWL := 0.7                  ## of a dread meter, less 0.1 per point of Wits, at least 0.2


static func level_for(charge: int) -> int:
	return clampi(HeroKits.LEVEL + ceili(charge / 2.0), 1, BASELINE.size())


## Everything a Fighter needs. A Solo monster: four times the baseline health, plus 10 a point of Charge.
static func data(shape: String, charge: int) -> Dictionary:
	var out: Dictionary = SHAPES[shape].duplicate(true)
	var base: Array = BASELINE[level_for(charge) - 1]
	out.nemesis = shape
	out.race = "nemesis"
	out.hp = (float(base[0]) * 4.0 + 10.0 * charge) * Enemies.HP_SCALE
	out.armor = (float(base[1]) - 10.0) * Enemies.ARMOUR_PER_DEF
	out.damage = float(base[3]) * Enemies.HP_SCALE * float(base[2]) / 20.0 / float(Weapons.DATA[out.weapon].heavy.damage)
	out.elite = true
	out.courage = 9.0
	out.noise = 1.0
	out.cost = 0
	out.minion = false
	return out


## How much Tension it takes with it each time it's put down: all its Charge, then half, then 1, then none.
static func relief(charge: int, downs: int) -> float:
	match downs:
		1: return charge * PER_CHARGE
		2: return maxi(charge / 2, 1) * PER_CHARGE
		3: return PER_CHARGE
	return 0.0


static func quality(charge: int) -> String:
	return "Good" if charge <= 2 else ("High" if charge <= 5 else "Amazing")


## [[name, type, quality]]: a piece for each point of Charge the first time, then one, one, nothing.
static func spoils(shape: String, charge: int, downs: int) -> Array:
	var count := charge if downs == 1 else (1 if downs <= 3 else 0)
	var info: Dictionary = SHAPES[shape]
	var out: Array = []
	for i in count:
		out.append([info.finds[i % info.finds.size()], info.treasure, quality(charge)])
	return out


## The shape a shrine's ritual raises: one, by the level's seed, unless a Cleric or Wizard can choose.
static func offered(rng: RandomNumberGenerator) -> String:
	var open := open_shapes()
	return open[rng.randi_range(0, open.size() - 1)]


## The shapes a party this seasoned can call: some wait for a higher level (from_level).
static func open_shapes() -> Array[String]:
	var best := 1
	for member: Dictionary in Run.party:
		if member.alive and not member.lost:
			best = maxi(best, int(member.data.get("level", 1)))
	var out: Array[String] = []
	for id in ORDER:
		if best >= int(SHAPES[id].get("from_level", 1)):
			out.append(id)
	return out


## Someone in the party who knows every Nemesis ritual.
static func ritualist_here() -> bool:
	return Run.party.any(func(m: Dictionary) -> bool: return m.alive and not m.lost and m.data.get("job", "") in RITUALISTS)


## The shapes the living party knows the rituals of (Rituals.known), of those open to it now.
static func known_shapes() -> Array[String]:
	var open := open_shapes()
	var out: Array[String] = []
	for member: Dictionary in Run.party:
		if not member.alive or member.lost:
			continue
		for id in Rituals.known(member.data):
			var shape := String(Rituals.DATA[id].get("nemesis", ""))
			if shape in open and not shape in out:
				out.append(shape)
	var ordered: Array[String] = []
	for id in ORDER:
		if id in out:
			ordered.append(id)
	return ordered


## The Nemesis standing near a point with a flag set (crown, halo, eats_light), or null.
static func near(tree: SceneTree, at: Vector3, flag: String, reach: float) -> Fighter:
	for other: Fighter in tree.get_nodes_in_group("fighters"):
		if other.is_up() and other.data.get(flag, false) and Vector2(other.global_position.x - at.x, other.global_position.z - at.z).length() <= reach:
			return other
	return null


## Crown of the Dead: the undead near the Hollow King shrug off half of what's done to them.
static func crowned(f: Fighter) -> bool:
	return f.data.get("race", "") == "undead" and f.is_inside_tree() and near(f.get_tree(), f.global_position, "crown", CROWN_REACH) != null


## Eats Light: how far the party's light reaches here.
static func light_share(f: Fighter) -> float:
	return EATS_SHARE if f.is_inside_tree() and near(f.get_tree(), f.global_position, "eats_light", EATS_REACH) != null else 1.0


## Halo: nobody in the Fallen Saint's light can hide.
static func in_halo(f: Fighter) -> bool:
	return f.faction == Fighter.Faction.PARTY and f.is_inside_tree() and near(f.get_tree(), f.global_position, "halo", HALO_REACH) != null
