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
}

## A night's camp off the road. Not a card: it takes the place of one.
const CAMP := {"name": "Abeyance", "tile": "camp",
	"text": "Pull the wagon off the road, eat, rest, and hope nothing finds the fire."}

## Top first. The way home is the same deck backwards.
const DECKS := {"barrow": ["waystone", "fellow_travellers", "rutted_road"]}


static func dc(id: String) -> int:
	return 10 + int(DATA[id].rank)
