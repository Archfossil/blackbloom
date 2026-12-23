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
