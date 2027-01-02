class_name Signs
## Before you meet a pack, the room next to theirs says something's there. Everyone gets a vague sign.
## A good PER (Awareness) roll tells how many and what they're doing, and the right lore names them.

const DC := 12
const EVERY := 2.0                ## seconds between signs, so two never crowd each other
const NEAR := 2.0                 ## metres between two rooms' walls that still makes them neighbours
const INK := Color("b8b09a")
const SPOTTING := "PER (Awareness)"

## What's left about where they live, when nothing they're doing carries.
const TRACES := {
	"goblin": "scratched tallies on the wall, at knee height", "bandit": "pipe smoke, not long gone",
	"orc": "a voice saying the same few words, over and over", "rat": "droppings, and rope chewed through",
	"undead": "cold air that smells of turned earth", "ooze": "a stretch of floor eaten smooth",
	"wolf": "a strong animal musk", "spider": "a thread across the way, and another behind it",
	"workings": "slow steps, all in time", "crypt": "cold air that smells of turned earth",
	"wildwood": "roots across the floor, and one of them moves",
}
const ANY_TRACE := "fresh marks on the floor"
## Which lore names a people. Anyone not here is INT (Dungeoneering)'s business.
const LORE := {
	"rat": "INT (Survival)", "wolf": "INT (Survival)", "spider": "INT (Survival)", "lion": "INT (Survival)", "griffon": "INT (Survival)",
	"undead": "ATT (Occultism)", "ooze": "ATT (Occultism)", "orc": "ATT (Occultism)", "workings": "ATT (Occultism)",
	"crypt": "ATT (Occultism)", "wildwood": "ATT (Occultism)", "wight": "ATT (Occultism)",
}


static func vague(pack: Pack) -> String:
	var heard: String = Doings.of(pack).heard
	return heard if heard != "" else String(TRACES.get(pack.race, ANY_TRACE))


static func how_many(count: int) -> String:
	if count == 1:
		return "one"
	if count == 2:
		return "a pair"
	return "a few" if count <= 4 else "a crowd"


## The line for a sign. named and seen: what the party's skills add to it.
static func line(pack: Pack, named: bool, seen: bool) -> String:
	var out := "From the next room: %s." % vague(pack)
	var people: String = String(Enemies.PEOPLE.get(pack.race, "something")).trim_prefix("the ")
	if named:
		out += " %s" % people.left(1).to_upper() + people.substr(1)
		out += ", %s of them, %s." % [how_many(pack.active_members().size()), Doings.of(pack).seen] if seen else "."
	elif seen:
		out += " %s of them, %s." % [how_many(pack.active_members().size()).capitalize(), Doings.of(pack).seen]
	return out


static func knows(heroes: Array, skill: String) -> bool:
	return heroes.any(func(h: Fighter) -> bool:
		return h.data.has("sheet") and CharacterSheet.from_dict(h.data.sheet).skill_tier(skill) > 0)


static func next_door(level: NodeLevel, here: int, there: int) -> bool:
	return here >= 0 and there >= 0 and here != there and level.tiles[here].box.grow(NEAR).intersects(level.tiles[there].box)


## Looks for one pack to give away. Called every EVERY seconds by the level.
static func tick(level: NodeLevel, rng: RandomNumberGenerator) -> void:
	var up := level.heroes.filter(func(h: Fighter) -> bool: return h.is_up())
	var rooms := {}
	for hero: Fighter in up:
		rooms[RoomReading.room_at(level, hero.global_position)] = true
	for pack in level.packs:
		if pack.room < 0 or pack.signed or pack.state != Pack.State.CALM or rooms.has(pack.room):
			continue
		for here: int in rooms:
			if next_door(level, here, pack.room):
				give(level, pack, up, rng)
				return


static func give(_level: NodeLevel, pack: Pack, heroes: Array, rng: RandomNumberGenerator) -> void:
	pack.signed = true
	var best := 0
	for hero: Fighter in heroes:
		var total := Beasts.roll(hero.data, SPOTTING, rng)
		if hero.crouched:
			total = maxi(total, Beasts.roll(hero.data, SPOTTING, rng))  # creeping, you hear more
		best = maxi(best, total)
	Events.say(line(pack, knows(heroes, String(LORE.get(pack.race, "INT (Dungeoneering)"))), best >= DC), INK)
