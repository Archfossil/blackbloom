class_name Nemeses
## The dungeon's hatred given a body: one hunter a party calls up at a shrine by pouring Tension into it.
## Rules from the wiki's Nemesis page. Only the Hound Below so far.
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
		"look": {"form": "hound", "body": Color("161417"), "trim": Color("3a2a1c"), "skin": Color("231d1a"), "scale": 1.0, "eyes": Color("d9472b")},
	},
}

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
