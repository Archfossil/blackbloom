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
	"camp": ["Chokepoint"], "gate": ["Vantage"], "crossing": ["Exposed"], "barrow": ["Enchanted"],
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
const EVENTS := {"missed_wages": -2, "bonus": 1, "job_done": 1, "extra_rest": -1}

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
