class_name JourneyCards
## Overworld cards from the wiki's biome pages, and how a contract's deck is dealt from them. Each card is
## one 8-hour leg of road, and a small 3D area to walk through (tile: scenes/tiles/road/<tile>.tscn).
## A Road Card turns up in any biome, so it has a place in each look (forest_tile: in the woods,
## mountain_tile: up in the Goathorns). Only Road Cards with a mountain_tile turn up on a Mountain road.
## Only the cards here are playable so far.

const SUIT_COLOR := {"Threat": Color("c2452d"), "Hazard": Color("d0a040"), "Wayfarer": Color("6fa8d0"), "Wonder": Color("9fc08a")}

const DATA := {
	"waystone": {"name": "Waystone", "suit": "Wonder", "rank": 2, "biome": "Grasslands", "tile": "waystone",
		"text": "A standing stone at a crossroads, carved with the marks of every caravan that passed.",
		"how": "Read the marks (INT Knowledge) to see the next two cards and choose their order."},
	"fellow_travellers": {"name": "Fellow Travellers", "suit": "Wayfarer", "rank": 1, "biome": "Road", "tile": "travellers", "forest_tile": "travellers_forest",
		"mountain_tile": "travellers_mountain",
		"text": "A family of tinkers with a painted cart, heading the same way.",
		"how": "Pass them by, or stop and talk. Friendly travellers share the road and trade."},
	"rutted_road": {"name": "Rutted Road", "suit": "Hazard", "rank": 2, "biome": "Road", "tile": "rutted_road", "forest_tile": "rutted_road_forest",
		"mountain_tile": "rutted_road_mountain",
		"text": "The road ahead is washed out, with ruts as deep as a wagon wheel.",
		"how": "Go slow and lose eight hours, or push on and risk an axle."},
	# --- The Wolfswood ---
	"crossroads_shrine": {"name": "Crossroads Shrine", "suit": "Wonder", "rank": 1, "biome": "Road", "tile": "crossroads_shrine_field", "forest_tile": "crossroads_shrine",
		"text": "A weathered shrine to a god nobody here remembers.",
		"how": "Leave an offering of Treasure to be healed and rested. One of you can pray: the shrine shows the next card."},
	"deadfall": {"name": "Deadfall", "suit": "Hazard", "rank": 3, "biome": "Forest", "tile": "deadfall",
		"text": "A storm has brought down half the forest across the road.",
		"how": "Clear the road (Stuck, unless someone swings the axe well), or drive round through the trees and risk the wagon."},
	"woodcutters_camp": {"name": "Woodcutters' Camp", "suit": "Wayfarer", "rank": 1, "biome": "Forest", "tile": "woodcutters",
		"text": "Smoke, axes, and people who know these woods.",
		"how": "Stop and talk. Friendly woodcutters sell Camp Supplies and tell you what's ahead."},
	"wolf_pack": {"name": "Wolf Pack", "suit": "Threat", "rank": 3, "biome": "Forest", "tile": "wolf_pack",
		"text": "Howls behind the caravan at dusk. Then howls ahead of it.",
		"how": "Fight them, defend the wagon, run for it, or throw them food. Kill or feed them and they leave you be for the whole trip."},
	"the_grove": {"name": "The Grove", "suit": "Wonder", "rank": 3, "biome": "Forest", "tile": "grove",
		"text": "A clearing of impossibly old trees, quiet as a held breath.",
		"how": "Rest here: it counts as a night's camp, nothing finds you, and the Profile drops by 3. A Leyline runs here: Primordial casters get all their mana back."},
	"webbed_hollow": {"name": "Webbed Hollow", "suit": "Threat", "rank": 4, "biome": "Forest", "tile": "webbed_hollow",
		"text": "The path runs under a ceiling of grey silk.",
		"how": "Fight the spiders or defend the wagon. Someone who spots the webs in time (PER Awareness) can take the wagon round: Stuck instead."},
	"collectors": {"name": "Collectors", "suit": "Threat", "rank": 4, "biome": "Road", "tile": "waystone", "forest_tile": "waystone_forest", "debt": true,
		"text": "Riders at the waystone, waiting. They have your names on a list, and what you owe.",
		"how": "Fight them, or defend the wagon and let them take what you owe. You can't outrun them: they know your road. Pay in full and they ride off."},
	"tangled_trails": {"name": "Tangled Trails", "suit": "Hazard", "rank": 4, "biome": "Forest", "tile": "tangled_trails",
		"text": "The road ahead splits into a dozen deer paths, and every tree looks like the last one.",
		"how": "Blaze a trail and lose eight hours, or pick a path (INT Survival, harder at night) and risk getting Lost."},
	# --- Grasslands ---
	"burned_farmsteads": {"name": "Burned Farmsteads", "suit": "Hazard", "rank": 2, "biome": "Grasslands", "tile": "farmsteads",
		"text": "Black fields, empty houses, and crows. Soldiers passed through.",
		"how": "Pass by, or search the ruins (PER Investigation) for Camp Supplies and an Heirloom. Someone sees you either way: Profile +1."},
	"swollen_ford": {"name": "Swollen Ford", "suit": "Hazard", "rank": 4, "biome": "Grasslands", "tile": "ford",
		"text": "The river was knee-deep this morning. Now it's brown and fast.",
		"how": "Wait for it to drop and lose eight hours, or ford it (Mobility) and risk the wagon and its load."},
	"battlefield": {"name": "Battlefield", "suit": "Wonder", "rank": 4, "biome": "Grasslands", "tile": "battlefield",
		"text": "Broken banners and bones, from a war nobody's finished.",
		"how": "Search it (PER Investigation) for Heirlooms and Coins, a Memento Mori on 20 or more. At night its dead get up to defend it."},
	"market_town": {"name": "Market Town", "suit": "Wayfarer", "rank": 1, "biome": "Grasslands", "tile": "market",
		"text": "A little town having its market day.",
		"how": "Buy supplies and light, sell Treasure, hire Crew. Resting here counts as a night's camp, but people talk: Profile +1."},
	"lion_pride": {"name": "Lion Pride", "suit": "Threat", "rank": 4, "biome": "Grasslands", "tile": "pride",
		"text": "The long grass moves against the wind.",
		"how": "Fight two lions, defend the wagon, or run. By day the pride sleeps: a DEX (Stealth) test gets the wagon past."},
	"centaur_herd": {"name": "Centaur Herd", "suit": "Wayfarer", "rank": 3, "biome": "Grasslands", "tile": "herd",
		"text": "Hoofbeats, then riders who are also the horses.",
		"how": "Their grazing land: pay a toll of 30 Camp Supplies, or roll their mood. Hostile, they drive you off: fight, or lose the toll and get Lost."},
	"griffon_hunt": {"name": "Griffon Hunt", "suit": "Threat", "rank": 5, "biome": "Grasslands", "tile": "outcrop",
		"text": "A shadow crosses the caravan, then comes round again.",
		"how": "A griffon wants your horses. Fight it as it dives, defend the wagon, or run."},
	# --- The Wolfswood, batch 2 ---
	"thing_in_the_wolfswood": {"name": "The Thing in the Wolfswood", "suit": "Threat", "rank": 6, "biome": "Forest", "tile": "silent_wood",
		"text": "The birds stop singing, all at once.",
		"how": "A werewolf and two wolves. Fight (only silver or magic bites deep), defend the wagon, or run. By day it only watches."},
	"unicorn_sighting": {"name": "Unicorn Sighting", "suit": "Wonder", "rank": 5, "biome": "Forest", "tile": "spring",
		"text": "White, at the edge of the trees, watching.",
		"how": "Go to it quietly. If it's friendly, it heals one of you and lifts every disease and curse."},
	# --- Road Cards: any biome ---
	"bandit_ambush": {"name": "Bandit Ambush", "suit": "Threat", "rank": 3, "biome": "Road", "tile": "ambush", "forest_tile": "ambush_forest",
		"mountain_tile": "ambush_mountain",
		"text": "A tree across the road, and figures stepping out from behind it.",
		"how": "They roll their mood first: wary, they'll take a toll. Otherwise fight, defend the wagon, or run."},
	"bloom_seep": {"name": "Bloom Seep", "suit": "Hazard", "rank": 5, "biome": "Road", "tile": "seep", "forest_tile": "seep_forest",
		"text": "The grass turns grey and the air tastes of rust. The Bloom has broken through across the road.",
		"how": "Go round (eight hours, Profile +1), rush through (Mobility; the Blight and the crew at risk), or banish it."},
	"gatestorm": {"name": "Gatestorm", "suit": "Hazard", "rank": 6, "biome": "Road", "tile": "gatestorm", "forest_tile": "gatestorm_forest",
		"text": "On the horizon the sky splits, and something else's weather pours through, heading your way.",
		"how": "Take shelter and lose eight hours, race it (Mobility), or chase it for what it leaves behind."},
	"house_patrol": {"name": "House Patrol", "suit": "Wayfarer", "rank": 4, "biome": "Road", "tile": "patrol", "forest_tile": "patrol_forest",
		"mountain_tile": "patrol_mountain",
		"text": "Riders in House colours, wanting to see your papers.",
		"how": "Their mood decides: waved through, a toll or a search, or an arrest. Fighting them makes that House an enemy."},
	"toll_bridge": {"name": "Toll Bridge", "suit": "Wayfarer", "rank": 2, "biome": "Road", "tile": "bridge", "forest_tile": "bridge_forest",
		"text": "The only bridge for miles, and a man in a chair in the middle of it.",
		"how": "Pay 10 coin for the wagon, or ford the river below (Mobility) and risk the Camp Supplies."},
	# --- The Goathorns: the Mountain road ---
	"loose_scree": {"name": "Loose Scree", "suit": "Hazard", "rank": 5, "biome": "Mountain", "tile": "scree",
		"text": "Above the road, a whole slope of broken red rock, shifting and ticking in the sun.",
		"how": "Creep under it one at a time (Stuck), or rush past (Mobility). If it comes down, everyone dodges or is crushed."},
	"narrow_pass": {"name": "The Narrow Pass", "suit": "Hazard", "rank": 4, "biome": "Mountain", "tile": "ledge",
		"text": "The road shrinks to a shelf of rock hardly wider than the wagon, and a long drop beside it.",
		"how": "Go the long way round (Stuck), or take the ledge (Mobility, with advantage for Climbing Gear) and risk cargo and a horse."},
	"razorhail": {"name": "Razorhail", "suit": "Hazard", "rank": 6, "biome": "Mountain", "tile": "razorhail",
		"text": "Bruise-coloured cloud sits in the next pass, and what falls out of it cuts.",
		"how": "Wait for it to move on (Stuck), or cross (Mobility). Caught in it, everyone is cut and bleeds."},
	"ogre_raiders": {"name": "Ogre Raiders", "suit": "Threat", "rank": 4, "biome": "Mountain", "tile": "ogre_camp",
		"text": "Goat bones by the road, cracked for the marrow. Something big has been eating well.",
		"how": "An ogre (a troll, if the Profile is high). It may take Camp Supplies and go. Otherwise fight, defend the wagon, or run."},
	"giants_toll": {"name": "Giant's Toll", "suit": "Wayfarer", "rank": 6, "biome": "Mountain", "tile": "giants_toll",
		"text": "A boulder across the pass, and someone the size of a house sitting on it.",
		"how": "The giant owns the pass: pay its toll in coin or a Luxury, or try its mood. Angry, it throws rocks."},
	"wyvern_ledge": {"name": "Wyvern's Ledge", "suit": "Threat", "rank": 6, "biome": "Mountain", "tile": "wyvern_ledge",
		"text": "Bones on the rocks under a cliff, and a nest of them on a ledge high above.",
		"how": "A wyvern. Fight it as it dives, defend the wagon, or run. At twilight it's out hunting: sneak past."},
	"mountain_hermitage": {"name": "Mountain Hermitage", "suit": "Wonder", "rank": 2, "biome": "Mountain", "tile": "hermitage",
		"text": "A monastery cut into the cliff, and a bell ringing somewhere inside it.",
		"how": "The monks give you a night's rest and quiet the road: Profile -2. Rested, one of you can retrain a Talent with them."},
	"pegasus_aerie": {"name": "Pegasus Aerie", "suit": "Wonder", "rank": 5, "biome": "Mountain", "tile": "aerie",
		"text": "White wings on the peak above the road.",
		"how": "One of you can climb up and try to win one over (INT (Animal Handling), at disadvantage). It takes eight hours, and a failure is a kick."},
}

## A night's camp off the road. Not a card: it takes the place of one. Its tile is the road's own.
## What an unknown card is called: only its land, the same for every card there, so the name gives nothing away.
const COVER := {"Road": "The open road", "Forest": "A forest path", "Grasslands": "Grassland track", "Mountain": "A mountain pass"}
const COVER_TEXT := {"Road": "The road runs on ahead. Whatever waits along it, you'll find out when you get there.",
	"Forest": "The path winds in under the trees. You can't see far.",
	"Grasslands": "Long grass either side of the track, and the wind in it.",
	"Mountain": "The road climbs between the rocks, and the next bend hides what's past it."}


static func cover(id: String) -> String:
	return String(COVER.get(String(DATA[id].biome), "The road ahead"))


const CAMP := {"name": "Abeyance", "tile": "camp",
	"text": "Pull the wagon off the road, eat, rest, and hope nothing finds the fire."}
const CAMP_TILE := {"fernhollow": "forest_camp", "climb": "mountain_camp", "workings": "mountain_camp"}
## What finds a camp in the night, by contract.
const RAIDERS := {"fernhollow": ["wolf", "wolf", "wolf"], "climb": ["orc_raider", "orc_raider"], "workings": ["orc_raider", "orc_raider"]}

## Each contract's road: the biome it crosses and how many cards long it is. "between": the road between the towns.
## "climb": a road between the towns that goes up to the Silver City, in the Goathorns.
const BIOME := {"barrow": "Grasslands", "fernhollow": "Forest", "between": "Grasslands", "climb": "Mountain", "workings": "Mountain"}
const LENGTH := {"barrow": 3, "fernhollow": 4, "between": 3, "climb": 4, "workings": 3}
## About a third of a deck is Road Cards, the rest the biome's (the wiki's two-thirds and one-third).
const ROAD_SHARE := 1.0 / 3.0
## Market Town: what's for sale, and what a hand costs.
const MARKET_SUPPLIES := 50
const MARKET_SUPPLIES_PRICE := 20
const MARKET_LIGHT_PRICE := 5
const MARKET_CREW_PRICE := 10
const TOLL := 10                 ## coin a wagon, at the Toll Bridge
const TOLL_LOSS := 20            ## Camp Supplies lost to a failed ford under the bridge
const FARM_SUPPLIES := 30
const BANDITS := 4               ## at an ambush
const BANDIT_TOLL := 50          ## coin, or BANDIT_TOLL_SUPPLIES Camp Supplies, to wary bandits
const BANDIT_TOLL_SUPPLIES := 30
const BATTLE_DEAD := Vector2i(2, 5)  ## 1d4+1 skeletons at night
const MEMENTO_ON := 20
const BLIGHT := 0.2              ## a share of health the Blight holds back until camp (Blighted 2)
const STORM_DIE := 10            ## 2d10 Shock to each hero racing a Gatestorm
const STORM_FIND := 5            ## a d6 of this or more: the storm leaves something behind
const LIONS := 2
const PRIDE_LOSS := 20           ## Camp Supplies, with the horse, when the lions get to the wagon
const CENTAURS := 3
const CENTAUR_TOLL := 30         ## Camp Supplies
const PATROL := ["house_soldier", "house_soldier", "house_soldier", "house_soldier", "hound", "hound"]
const PATROL_TOLL := 25
const PATROL_FINE := 50          ## to have an arrest dropped
const THING := ["werewolf", "wolf", "wolf"]
const THING_CREW := 2            ## lost when it gets to the wagon
const SCREE_DC := 15             ## each hero's DEX save when the scree comes down
const SCREE_DIE := 10            ## 3d10 Crush to each who fails
const SCREE_DICE := 3
const LEDGE_CARGO := 2           ## over the edge with a horse, on a failed ledge
const HAIL_DIE := 8              ## 2d8 Slash to each hero caught in the Razorhail, and Bleeding
const HAIL_DICE := 2
const HAIL_BLEED := 6.0          ## seconds of Bleeding
const OGRE_BRIBE := 40           ## Camp Supplies a wary ogre goes away with; lost to it if it reaches the wagon
const TROLL_AT := 8              ## Profile at which the raider is a troll
const GIANT_TOLL := 100          ## coin, or a Luxury
const GIANT_DIE := 8
const GIANT_DAMAGE := 3          ## Armor lost when its rocks get through
const KICK_DIE := 8              ## 2d8 Crush: a pegasus kick
const KICK_DICE := 2
const HERMITAGE_QUIET := 2       ## Profile lowered at the Hermitage
const CLIMBING_GEAR := 25        ## coin, at an outfitter: advantage on the Narrow Pass
## Who holds each road (the wiki's Great Houses): their soldiers patrol it.
const HOUSE := {"barrow": "Oakenhart", "between": "Oakenhart", "fernhollow": "Umber", "climb": "Carmesi", "workings": "Carmesi"}
const HOUSE_COLOURS := {"Oakenhart": [Color("3a5a2a"), Color("d8c070")], "Umber": [Color("4a3424"), Color("9a2a22")],
	"Carmesi": [Color("a8322c"), Color("e8c45a")]}
## Bloom-touched spoils a unicorn won't come near.
const BLOOM_AFFINITIES: Array[String] = ["Void", "Umbra"]


## A road's deck, dealt from its seed: Road Cards and the biome's, no card twice, the debt's own cards left out.
## length: how many cards, or -1 for the contract's own (a board job's is set by its rank).
static func deal(contract: String, rng: RandomNumberGenerator, cards := -1) -> Array[String]:
	var length: int = cards if cards > 0 else LENGTH.get(contract, 3)
	var roads := roundi(length * ROAD_SHARE)
	var land := String(BIOME.get(contract, "Grasslands"))
	var road_pool := road_cards(land)
	var land_pool := biome(land)
	var out: Array[String] = []
	for k in length:
		var pool := road_pool if k < roads else land_pool
		if pool.is_empty():
			pool = land_pool if k < roads else road_pool
		if pool.is_empty():
			break
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	for k in range(out.size() - 1, 0, -1):  # shuffled, so the Road Cards aren't always first
		var other := rng.randi_range(0, k)
		var held := out[k]
		out[k] = out[other]
		out[other] = held
	return out


## The biome a card is in on this road: its own, or for a Road Card, the biome the road crosses.
static func biome_of(id: String, contract := "") -> String:
	var own := String(DATA.get(id, {}).get("biome", ""))
	if own != "Road":
		return own
	if contract == "" and Run.journey:
		contract = Run.journey.contract
	return String(BIOME.get(contract, "Grasslands"))


## The card's place, in the look of the country it's in.
static func tile_for(id: String, look: String) -> String:
	var data: Dictionary = DATA[id]
	if look == "mountain":
		return String(data.get("mountain_tile", data.tile))
	return String(data.get("forest_tile", data.tile)) if look == "forest" else String(data.tile)


## The Road Cards that can turn up in a biome: up a mountain, only those with a place up there.
static func road_cards(land: String) -> Array[String]:
	var out := biome("Road")
	if land == "Mountain":
		out.assign(out.filter(func(id: String) -> bool: return DATA[id].has("mountain_tile")))
	return out


static func dc(id: String) -> int:
	return 10 + int(DATA[id].rank)


static func camp_tile(contract: String) -> String:
	return CAMP_TILE.get(contract, CAMP.tile)


## Every card of a biome: where a side path's face-down card comes from. Never the debt's own cards.
static func biome(name: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in DATA:
		if DATA[id].biome == name and not DATA[id].get("debt", false):
			out.append(id)
	return out
