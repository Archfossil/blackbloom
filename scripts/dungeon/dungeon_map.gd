class_name DungeonMap
extends RefCounted
## The node chart: a layered web, always reproducible from its seed.
## Links run both ways, so cleared ground behind you is still ground you can fall back to.

enum Status { UNKNOWN, SECURED, BYPASSED }

const FIRST := ["The Weeping", "The Drowned", "The Hollow", "The Tallow", "The Bent", "The Black", "The Choir", "The Salt"]
const SECOND := ["Stair", "Cistern", "Ossuary", "Gallery", "Warren", "Vault", "Chapel", "Kennels"]

const KIND_INFO := {
	"surface": "Daylight, such as it is. Your camp.",
	"den": "Denizens have settled here.",
	"crossing": "A through-road. Patrols, and more than one people using it.",
	"cache": "Someone hid things here, and trapped the way in.",
	"camp": "An old camp room lies somewhere inside.",
	"gate": "The way down. Something guards it.",
	"barrow": "Eight rooms under a hill, and a king who won't lie still. Find the black flower and cut it down.",
	"cellar": "A silent grange and the root cellar under it. The seed chest is somewhere below.",
	"breach": "Where the miners broke into something old. The black flower grows there, and the foreman went in after it.",
	"heart": "The deepest place. The black flower grows there, and whatever the Bloom loves best stands over it.",
}
## A board job's places, by region: what the people who fled them called them.
const JOB_NAMES := {
	"crypt": ["The Bone Gallery", "The Weeping Niches", "The Statue Hall", "The Lantern Stair", "The Long Shelves", "The Mourners' Walk",
		"The Shroud Chapel", "The Drowned Vault", "The Charnel Pit", "The Abbots' Row", "The Silent Cloister", "The Low Ossuary"],
	"wildwood": ["The Root Hall", "The Broken Tower", "The Sunken Court", "The Ivy Gallery", "The Rook Stair", "The Green Chapel",
		"The Stag Hall", "The Fallen Cloister", "The Owl Loft", "The Moss Cellars", "The Thorn Walk", "The Old Kitchens"],
	"deep": ["The Upper Level", "The Wet Drift", "The Copper Stope", "Number Two Winze", "The Candle Gallery", "The Old Adit",
		"The Kibble Landing", "The Long Crosscut", "The Powder Store", "The Low Seam", "The Sump Level", "Widow's Drift"],
}
const JOB_HEART := {"crypt": "The Heart of the Crypt", "wildwood": "The Heart of the Ruin", "deep": "The Heart of the Delve"}
const JOB_STAIR := {"crypt": "The Bone Stair", "wildwood": "The Sunken Stair", "deep": "The Old Shaft"}
## From this step of the die (d10) a job's place goes down two levels.
const LOWER_FROM := 4
const JOB_WAY_IN := {"crypt": "The Tomb Door", "wildwood": "The Ruin Gate", "deep": "The Adit Mouth"}
## The Deep Workings' places, by the names the miners gave them.
const MINE_NAMES := ["Number Three Shaft", "The Silver Drift", "The Long Level", "Hob's Stope", "The Wet Gallery",
	"Number Five Winze", "The Old Workings", "Candle Crosscut", "The Low Drift", "Widow's Rise"]
const MINE_INFO := {
	"den": "The night shift is still down here. What's left of it.",
	"crossing": "A cart junction. Rails run every way, and something uses them.",
	"cache": "A powder store and a tally room, with the miners' traps still set.",
	"camp": "The miners' old camp: bunks, a stove, and a door that bars.",
}

## {id, layer, lane, lanes, name, kind, seed, status, links, chain, threat, race, shrine}
var nodes: Array[Dictionary] = []
var depth := 1


static func generate(map_seed: int, p_depth: int) -> DungeonMap:
	var map := DungeonMap.new()
	map.depth = p_depth
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	# The slice is surface + 4 nodes. Deeper maps grow a layer and get wider.
	var layers: Array[int] = [1, 1, 2, 1]
	for extra in mini(p_depth - 1, 4):
		layers.insert(layers.size() - 1, rng.randi_range(2, 3))
	var by_layer: Array = []
	for layer in layers.size():
		var row: Array[int] = []
		for lane in layers[layer]:
			row.append(map.nodes.size())
			map.nodes.append(map._make_node(rng, layer, lane, layers[layer], layer == layers.size() - 1))
		by_layer.append(row)
	for layer in range(1, by_layer.size()):
		map._link_layers(by_layer[layer - 1], by_layer[layer], rng)
	# A side passage between neighbours keeps the web from being a straight march.
	for row: Array in by_layer:
		for i in range(1, row.size()):
			if rng.randf() < 0.6:
				map.link(row[i - 1], row[i])
	# Every map offers at least one place to rest.
	if by_layer.size() > 3:
		var middle: Array = by_layer[by_layer.size() - 2]
		map.nodes[middle[rng.randi_range(0, middle.size() - 1)]].kind = "camp"
	map.nodes[0].status = Status.SECURED
	# The first node always has a shrine, so there is a bargain to weigh before the map opens up.
	var shrine_rng := RandomNumberGenerator.new()
	shrine_rng.seed = hash([map_seed, "shrines"])
	for node in map.nodes:
		node.shrine = node.kind != "surface" and node.kind != "gate" and (node.layer == 1 or shrine_rng.randf() < 0.5)
	return map


## Two places: the wagon at the foot of the hill, and the barrow.
static func barrow(map_seed: int) -> DungeonMap:
	return _one_place(map_seed, "The Harrow Barrow", "barrow", 7)


## Two places: the wagon at the grange gate, and Fernhollow's yard and cellar.
static func cellar(map_seed: int) -> DungeonMap:
	return _one_place(map_seed, "Fernhollow", "cellar", 6)


static func _one_place(map_seed: int, title: String, kind: String, chain: int) -> DungeonMap:
	var map := DungeonMap.new()
	var place := {"lane": 0, "lanes": 1, "seed": map_seed, "links": [], "threat": 3, "race": "undead", "shrine": false, "chain": chain}
	for i in 2:
		var node := place.duplicate(true)
		node.merge({"id": i, "layer": i, "status": Status.UNKNOWN if i else Status.SECURED,
			"name": title if i else "The Wagon", "kind": kind if i else "surface"})
		map.nodes.append(node)
	map.link(0, 1)
	return map


## The Deep Workings: the Pithead, a web of galleries going down, and the Breach at the bottom.
## Every place is `mine` (the mine tiles and set pieces), the deepest galleries are `deep` (something
## older than the Bloom woke there), and one to three miners are still alive behind the rubble somewhere.
static func mine(map_seed: int) -> DungeonMap:
	var map := DungeonMap.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var layers: Array[int] = [1, 1, 2, 2, 1]
	var names := MINE_NAMES.duplicate()
	for i in range(names.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: String = names[i]
		names[i] = names[j]
		names[j] = swap
	var by_layer: Array = []
	for layer in layers.size():
		var row: Array[int] = []
		for lane in layers[layer]:
			row.append(map.nodes.size())
			var kind: String = ["den", "crossing", "cache"][rng.randi_range(0, 2)]
			var node := {"id": map.nodes.size(), "layer": layer, "lane": lane, "lanes": layers[layer], "kind": kind,
				"seed": rng.randi(), "status": Status.UNKNOWN, "links": [], "chain": 3 + (1 if layer > 1 else 0),
				"threat": 2 + layer, "race": "workings", "shrine": false, "mine": true, "deep": layer >= 3, "trapped": 0}
			if layer == 0:
				node.merge({"kind": "surface", "name": "The Pithead", "status": Status.SECURED, "mine": false, "chain": 1}, true)
			elif layer == layers.size() - 1:
				node.merge({"kind": "breach", "name": "The Breach", "mine": false, "chain": 2}, true)
			else:
				node.name = names.pop_back()
				if layer == 1:
					node.kind = "den"
			map.nodes.append(node)
		by_layer.append(row)
	for layer in range(1, by_layer.size()):
		map._link_layers(by_layer[layer - 1], by_layer[layer], rng)
	for row: Array in by_layer:
		for i in range(1, row.size()):
			if rng.randf() < 0.6:
				map.link(row[i - 1], row[i])
	var middle: Array = by_layer[by_layer.size() - 2]
	map.nodes[middle[rng.randi_range(0, middle.size() - 1)]].kind = "camp"
	# The trapped miners: one to three, each behind the rubble of a gallery that isn't the camp.
	var galleries: Array = map.nodes.filter(func(n: Dictionary) -> bool: return n.mine and n.kind != "camp")
	for i in rng.randi_range(1, 3):
		var at: Dictionary = galleries[rng.randi_range(0, galleries.size() - 1)]
		at.trapped = int(at.trapped) + 1
	return map


## A board job's dungeon (Board): a chart as deep as its die, every place in its region's look (`look`, the
## tiles NodeLevel lays out) and people, a camp for every four places, a guarded last gallery, and the Bloom's
## heart at the bottom (`heart`, HeartLevel). d4 is three places and the heart; d12 is eleven and the heart.
## kind: a Hunt or a Retrieve marks the place the client names (two-thirds down, never the heart): the
## quarry's "lair" or the "hold" where the thing or the person is; a captive is "captive_here" there.
## A Survey marks every place on the layer above the heart as the "depth", and every place has a mark to set.
static func job(map_seed: int, die: int, region: String, wanted := "banish", captive := false) -> DungeonMap:
	var map := DungeonMap.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var step := Board.step(die)
	var layers: Array[int] = [1, 1]
	var left := die - 2
	while left > 0:
		var wide := mini(rng.randi_range(2, 3) if step >= 3 else 2, left)
		layers.append(wide)
		left -= wide
	layers.append(1)
	# A d10 or d12 goes down two levels: a guarded stair halfway, and older, darker places below it.
	var gate_layer := -1
	if step >= LOWER_FROM:
		gate_layer = 1 + (layers.size() - 2) / 2
		layers.insert(gate_layer, 1)
	var names: Array = JOB_NAMES.get(region, JOB_NAMES.crypt).duplicate()
	for i in range(names.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: String = names[i]
		names[i] = names[j]
		names[j] = swap
	var race: String = Board.RACE.get(region, "crypt")
	var by_layer: Array = []
	for layer in layers.size():
		var row: Array[int] = []
		for lane in layers[layer]:
			row.append(map.nodes.size())
			var kind: String = ["den", "crossing", "cache"][rng.randi_range(0, 2)]
			var lower := gate_layer > 0 and layer > gate_layer
			var node := {"id": map.nodes.size(), "layer": layer, "lane": lane, "lanes": layers[layer], "kind": kind,
				"seed": rng.randi(), "status": Status.UNKNOWN, "links": [], "chain": 3 + (1 if layer > 1 else 0) + mini(step - 1, 2) + (1 if lower else 0),
				"threat": layer + (step - 1) * 2, "race": race, "shrine": false, "look": region, "lower": lower, "die": die,
				"mine": region == "deep", "trapped": 0, "deep": layer == layers.size() - 2 and layer > 1 and step >= 3}  # guarded from d8
			if layer == gate_layer:
				node.merge({"kind": "gate", "name": JOB_STAIR.get(region, "The Stair Down"), "deep": false, "shrine": false}, true)
				map.nodes.append(node)
				continue
			if layer == 0:
				node.merge({"kind": "surface", "name": JOB_WAY_IN.get(region, "The Way In"), "status": Status.SECURED, "chain": 1, "mine": false}, true)
			elif layer == layers.size() - 1:
				node.merge({"kind": "heart", "name": JOB_HEART.get(region, "The Heart"), "chain": 2, "mine": false}, true)
			else:
				node.name = names.pop_back() if not names.is_empty() else "%s %s" % [FIRST[rng.randi_range(0, 7)], SECOND[rng.randi_range(0, 7)]]
				if layer == 1:
					node.kind = "den"
					node.shrine = true  # a bargain to weigh before it opens up
				else:
					node.shrine = rng.randf() < 0.4
			map.nodes.append(node)
		by_layer.append(row)
	for layer in range(1, by_layer.size()):
		map._link_layers(by_layer[layer - 1], by_layer[layer], rng)
	for row: Array in by_layer:
		for i in range(1, row.size()):
			if rng.randf() < 0.6:
				map.link(row[i - 1], row[i])
	var last_layer := layers.size() - 1
	match wanted:
		"hunt", "retrieve":
			var at_layer := clampi(roundi(last_layer * 2.0 / 3.0), 1, last_layer - 1)
			if at_layer == gate_layer:
				at_layer += 1  # below the stair, never on it
			var row: Array = by_layer[at_layer]
			var node: Dictionary = map.nodes[row[rng.randi_range(0, row.size() - 1)]]
			node.job = "lair" if wanted == "hunt" else "hold"
			if node.kind == "crossing":
				node.kind = "den"
			if captive:
				node.captive_here = true
		"survey":
			for id: int in by_layer[last_layer - 1]:
				map.nodes[id].job = "depth"
	if wanted == "survey":
		for n: Dictionary in map.nodes:
			if not n.kind in ["surface", "heart"]:
				n.survey_mark = true
	# A camp for every four places, never in the first layer or the guarded last one, nor the job's own.
	# With two levels, one on each.
	var middle: Array = map.nodes.filter(func(n: Dictionary) -> bool: return n.layer > 1 and not n.kind in ["heart", "gate"] and not n.deep and not n.has("job"))
	if middle.is_empty():
		middle = map.nodes.filter(func(n: Dictionary) -> bool: return n.layer >= 1 and not n.kind in ["heart", "gate"] and not n.has("job"))
	var camps := maxi((die - 1) / 4, 1)
	if gate_layer > 0:
		for below in [false, true]:
			var level := middle.filter(func(n: Dictionary) -> bool: return bool(n.lower) == below)
			if level.is_empty():
				continue
			var pick: Dictionary = level[rng.randi_range(0, level.size() - 1)]
			pick.kind = "camp"
			middle.erase(pick)
			camps -= 1
	for i in maxi(camps, 0):
		if middle.is_empty():
			break
		middle.pop_at(rng.randi_range(0, middle.size() - 1)).kind = "camp"
	return map


## A board job's stair gate not yet cleared: nobody goes down past it.
func held(from: int, to: int) -> bool:
	return nodes[from].kind == "gate" and nodes[from].has("look") and nodes[from].status != Status.SECURED \
		and int(nodes[to].layer) > int(nodes[from].layer)


## How many miners are still trapped down here, all told.
func trapped() -> int:
	var out := 0
	for node in nodes:
		out += int(node.get("trapped", 0))
	return out


## Tension climbed a tier: the Bloom creeps back into cleared ground. Every cleared place but the
## way in and where you stand stops counting as cleared, and remembers the worst tier it saw:
## 1 its traps are set again, 2 also a side way grows shut, 3 a pack moves back in too.
## Returns how many places changed.
func reclaim(tier: int, here: int) -> int:
	if tier <= 0:
		return 0
	var changed := 0
	for node: Dictionary in nodes:
		if node.id == 0 or node.id == here:
			continue
		if node.status == Status.SECURED:
			node.status = Status.BYPASSED
			node.reclaimed = tier
			changed += 1
		elif node.has("reclaimed"):
			node.reclaimed = maxi(int(node.reclaimed), tier)
	return changed


## Cleared again: it counts as yours until the next tier.
static func secure(node: Dictionary) -> void:
	node.status = Status.SECURED
	node.erase("reclaimed")


func link(a: int, b: int) -> void:
	if not b in nodes[a].links:
		nodes[a].links.append(b)
		nodes[b].links.append(a)


func last_id() -> int:
	return nodes.size() - 1


func _make_node(rng: RandomNumberGenerator, layer: int, lane: int, lanes: int, last: bool) -> Dictionary:
	var kinds: Array[String] = ["den", "crossing", "cache"]
	var kind := kinds[rng.randi_range(0, 2)]
	if layer == 0:
		kind = "surface"
	elif last:
		kind = "gate"
	elif layer == 1:
		kind = "den"
	return {
		"id": nodes.size(), "layer": layer, "lane": lane, "lanes": lanes,
		"name": "The Surface" if layer == 0 and depth == 1 else "%s %s" % [FIRST[rng.randi_range(0, 7)], SECOND[rng.randi_range(0, 7)]],
		"kind": kind, "seed": rng.randi(), "status": Status.UNKNOWN, "links": [],
		"chain": 3 + (1 if layer > 1 else 0) + mini(depth - 1, 2),
		"threat": 1 + layer + (depth - 1) * 2,
		"race": _people(rng, layer, last),
	}


## Goblins hold the first layer, orcs guard the way down, and anyone may be in between.
func _people(rng: RandomNumberGenerator, layer: int, last: bool) -> String:
	if layer == 1:
		return "goblin"
	return "orc" if last else ["goblin", "bandit", "orc"][rng.randi_range(0, 2)]


func _link_layers(above: Array, below: Array, rng: RandomNumberGenerator) -> void:
	for i in below.size():
		link(above[mini(i * above.size() / below.size(), above.size() - 1)], below[i])
	for i in above.size():
		if not nodes[above[i]].links.any(func(id: int) -> bool: return id in below):
			link(above[i], below[mini(i * below.size() / above.size(), below.size() - 1)])
		if below.size() > 1 and rng.randf() < 0.35:
			link(above[i], below[rng.randi_range(0, below.size() - 1)])
