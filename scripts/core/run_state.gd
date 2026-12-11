extends Node
## Everything that survives between nodes: the map, the party, the haul, and what you know.

enum Approach { CASE, BREACH }

const LEXICON_PATH := "user://lexicon.json"

var seed_value := 0
var depth := 1
var map: DungeonMap
var current_id := 0
var coins := 0
var relics := 0
var approach := Approach.CASE
## [{id, hp, alive}] in party order.
var party: Array[Dictionary] = []
## Index of the hero the player drives.
var lead := 0
## How each people feels about you, -100 to 100. Feeds every pack's disposition.
var standing := {"goblin": 0.0, "orc": -10.0}
var lexicon := Lexicon.new()


func start(lead_hero: String, forced_seed := 0, partner := "") -> void:
	if partner.is_empty():
		partner = "warrior" if lead_hero == "scout" else "scout"
	seed_value = forced_seed if forced_seed != 0 else randi_range(1, 999999999)
	depth = 1
	coins = 30
	relics = 0
	approach = Approach.CASE
	standing = {"goblin": 0.0, "orc": -10.0}
	party.clear()
	for id: String in [lead_hero, partner]:
		party.append({"id": id, "hp": float(Characters.DATA[id].hp), "alive": true})
	lead = 0
	lexicon.load_from(LEXICON_PATH)
	Tension.reset()
	_new_map()


func descend() -> void:
	depth += 1
	_new_map()


func _new_map() -> void:
	map = DungeonMap.generate(hash([seed_value, depth]), depth)
	current_id = 0


func current() -> Dictionary:
	return map.nodes[current_id]


func shift_standing(race: String, amount: float) -> void:
	standing[race] = clampf(standing.get(race, 0.0) + amount, -100.0, 100.0)


func rest() -> void:
	for member in party:
		if member.alive:
			member.hp = float(Characters.DATA[member.id].hp)
	Tension.add(Tension.REST, "Hours pass")


func anyone_alive() -> bool:
	return party.any(func(m: Dictionary) -> bool: return m.alive)


func haul_value() -> int:
	return coins + relics * 50


func save_lexicon() -> void:
	lexicon.save_to(LEXICON_PATH)
