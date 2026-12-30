class_name Estate
## The party's land by a town (The Estate, Quarters phase 4). Run.estate holds one as a Dictionary, or {}:
## {town, tier (0 Homestead to 4 Demesne), retainers, buildings: [{id, upgrades}], treasury, term (the
## last Term it ran), month (the last month it turned), bank (segments), stores (Camp Supplies from the
## Granary), vault (Treasure kept there), news (what happened while you were away)}.
## Batch b: projects: [{id, filled, arg}], haunted (a building the spirits have shut, or ""), rival (true while a
## neighbour disputes the claim), matters: [{kind: "tax"/"refugees", ...}] waiting for you at the Steward,
## tax_owed (taken out of the rent), blight and harvest (the month they hit), festival (Limelight waiting),
## extra_slots, walls, tied (Retainers busy on the Orchard), orchard, shrine (a god's name), maps (contract ids).

const GRANT_INFLUENCE := 3          ## Influence in the town for the land grant
const FOUND_HOLDINGS := 2           ## a house and the first fields
const FIRST_RETAINERS := 4          ## 1d4 came with the land
const UPGRADES_MOST := 2
const UPGRADE_HOLDINGS := 1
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
	"Sage": "Speaks for the land and its spirits: on a d6 equal to or under their level, turns aside Blight and Restless Spirits.",
	"Cartographer": "Before you set out, looks at one card at the top of the road deck for each of their levels, and puts the one you choose first.",
	"Spy": "Works abroad: on a d6 equal to or under their level, a secret each season, and a rival's claim seen off.",
}

## cost in Holdings, staff in Retainers. Staffed in the order they were built.
const BUILDINGS := {
	"granary": {"name": "Granary", "cost": 1, "staff": 2,
		"text": "Each month, 100 Camp Supplies for the wagon, and in spring and autumn 1d4 Retainers come for the surplus."},
	"herb_garden": {"name": "Herb Garden", "cost": 1, "staff": 1, "text": "Each Term, a dose of Minor Healing or a Good Flora, and a Batch of herbs for brewing, kept in the stores."},
	"watchtower": {"name": "Watchtower", "cost": 1, "staff": 2, "text": "Estate Defense +2."},
	"vault": {"name": "Vault", "cost": 1, "staff": 0, "text": "Treasure kept here waits for a better buyer, and can't be stolen."},
	"stables": {"name": "Stables & Yard", "cost": 1, "staff": 2, "text": "Buy, mend and upgrade your wagon at home."},
	"training_yard": {"name": "Training Yard", "cost": 1, "staff": 1, "text": "Train at home."},
	"barracks": {"name": "Barracks", "cost": 2, "staff": 2, "text": "Room for 10 Soldiers between delves. Estate Defense +2."},
	"bank": {"name": "Bank", "cost": 2, "staff": 2, "text": "A clock of 8 Terms: when it fills, 100 coin to the Treasury, and it starts again."},
	"market_hall": {"name": "Market Hall", "cost": 2, "staff": 3, "text": "The Steward adds 10 coin to each Term's income."},
	"forge": {"name": "Forge", "cost": 2, "staff": 2, "text": "Crafting at home, and your callings' gear 10% cheaper at any outfitter."},
	"enchanting_table": {"name": "Enchanting Table", "cost": 1, "staff": 1,
		"text": "Lift enchantments out of your gear into an Enchanter's Codex, for runes to lay them again by hand. No fee."},
	"alchemy_lab": {"name": "Alchemist's Lab", "cost": 2, "staff": 1,
		"text": "Alchemy at home, round a cauldron: pour unwanted brews in for base, and brew troches, syringes, oils and Potent brews with it."},
	"library": {"name": "Library", "cost": 2, "staff": 1, "text": "Research and training at home."},
	"abbey": {"name": "Abbey", "cost": 2, "staff": 2,
		"text": "Devotion and Recovery at home, with a free Caretaker; in summer and winter 1d4 Retainers come seeking refuge."},
	"atlas_guild": {"name": "Atlas Guild", "cost": 2, "staff": 3, "text": "Your Packmaster and Cartographer, and the wagon's Guide and Outrider, count 2 levels higher."},
}
const ORDER: Array[String] = ["granary", "herb_garden", "watchtower", "vault", "stables", "training_yard", "barracks", "bank",
	"market_hall", "forge", "enchanting_table", "alchemy_lab", "library", "abbey", "atlas_guild"]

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
const HOME_LIFE := {"forge": ["crafting"], "herb_garden": ["alchemy"], "alchemy_lab": ["alchemy"], "library": ["research", "mentorship"], "barracks": ["mentorship"], "abbey": ["devotion", "recovery"]}
const RETAINER_GIFT := 4            ## the Granary's and the Abbey's 1d4

## The calendar's seasons, three months each: the year starts in spring (Estrao is the world's March).
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const GRANARY_SEASONS: Array[String] = ["spring", "autumn"]
const ABBEY_SEASONS: Array[String] = ["summer", "winter"]


## What an upgrade does, building by building (once or twice each). The rest have none.
const UPGRADE := {
	"granary": "1 more Retainer when people come, and 50 more Camp Supplies a month",
	"abbey": "1 more Retainer when people come seeking refuge",
	"bank": "the clock 2 Terms shorter",
	"market_hall": "10 coin more rent a Term",
	"herb_garden": "1 more potion or Flora a Term",
	"watchtower": "Estate Defense +1",
	"barracks": "Estate Defense +1",
}
const GRANARY_MORE := 50
const BANK_SHORTER := 2

## Projects: a clock that fills once, a segment a Term and one more for each hero on Estate Management.
## retainers: needed free to start; used: they're used up (else tied up until it's done). holdings, coin:
## paid at the start. officer and building: needed to start.
const PROJECTS := {
	"clear_land": {"name": "Clear New Land", "segments": 8, "retainers": 5, "used": true, "text": "One more building plot. The 5 Retainers become its settlers."},
	"map": {"name": "Commission a Map", "segments": 4, "officer": "Cartographer", "text": "A map of one road: advantage against getting Lost on it, for good."},
	"shrine": {"name": "Build a Shrine", "segments": 6, "holdings": 1,
		"text": "Name a god. A hero who spends a Term at home in Devotion there carries its favour into the next dungeon: their first failed test there is rolled again."},
	"feast": {"name": "Host a Feast", "segments": 2, "coin": 100, "text": "Each of you gains 2 Influence in the Estate's town."},
	"tournament": {"name": "Host a Tournament", "segments": 4, "coin": 200, "building": "training_yard", "text": "Each of you gains Limelight equal to the Estate's tier + 2."},
	"orchard": {"name": "Plant an Orchard", "segments": 12, "retainers": 3, "text": "A High quality Flora every month after. 3 Retainers are busy with it until it's grown."},
	"spy": {"name": "Send a Spy Abroad", "segments": 6, "officer": "Spy", "text": "A great secret about a House or Faction: something it would go to war over."},
	"walls": {"name": "Raise the Walls", "segments": 10, "holdings": 2,
		"text": "Walls round all your land: Estate Defense +4 (ground bought later lowers it until that's walled too). A Raid comes by whatever's left open."},
}
## Clear New Land is gone with the grid: working the land's features clears it (kept for Estates mid-way).
const P_ORDER: Array[String] = ["map", "shrine", "feast", "tournament", "orchard", "spy", "walls"]
const FEAST_INFLUENCE := 2
const TOURNEY_LIMELIGHT := 2
const WALLS := 4

## Season Events, a d8 at each month's turn (Adapted: a season's turn every month).
const RAID_DC := 15
const RAID_LOSS := 4                ## 1d4 Retainers
const DELVE_TENSION := 30.0         ## under the Estate: what's below is stirring, not roused
const RAID_BAND := 3                ## raiders on the land: this many and the Estate's tier
const TAX_PER_TIER := 50
const TAX_INFLUENCE := 2
const REFUGEES := 6                 ## 1d6
const RIVAL_INFLUENCE := 3
const FESTIVAL_RETAINERS := 4       ## 1d4
const GREAT_SECRET := 3             ## a great secret is worth three ordinary ones
## Something a House or Faction would go to war over.
const GREAT_SECRETS: Array[String] = [
	"%s is quietly raising soldiers in another House's lands.",
	"%s has been paying the Bloom-cultists to leave its own lands alone.",
	"%s forged the charter its oldest claim rests on.",
	"%s has promised the same land to two Houses, and taken both their gold.",
]


static func found(town: String, retainers: int, term: int, month: int) -> Dictionary:
	return {"town": town, "tier": 0, "retainers": retainers, "buildings": [], "treasury": 0, "term": term, "month": month,
		"bank": 0, "stores": 0, "vault": [], "news": [], "herbs": 0, "projects": [], "haunted": "", "rival": false, "matters": [],
		"tax_owed": 0, "blight": -1, "harvest": -1, "festival": 0, "extra_slots": 0, "walls": false, "tied": 0, "orchard": false,
		"shrine": "", "maps": []}


## A building's upgrades (0 to 2), 0 if it isn't built. A waterwheel beside it counts one more.
static func ups(e: Dictionary, id: String) -> int:
	for b: Dictionary in e.get("buildings", []):
		if b.id == id:
			return int(b.get("upgrades", 0)) + (1 if id in EstateLand.wheel_turns(e) else 0)
	return 0


static func cant_upgrade(e: Dictionary, id: String, holdings: int) -> String:
	if not UPGRADE.has(id):
		return "There's nothing to add to it."
	if ups(e, id) >= UPGRADES_MOST:
		return "It's been upgraded twice already."
	if holdings < UPGRADE_HOLDINGS:
		return "An upgrade takes a Holding."
	return ""


static func running(e: Dictionary, id: String) -> bool:
	return e.get("projects", []).any(func(p: Dictionary) -> bool: return p.id == id)


static func project_segments(id: String) -> int:
	return int(PROJECTS[id].segments)


## Why a project can't start, or "". officer: that post's level at home (-1: nobody).
static func cant_start(e: Dictionary, id: String, holdings: int, coin: int, officer: int) -> String:
	var p: Dictionary = PROJECTS[id]
	if running(e, id):
		return "It's already under way."
	if id == "shrine" and String(e.get("shrine", "")) != "" or id == "walls" and EstateLand.wall_share(e) >= 1.0 or id == "orchard" and e.get("orchard", false):
		return "That's done already."
	if p.has("officer") and officer < 0:
		return "It needs a %s." % p.officer
	if p.has("building") and not has(e, p.building):
		return "It needs a %s." % BUILDINGS[p.building].name
	if holdings < int(p.get("holdings", 0)):
		return "It takes %d Holding%s." % [p.holdings, "" if int(p.holdings) == 1 else "s"]
	if coin < int(p.get("coin", 0)):
		return "It costs %d coin." % p.coin
	if free_hands(e) < int(p.get("retainers", 0)):
		return "It needs %d Retainers with nothing else to do." % p.retainers
	return ""


## Retainers not staffing a building or a work, or busy on the Orchard.
static func free_hands(e: Dictionary) -> int:
	var hands := int(e.retainers) - int(e.get("tied", 0))
	for id in working(e):
		hands -= int(BUILDINGS[id].staff)
	for id in works_running(e):
		hands -= int(EstateLand.WORKS[id].staff)
	return maxi(hands, 0)


## The works on the land with hands enough, after the buildings, in the order they went up.
static func works_running(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var hands := int(e.get("retainers", 0)) - int(e.get("tied", 0))
	for id in working(e):
		hands -= int(BUILDINGS[id].staff)
	for id in EstateLand.working_works(e):
		var need := int(EstateLand.WORKS[id].staff)
		if hands >= need:
			hands -= need
			out.append(id)
	return out


static func size(e: Dictionary) -> Dictionary:
	return SIZES[int(e.tier)]


static func title(e: Dictionary) -> String:
	return "the %s by %s" % [size(e).name, e.town]


static func slots(e: Dictionary) -> int:
	return int(size(e).slots) + int(e.get("extra_slots", 0))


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
	var hands := int(e.retainers) - int(e.get("tied", 0))
	for b: Dictionary in e.buildings:
		var id := String(b.id)
		if id == String(e.get("haunted", "")) or int(b.get("ready", 0)) > int(e.get("term", 0)):
			continue  # the spirits have it, or it's still going up
		var need := int(BUILDINGS[id].staff)
		if hands >= need:
			hands -= need
			out.append(id)
	return out


static func has(e: Dictionary, id: String) -> bool:
	return id in working(e)


static func defense(e: Dictionary) -> int:
	var total := int(e.tier) + 1 + floori(WALLS * EstateLand.wall_share(e) + 0.001)
	for id: String in DEFENSE:
		if has(e, id):
			total += int(DEFENSE[id]) + ups(e, id)
	return total


## A Term's rent before the House's share. 0 without a Steward (steward < 0).
static func income(e: Dictionary, steward: int) -> int:
	if steward < 0:
		return 0
	return (int(e.tier) + 1 + steward) * INCOME + (MARKET_HALL * (1 + ups(e, "market_hall")) if has(e, "market_hall") else 0)


static func house_share(gross: int, steward: int) -> int:
	return gross / (LOOPHOLE_SHARE if steward >= LOOPHOLES_AT else HOUSE_SHARE)


## The Lifestyles open at home: Peaceful Rest and Estate Management, and what the buildings allow.
static func home_life(e: Dictionary) -> Array[String]:
	var out: Array[String] = ["rest", "estate"]
	if String(e.get("shrine", "")) != "":
		out.append("devotion")  # prayer at the Shrine
	for id: String in HOME_LIFE:
		if has(e, id):
			for life: String in HOME_LIFE[id]:
				if not life in out:
					out.append(life)
	return out


static func _going_up(e: Dictionary, id: String) -> bool:
	for b: Dictionary in e.buildings:
		if String(b.id) == id:
			return int(b.get("ready", 0)) > int(e.get("term", 0))
	return false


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


## Why it can't be built, or "". Timber, stone and bricks in the stockpile pay part of it.
static func cant_build(e: Dictionary, id: String, holdings: int) -> String:
	if not EstateLand.WORKS.has(id) and id in built(e) and not EstateLand.moving(e, id):
		return "There's one already."
	var cost := EstateLand.plan_cost(e, id)
	var need := cost - EstateLand.stock_pays(e, cost)
	if holdings < need:
		return "It takes %d Holding%s." % [need, "" if need == 1 else "s"]
	return ""


## The Estate in a few lines.
static func describe(e: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var work := working(e)
	var named := title(e)
	lines.append("%s: Retainers %d of %d, %d squares of land, Estate Defense %d." % [named.left(1).to_upper() + named.substr(1), e.retainers, most_retainers(e),
		(e.get("land", {}).get("cells", []) as Array).size(), defense(e)])
	if not e.buildings.is_empty():
		var names: Array[String] = []
		for id in built(e):
			var label := String(BUILDINGS[id].name) + (" +%d" % ups(e, id) if ups(e, id) > 0 else "")
			names.append(label + ("" if id in work else " (the spirits have it)" if id == String(e.get("haunted", "")) else " (going up)" if _going_up(e, id) else " (too few hands: needs %d)" % BUILDINGS[id].staff))
		lines.append("Buildings: %s." % ", ".join(names))
	if not e.get("works", []).is_empty():
		var running := works_running(e)
		var named_works: Array[String] = []
		for w: Dictionary in e.works:
			named_works.append(String(EstateLand.WORKS[w.id].name) + ("" if String(w.id) in running else " (going up)" if int(w.get("ready", 0)) > int(e.get("term", 0)) else " (too few hands)"))
		lines.append("On the land: %s." % ", ".join(named_works))
	var features: Array[String] = []
	for f: Dictionary in e.get("land", {}).get("features", []):
		features.append(String(EstateLand.FEATURES[f.kind].name))
	if not features.is_empty():
		lines.append("The ground holds %s." % ", ".join(features))
	if int(e.get("stock", 0)) > 0:
		lines.append("Stockpiled for building: %d load%s of timber, stone and brick (%d pay a Holding)." % [e.stock, "" if int(e.stock) == 1 else "s", EstateLand.LOADS_PER_HOLDING])
	return lines
