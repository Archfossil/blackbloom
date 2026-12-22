class_name Factions
## The guilds, orders and companies of Madai, from the wiki's Factions page. Each buys one type of
## Treasure at the Favoured Price, one at the Reduced Price, refuses one, and pays the Base Price for the rest.
## Standing, contracts and Alignment come with the town.

## A buyer who pays the Base Price for anything.
const MARKET := "market"

const DATA := {
	"mint_wardens": {"name": "The Mint Wardens", "colour": "White", "favours": "Coins", "reduced": "Heirlooms", "rejects": "Luxuries"},
	"gallows_court": {"name": "The Gallows Court", "colour": "White", "favours": "Memento Mori", "reduced": "Enigmas", "rejects": "Anomalies"},
	"wardens_of_the_writ": {"name": "Wardens of the Writ", "colour": "White", "favours": "Heirlooms", "reduced": "Luxuries", "rejects": "Memento Mori"},
	"honest_scriveners": {"name": "The Honest Scriveners", "colour": "Gold", "favours": "Enigmas", "reduced": "Heirlooms", "rejects": "Anomalies"},
	"physic_garden": {"name": "The Physic Garden", "colour": "Gold", "favours": "Flora", "reduced": "Stones", "rejects": "Memento Mori"},
	"lightkeepers": {"name": "The Lightkeepers", "colour": "Gold", "favours": "Vestiges", "reduced": "Stones", "rejects": "Flora"},
	"hearthroot_granges": {"name": "The Hearthroot Granges", "colour": "Jade", "favours": "Flora", "reduced": "Coins", "rejects": "Vestiges"},
	"ossuary_keepers": {"name": "The Ossuary Keepers", "colour": "Jade", "favours": "Memento Mori", "reduced": "Ornaments", "rejects": "Vestiges"},
	"shrinewrights": {"name": "The Shrinewrights", "colour": "Jade", "favours": "Ornaments", "reduced": "Memento Mori", "rejects": "Anomalies"},
	"quarrymasters": {"name": "The Quarrymasters' Compact", "colour": "Silver", "favours": "Stones", "reduced": "Enigmas", "rejects": "Heirlooms"},
	"ironbound_survey": {"name": "The Ironbound Survey", "colour": "Silver", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Flora"},
	"sealwardens": {"name": "The Sealwardens", "colour": "Silver", "favours": "Vestiges", "reduced": "Memento Mori", "rejects": "Luxuries"},
	"tidewatchers": {"name": "The Tidewatchers", "colour": "Teal", "favours": "Coins", "reduced": "Ornaments", "rejects": "Luxuries"},
	"quiet_order": {"name": "The Quiet Order", "colour": "Teal", "favours": "Enigmas", "reduced": "Anomalies", "rejects": "Coins"},
	"anchorites": {"name": "The Anchorites", "colour": "Teal", "favours": "Ornaments", "reduced": "Memento Mori", "rejects": "Coins"},
	"counting_house": {"name": "The Counting House", "colour": "Black", "favours": "Coins", "reduced": "Enigmas", "rejects": "Flora"},
	"saltway_company": {"name": "The Saltway Company", "colour": "Black", "favours": "Luxuries", "reduced": "Flora", "rejects": "Stones"},
	"ascendancy": {"name": "The Ascendancy", "colour": "Black", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Heirlooms"},
	"starward_society": {"name": "The Starward Society", "colour": "Indigo", "favours": "Anomalies", "reduced": "Vestiges", "rejects": "Stones"},
	"lockbreakers": {"name": "The Lockbreakers' Academy", "colour": "Indigo", "favours": "Enigmas", "reduced": "Heirlooms", "rejects": "Ornaments"},
	"grafters": {"name": "The Grafters", "colour": "Indigo", "favours": "Flora", "reduced": "Anomalies", "rejects": "Ornaments"},
	"danse_macabre": {"name": "The Danse Macabre", "colour": "Violet", "favours": "Memento Mori", "reduced": "Luxuries", "rejects": "Ornaments"},
	"gilded_heretics": {"name": "The Gilded Heretics", "colour": "Violet", "favours": "Ornaments", "reduced": "Stones", "rejects": "Coins"},
	"shardsingers": {"name": "The Shardsingers", "colour": "Violet", "favours": "Stones", "reduced": "Ornaments", "rejects": "Heirlooms"},
	"red_vigil": {"name": "The Red Vigil", "colour": "Crimson", "favours": "Stones", "reduced": "Coins", "rejects": "Enigmas"},
	"vendetta": {"name": "The Vendetta", "colour": "Crimson", "favours": "Heirlooms", "reduced": "Coins", "rejects": "Enigmas"},
	"scarlet_salon": {"name": "The Scarlet Salon", "colour": "Crimson", "favours": "Luxuries", "reduced": "Flora", "rejects": "Enigmas"},
	"almoners": {"name": "The Almoners", "colour": "Rose", "favours": "Heirlooms", "reduced": "Luxuries", "rejects": "Memento Mori"},
	"open_table": {"name": "The Open Table", "colour": "Rose", "favours": "Luxuries", "reduced": "Flora", "rejects": "Vestiges"},
	"mending_hands": {"name": "The Mending Hands", "colour": "Rose", "favours": "Vestiges", "reduced": "Anomalies", "rejects": "Stones"},
}


static func display_name(buyer: String) -> String:
	return "the market" if buyer == MARKET else DATA[buyer].name


## What this buyer pays for a find, or -1 if it won't take it.
static func price(buyer: String, find: Dictionary) -> int:
	var prices: Array = Treasure.PRICES[find.quality]
	if buyer == MARKET:
		return prices[1]
	var faction: Dictionary = DATA[buyer]
	if find.type == faction.rejects:
		return -1
	if find.type == faction.favours:
		return prices[2]
	if find.type == faction.reduced:
		return prices[0]
	return prices[1]


## Who'll buy it: the market first, then the buyers that don't reject its type.
static func offers(find: Dictionary, buyers: Array) -> Array[String]:
	var out: Array[String] = [MARKET]
	for buyer: String in buyers:
		if price(buyer, find) >= 0:
			out.append(buyer)
	return out


## [buyer, price]: the best offer in town. The market always takes it, at Base Price.
static func best_offer(find: Dictionary, buyers: Array) -> Array:
	var best: Array = [MARKET, price(MARKET, find)]
	for buyer: String in buyers:
		if price(buyer, find) > best[1]:
			best = [buyer, price(buyer, find)]
	return best
