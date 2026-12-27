class_name Followers
## The support crew's catalogue, from the wiki's Followers & Hirelings, Follower Templates and Soldiers
## pages: what Soldiers and Followers cost, the five templates, the eight Archetypes, the Adventure posts
## and the Checkpoint qualities. Crew (scripts/core/crew.gd) does the work.

const SOLDIER := 10              ## coin a Soldier, at a tavern
const RECRUIT := 30              ## coin to recruit a level 0 Follower (the tabletop spends a Milestone)
const RAISE := 30                ## coin a level, times the level they're at (1 at level 0)
const WAGE := 10                 ## coin a level each Term, 5 at level 0
const ENDLESS_SOLDIERS := 4      ## the endless dungeon has no town to hire in
const START_LOYALTY := 5
const MOST_LOYALTY := 10
const BONUS_LOYALTY := 1         ## a bonus of at least their wages

## Who answers a patrol at a Checkpoint: Danger against Reinforcement. A Minion counts a quarter.
const MINION_SHARE := 0.25
const QUALITY := {"Chokepoint": 2, "Vantage": 2, "Exposed": -2}
const QUALITY_INFO := {
	"Chokepoint": "One narrow way in: +2.",
	"Vantage": "High ground or murder holes: +2.",
	"Enchanted": "Old wards still hum: the Scholar's level.",
	"Exposed": "Too many ways in: -2.",
}
## What a place is like to hold, by its kind on the chart. A camp room is always a Chokepoint.
const KIND_QUALITIES := {
	"camp": ["Chokepoint"], "gate": ["Vantage"], "crossing": ["Exposed"], "barrow": ["Enchanted"], "breach": ["Enchanted"],
}

## The Seer reads, and the Scholar spots runes, this far out from the Checkpoint, and as much again
## for every 2 levels.
const SIGHT_STEP := 12.0

const POSTS: Array[String] = ["Captain", "Chirurgeon", "Engineer", "Packmaster", "Scholar", "Seer"]
const POST_INFO := {
	"Captain": "Adds their level to a Checkpoint's Reinforcement.",
	"Chirurgeon": "Each rest at a Checkpoint mends 1 Injury on every hero, or 2 from level 3.",
	"Engineer": "Fortifies each new Checkpoint: removes Exposed, or adds Chokepoint or Vantage. Two of these from level 3.",
	"Packmaster": "At each rest with the supply line open, sends up to twice their level in Treasure out to the wagon.",
	"Scholar": "Spots hidden doors around each Checkpoint, and adds their level to Reinforcement where it's Enchanted.",
	"Seer": "Reads the way ahead from each Checkpoint: the next place's traps are marked before you walk in.",
}

## suits: the Adventure posts the template counts 1 level higher in.
const TEMPLATES := {
	"sellsword": {"name": "Sellsword", "class": "Fighter", "suits": ["Captain", "Packmaster"],
		"about": "Old soldiers and hired guards. They hold a line and carry heavy things."},
	"wanderer": {"name": "Wanderer", "class": "Monk", "suits": [],
		"about": "Pilgrims and runners who go where they're sent. No Adventure post suits them, but any will do."},
	"hedge_druid": {"name": "Hedge Druid", "class": "Druid", "suits": ["Chirurgeon"],
		"about": "Herb-wives and grove-keepers who know which plants heal."},
	"rune_scribe": {"name": "Rune-Scribe", "class": "Magus", "suits": ["Engineer", "Scholar"],
		"about": "Failed apprentices and guild clerks, useful with a pen, a lens or a hammer."},
	"hedge_blood": {"name": "Hedge-Blood", "class": "Sorcerer", "suits": ["Seer"],
		"about": "Fortune-tellers and smooth talkers with a little too much luck in the blood."},
}

## The game's own signs of each Archetype's triggers. rises/falls: events Crew.moved() hears.
## breaks: what they do at Breaking, beyond refusing their post.
const ARCHETYPES: Array[Dictionary] = [
	{"name": "Honorable Lawman", "rises": ["job_done"], "falls": ["wanted"],
		"likes": "a job seen through", "hates": "being wanted by the watch"},
	{"name": "Ruthless Scoundrel", "rises": ["payday"], "falls": ["job_failed"], "breaks": "rob",
		"likes": "a big payday", "hates": "a job that pays nothing"},
	{"name": "Glory Hound", "rises": ["limelight"], "falls": ["retreat"],
		"likes": "fame", "hates": "falling back"},
	{"name": "Zealot", "rises": ["banished"], "falls": ["boon"],
		"likes": "putting down undead and Bloomspawn", "hates": "bargains at the dungeon's shrines"},
	{"name": "Old Hand", "rises": ["first_rest"], "falls": ["breach"],
		"likes": "a careful rest", "hates": "breaching in"},
	{"name": "Wide-Eyed Youth", "rises": ["descend"], "falls": ["hero_died"],
		"likes": "going somewhere new", "hates": "seeing a hero die"},
	{"name": "Coin-Counter", "rises": ["paid", "bonus"], "falls": ["missed_wages"],
		"likes": "wages on time", "hates": "wages late"},
	{"name": "Penitent", "rises": ["mercy"], "falls": ["hero_lost"],
		"likes": "mercy shown to a foe", "hates": "a friend left in the dark"},
]

## What moves every Follower's Loyalty, whatever their Archetype.
const EVENTS := {"missed_wages": -2, "bonus": 1, "job_done": 1, "extra_rest": -1,
	"saved": 2, "follower_died": -1, "left_behind": -3}

## Names for new Followers.
const NAMES: Array[String] = ["Bram", "Odile", "Tamsin", "Corwen", "Hesk", "Mabli", "Rook", "Ines", "Jory",
	"Petra", "Aldous", "Sefa", "Garrow", "Lise", "Nim", "Osric", "Talia", "Dunmore", "Wynn", "Edda"]


static func state(loyalty: int) -> String:
	if loyalty >= 9:
		return "Devoted"
	if loyalty >= 4:
		return "Steady"
	if loyalty >= 2:
		return "Restless"
	return "Breaking"


static func wage(level: int) -> int:
	return WAGE * level if level > 0 else WAGE / 2


static func raise_cost(level: int) -> int:
	return RAISE * maxi(level, 1)


static func qualities(kind: String, camp_room := false) -> Array[String]:
	var out: Array[String] = []
	out.assign(KIND_QUALITIES.get(kind, []))
	if camp_room and not "Chokepoint" in out:
		out.append("Chokepoint")
	return out


## A patrol's Danger: the total level of its monsters, a Minion counting a quarter of its level.
static func danger(ids: Array) -> float:
	var total := 0.0
	for id: String in ids:
		var stats := Enemies.data(id)
		total += float(stats.level) * (MINION_SHARE if stats.minion else 1.0)
	return total


# --- Followers who fight (see docs/SMGS.md, the rulings of 2026-12-24) ---

## Not one of the Adventure posts: walking with the party, as far as the place it's in and never first.
const SIDE := "At my side"
const SIDE_MOST := 2              ## Followers at the party's side at once
const SIDE_INFO := "Walks with the party and fights beside it, at the back of the line. The Bloom kills mortals who lead the way, so never in front."

## The wiki's Followers by Level: [HP, DEF, ATK, average damage]. Past 5: +7 HP and +1 DEF and ATK a level.
const BY_LEVEL: Array = [[6, 11, 12, 3.5], [9, 12, 13, 4.5], [14, 13, 14, 5.5], [20, 14, 15, 6.5], [27, 15, 16, 9.0], [35, 16, 17, 11.0]]

## How each template fights. hp/def/atk: the template's adjustments (hp: per level, and at level 0).
## knack: what it does beside the blows. melee_from: the level they come to blows from (the Rune-Scribe's
## Spark through a weapon); below it they keep their distance.
const FIGHT := {
	"sellsword": {"weapon": "soldier_sword", "def": 1, "hp": 2, "knack": "shield_wall", "noise": 1.0,
		"look": {"body": Color("4e4c46"), "trim": Color("5a3b24"), "skin": Color("b08767"), "scale": 1.0, "bulk": 1.08,
			"helm": true, "eyes": Color(0, 0, 0), "mail": true}},
	"wanderer": {"weapon": "open_hands", "atk": 1, "speed": 1.15, "knack": "unseen", "noise": 0.0,
		"look": {"body": Color("8a7d63"), "trim": Color("5b4a35"), "skin": Color("a57c5c"), "scale": 0.97, "bulk": 0.9,
			"helm": false, "eyes": Color(0, 0, 0), "robe": true, "hood": true}},
	"hedge_druid": {"weapon": "thorn_staff", "knack": "mend", "noise": 0.8,
		"look": {"body": Color("3f5a36"), "trim": Color("5b4630"), "skin": Color("b08767"), "scale": 0.97, "bulk": 0.95,
			"helm": false, "eyes": Color(0, 0, 0), "hood": true}},
	"rune_scribe": {"weapon": "rune_rod", "knack": "", "noise": 0.9, "melee_from": 2,
		"look": {"body": Color("6b5a3e"), "trim": Color("3e2c1e"), "skin": Color("c09a78"), "scale": 0.96, "bulk": 0.92,
			"helm": false, "eyes": Color(0, 0, 0), "hood": true, "apron": true, "satchel": true}},
	"hedge_blood": {"weapon": "hex_hand", "knack": "", "noise": 0.8,
		"look": {"body": Color("4a2f45"), "trim": Color("7a3c5c"), "skin": Color("b08767"), "scale": 0.98, "bulk": 0.92,
			"helm": false, "eyes": Color(0, 0, 0), "hood": true, "cloak": 0.6}},
}

const SHIELD_WALL := 0.9          ## what an ally right beside a Sellsword takes
## Balance (ruling 10): two Followers on the wiki's numbers won 23 of 24 endless runs for a full party, against
## 16 without (2026-12-24). Mortals hold back: their blows land this much of the table's damage, they guard less
## well, and they only fight whoever comes at them or gets near (FollowerBrain).
const HOLD_BACK := 0.6
const HANG_BACK := 4.0            ## metres: a foe nearer than this, or after them, is theirs to fight
const SHIELD_WALL_REACH := 1.8    ## 5 ft
const MEND_REACH := 1.6
const DEVOTED_REACH := 4.0        ## how near a Devoted Follower must be to throw themself in the way


## The wiki's numbers for a Follower's level, with the template's adjustments: [HP, DEF, ATK, damage].
static func numbers(f: Dictionary) -> Array:
	var level := int(f.level)
	var row: Array = BY_LEVEL[mini(level, 5)].duplicate()
	if level > 5:
		row[0] += 7 * (level - 5)
		row[1] += level - 5
		row[2] += level - 5
	var fight: Dictionary = FIGHT[f.template]
	row[0] += int(fight.get("hp", 0)) * maxi(level, 1)
	row[1] += int(fight.get("def", 0))
	row[2] += int(fight.get("atk", 0))
	return row


## What Fighter.spawn() takes. Built the way a denizen is (Enemies), on the Follower table, with no
## extra health: they're mortals, and a level 0 one doesn't last long.
static func fighter_data(f: Dictionary) -> Dictionary:
	var fight: Dictionary = FIGHT[f.template]
	var row := numbers(f)
	var weapon: Dictionary = Weapons.DATA[fight.weapon]
	return {
		"name": f.name, "follower": f.template, "job": "", "weapon": fight.weapon,
		"hp": float(row[0]) * HeroKits.HP_SCALE, "stamina": 80.0 + 4.0 * float(f.level),
		"armor": (float(row[1]) - 10.0) * Enemies.ARMOUR_PER_DEF,
		"damage": float(row[3]) * HeroKits.HP_SCALE * float(row[2]) / 20.0 / float(weapon.heavy.damage) * HOLD_BACK,
		"atk": int(row[2]), "level": float(f.level), "speed": float(fight.get("speed", 1.0)),
		"noise": float(fight.noise), "wits": 0, "charisma": 0, "might": 0, "knack": fight.knack,
		"melee_from": int(fight.get("melee_from", 0)),
		"look": (fight.look as Dictionary).duplicate(true),
	}


## Shield Wall: an ally right beside a Sellsword on their feet takes a little less.
static func shield_wall(victim: Fighter, amount: float) -> float:
	if not victim.is_inside_tree():
		return amount
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if other != victim and other.faction == victim.faction and other.is_up() and other.data.get("knack", "") == "shield_wall" \
				and other.flat_distance(victim) < SHIELD_WALL_REACH:
			return amount * SHIELD_WALL
	return amount


## Once a delve, a Devoted Follower near a hero about to fall throws themself in front of the blow and
## takes all of it. Hands back what the hero still takes.
static func devoted(victim: Fighter, amount: float) -> float:
	if victim.is_follower() or victim.is_beast() or not victim.is_inside_tree():
		return amount
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if not other.is_follower() or not other.is_up() or other.flat_distance(victim) > DEVOTED_REACH \
				or state(int(other.follower.loyalty)) != "Devoted" or not Run.crew.deed_left(other.follower):
			continue
		Run.crew.deeds.append(str(other.follower.name))
		Events.say("%s throws themself in front of the blow meant for %s" % [other.display_name, victim.display_name], Color("d8b65a"))
		other.take_pure(amount)
		return 0.0
	return amount
