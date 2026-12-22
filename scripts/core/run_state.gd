extends Node
## Everything that survives between nodes: the map, the party, the haul, and what you know.

enum Approach { CASE, BREACH }

enum Light { DARK, LANTERN, TORCH }

const LEXICON_PATH := "user://lexicon.json"
const START_STANDING := {"goblin": 0.0, "bandit": -10.0, "orc": -100.0}

## A lantern is a poor light, but it hangs from a belt, lasts and can be hooded. A torch is far brighter,
## takes up a hand, and there is no hiding with one.
const LIGHT_NAME: Array[String] = ["Darkness", "Lantern", "Torch"]
const BURN: Array[float] = [0.0, 1800.0, 600.0]        ## seconds a filling or a torch lasts
const TRAP_SIGHT: Array[float] = [0.3, 0.85, 1.6]       ## times a hero's own eye for traps
const STARTING_SPARES: Array[int] = [0, 1, 3]
const PATROL_EVERY := 300.0

## What each quality of Treasure is worth at Base Price.
const PRICE := {"Low": 25, "Good": 50, "High": 100, "Amazing": 250}
## Jobs with a dungeon of their own. tension: how awake it is when you arrive.
const CONTRACTS := {
	"barrow": {"name": "The Harrow Barrow", "pay": 100, "tension": 40.0},
}

var seed_value := 0
var depth := 1
var map: DungeonMap
var current_id := 0
var coins := 0
var relics := 0
## [{name, type, quality}]: named pieces of Treasure.
var finds: Array[Dictionary] = []
## A key of CONTRACTS, or "" for the endless dungeon.
var contract := ""
## The dungeon's Nemesis, if one walks: {shape, charge, downs, checks, health (share of full)}. Empty if none.
var nemesis := {}
var hunt_in := PATROL_EVERY      ## seconds to its next chance to find you
var approach := Approach.CASE
## [{id, data, hp, alive, exhaustion, dread, dread_meter, stood, spent, drained}] in party order.
## stood, spent: the last stand and class abilities used since camping.
## id = the body in Characters, data = this hero's numbers.
var party: Array[Dictionary] = []
## Index of the hero the player drives.
var lead := 0
## How each people feels about you, -100 to 100. Feeds every pack's disposition.
var standing := START_STANDING.duplicate()
var lexicon := Lexicon.new()
## Boons taken at shrines, waiting for the next node you haven't seen.
var boons: Array[String] = []
## What the dungeon was paid for them and hasn't spent yet.
var omen := 0
## One light for the whole party, and what's left of each kind: seconds in use, and spares.
var light := Light.LANTERN
var light_left: Array[float] = BURN.duplicate()
var spares: Array[int] = STARTING_SPARES.duplicate()
## Who holds the torch, as an index into the party. Everyone has a lantern on their belt.
var bearer := 0
## Counts down only while the party is somewhere dangerous.
var patrol_in := PATROL_EVERY


## Two ready-made heroes, for tests and AI runs.
func start(lead_hero: String, forced_seed := 0, partner := "") -> void:
	if partner.is_empty():
		partner = "warrior" if lead_hero == "scout" else "scout"
	_begin([[lead_hero, Characters.DATA[lead_hero]], [partner, Characters.DATA[partner]]], forced_seed)


## Created characters. The first is the one you drive.
func start_party(sheets: Array[CharacterSheet], forced_seed := 0, p_contract := "") -> void:
	_begin(sheets.map(func(s: CharacterSheet) -> Array: return [HeroKits.KITS[s.job].body, HeroKits.fighter_data(s)]), forced_seed, p_contract)


## heroes: [[body id, numbers]]
func _begin(heroes: Array, forced_seed: int, p_contract := "") -> void:
	contract = p_contract
	seed_value = forced_seed if forced_seed != 0 else randi_range(1, 999999999)
	depth = 1
	coins = 30
	relics = 0
	finds.clear()
	approach = Approach.CASE
	standing = START_STANDING.duplicate()
	party.clear()
	for hero: Array in heroes:
		party.append({"id": hero[0], "data": hero[1], "hp": float(hero[1].hp), "alive": true,
			"exhaustion": 0.0, "dread": 0.0, "dread_meter": 0.0, "stood": false, "spent": {}, "drained": 0.0})
	lead = 0
	lexicon.load_from(LEXICON_PATH)
	boons.clear()
	omen = 0
	light = Light.LANTERN
	bearer = 0
	light_left = BURN.duplicate()
	spares = STARTING_SPARES.duplicate()
	patrol_in = PATROL_EVERY
	hunt_in = PATROL_EVERY
	nemesis = {}
	if contract.is_empty():
		Tension.reset()
	else:
		Tension.reset(CONTRACTS[contract].tension)
	_new_map()


func descend() -> void:
	depth += 1
	nemesis = {}  # a new dungeon: it can't follow you
	_new_map()


func _new_map() -> void:
	map = DungeonMap.barrow(hash([seed_value, contract])) if contract == "barrow" else DungeonMap.generate(hash([seed_value, depth]), depth)
	current_id = 0


func current() -> Dictionary:
	return map.nodes[current_id]


func shift_standing(race: String, amount: float) -> void:
	standing[race] = clampf(standing.get(race, 0.0) + amount, -100.0, 100.0)


func accept_boon(id: String) -> void:
	boons.append(id)
	omen += int(Boons.DATA[id].omen)


## A new node takes the waiting boons, and the dungeon spends its Omen on the same ground.
func settle_omen(info: Dictionary) -> void:
	info.boons = boons.duplicate()
	boons.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([info.seed, "omen"])  # its own stream, so the layout stays what the seed says
	var bought := Omens.buy(omen, rng)
	info.omens = bought
	omen -= Omens.price(bought)


# --- Light ---

func burn(delta: float) -> void:
	if light == Light.DARK:
		return
	light_left[light] -= delta
	if light_left[light] > 0.0:
		return
	light_left[light] = 0.0
	if _refill(light):
		Events.say("You light another torch" if light == Light.TORCH else "You refill the lantern", Color("e0913a"))
		return
	var other := Light.LANTERN if light == Light.TORCH else Light.TORCH
	light = other if has_light(other) else Light.DARK
	bearer = lead
	if light != Light.DARK and light_left[light] <= 0.0:
		_refill(light)
	Events.say("Your last light goes out" if light == Light.DARK else "It burns out. You switch to the %s." % LIGHT_NAME[light].to_lower(), Color("e0913a"))


## A long while in one place: the light burns through torch after torch if it has to.
func pass_time(seconds: float) -> void:
	while seconds > 0.0 and light != Light.DARK:
		var step := minf(seconds, maxf(light_left[light], 0.01))
		burn(step)
		seconds -= step


func has_light(kind: Light) -> bool:
	return light_left[kind] > 0.0 or spares[kind] > 0


## Torch to lantern and back. What you put away keeps what it had left. who: takes the torch in hand.
func switch_light(who := lead) -> void:
	var other := Light.TORCH if light == Light.LANTERN else Light.LANTERN
	if light == Light.DARK and not has_light(other):
		other = Light.TORCH
	if not has_light(other):
		Events.say("You have no %s" % ("torches left" if other == Light.TORCH else "oil left"))
		return
	light = other
	bearer = who
	if light_left[light] <= 0.0:
		_refill(light)
	if light == Light.TORCH:
		var held: Dictionary = Weapons.DATA[party[who].data.weapon].one_handed
		Events.say("Torch in hand: %s" % held.text, Color("e0913a"))
	else:
		Events.say("Lanterns lit, both hands free", Color("e0913a"))


func find_light(kind: Light) -> void:
	spares[kind] += 1
	if light == Light.DARK:
		light = kind
		bearer = lead
		if light_left[kind] <= 0.0:
			_refill(kind)


func _refill(kind: Light) -> bool:
	if spares[kind] <= 0:
		return false
	spares[kind] -= 1
	light_left[kind] = BURN[kind]
	return true


## Camping: wounds and exhaustion go. Dread stays until you leave the dungeon.
func rest() -> void:
	for member in party:
		if member.alive:
			member.hp = float(member.data.hp)
			member.exhaustion = 0.0
			member.dread_meter = 0.0
			member.stood = false
			member.spent = {}
			member.drained = 0.0
	Tension.add(Tension.REST, "Hours pass")


func anyone_alive() -> bool:
	return party.any(func(m: Dictionary) -> bool: return m.alive)


func haul_value() -> int:
	return coins + relics * 50 + finds_value()


func finds_value() -> int:
	var total := 0
	for find in finds:
		total += int(PRICE[find.quality])
	return total


## treasure: [name, type, quality]
func take_find(treasure: Array) -> void:
	finds.append({"name": treasure[0], "type": treasure[1], "quality": treasure[2]})
	Sfx.play("coin")
	Events.say("Found: %s (%s %s, %d)" % [treasure[0], treasure[2], treasure[1], PRICE[treasure[2]]], Color("d8b65a"))


## A Nemesis ritual: Tension poured into one hunter. A second ritual feeds the one that walks.
func call_nemesis(shape: String, charge: int) -> void:
	coins -= charge * Nemeses.COIN_PER_CHARGE
	pass_time(Nemeses.RITUAL_TIME)
	Tension.add(-charge * Nemeses.PER_CHARGE, Nemeses.SHAPES[nemesis.get("shape", shape)].ritual)
	if nemesis.is_empty():
		nemesis = {"shape": shape, "charge": charge, "downs": 0, "checks": 0, "health": 1.0}
		hunt_in = PATROL_EVERY
	else:
		nemesis.charge += charge


## The Charges a ritual could pour in now: it must leave the dungeon at least one point, and you must pay for it.
func nemesis_charges() -> Array[int]:
	var out: Array[int] = []
	for charge in Nemeses.CHARGES:
		if Tension.value - charge * Nemeses.PER_CHARGE >= Nemeses.PER_CHARGE and coins >= charge * Nemeses.COIN_PER_CHARGE:
			out.append(charge)
	return out


func save_lexicon() -> void:
	lexicon.save_to(LEXICON_PATH)
