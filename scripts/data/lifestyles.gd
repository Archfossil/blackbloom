class_name Lifestyles
## A Term in town: five days, and each hero spends them one way. Chosen at the inn ("terms"); the
## rolls go to the dice tray. Costs scale with the town's size step (Small 1, Medium 2, Large 3, City 4).
## district: where the town must have it, beyond the Common.

const DAYS := 5
const DATA := {
	"work": {"name": "Work", "district": "", "text": "A test with your best trained skill: earn the result in coin, and %d more for each size step past Small."},
	"rest": {"name": "Peaceful Rest", "district": "", "text": "Wounds and ordinary Exhaustion go."},
	"recovery": {"name": "Recovery", "district": "", "text": "Rest, and win back 1d4 points of Injury."},
	"carousing": {"name": "Carousing", "district": "Tavern", "text": "CHA (Performance) for Influence, then whatever the nights bring."},
	"trade": {"name": "Trade", "district": "Market", "text": "Put coin into a venture, and CHA (Oration) says what comes back."},
	"crafting": {"name": "Crafting", "district": "Workshops", "text": "Make a piece from your own catalogues, a little each Term."},
	"inquisitor": {"name": "Inquisitor", "district": "", "text": "Dead Drops: tap the Amber Inquisition's hidden network of supplies and contacts, serving it or robbing it."},
	"faction_work": {"name": "Faction Work", "district": "", "text": "Errands, books, guard duty or broken heads for a Faction with a hall here: half the result in coin, and a chance at Promotion, which raises your Standing."},
	"devotion": {"name": "Devotion", "district": "Temple", "text": "Prayer and service: at %d you go into the next dungeon blessed, and the first %d Dread there passes you by (%d at %d). At %d the priests lift a curse."},
}
const ORDER: Array[String] = ["work", "rest", "recovery", "faction_work", "devotion", "carousing", "trade", "crafting", "inquisitor"]

const WORK_STEP := 5                ## Work's coin for each size step past Small
const REST_PER_STEP := 5            ## Peaceful Rest and Recovery: 10 coin in a Medium town
const CAROUSE_PER_STEP := 10        ## Carousing: 20 in a Medium town
const STAKE_PER_STEP := 50          ## the most a venture takes: 100 in a Medium town
const STAKES: Array[int] = [25, 50, 100]
const CAROUSE_SKILL := "CHA (Performance)"
const CAROUSE_ONE := 15             ## a point of Influence for this...
const CAROUSE_TWO := 20             ## ...two for this
const TRADE_SKILL := "CHA (Oration)"
const CRAFT_SKILL := "INT (Crafting)"
const CRAFT_PER := 5                ## progress a Term: the result times this, in coin of the piece's price
const CRAFT_FAILS := 10             ## under this, no progress, and a quarter of the price more in materials
## The Inquisitor (Dead Drops, a Special Lifestyle). Serve: the better of these, half the result in coin, a
## drop at DROP_AT, a contact's rumour at CONTACT_AT. Rob: the better of those; caught under CAUGHT_UNDER (the
## town's law, a fine of 20), a drop from 10, the result in coin too from 15, double and a Good material from 20.
const SERVE_SKILLS: Array[String] = ["PER (Insight)", "DEX (Stealth)"]
const ROB_SKILLS: Array[String] = ["DEX (Sleight of Hand)", "DEX (Stealth)"]
const DROP_AT := 15
const CONTACT_AT := 20
const CAUGHT_UNDER := 10
const ROB_COIN_AT := 15
const ROB_RICH_AT := 20
const ROB_WORTH := 10               ## what the watch reckons it was worth: a fine of 20
const DROPS := {
	"supplies": "50 Camp Supplies for the wagon",
	"light": "a bundle of torches and 2 flasks of oil",
	"potions": "2 Minor Healing Potions",
}
## Faction Work needs a Guildhall; a town's Faction halls stand in for one. See Factions for its pay and Promotion.
## Devotion, at a Temple: a donation, then ATT (Divinity).
const DEVOTION_SKILL := "ATT (Divinity)"
const DONATION := 10
const BLESS_AT := 10
const BLESS := 2                    ## Dread a blessing turns aside...
const BLESS_HIGH_AT := 20
const BLESS_HIGH := 4               ## ...or this many, on a great result
const LIFT_AT := 15                 ## and the priests lift a curse
## Recovery at a Temple has a free Caretaker: a priest's INT (Medicine) of d20 + CARE_SKILL, and a d4 more for each CARE_PER of it.
const CARE_SKILL := 4
const CARE_PER := 5
## Influence, called in for a Term: a free Peaceful Rest, or a Lifestyle whose District the town hasn't got.
const FAVOUR_REST := 1
const FAVOUR_DISTRICT := 2
const CALLS_AFTER := 6              ## Terms in town before the Bloom starts calling
const CALL_DREAD := 1.0             ## Dread each hero carries into the next dungeon, for each day past that


## Small 1, Medium 2, Large 3, City 4.
static func step(town: String) -> int:
	return ["Small", "Medium", "Large", "City"].find(Towns.DATA.get(town, {"size": "Medium"}).size) + 1


static func open_in(id: String, town: String) -> bool:
	var district: String = DATA[id].district
	return district.is_empty() or Towns.has_district(town, district)


## What it costs up front, beside a venture's stake and a craft's materials.
static func cost(id: String, town: String) -> int:
	match id:
		"rest", "recovery":
			return REST_PER_STEP * step(town)
		"carousing":
			return CAROUSE_PER_STEP * step(town)
		"devotion":
			return DONATION
	return 0


## The Dread a Devotion result turns aside in the next dungeon.
static func blessing(result: int) -> int:
	return BLESS_HIGH if result >= BLESS_HIGH_AT else (BLESS if result >= BLESS_AT else 0)


## The d4s a Caretaker's INT (Medicine) total adds to Recovery.
static func care_dice(total: int) -> int:
	return maxi(total, 0) / CARE_PER


static func stakes(town: String) -> Array[int]:
	var out: Array[int] = []
	for s in STAKES:
		if s <= STAKE_PER_STEP * step(town):
			out.append(s)
	return out


## What a venture of `stake` hands back for a CHA (Oration) result.
static func trade_return(stake: int, result: int) -> int:
	if result < 10:
		return stake / 2
	if result < 15:
		return stake
	if result < 20:
		return stake + stake / 2
	return stake * 2


## Influence from a night out, for a CHA (Performance) result.
static func carouse_influence(result: int) -> int:
	return 2 if result >= CAROUSE_TWO else (1 if result >= CAROUSE_ONE else 0)


## The highest catalogue tier a hero can make: Trained Simple, Adept Advanced. 0: they can't.
static func craft_tier(sheet: CharacterSheet) -> int:
	return mini(sheet.skill_tier(CRAFT_SKILL), Catalog.SOLD_UP_TO)


static func inquisitor(sheet: CharacterSheet) -> bool:
	return "Dead Drops" in sheet.traits()


## Whichever of these skills has the better odds for the hero.
static func better_of(data: Dictionary, skills: Array[String]) -> String:
	var best := ""
	var best_mean := -INF
	for skill in skills:
		var mean := 0.0
		for sides: int in Journey.bonus_dice(data, skill):
			mean += signf(sides) * (absi(sides) + 1) / 2.0
		if mean > best_mean:
			best_mean = mean
			best = skill
	return best


## A hero's trained skill with the best odds: what they work at.
static func best_skill(data: Dictionary) -> String:
	var sheet := CharacterSheet.from_dict(data.sheet)
	var best := ""
	var best_mean := -INF
	for skill: String in sheet.skills():
		var mean := 0.0
		for sides: int in Journey.bonus_dice(data, skill):
			mean += signf(sides) * (absi(sides) + 1) / 2.0
		if mean > best_mean:
			best_mean = mean
			best = skill
	return best
