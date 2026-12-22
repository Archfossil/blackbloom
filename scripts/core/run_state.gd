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
## Who carries a piece of Treasure that's safe outside: the porters' wagon.
const WAGON := -1

## Jobs with a dungeon of their own. tension: how awake it is if you skip the road (tests, AI runs).
## Played properly, the journey's Profile sets it on arrival.
const CONTRACTS := {
	"barrow": {"name": "The Harrow Barrow", "pay": 100, "tension": 40.0, "cut": 0.5,
		"buyers": ["hearthroot_granges", "saltway_company"]},
}

var seed_value := 0
var depth := 1
var map: DungeonMap
var current_id := 0
var coins := 0
## Treasure the porters hold outside. Only a contract has a wagon.
var wagon: Array[Dictionary] = []
## Every piece of Treasure the party has, on the wagon and in the packs: Items of kind "treasure".
## Read only. Change it with give, remove_find and sell_to.
var finds: Array[Dictionary]:
	get:
		var out: Array[Dictionary] = wagon.duplicate()
		for member in party:
			out.append_array(member.case.treasure())
		return out
## A key of CONTRACTS, or "" for the endless dungeon.
var contract := ""
## The Factions in town who buy Treasure, besides the market.
var buyers: Array[String] = []
## The dungeon's Nemesis, if one walks: {shape, charge, downs, checks, health (share of full)}. Empty if none.
var nemesis := {}
## The road to and from a contract, while you're on it. null in the endless dungeon.
var journey: Journey = null
var hunt_in := PATROL_EVERY      ## seconds to its next chance to find you
var approach := Approach.CASE
## [{id, data, case, hp, alive, exhaustion, dread, dread_meter, stood, spent, drained}] in party order.
## case: their Backpack.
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
## One light for the whole party, and the seconds left in the one in use of each kind.
## Spares are in the packs: torches in their tubes, oil in the lanterns.
var light := Light.LANTERN
var light_left: Array[float] = BURN.duplicate()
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
	wagon.clear()
	approach = Approach.CASE
	standing = START_STANDING.duplicate()
	party.clear()
	for hero: Array in heroes:
		party.append({"id": hero[0], "data": hero[1], "case": Backpack.for_hero(hero[1]), "hp": float(hero[1].hp), "alive": true,
			"exhaustion": 0.0, "dread": 0.0, "dread_meter": 0.0, "stood": false, "spent": {}, "drained": 0.0})
	lead = 0
	lexicon.load_from(LEXICON_PATH)
	boons.clear()
	omen = 0
	light = Light.LANTERN
	bearer = 0
	light_left = BURN.duplicate()
	for kind in [Light.TORCH, Light.LANTERN]:
		for i in STARTING_SPARES[kind]:
			party[i % party.size()].case.stow({"kind": "torch" if kind == Light.TORCH else "oil"})
	patrol_in = PATROL_EVERY
	hunt_in = PATROL_EVERY
	nemesis = {}
	journey = null
	buyers.assign(CONTRACTS[contract].buyers if contract else _two_buyers())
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
	return light_left[kind] > 0.0 or spare(kind) > 0


## Spare torches, or flasks of oil, in the packs of the living.
func spare(kind: Light) -> int:
	var total := 0
	for member in party:
		if member.alive:
			total += member.case.torches if kind == Light.TORCH else member.case.oil
	return total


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


## Into who's compartment, if there's room. Lit at once if you were in the dark.
func find_light(kind: Light, who := lead) -> bool:
	if not give({"kind": "torch" if kind == Light.TORCH else "oil"}, who):
		return false
	if light == Light.DARK:
		light = kind
		bearer = lead
		if light_left[kind] <= 0.0:
			_refill(kind)
	return true


## The bearer's own spares first, then anyone's.
func _refill(kind: Light) -> bool:
	var order: Array = [bearer]
	order.append_array(range(party.size()).filter(func(i: int) -> bool: return i != bearer))
	for i: int in order:
		var case: Backpack = party[i].case
		if not party[i].alive:
			continue
		if kind == Light.TORCH and case.torches > 0:
			case.torches -= 1
		elif kind == Light.LANTERN and case.oil > 0:
			case.oil -= 1
		else:
			continue
		light_left[kind] = BURN[kind]
		return true
	return false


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
	return coins + finds_value()


## At Base Price.
func finds_value() -> int:
	var total := 0
	for find in finds:
		total += Treasure.base_price(find.quality)
	return total


## The endless dungeon's town has two Factions buying, picked by the run's seed.
func _two_buyers() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "buyers"])
	var all := Factions.DATA.keys()
	var first: String = all[rng.randi_range(0, all.size() - 1)]
	all.erase(first)
	return [first, all[rng.randi_range(0, all.size() - 1)]]


## Each piece to the buyer chosen for it, in the same order as finds. The coin is yours.
func sell_to(choice: Array) -> int:
	var total := 0
	var all := finds
	for i in all.size():
		total += maxi(Factions.price(choice[i], all[i]), 0)
	coins += total
	wagon.clear()
	for member in party:
		member.case.take_treasure()
	return total


func carried_by(who: int) -> Array[Dictionary]:
	return wagon.duplicate() if who == WAGON else party[who].case.treasure()


## Into who's pack wherever it fits, or onto the wagon. False, and not taken, if there's no room.
func give(item: Dictionary, who: int) -> bool:
	if who == WAGON:
		wagon.append(item)
		return true
	return party[who].case.stow(item)


## Out of wherever it is: the wagon or a pack.
func remove_find(item: Dictionary) -> void:
	for i in wagon.size():
		if is_same(wagon[i], item):
			wagon.remove_at(i)
			return
	for member in party:
		if member.case.remove(item):
			return


## Out at the entrance, the porters load the Treasure you carried onto the wagon.
func to_wagon() -> void:
	for member in party:
		wagon.append_array(member.case.take_treasure())


## Whatever the dead and the abandoned carried stays in the dark: Treasure and spare light.
## Their kit stays with them, for the church.
func lose_packs() -> int:
	var lost := 0
	for member in party:
		if not member.alive:
			lost += member.case.take_treasure().size()
			member.case.torches = 0
			member.case.oil = 0
	return lost


## The client's share of the job's Treasure, at Base Price.
func cut_owed() -> int:
	return ceili(finds_value() * float(CONTRACTS[contract].get("cut", 0.0))) if contract else 0


## treasure: [name, type, quality]. Into who's pack if it fits, or straight to the wagon.
func take_find(treasure: Array, who := WAGON) -> bool:
	if not give(Items.treasure(treasure), who):
		return false
	Sfx.play("coin")
	Events.say("Found: %s (%s %s, %d)" % [treasure[0], treasure[2], treasure[1], Treasure.base_price(treasure[2])], Color("d8b65a"))
	return true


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
