class_name Estate
## The party's land by a town (The Estate, Quarters phase 4). Run.estate holds one as a Dictionary, or {}:
## {town, tier (0 Homestead to 4 Demesne), retainers, buildings: [{id, upgrades}], treasury, term (the
## last Term it ran), month (the last month it turned), bank (segments), stores (Camp Supplies from the
## Granary), vault (Treasure kept there), news (what happened while you were away)}.
## Clocks, projects, building upgrades and Season Events come in batch b.

const GRANT_INFLUENCE := 3          ## Influence in the town for the land grant
const FOUND_HOLDINGS := 2           ## a house and the first fields
const FIRST_RETAINERS := 4          ## 1d4 came with the land
const RETAINER := 10                ## coin to hire one at a tavern
## Tier by tier: building slots, most Retainers, Holdings to grow to it (the first is the founding).
const SIZES := [
	{"name": "Homestead", "slots": 2, "retainers": 5, "holdings": 2},
	{"name": "Manor", "slots": 4, "retainers": 10, "holdings": 3},
	{"name": "Hall", "slots": 6, "retainers": 20, "holdings": 5},
	{"name": "Keep", "slots": 8, "retainers": 35, "holdings": 8},
	{"name": "Demesne", "slots": 10, "retainers": 50, "holdings": 12, "influence": 5},
]

## The Steward's rent: (tier + their level) x this a Term. The House takes a quarter, or an eighth once
## the Steward finds the loopholes.
const INCOME := 10
const HOUSE_SHARE := 4
const LOOPHOLE_SHARE := 8
const LOOPHOLES_AT := 3

const OFFICERS: Array[String] = ["Steward", "Sage", "Cartographer", "Spy"]
const OFFICER_INFO := {
	"Steward": "Collects the rent: each Term the Estate earns (its tier + the Steward's level) x 10 coin, less the House's share. Without a Steward it earns nothing.",
	"Sage": "Speaks for the land and its spirits: turns aside Season Events of nature and spirits (in batch b).",
	"Cartographer": "Before you set out, looks at one card at the top of the road deck for each of their levels, and puts the one you choose first.",
	"Spy": "Works abroad: a secret each season, and the Estate's guard against rivals (in batch b).",
}

## cost in Holdings, staff in Retainers. Staffed in the order they were built.
const BUILDINGS := {
	"granary": {"name": "Granary", "cost": 1, "staff": 2,
		"text": "Each month, 100 Camp Supplies for the wagon, and in spring and autumn 1d4 Retainers come for the surplus."},
	"herb_garden": {"name": "Herb Garden", "cost": 1, "staff": 1, "text": "Each Term, a Minor Healing Potion or a Good Flora, kept in the stores."},
	"watchtower": {"name": "Watchtower", "cost": 1, "staff": 2, "text": "Estate Defense +2."},
	"vault": {"name": "Vault", "cost": 1, "staff": 0, "text": "Treasure kept here waits for a better buyer, and can't be stolen."},
	"stables": {"name": "Stables & Yard", "cost": 1, "staff": 2, "text": "Buy, mend and upgrade your wagon at home."},
	"training_yard": {"name": "Training Yard", "cost": 1, "staff": 1, "text": "Train at home."},
	"barracks": {"name": "Barracks", "cost": 2, "staff": 2, "text": "Room for 10 Soldiers between delves. Estate Defense +2."},
	"bank": {"name": "Bank", "cost": 2, "staff": 2, "text": "A clock of 8 Terms: when it fills, 100 coin to the Treasury, and it starts again."},
	"market_hall": {"name": "Market Hall", "cost": 2, "staff": 3, "text": "The Steward adds 10 coin to each Term's income."},
	"forge": {"name": "Forge", "cost": 2, "staff": 2, "text": "Crafting at home, and your callings' gear 10% cheaper at any outfitter."},
	"library": {"name": "Library", "cost": 2, "staff": 1, "text": "Research and training at home."},
	"abbey": {"name": "Abbey", "cost": 2, "staff": 2,
		"text": "Devotion and Recovery at home, with a free Caretaker; in summer and winter 1d4 Retainers come seeking refuge."},
	"atlas_guild": {"name": "Atlas Guild", "cost": 2, "staff": 3, "text": "Your Packmaster and Cartographer, and the wagon's Guide and Outrider, count 2 levels higher."},
}
const ORDER: Array[String] = ["granary", "herb_garden", "watchtower", "vault", "stables", "training_yard", "barracks", "bank",
	"market_hall", "forge", "library", "abbey", "atlas_guild"]

const MARKET_HALL := 10
const BANK_SEGMENTS := 8
const BANK_PAYS := 100
const GRANARY_SUPPLIES := 100
const ATLAS := 2
const ATLAS_POSTS: Array[String] = ["Packmaster", "Cartographer"]
const ATLAS_ROAD_POSTS: Array[String] = ["guide", "outrider"]
const FORGE := 0.9
const DEFENSE := {"watchtower": 2, "barracks": 2}
## What a building lets you take at home, beside Peaceful Rest and Estate Management.
const HOME_LIFE := {"forge": ["crafting"], "library": ["research"], "abbey": ["devotion", "recovery"]}
const RETAINER_GIFT := 4            ## the Granary's and the Abbey's 1d4

## The calendar's seasons, three months each: the year starts in spring (Estrao is the world's March).
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const GRANARY_SEASONS: Array[String] = ["spring", "autumn"]
const ABBEY_SEASONS: Array[String] = ["summer", "winter"]


static func found(town: String, retainers: int, term: int, month: int) -> Dictionary:
	return {"town": town, "tier": 0, "retainers": retainers, "buildings": [], "treasury": 0, "term": term, "month": month,
		"bank": 0, "stores": 0, "vault": [], "news": [], "herbs": 0}


static func size(e: Dictionary) -> Dictionary:
	return SIZES[int(e.tier)]


static func title(e: Dictionary) -> String:
	return "the %s by %s" % [size(e).name, e.town]


static func slots(e: Dictionary) -> int:
	return int(size(e).slots)


static func most_retainers(e: Dictionary) -> int:
	return int(size(e).retainers)


static func built(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for b: Dictionary in e.buildings:
		out.append(String(b.id))
	return out


## The buildings with staff enough to work, in the order they went up.
static func working(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if e.is_empty():
		return out
	var hands := int(e.retainers)
	for id in built(e):
		var need := int(BUILDINGS[id].staff)
		if hands >= need:
			hands -= need
			out.append(id)
	return out


static func has(e: Dictionary, id: String) -> bool:
	return id in working(e)


static func defense(e: Dictionary) -> int:
	var total := int(e.tier) + 1
	for id: String in DEFENSE:
		if has(e, id):
			total += int(DEFENSE[id])
	return total


## A Term's rent before the House's share. 0 without a Steward (steward < 0).
static func income(e: Dictionary, steward: int) -> int:
	if steward < 0:
		return 0
	return (int(e.tier) + 1 + steward) * INCOME + (MARKET_HALL if has(e, "market_hall") else 0)


static func house_share(gross: int, steward: int) -> int:
	return gross / (LOOPHOLE_SHARE if steward >= LOOPHOLES_AT else HOUSE_SHARE)


## The Lifestyles open at home: Peaceful Rest and Estate Management, and what the buildings allow.
static func home_life(e: Dictionary) -> Array[String]:
	var out: Array[String] = ["rest", "estate"]
	for id: String in HOME_LIFE:
		if has(e, id):
			for life: String in HOME_LIFE[id]:
				out.append(life)
	return out


static func season(month: int) -> String:
	return SEASONS[(month / 3) % SEASONS.size()]


## Why it can't grow, or "".
static func cant_grow(e: Dictionary, holdings: int, influence: int) -> String:
	if int(e.tier) >= SIZES.size() - 1:
		return "It's as big as land gets."
	var next: Dictionary = SIZES[int(e.tier) + 1]
	if holdings < int(next.holdings):
		return "Growing to a %s takes %d Holdings." % [next.name, next.holdings]
	if influence < int(next.get("influence", 0)):
		return "A %s needs %d Influence with the House that rules the land." % [next.name, next.influence]
	return ""


## Why it can't be built, or "".
static func cant_build(e: Dictionary, id: String, holdings: int) -> String:
	if id in built(e):
		return "There's one already."
	if e.buildings.size() >= slots(e):
		return "Every plot is taken. A bigger Estate has more."
	if holdings < int(BUILDINGS[id].cost):
		return "It takes %d Holding%s." % [BUILDINGS[id].cost, "" if int(BUILDINGS[id].cost) == 1 else "s"]
	return ""


## The Estate in a few lines.
static func describe(e: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var work := working(e)
	var named := title(e)
	lines.append("%s: Retainers %d of %d, %d of %d plots built, Estate Defense %d." % [named.left(1).to_upper() + named.substr(1), e.retainers, most_retainers(e),
		e.buildings.size(), slots(e), defense(e)])
	if not e.buildings.is_empty():
		var names: Array[String] = []
		for id in built(e):
			names.append(String(BUILDINGS[id].name) + ("" if id in work else " (too few hands: needs %d)" % BUILDINGS[id].staff))
		lines.append("Buildings: %s." % ", ".join(names))
	return lines
