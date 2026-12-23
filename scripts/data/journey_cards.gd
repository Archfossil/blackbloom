class_name JourneyCards
## Overworld cards from the wiki's biome pages, and the decks the contracts use. Each card is one
## 8-hour leg of road, and a small 3D area to walk through (tile: scenes/tiles/road/<tile>.tscn).
## Only the cards here are playable so far.

const SUIT_COLOR := {"Threat": Color("c2452d"), "Hazard": Color("d0a040"), "Wayfarer": Color("6fa8d0"), "Wonder": Color("9fc08a")}

const DATA := {
	"waystone": {"name": "Waystone", "suit": "Wonder", "rank": 2, "biome": "Grasslands", "tile": "waystone",
		"text": "A standing stone at a crossroads, carved with the marks of every caravan that passed.",
		"how": "Read the marks (INT Knowledge) to see the next two cards and choose their order."},
	"fellow_travellers": {"name": "Fellow Travellers", "suit": "Wayfarer", "rank": 1, "biome": "Road", "tile": "travellers",
		"text": "A family of tinkers with a painted cart, heading the same way.",
		"how": "Pass them by, or stop and talk. Friendly travellers share the road and trade."},
	"rutted_road": {"name": "Rutted Road", "suit": "Hazard", "rank": 2, "biome": "Road", "tile": "rutted_road",
		"text": "The road ahead is washed out, with ruts as deep as a wagon wheel.",
		"how": "Go slow and lose eight hours, or push on and risk an axle."},
	# --- The Wolfswood ---
	"crossroads_shrine": {"name": "Crossroads Shrine", "suit": "Wonder", "rank": 1, "biome": "Forest", "tile": "crossroads_shrine",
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
	"the_grove": {"name": "The Grove", "suit": "Wonder", "rank": 3, "biome": "Forest", "tile": "grove", "side": true,
		"text": "A clearing of impossibly old trees, quiet as a held breath.",
		"how": "Rest here: it counts as a night's camp, nothing finds you, and the Profile drops by 3."},
	"webbed_hollow": {"name": "Webbed Hollow", "suit": "Threat", "rank": 4, "biome": "Forest", "tile": "webbed_hollow", "side": true,
		"text": "The path runs under a ceiling of grey silk.",
		"how": "Fight the spiders or defend the wagon. Someone who spots the webs in time (PER Awareness) can take the wagon round: Stuck instead."},
	"collectors": {"name": "Collectors", "suit": "Threat", "rank": 4, "biome": "Road", "tile": "waystone", "debt": true,
		"text": "Riders at the waystone, waiting. They have your names on a list, and what you owe.",
		"how": "Fight them, or defend the wagon and let them take what you owe. You can't outrun them: they know your road. Pay in full and they ride off."},
	"tangled_trails": {"name": "Tangled Trails", "suit": "Hazard", "rank": 4, "biome": "Forest", "tile": "tangled_trails", "side": true,
		"text": "The road ahead splits into a dozen deer paths, and every tree looks like the last one.",
		"how": "Blaze a trail and lose eight hours, or pick a path (INT Survival, harder at night) and risk getting Lost."},
}

## A night's camp off the road. Not a card: it takes the place of one. Its tile is the road's own.
const CAMP := {"name": "Abeyance", "tile": "camp",
	"text": "Pull the wagon off the road, eat, rest, and hope nothing finds the fire."}
const CAMP_TILE := {"fernhollow": "forest_camp"}
## What finds a camp in the night, by contract.
const RAIDERS := {"fernhollow": ["wolf", "wolf", "wolf"]}

## Top first. The way home is the same deck backwards.
const DECKS := {"barrow": ["waystone", "fellow_travellers", "rutted_road"],
	"fernhollow": ["crossroads_shrine", "deadfall", "woodcutters_camp", "wolf_pack"],
	"between": ["fellow_travellers", "waystone", "rutted_road"]}  # the road between the towns
## The side paths a road offers: set the next card aside, choose one of two of these, then a third card
## face down. On the way home the side cards are passed instead of the one skipped.
const SIDES := {"fernhollow": ["the_grove", "webbed_hollow", "tangled_trails"]}


static func dc(id: String) -> int:
	return 10 + int(DATA[id].rank)


static func camp_tile(contract: String) -> String:
	return CAMP_TILE.get(contract, CAMP.tile)


## Every card of a biome: where a side path's face-down card comes from.
static func biome(name: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in DATA:
		if DATA[id].biome == name:
			out.append(id)
	return out
