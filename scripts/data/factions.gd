class_name Factions
## The guilds, orders and companies of Madai, from the wiki's Factions page. Each buys one type of
## Treasure at the Favoured Price, one at the Reduced Price, refuses one, and pays the Base Price for the rest.
## work: the skills its Faction Work wants; a hero uses the better.
##
## Standing, 0 to 4, is each hero's own and counts in every town with the Faction's hall. Selling,
## the party gets the best Standing among those present. See RANKS.

## A buyer who pays the Base Price for anything.
const MARKET := "market"
## The Undercity's fence: the Reduced Price for anything, no questions asked.
const FENCE := "fence"

const DATA := {
	"mint_wardens": {"name": "The Mint Wardens", "colour": "White", "favours": "Coins", "reduced": "Heirlooms", "rejects": "Luxuries", "work": ["INT (Knowledge)", "PER (Awareness)"]},
	"gallows_court": {"name": "The Gallows Court", "colour": "White", "favours": "Memento Mori", "reduced": "Enigmas", "rejects": "Anomalies", "work": ["PER (Insight)", "STR (Athletics)"]},
	"wardens_of_the_writ": {"name": "Wardens of the Writ", "colour": "White", "favours": "Heirlooms", "reduced": "Luxuries", "rejects": "Memento Mori", "work": ["INT (Knowledge)", "CHA (Oration)"]},
	"honest_scriveners": {"name": "The Honest Scriveners", "colour": "Gold", "favours": "Enigmas", "reduced": "Heirlooms", "rejects": "Anomalies", "work": ["INT (Knowledge)", "DEX (Sleight of Hand)"]},
	"physic_garden": {"name": "The Physic Garden", "colour": "Gold", "favours": "Flora", "reduced": "Stones", "rejects": "Memento Mori", "work": ["INT (Medicine)", "PER (Harvesting)"]},
	"lightkeepers": {"name": "The Lightkeepers", "colour": "Gold", "favours": "Vestiges", "reduced": "Stones", "rejects": "Flora", "work": ["ATT (Divinity)", "CON (Endurance)"]},
	"hearthroot_granges": {"name": "The Hearthroot Granges", "colour": "Jade", "favours": "Flora", "reduced": "Coins", "rejects": "Vestiges", "work": ["INT (Survival)", "WIS (Ancient Customs)"]},
	"ossuary_keepers": {"name": "The Ossuary Keepers", "colour": "Jade", "favours": "Memento Mori", "reduced": "Ornaments", "rejects": "Vestiges", "work": ["ATT (Occultism)", "STR (Athletics)"]},
	"shrinewrights": {"name": "The Shrinewrights", "colour": "Jade", "favours": "Ornaments", "reduced": "Memento Mori", "rejects": "Anomalies", "work": ["INT (Crafting)", "ATT (Divinity)"]},
	"quarrymasters": {"name": "The Quarrymasters' Compact", "colour": "Silver", "favours": "Stones", "reduced": "Enigmas", "rejects": "Heirlooms", "work": ["STR (Athletics)", "INT (Dungeoneering)"]},
	"ironbound_survey": {"name": "The Ironbound Survey", "colour": "Silver", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Flora", "work": ["INT (Dungeoneering)", "PER (Awareness)"]},
	"sealwardens": {"name": "The Sealwardens", "colour": "Silver", "favours": "Vestiges", "reduced": "Memento Mori", "rejects": "Luxuries", "work": ["WIS (Arcana)", "CON (Concentration)"]},
	"tidewatchers": {"name": "The Tidewatchers", "colour": "Teal", "favours": "Coins", "reduced": "Ornaments", "rejects": "Luxuries", "work": ["PER (Awareness)", "STR (Athletics)"]},
	"quiet_order": {"name": "The Quiet Order", "colour": "Teal", "favours": "Enigmas", "reduced": "Anomalies", "rejects": "Coins", "work": ["CON (Concentration)", "WIS (Ancient Customs)"]},
	"anchorites": {"name": "The Anchorites", "colour": "Teal", "favours": "Ornaments", "reduced": "Memento Mori", "rejects": "Coins", "work": ["INT (Knowledge)", "CON (Endurance)"]},
	"counting_house": {"name": "The Counting House", "colour": "Black", "favours": "Coins", "reduced": "Enigmas", "rejects": "Flora", "work": ["INT (Knowledge)", "CHA (Poise)"]},
	"saltway_company": {"name": "The Saltway Company", "colour": "Black", "favours": "Luxuries", "reduced": "Flora", "rejects": "Stones", "work": ["CHA (Oration)", "CON (Endurance)"]},
	"ascendancy": {"name": "The Ascendancy", "colour": "Black", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Heirlooms", "work": ["INT (Use Magic Device)", "WIS (Arcana)"]},
	"starward_society": {"name": "The Starward Society", "colour": "Indigo", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Stones", "work": ["WIS (Arcana)", "INT (Knowledge)"]},
	"lockbreakers": {"name": "The Lockbreakers' Academy", "colour": "Indigo", "favours": "Enigmas", "reduced": "Heirlooms", "rejects": "Ornaments", "work": ["DEX (Sleight of Hand)", "INT (Crafting)"]},
	"grafters": {"name": "The Grafters", "colour": "Indigo", "favours": "Flora", "reduced": "Anomalies", "rejects": "Ornaments", "work": ["INT (Alchemy)", "PER (Harvesting)"]},
	"danse_macabre": {"name": "The Danse Macabre", "colour": "Violet", "favours": "Memento Mori", "reduced": "Luxuries", "rejects": "Ornaments", "work": ["CHA (Performance)", "ATT (Occultism)"]},
	"gilded_heretics": {"name": "The Gilded Heretics", "colour": "Violet", "favours": "Ornaments", "reduced": "Stones", "rejects": "Coins", "work": ["CHA (Oration)", "ATT (Occultism)"]},
	"shardsingers": {"name": "The Shardsingers", "colour": "Violet", "favours": "Stones", "reduced": "Ornaments", "rejects": "Heirlooms", "work": ["CHA (Performance)", "INT (Use Magic Device)"]},
	"red_vigil": {"name": "The Red Vigil", "colour": "Crimson", "favours": "Stones", "reduced": "Coins", "rejects": "Enigmas", "work": ["STR (Athletics)", "PER (Awareness)"]},
	"vendetta": {"name": "The Vendetta", "colour": "Crimson", "favours": "Heirlooms", "reduced": "Coins", "rejects": "Enigmas", "work": ["DEX (Stealth)", "PER (Insight)"]},
	"scarlet_salon": {"name": "The Scarlet Salon", "colour": "Crimson", "favours": "Luxuries", "reduced": "Flora", "rejects": "Enigmas", "work": ["CHA (Poise)", "CHA (Performance)"]},
	"almoners": {"name": "The Almoners", "colour": "Rose", "favours": "Heirlooms", "reduced": "Luxuries", "rejects": "Memento Mori", "work": ["CHA (Poise)", "INT (Medicine)"]},
	"open_table": {"name": "The Open Table", "colour": "Rose", "favours": "Luxuries", "reduced": "Flora", "rejects": "Vestiges", "work": ["CHA (Performance)", "INT (Survival)"]},
	"mending_hands": {"name": "The Mending Hands", "colour": "Rose", "favours": "Vestiges", "reduced": "Anomalies", "rejects": "Stones", "work": ["INT (Medicine)", "PER (Insight)"]},
}

## Standing: what each rank is called, and what it gives on top of the ranks below.
const RANKS: Array[String] = ["Stranger", "Associate", "Agent", "Trusted", "Officer"]
const GIVES: Array[String] = [
	"It buys your Treasure, and that's all.",
	"It offers you contracts.",
	"It buys its reduced Treasure from you at the Base Price.",
	"Free Peaceful Rest in its halls, and its contracts open with two terms.",
	"It buys even what it rejects, at the Reduced Price, and once a visit it backs you as the town would for 5 Influence.",
]
const TOP := 4
const STARTING := 1               ## the Faction a hero has worked for, at creation
const AGENT := 2
const TRUSTED := 3
const OFFICER := 4
## Faction Work: half the better skill's result in coin. A Promotion is 1d4 against PROMOTE_DC, +PROMOTE_STEP for each
## Promotion already won in its work; +1 for every 5 the result beat 10, +1 more for sharing its colour. Each raises Standing.
const WORK_SHARE := 0.5
const PROMOTE_DIE := 4
const PROMOTE_DC := 5
const PROMOTE_STEP := 5
const YIELD_FROM := 10
const YIELD_PER := 5
const AUDIENCE_BONUS := 2         ## an audience with the hall's master: a Promotion roll, this much better


static func id_of(name: String) -> String:
	for id: String in DATA:
		if DATA[id].name == name:
			return id
	return ""


static func rank(standing: int) -> String:
	return RANKS[clampi(standing, 0, TOP)]


## The d4's bonus on a Promotion roll, for a Yield result and whether the hero shares its colour.
static func promotion_bonus(result: int, same_colour: bool) -> int:
	return maxi(result - YIELD_FROM, 0) / YIELD_PER + int(same_colour)


static func promotion_dc(promotions: int) -> int:
	return PROMOTE_DC + PROMOTE_STEP * promotions


static func display_name(buyer: String) -> String:
	if buyer == FENCE:
		return "the fence"
	return "the market" if buyer == MARKET else DATA[buyer].name


## What this buyer pays for a find, or -1 if it won't take it. standing: the seller's with this buyer.
## An Agent gets the Base Price for its reduced type; an Officer the Reduced Price for what it rejects.
static func price(buyer: String, find: Dictionary, standing := 0) -> int:
	var prices: Array = Treasure.PRICES[find.quality]
	if buyer == MARKET:
		return prices[1]
	if buyer == FENCE:
		return prices[0]
	var faction: Dictionary = DATA[buyer]
	if find.type == faction.rejects:
		return prices[0] if standing >= OFFICER else -1
	if find.type == faction.favours:
		return prices[2]
	if find.type == faction.reduced:
		return prices[1] if standing >= AGENT else prices[0]
	return prices[1]


## Who'll buy it: the market first, then the buyers that don't reject its type. standings: buyer -> Standing.
static func offers(find: Dictionary, buyers: Array, standings := {}) -> Array[String]:
	var out: Array[String] = [MARKET]
	for buyer: String in buyers:
		if price(buyer, find, int(standings.get(buyer, 0))) >= 0:
			out.append(buyer)
	return out


## [buyer, price]: the best offer in town. The market always takes it, at Base Price.
static func best_offer(find: Dictionary, buyers: Array, standings := {}) -> Array:
	var best: Array = [MARKET, price(MARKET, find)]
	for buyer: String in buyers:
		var offer := price(buyer, find, int(standings.get(buyer, 0)))
		if offer > best[1]:
			best = [buyer, offer]
	return best
