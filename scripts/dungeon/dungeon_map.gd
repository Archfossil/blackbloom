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
}

## {id, layer, lane, lanes, name, kind, seed, status, links, chain, threat, race}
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
	return map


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
		"race": "goblin" if layer == 1 or (not last and rng.randf() < 0.5) else "orc",
	}


func _link_layers(above: Array, below: Array, rng: RandomNumberGenerator) -> void:
	for i in below.size():
		link(above[mini(i * above.size() / below.size(), above.size() - 1)], below[i])
	for i in above.size():
		if not nodes[above[i]].links.any(func(id: int) -> bool: return id in below):
			link(above[i], below[mini(i * below.size() / above.size(), below.size() - 1)])
		if below.size() > 1 and rng.randf() < 0.35:
			link(above[i], below[rng.randi_range(0, below.size() - 1)])
