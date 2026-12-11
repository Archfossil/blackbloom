class_name Stitcher
## Joins hand-made tiles doorway to doorway, in random order, without overlaps.
## To add a tile to the game: save the scene in scenes/tiles/ and list it here.

const CHAIN_TILES: Array[String] = [
	"res://scenes/tiles/hall.tscn",
	"res://scenes/tiles/crossing.tscn",
	"res://scenes/tiles/gallery.tscn",
]
const CAMP_TILES: Array[String] = ["res://scenes/tiles/camp.tscn"]
const BRANCH_CHANCE := 0.55
const ATTEMPTS := 60

const _TURN := Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)), Vector3.ZERO)


class Placed:
	var path := ""
	var at := Transform3D.IDENTITY
	var box := AABB()
	var entry := -1               ## connector joined to the tile before
	var exit := -1                ## connector joined to the tile after, or the way out
	var branch := false
	var used: Array[int] = []
	var node: MapTile             ## filled in by build()


## {path: {bounds, doors: [Transform3D]}}, read once from the scenes themselves.
static var _prints := {}


static func blueprint(path: String) -> Dictionary:
	if not _prints.has(path):
		var tile: MapTile = (load(path) as PackedScene).instantiate()
		var doors: Array[Transform3D] = []
		for c in tile.connectors():
			doors.append(c.transform)
		_prints[path] = {"bounds": tile.bounds, "doors": doors}
		tile.free()
	return _prints[path]


## Pure layout, no nodes created. Returns the chain first, then dead-end branches.
static func plan(rng: RandomNumberGenerator, length: int, camp: bool) -> Array[Placed]:
	for attempt in ATTEMPTS:
		var chain := _try_chain(rng, length, camp)
		if chain.size() == length:
			_add_branches(chain, rng)
			return chain
	push_error("Stitcher: no layout of length %d after %d attempts" % [length, ATTEMPTS])
	return _try_chain(rng, 1, false)


## World transform of one doorway. -Z points out of the tile.
static func door(placed: Placed, index: int) -> Transform3D:
	return placed.at * (blueprint(placed.path).doors[index] as Transform3D)


## Instantiate a plan under `parent`.
static func build(parent: Node3D, tiles: Array[Placed]) -> void:
	for placed in tiles:
		placed.node = (load(placed.path) as PackedScene).instantiate()
		parent.add_child(placed.node)
		placed.node.transform = placed.at


static func _try_chain(rng: RandomNumberGenerator, length: int, camp: bool) -> Array[Placed]:
	var out: Array[Placed] = []
	# Every chain tile appears once before any repeats, in a fresh order each time.
	var bag: Array[String] = []
	while bag.size() < length:
		var round_tiles := CHAIN_TILES.duplicate()
		_shuffle(round_tiles, rng)
		bag.append_array(round_tiles)
	bag.resize(length)
	if camp:
		bag[rng.randi_range(1, maxi(length - 2, 1))] = CAMP_TILES[rng.randi_range(0, CAMP_TILES.size() - 1)]
	for i in length:
		var placed: Placed
		if i == 0:
			placed = Placed.new()
			placed.path = bag[0]
			placed.box = blueprint(bag[0]).bounds
			placed.entry = rng.randi_range(0, blueprint(bag[0]).doors.size() - 1)
		else:
			var last := out[i - 1]
			placed = _fit(bag[i], door(last, last.exit), out, rng)
			if placed == null:
				return out
		placed.used.append(placed.entry)
		# Leave through any door but the one we came in by.
		var exits: Array = range(blueprint(placed.path).doors.size())
		exits.erase(placed.entry)
		placed.exit = exits[rng.randi_range(0, exits.size() - 1)]
		placed.used.append(placed.exit)
		out.append(placed)
	return out


static func _fit(path: String, socket: Transform3D, others: Array[Placed], rng: RandomNumberGenerator) -> Placed:
	var print_data := blueprint(path)
	var order: Array = range(print_data.doors.size())
	_shuffle(order, rng)
	for index: int in order:
		var at: Transform3D = socket * _TURN * (print_data.doors[index] as Transform3D).affine_inverse()
		var box: AABB = (at * (print_data.bounds as AABB)).grow(-0.2)
		if others.any(func(o: Placed) -> bool: return o.box.grow(-0.2).intersects(box)):
			continue
		var placed := Placed.new()
		placed.path = path
		placed.at = at
		placed.box = box.grow(0.2)
		placed.entry = index
		return placed
	return null


static func _add_branches(tiles: Array[Placed], rng: RandomNumberGenerator) -> void:
	for host in tiles.duplicate():
		for index in blueprint(host.path).doors.size():
			if index in host.used or rng.randf() > BRANCH_CHANCE:
				continue
			var side := _fit(CHAIN_TILES[0], door(host, index), tiles, rng)
			if side:
				side.branch = true
				side.used.append(side.entry)
				host.used.append(index)
				tiles.append(side)


static func _shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = list[i]
		list[i] = list[j]
		list[j] = held
