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
	"crafting": {"name": "Crafting", "district": "Workshops", "text": "Make a piece from your own catalogues, a little each Term, or lay an enchantment with your own hands."},
	"alchemy": {"name": "Alchemy", "district": "Workshops", "text": "A workshop's stills and a Term of care: finer potions than a camp's fire makes, a few at a time."},
	"inquisitor": {"name": "Inquisitor", "district": "", "text": "Dead Drops: tap the Amber Inquisition's hidden network of supplies and contacts, serving it or robbing it."},
	"faction_work": {"name": "Faction Work", "district": "", "text": "Errands, books, guard duty or broken heads for a Faction with a hall here: half the result in coin, and a chance at Promotion, which raises your Standing."},
	"prize_fighting": {"name": "Prize Fighting", "district": "Arena", "text": "A bout in the ring, fought for real when the Term is spent: win and earn %d coin a level and a point of Limelight; lose and take an Injury."},
	"patronage": {"name": "Patronage", "district": "Noble Quarter", "text": "Dinners, hunts and favours for the people who run the city, for %d of your own Limelight: CHA (Poise) for Influence, and under 10 you offend someone."},
	"smuggling": {"name": "Smuggling", "district": "Undercity", "text": "Moving what the Houses ban: like Trade, but at 20 the stake comes back threefold, and under 5 you're caught."},
	"skulduggery": {"name": "Skulduggery", "district": "Undercity", "text": "Listening at doors: at 15 you learn a secret someone would pay to keep quiet, at 20 a point of Influence too; under 10 someone notices you."},
	"research": {"name": "Research", "district": "Library", "text": "Old maps and older books, for %d coin: for every 5 over 10, the scholars tell you something true about the job, or help you study an Enigma or Vestige up a quality."},
	"mentorship": {"name": "Mentorship", "district": "Estate", "text": "Teaching your Scion yourself, at home: %d of your own Experience raises them a level, as far as they can go."},
	"estate": {"name": "Estate Management", "district": "Estate", "text": "Directing the work on your land in person: grow it, build, or appoint or promote an Officer. Every clock there runs a Term faster."},
	"devotion": {"name": "Devotion", "district": "Temple", "text": "Prayer and service: at %d you go into the next dungeon blessed, and the first %d Dread there passes you by (%d at %d). At %d the priests lift a curse."},
}
const ORDER: Array[String] = ["work", "rest", "recovery", "faction_work", "devotion", "carousing", "trade", "crafting", "alchemy", "prize_fighting", "patronage",
	"smuggling", "skulduggery", "research", "inquisitor", "mentorship", "estate"]
## What a favour can stand in for, where the town has no District for it (not the Arena: a bout needs a ring).
const BY_FAVOUR: Array[String] = ["carousing", "trade", "devotion", "patronage", "smuggling", "skulduggery", "research"]

const WORK_STEP := 5                ## Work's coin for each size step past Small
const REST_PER_STEP := 5            ## Peaceful Rest and Recovery: 10 coin in a Medium town
const CAROUSE_PER_STEP := 10        ## Carousing: 20 in a Medium town
const STAKE_PER_STEP := 50          ## the most a venture takes: 100 in a Medium town
const STAKES: Array[int] = [25, 50, 100, 200]
const CAROUSE_SKILL := "CHA (Performance)"
const CAROUSE_ONE := 15             ## a point of Influence for this...
const CAROUSE_TWO := 20             ## ...two for this
const TRADE_SKILL := "CHA (Oration)"
const CRAFT_SKILL := "INT (Crafting)"
const CRAFT_PER := 5                ## progress a Term: the result times this, in coin of the piece's price
const CRAFT_FAILS := 10             ## under this, no progress, and a quarter of the price more in materials
## Alchemy (the wiki names it, and leaves it to us): Crafting's maths for potions. The result x CRAFT_PER is
## progress, a potion made for each price's worth, BREW_MOST a Term; each takes a material from the pack or
## half its price in coin. Potions up to BREW_ABOVE levels past the hero's own; at BREW_EXTRA a dose more.
const BREW_MOST := 3
const BREW_ABOVE := 2
const BREW_EXTRA := 20
## Enchanting by hand (a Crafting Term): the Affinity Material it needs, by the enchantment's tier, and the
## progress it takes, as a share of its price (the rest is the material). A focus's is WIS (Lore).
const ENCHANT_QUALITY := {1: "Good", 2: "High", 3: "Amazing"}
const ENCHANT_SHARE := 0.5
const LORE_SKILL := "WIS (Lore)"
## Moving one by hand: a quarter of its price in materials, and a test: MOVE_CLEAN or more it moves, from
## CRAFT_FAILS it moves but the old piece is ruined, under that the materials are lost.
const MOVE_SHARE := 0.25
const MOVE_CLEAN := 15
## Affinity-made: crafted round a material of at least this quality, of an affinity the piece can take.
## The work is the piece's price, or the material's Base Price if that's more.
const AFFINITY_QUALITY := "High"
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
## Prize Fighting: an entry fee; a win pays PURSE coin a level and a Limelight, and a Promotion roll (+1 if they won
## with more than half their health), each Promotion PURSE_STEP more a level; a loss is an Injury.
const ENTRY := 5
const PURSE := 10
const PURSE_STEP := 2
const FIGHT_KEY := "prize_fighting"   ## where its Promotions are kept, beside the Factions'
## Patronage: Limelight spent, then CHA (Poise).
const PATRON_COST := 3
const PATRON_SKILL := "CHA (Poise)"
const PATRON_TWO := 15
const PATRON_THREE := 20
const PATRON_OFFENDS := 10
## Smuggling: as Trade, with the better of these.
const SMUGGLE_SKILLS: Array[String] = ["DEX (Sleight of Hand)", "CHA (Performance)"]
const SMUGGLE_TRIPLE := 20
const SMUGGLE_CAUGHT := 5
const SMUGGLE_SHAME := 2           ## Influence lost when caught, with the stake
## Skulduggery: the better of these.
const SKULK_SKILLS: Array[String] = ["DEX (Stealth)", "PER (Insight)"]
const SECRET_AT := 15
const SKULK_INFLUENCE_AT := 20
const NOTICED_UNDER := 10          ## noticed: a point of Influence
## A secret: let slip in the Noble Quarter for SECRET_INFLUENCE, or sold to the fence for SECRET_COIN a size step.
const SECRET_INFLUENCE := 2
const SECRET_COIN := 10
## What a secret is about: a Faction in town, or the House that rules it.
const SECRETS: Array[String] = [
	"%s's hall master has been skimming the House's tithe.",
	"%s owes the Undercity more than it can ever pay back.",
	"%s paid to have a rival's ledgers burned last winter.",
	"%s is selling to the House's enemies, through a third party.",
	"%s keeps a second set of books, and the House has never seen them.",
]
## Research: the better of these; a finding for every RESEARCH_PER over RESEARCH_FROM.
const RESEARCH_COST := 10
const RESEARCH_SKILLS: Array[String] = ["INT (Knowledge)", "WIS (Lore)"]
const RESEARCH_FROM := 10
const RESEARCH_PER := 5
const STUDIED: Array[String] = ["Enigmas", "Vestiges"]
const STUDY_TOP := "High"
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
		"prize_fighting":
			return ENTRY
		"research":
			return RESEARCH_COST
	return 0


## What a venture or a smuggled load of `stake` hands back.
static func smuggle_return(stake: int, result: int) -> int:
	if result < SMUGGLE_CAUGHT:
		return 0
	return stake * 3 if result >= SMUGGLE_TRIPLE else trade_return(stake, result)


static func patron_influence(result: int) -> int:
	if result >= PATRON_THREE:
		return 3
	if result >= PATRON_TWO:
		return 2
	return -1 if result < PATRON_OFFENDS else 0


static func findings(result: int) -> int:
	return maxi(result - RESEARCH_FROM, 0) / RESEARCH_PER


## A Prize Fighting purse for a hero of this level with this many Promotions.
static func purse(level: int, promotions: int) -> int:
	return (PURSE + PURSE_STEP * promotions) * level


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


## The tier of enchantment a hero can lay in this piece: INT (Crafting), or WIS (Lore) for a focus.
static func enchant_tier(sheet: CharacterSheet, focus: bool) -> int:
	return sheet.skill_tier(LORE_SKILL if focus else CRAFT_SKILL)


static func enchant_skill(id: String) -> String:
	return LORE_SKILL if Enchants.FOCUS.has(id) else CRAFT_SKILL


## The Affinity Material an enchantment wants: {affinity, quality}.
static func enchant_needs(id: String) -> Dictionary:
	var e := Enchants.data(id)
	return {"affinity": String(e.get("affinity", "Any")), "quality": String(ENCHANT_QUALITY[int(e.tier)])}


## The poorest material in these items that an enchantment can be laid with, or {}.
static func enchant_material(id: String, items: Array) -> Dictionary:
	var need := enchant_needs(id)
	var best := {}
	for item: Dictionary in items:
		if item.kind == "material" and (need.affinity == "Any" or item.affinity == need.affinity) \
				and Alchemy.rank(item.quality) >= Alchemy.rank(need.quality) and (best.is_empty() or Alchemy.rank(item.quality) < Alchemy.rank(best.quality)):
			best = item
	return best


## A material a new piece could be made round, Affinity-made: High or better, of an affinity one of its
## enchantments wants. The poorest that will do, or {}.
static func affinity_material(name: String, items: Array) -> Dictionary:
	var wanted: Array[String] = []
	for id in Enchants.fitting(name):
		wanted.append(String(Enchants.data(id).get("affinity", "Any")))
	var best := {}
	for item: Dictionary in items:
		if item.kind == "material" and ("Any" in wanted or item.affinity in wanted) and Alchemy.rank(item.quality) >= Alchemy.rank(AFFINITY_QUALITY) \
				and (best.is_empty() or Alchemy.rank(item.quality) < Alchemy.rank(best.quality)):
			best = item
	return best


## Can this hero take up Alchemy: Trained, with a kit.
static func can_brew(data: Dictionary, pack: Backpack) -> bool:
	return Alchemy.trained(data) and Alchemy.has_kit(pack)


## The potions a Term of Alchemy can make for this hero: up to BREW_ABOVE levels past their own. Brewed oils
## want the cauldron's base: only at the Alchemist's Lab.
static func term_potions(data: Dictionary, lab := false) -> Array[String]:
	var out: Array[String] = []
	var level := int(data.get("sheet", {}).get("level", data.get("level", 1)))
	for id: String in Alchemy.POTIONS:
		if int(Alchemy.POTIONS[id].get("base", 0)) > 0 and not lab:
			continue
		if int(Alchemy.POTIONS[id].level) <= level + BREW_ABOVE:
			out.append(id)
	return out


## What a companion brews on their own: the dearest potion they have the makings of in the pack. {} if none.
static func own_brew(data: Dictionary, pack: Backpack) -> Dictionary:
	if not can_brew(data, pack):
		return {}
	var best := ""
	for id in term_potions(data):
		var stuff := Alchemy.brew_with(id, pack)
		if not stuff.is_empty() and (best.is_empty() or int(Alchemy.POTIONS[id].price) > int(Alchemy.POTIONS[best].price)):
			best = id
	return {} if best.is_empty() else {"id": "alchemy", "potion": best, "own": true}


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
