class_name Rumours
## What the taverns say about a contract's dungeon: a d6 table each. Some of it is true.
## learn: something the heroes now know, which the dungeon checks ("name": the barrow-king's or the
## seed-keeper's; "door": where the seed vault's door is).

const DATA := {
	"barrow": [
		{"text": "The old king was Harrowmund. The town's named for him. Farmer, warlord, then king, in that order, like the song says.", "learn": "name"},
		{"text": "The rats came out of the mound a week before the dead did. Big as dogs."},
		{"text": "Old Mags the herb-woman saw a black flower on top of the mound, and it wasn't there the next night."},
		{"text": "The dead can't cross running water."},
		{"text": "There's gold down there. The king was buried with all of it."},
		{"text": "Something's eating the dead in the fields. Found bones gnawed clean."},
	],
	"fernhollow": [
		{"text": "Old Wenna kept the seed. Forty years she's kept it, and she'd not leave it for anything.", "learn": "name"},
		{"text": "Fernhollow's dogs ran into town a week ago. They won't go back, not for food, not for anything."},
		{"text": "Wenna kept the chest under the root cellar, behind the old roots. Nobody else knew the way.", "learn": "door"},
		{"text": "There are wolves on the Fernhollow road. They'll leave a wagon be if you throw them something."},
		{"text": "The rats in that cellar were always fat. Throw them food and they'll go about their business."},
		{"text": "The Fernhollow folk dug their cellar into an old cave. There's a pool down there that never freezes."},
	],
	"workings": [
		{"text": "The night shift broke through into a cave with a black flower growing in it. The foreman went in to pick it."},
		{"text": "Carmesi takes a tithe of every ingot. Whatever's down there, the House wants the mine working by the next tithe."},
		{"text": "The deep levels are older than the city. The miners say somebody dug them before there was a Silver City."},
		{"text": "Things in the dark down there hate lamplight. Keep your lamps lit and they'll keep their distance."},
		{"text": "Silver burns the things that came up out of the Workings. The Quarrymasters are paying miners in silver picks."},
		{"text": "The whole night shift is down there alive, waiting to be dug out."},
	],
}
const ROUND := 5
const DC := 12


## The ones not heard yet, as indexes into the contract's table.
static func unheard(contract: String, heard: Array) -> Array[int]:
	var out: Array[int] = []
	for i in DATA.get(contract, []).size():
		if not i in heard:
			out.append(i)
	return out


## Whether any rumour heard taught learn.
static func knows(contract: String, heard: Array, learn: String) -> bool:
	for i: int in heard:
		if DATA[contract][i].get("learn", "") == learn:
			return true
	return false
