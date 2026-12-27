class_name Wilds
## A Journey card's ground: 5 to 10 open-air pieces from scenes/tiles/wild stitched into a road, with
## the card's own place (its old tile, with the landmark on it) somewhere along it, and side ground
## hanging off the road. All from one seed, so the way home walks the same ground from the far end.

const FOLDER := "res://scenes/tiles/wild/"
const ROAD_PIECES: Array[String] = ["straight", "straight", "bend", "bend", "fork", "ford", "rise", "narrow"]
const SIDE_PIECES: Array[String] = ["clearing", "thicket", "gully", "ruin"]
const LENGTH := Vector2i(5, 10)  ## pieces of road, counting the card's own place
const SIDES := Vector2i(1, 3)    ## pieces of side ground
const DEEPER := 0.35             ## the chance a side piece leads on to another
const ATTEMPTS := 40
## Side roads: a fork in the last third of the road, and this many pieces of road off its third opening,
## ending at a fingerpost. The wagon can take it to a side path's cards.
const SPUR_PIECES: Array[String] = ["straight", "bend", "rise"]
const SPUR_LENGTH := 2

const _TURN := Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)), Vector3.ZERO)


## "forest", "mountain" or "field": what a card's ground looks like.
static func look(card: String) -> String:
	match JourneyCards.biome_of(card):
		"Forest":
			return "forest"
		"Mountain":
			return "mountain"
	return "field"


## {tiles: the road in order, then a camp if asked for, then the side road, then the side ground; chain: how
## many are road; event: the card's place's index; camp: the camp's index, or -1; fork: the fork's index on
## the road, or -1; spur: the side road's tiles from the fork outward}.
## back: the way home, the same road walked from its far end. camp: a camp clearing's tile, to put
## just past the far end. Room is kept for one at both ends, so either way the ground is the same.
## fork: give the road a side road. Asked for (or not) the same both ways, so the ground is the same.
static func plan(seed_value: int, place: String, card_look: String, back := false, camp := "", fork := false) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var length := rng.randi_range(LENGTH.x, LENGTH.y)
	var event := rng.randi_range(2, length - 3)
	var fork_at := rng.randi_range(maxi(event + 1, length * 2 / 3), length - 2) if fork else -1
	var chain: Array[Stitcher.Placed] = []
	var ends: Array[Stitcher.Placed] = []  # the camps: past the far end, and before the near one
	for attempt in ATTEMPTS:
		chain = _road(rng, length, event, place, card_look, fork_at)
		if chain.size() == length:
			ends = _camps(chain, camp, rng)
			if camp == "" or ends.size() == 2:
				break
			chain.clear()
	if chain.size() != length:  # never seen, but a card's place alone is still a road
		push_error("Wilds: no road of %d pieces" % length)
		chain = Stitcher.fixed([{"path": place, "entry": "DoorS", "exit": "DoorN"}])
		event = 0
		fork_at = -1
		ends.clear()
	var tiles: Array[Stitcher.Placed] = chain.duplicate()
	tiles.append_array(ends)
	var spur: Array[Stitcher.Placed] = []
	if fork_at >= 0:
		spur = _spur(rng, tiles, chain[fork_at], card_look)
	if spur.is_empty():
		fork_at = -1
	tiles.append_array(spur)
	_side_ground(rng, tiles, chain.size(), event, card_look)
	var camp_at := -1
	if ends.size() == 2:
		tiles.remove_at(chain.size() + (0 if back else 1))  # only the camp ahead is built
		camp_at = chain.size()
	# Something to find on each piece of side ground: [{tile, side, kind}], side counting the pieces in order.
	var finds: Array = []
	for i in tiles.size():
		if tiles[i].branch:
			finds.append({"tile": i, "side": finds.size(), "kind": RoadFinds.pick(rng, card_look)})
	if back:
		var road := tiles.slice(0, chain.size())
		road.reverse()
		for placed: Stitcher.Placed in road:
			var held := placed.entry
			placed.entry = placed.exit
			placed.exit = held
		for i in road.size():
			tiles[i] = road[i]
		event = chain.size() - 1 - event
		if fork_at >= 0:
			fork_at = chain.size() - 1 - fork_at
	return {"tiles": tiles, "chain": chain.size(), "event": event, "camp": camp_at, "finds": finds,
		"fork": fork_at, "spur": spur.map(func(p: Stitcher.Placed) -> int: return tiles.find(p))}


## The side road: road pieces off the fork's third opening, each in at a road door and out at another. The
## last one's way out is where the fingerpost stands. [] if none will fit.
static func _spur(rng: RandomNumberGenerator, tiles: Array[Stitcher.Placed], fork: Stitcher.Placed, card_look: String) -> Array[Stitcher.Placed]:
	var out: Array[Stitcher.Placed] = []
	var side: int = Stitcher.blueprint(fork.path).names.find("RoadE")
	if side < 0 or side in fork.used:
		return out
	var socket := Stitcher.door(fork, side)
	var others := tiles.duplicate()
	for k in SPUR_LENGTH:
		var path := FOLDER + "%s_%s.tscn" % [card_look, SPUR_PIECES[rng.randi_range(0, SPUR_PIECES.size() - 1)]]
		var placed := _fit(path, socket, road_doors(path), others, rng)
		if placed == null:
			break
		placed.used.append(placed.entry)
		var exits := road_doors(path)
		exits.erase(placed.entry)
		placed.exit = exits[rng.randi_range(0, exits.size() - 1)]
		placed.used.append(placed.exit)
		out.append(placed)
		others.append(placed)
		socket = Stitcher.door(placed, placed.exit)
	if not out.is_empty():
		fork.used.append(side)
	return out


## The wagon's way down the side road: the road as far as the fork's middle, then out of its side and along.
static func spur_way(tiles: Array[Stitcher.Placed], fork: int, spur: Array) -> PackedVector3Array:
	var out := way(tiles, fork)
	var at_fork := tiles[fork]
	var side: int = Stitcher.blueprint(at_fork.path).names.find("RoadE")
	var points: Array[Vector3] = [Stitcher.door(at_fork, at_fork.entry).origin, at_fork.at.origin, Stitcher.door(at_fork, side).origin]
	for i: int in spur:
		var placed := tiles[i]
		points.append_array([Stitcher.door(placed, placed.entry).origin, placed.at.origin, Stitcher.door(placed, placed.exit).origin])
	for at in points:
		at.y = 0.0
		if out.is_empty() or out[-1].distance_to(at) > 0.5:
			out.append(at)
	return out


## A camp clearing at each end of the road, entered by its DoorS, or [] if one won't fit.
static func _camps(chain: Array[Stitcher.Placed], camp: String, rng: RandomNumberGenerator) -> Array[Stitcher.Placed]:
	var out: Array[Stitcher.Placed] = []
	if camp == "":
		return out
	var entry: Array[int] = [Stitcher.blueprint(camp).names.find("DoorS")]
	var others: Array[Stitcher.Placed] = chain.duplicate()
	for socket: Transform3D in [Stitcher.door(chain[-1], chain[-1].exit), Stitcher.door(chain[0], chain[0].entry)]:
		var placed := _fit(camp, socket, entry, others, rng)
		if placed == null:
			return []
		placed.used.append(placed.entry)
		out.append(placed)
		others.append(placed)
	return out


## Names of a piece's doorways that carry the road: "Road" on the kit, "Door" on a card's own place.
static func road_doors(path: String) -> Array[int]:
	var out: Array[int] = []
	var names: Array = Stitcher.blueprint(path).names
	for i in names.size():
		if String(names[i]).begins_with("Road") or String(names[i]).begins_with("Door"):
			out.append(i)
	return out


## The wagon's way: in at each piece's entry, through its middle, out at its exit.
static func way(tiles: Array[Stitcher.Placed], chain: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in chain:
		var placed := tiles[i]
		for at: Vector3 in [Stitcher.door(placed, placed.entry).origin, placed.at.origin, Stitcher.door(placed, placed.exit).origin]:
			at.y = 0.0
			if out.is_empty() or out[-1].distance_to(at) > 0.5:
				out.append(at)
	return out


static func _road(rng: RandomNumberGenerator, length: int, event: int, place: String, card_look: String, fork_at := -1) -> Array[Stitcher.Placed]:
	var out: Array[Stitcher.Placed] = []
	for i in length:
		var path := place if i == event else FOLDER + "%s_%s.tscn" % [card_look, ROAD_PIECES[rng.randi_range(0, ROAD_PIECES.size() - 1)]]
		if i == fork_at:
			path = FOLDER + "%s_fork.tscn" % card_look
		var names: Array = Stitcher.blueprint(path).names
		var entries := road_doors(path)
		if i == event:
			entries.assign([names.find("DoorS")])
		elif i == fork_at:
			entries.assign([names.find("RoadS")])  # straight through, the side road off to the east
		var placed: Stitcher.Placed
		if i == 0:
			placed = Stitcher.Placed.new()
			placed.path = path
			placed.entry = entries[rng.randi_range(0, entries.size() - 1)]
			placed.box = Stitcher.blueprint(path).bounds
		else:
			var last := out[i - 1]
			placed = _fit(path, Stitcher.door(last, last.exit), entries, out, rng)
			if placed == null:
				return out
		placed.used.append(placed.entry)
		var exits := road_doors(path)
		exits.erase(placed.entry)
		placed.exit = names.find("DoorN") if i == event else names.find("RoadN") if i == fork_at else exits[rng.randi_range(0, exits.size() - 1)]
		placed.used.append(placed.exit)
		out.append(placed)
	return out


## Side ground off any spare opening along the road, not the card's own place: 1 to 3 pieces.
static func _side_ground(rng: RandomNumberGenerator, tiles: Array[Stitcher.Placed], chain: int, event: int, card_look: String) -> void:
	var want := rng.randi_range(SIDES.x, SIDES.y)
	var hosts: Array = []
	for i in chain:
		if i == event:
			continue
		for index in Stitcher.blueprint(tiles[i].path).doors.size():
			var at_end: bool = (i == 0 and index == tiles[i].entry) or (i == chain - 1 and index == tiles[i].exit)
			if not index in tiles[i].used and not at_end:
				hosts.append([tiles[i], index])
	Stitcher._shuffle(hosts, rng)
	var made := 0
	while not hosts.is_empty() and made < want:
		var host: Array = hosts.pop_front()
		var path := FOLDER + "%s_%s.tscn" % [card_look, SIDE_PIECES[rng.randi_range(0, SIDE_PIECES.size() - 1)]]
		var entry: Array[int] = [Stitcher.blueprint(path).names.find("PathS")]
		var side := _fit(path, Stitcher.door(host[0], host[1]), entry, tiles, rng)
		if side == null:
			continue
		side.branch = true
		side.used.append(side.entry)
		(host[0] as Stitcher.Placed).used.append(host[1])
		tiles.append(side)
		made += 1
		if rng.randf() < DEEPER:  # and sometimes on again, further from the road
			for index in Stitcher.blueprint(path).doors.size():
				if index != side.entry:
					hosts.push_front([side, index])


# --- Lost ---

const LOST_PIECES: Array[String] = ["clearing", "gully", "thicket", "ruin", "fork", "bend", "straight", "rise"]
const LOST_LENGTH := Vector2i(5, 8)
const LOST_WAYS := Vector2i(2, 4)
const LOST_FINDS := Vector2i(1, 2)
## The signs at a Lost area's ways out: the weenies that draw you to each edge. Each tall enough to see over the trees.
const SIGNS: Array[String] = ["cairn", "blazed_tree", "stream", "smoke", "birds", "antlers"]


## A Lost area: pieces of the wild kit joined every which way, with no road through them, the way you came
## in grown over behind you. {tiles; ways: [{tile, door, odds (before the streak), sign}]; finds: as plan()'s}.
static func lost(seed_value: int, card_look: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var want := rng.randi_range(LOST_LENGTH.x, LOST_LENGTH.y)
	var tiles: Array[Stitcher.Placed] = []
	var open: Array = []
	for attempt in ATTEMPTS:
		tiles = []
		var first := Stitcher.Placed.new()
		first.path = FOLDER + "%s_clearing.tscn" % card_look
		first.entry = Stitcher.blueprint(first.path).names.find("PathS")
		first.box = Stitcher.blueprint(first.path).bounds
		first.used.append(first.entry)
		tiles.append(first)
		var hosts: Array = [[first, Stitcher.blueprint(first.path).names.find("PathN")]]
		while not hosts.is_empty() and tiles.size() < want:
			var host: Array = hosts.pop_at(rng.randi_range(0, hosts.size() - 1))
			var kind := LOST_PIECES[rng.randi_range(0, LOST_PIECES.size() - 1)]
			if tiles.size() < 3 and kind in ["thicket", "ruin"]:
				kind = "gully"  # not a dead end so soon
			var path := FOLDER + "%s_%s.tscn" % [card_look, kind]
			var entries: Array[int] = []
			entries.assign(range(Stitcher.blueprint(path).doors.size()))
			var placed := _fit(path, Stitcher.door(host[0], host[1]), entries, tiles, rng)
			if placed == null:
				continue
			placed.used.append(placed.entry)
			(host[0] as Stitcher.Placed).used.append(host[1])
			tiles.append(placed)
			for index in Stitcher.blueprint(path).doors.size():
				if index != placed.entry:
					hosts.append([placed, index])
		open = []
		for placed in tiles:
			for index in Stitcher.blueprint(placed.path).doors.size():
				if not index in placed.used and placed != tiles[0]:
					open.append([tiles.find(placed), index])
		if tiles.size() >= LOST_LENGTH.x and open.size() >= LOST_WAYS.x:
			break
	Stitcher._shuffle(open, rng)
	var ways: Array = []
	var signs := SIGNS.duplicate()
	Stitcher._shuffle(signs, rng)
	for k in mini(rng.randi_range(LOST_WAYS.x, LOST_WAYS.y), open.size()):
		ways.append({"tile": open[k][0], "door": open[k][1], "odds": snappedf(rng.randf_range(Journey.LOST_ODDS.x, Journey.LOST_ODDS.y), 0.01),
			"sign": signs[k % signs.size()]})
	# Something worth the walk: on pieces away from where you came in, dead ends first.
	var spots: Array = []
	for i in range(1, tiles.size()):
		spots.append(i)
	Stitcher._shuffle(spots, rng)
	spots.sort_custom(func(a: int, b: int) -> bool: return Stitcher.blueprint(tiles[a].path).doors.size() < Stitcher.blueprint(tiles[b].path).doors.size())
	var finds: Array = []
	for k in mini(rng.randi_range(LOST_FINDS.x, LOST_FINDS.y), spots.size()):
		finds.append({"tile": spots[k], "side": k, "kind": RoadFinds.pick_lost(rng, card_look)})
	return {"tiles": tiles, "ways": ways, "finds": finds}


static func _fit(path: String, socket: Transform3D, entries: Array[int], others: Array[Stitcher.Placed], rng: RandomNumberGenerator) -> Stitcher.Placed:
	var print_data := Stitcher.blueprint(path)
	var order := entries.duplicate()
	Stitcher._shuffle(order, rng)
	for index: int in order:
		var at: Transform3D = socket * _TURN * (print_data.doors[index] as Transform3D).affine_inverse()
		var box: AABB = (at * (print_data.bounds as AABB)).grow(-0.2)
		if others.any(func(o: Stitcher.Placed) -> bool: return o.box.grow(-0.2).intersects(box)):
			continue
		var placed := Stitcher.Placed.new()
		placed.path = path
		placed.at = at
		placed.box = box.grow(0.2)
		placed.entry = index
		return placed
	return null
