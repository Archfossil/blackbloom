class_name Rumours
## What the taverns say about a contract's dungeon: a d6 table each. Some of it is true.
## learn: something the heroes now know, which the dungeon checks ("name": the barrow-king's).

const DATA := {
	"barrow": [
		{"text": "The old king was Harrowmund. The town's named for him. Farmer, warlord, then king, in that order, like the song says.", "learn": "name"},
		{"text": "The rats came out of the mound a week before the dead did. Big as dogs."},
		{"text": "Old Mags the herb-woman saw a black flower on top of the mound, and it wasn't there the next night."},
		{"text": "The dead can't cross running water."},
		{"text": "There's gold down there. The king was buried with all of it."},
		{"text": "Something's eating the dead in the fields. Found bones gnawed clean."},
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
