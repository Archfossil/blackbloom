class_name Towns
## Settlements, and what the party's name is worth in each. A hero's fame from a job is Limelight:
## it fades. Leaving town, two Limelight become one Influence there, which lasts: cheaper prices,
## better offers, favours to call in. Ill repute is Influence below zero.

## size: Small, Medium, Large or City. districts: beyond the Common, which every town has. A Tavern
## district has dice in the back room. shady: higher stakes, and a watch that's cheaper to square.
const DATA := {
	"Harrow's Ford": {"size": "Medium", "districts": ["Market", "Tavern", "Temple"], "shady": false, "house": "Oakenhart"},
	"Thornwick": {"size": "Medium", "districts": ["Market", "Workshops"], "shady": false, "house": "Umber"},
	"The Silver City": {"size": "City", "districts": ["Market", "Tavern", "Arena", "Library", "Noble Quarter", "Undercity"], "shady": false,
		"house": "Carmesi"},
}
## limit: the most Influence a hero can hold there. drain: Limelight lost each time you leave.
## eyes: the DC to steal there (more people, more eyes). watch: how many come when you resist.
const SIZES := {
	"Small": {"limit": 5, "drain": 1, "eyes": 10, "watch": 2},
	"Medium": {"limit": 10, "drain": 2, "eyes": 12, "watch": 3},
	"Large": {"limit": 15, "drain": 3, "eyes": 14, "watch": 4},
	"City": {"limit": 20, "drain": 4, "eyes": 16, "watch": 5},
}
const LEAST := -5                  ## ill repute bottoms out here
const SHUNNED := -3                ## this low, Faction halls turn you away and nobody signs on
const PRICE_STEP := 0.02           ## each point of Influence takes this off what you pay (ill repute adds it)
const SALE_STEP := 0.025           ## and adds this to what a stall first offers for your gear
const SALE_FLOOR := 0.10           ## the worst first offer, deep in ill repute
const LIMELIGHT_BASE := 2          ## coming home with proof, plus a point per TENSION_PER of Tension
const TENSION_PER := 20.0
const LIMELIGHT_PER_INFLUENCE := 2
const FAILED_JOB := 2              ## Influence each hero loses for a job failed or given up
const ADVANCED_FAVOUR := 2         ## Influence that gets Advanced gear where there's no Market
const EXTRA_TERM := 2              ## Influence for one more term on a contract
const AUDIENCE := 3                ## Influence for an audience with a Faction's master here: a Promotion roll
const FOLLOWER_FAVOUR := 3         ## Influence for a Follower who comes to you, unpaid
const BACKING := 5                 ## Influence for the town to back you: Soldiers and supplies for the road
const BACKING_SOLDIERS := 2
const BACKING_SUPPLIES := 50
const TEMPLE_DRAUGHT := 10         ## a Temple sells a Minor Healing Potion's worth for this


static func size_of(town: String) -> Dictionary:
	return SIZES[DATA.get(town, {"size": "Medium"}).size]


static func limit(town: String) -> int:
	return int(size_of(town).limit)


static func drain(town: String) -> int:
	return int(size_of(town).drain)


static func has_district(town: String, district: String) -> bool:
	return district in DATA.get(town, {"districts": []}).districts


## What you pay for something priced `base`, with this much Influence.
static func price(base: int, influence: int) -> int:
	return maxi(roundi(base * (1.0 - PRICE_STEP * influence)), 1)


## The Limelight a job's Tension is worth, before each hero's CHA die.
static func limelight(tension: float) -> int:
	return LIMELIGHT_BASE + floori(tension / TENSION_PER)


static func standing_name(influence: int) -> String:
	if influence <= SHUNNED:
		return "shunned"
	if influence < 0:
		return "distrusted"
	if influence == 0:
		return "strangers"
	return "known" if influence < 5 else "well liked"


# --- Dice, theft and the law ---

## Bones, in a back room: you and the house each roll 2d6, and the house takes ties.
const STAKES: Array[int] = [5, 10, 25]
const SHADY_STAKES: Array[int] = [25, 50, 100]
const CHEAT_SKILL := "DEX (Sleight of Hand)"
const CHEAT_DC := 12               ## to set one of your dice, and the house watches closer...
const CHEAT_WATCHED := 2           ## ...by this much for every win in a row
const THROWN_OUT := 1              ## Influence lost the first time you're caught cheating
const THEFT_SKILL := "DEX (Stealth)"
const FINE_MULT := 2               ## a fine is twice what it was worth...
const LEAST_FINE := 10             ## ...and never less than this
const SHADY_FINE := 0.5            ## a shady town's watch settles for half
const CELLS_INFLUENCE := 1         ## a night in the cells costs a day and this
const CLEARED_BY := 5              ## Influence that makes a crime go away
const RESISTED := 3                ## Influence lost for fighting the watch
const SURRENDERS_AT := 0.35        ## share of health a watchman throws down his spear at


static func shady(town: String) -> bool:
	return bool(DATA.get(town, {}).get("shady", false))


static func stakes(town: String) -> Array[int]:
	return SHADY_STAKES if shady(town) else STAKES


static func theft_dc(town: String) -> int:
	return int(size_of(town).eyes)


static func watch_size(town: String) -> int:
	return int(size_of(town).watch)


static func fine(town: String, worth: int) -> int:
	var amount := maxi(worth * FINE_MULT, LEAST_FINE)
	return maxi(roundi(amount * SHADY_FINE), LEAST_FINE) if shady(town) else amount
