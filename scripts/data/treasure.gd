class_name Treasure
## The ten types of Treasure and their five qualities, from the wiki's Treasure Types page.
## A find is {name, type, quality}. What it fetches depends on who buys it: see Factions.

const TYPES: Array[String] = ["Anomalies", "Coins", "Enigmas", "Flora", "Heirlooms",
	"Luxuries", "Memento Mori", "Ornaments", "Stones", "Vestiges"]
const QUALITIES: Array[String] = ["Junk", "Low", "Good", "High", "Amazing"]
## quality: [reduced, base, favoured]
const PRICES := {
	"Junk": [0, 5, 10], "Low": [10, 25, 50], "Good": [25, 50, 100], "High": [50, 100, 200], "Amazing": [100, 250, 500],
}

## What turns up in a dungeon chest, by type. Plain words; the quality says how fine it is.
const NAMES := {
	"Anomalies": ["a humming brass sphere", "a lens that shows the wrong room", "a cold metal seed"],
	"Coins": ["a purse of old square coins", "a string of pierced coppers", "a tray of coins from a dead realm"],
	"Enigmas": ["a puzzle box", "a map of a coast nobody knows", "a cipher wheel"],
	"Flora": ["a jar of black seed", "a bundle of dried night-bloom", "a twist of root that smells of rain"],
	"Heirlooms": ["a silver goblet", "a family crest on a chain", "a sealed deed"],
	"Luxuries": ["a bolt of dyed silk", "a sealed jar of spice", "a cask of salt"],
	"Memento Mori": ["a carved skull", "a bone reliquary", "a mourning ring"],
	"Ornaments": ["a bronze icon", "a censer", "a saint's hand in a glass case"],
	"Stones": ["an uncut gem", "a block of veined marble", "a handful of featherstone"],
	"Vestiges": ["a rune-scored plate", "an engine fragment", "a warding nail"],
}
const FINE := {"Junk": "a broken ", "Low": "", "Good": "", "High": "a fine ", "Amazing": "a priceless "}


static func base_price(quality: String) -> int:
	return PRICES[quality][1]


## Junk is common in a quiet dungeon. Good, High and Amazing pieces turn up as it wakes.
static func quality_for(rng: RandomNumberGenerator, tension: float) -> String:
	var roll := rng.randf() * 100.0 + tension * 0.6
	if roll < 15.0:
		return "Junk"
	if roll < 75.0:
		return "Low"
	if roll < 112.0:
		return "Good"
	if roll < 142.0:
		return "High"
	return "Amazing"


## A quality this many steps finer, Amazing at most.
static func better(quality: String, steps: int) -> String:
	return QUALITIES[clampi(QUALITIES.find(quality) + steps, 0, QUALITIES.size() - 1)]


## [name, type, quality]
## of_type: one of TYPES, for a find that always holds that kind of thing (a grave's Heirloom); "" for any.
## finer: steps of quality on top (a hard board job's chests).
static func roll(rng: RandomNumberGenerator, tension: float, of_type := "", finer := 0) -> Array:
	var type := of_type if of_type != "" else TYPES[rng.randi_range(0, TYPES.size() - 1)]
	var quality := better(quality_for(rng, tension), finer)
	var names: Array = NAMES[type]
	var noun: String = names[rng.randi_range(0, names.size() - 1)]
	if not FINE[quality].is_empty():
		noun = FINE[quality] + noun.split(" ", true, 1)[1]
	return [noun.substr(0, 1).to_upper() + noun.substr(1), type, quality]
