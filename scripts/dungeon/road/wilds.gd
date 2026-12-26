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

const _TURN := Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)), Vector3.ZERO)


## "forest" or "field": what a card's ground looks like.
static func look(card: String) -> String:
	return "forest" if String(JourneyCards.DATA.get(card, {}).get("biome", "")) == "Forest" else "field"


## {tiles: the road in order then the side ground, chain: how many are road, event: the card's place's index}.
## back: the way home, the same road walked from its far end.
static func plan(seed_value: int, place: String, card_look: String, back := false) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var length := rng.randi_range(LENGTH.x, LENGTH.y)
	var event := rng.randi_range(2, length - 3)
	var chain: Array[Stitcher.Placed] = []
	for attempt in ATTEMPTS:
		chain = _road(rng, length, event, place, card_look)
		if chain.size() == length:
			break
	if chain.size() != length:  # never seen, but a card's place alone is still a road
		push_error("Wilds: no road of %d pieces" % length)
		chain = Stitcher.fixed([{"path": place, "entry": "DoorS", "exit": "DoorN"}])
		event = 0
	var tiles: Array[Stitcher.Placed] = chain.duplicate()
	_side_ground(rng, tiles, chain.size(), event, card_look)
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
	return {"tiles": tiles, "chain": chain.size(), "event": event}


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


static func _road(rng: RandomNumberGenerator, length: int, event: int, place: String, card_look: String) -> Array[Stitcher.Placed]:
	var out: Array[Stitcher.Placed] = []
	for i in length:
		var path := place if i == event else FOLDER + "%s_%s.tscn" % [card_look, ROAD_PIECES[rng.randi_range(0, ROAD_PIECES.size() - 1)]]
		var names: Array = Stitcher.blueprint(path).names
		var entries := road_doors(path)
		if i == event:
			entries.assign([names.find("DoorS")])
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
		placed.exit = names.find("DoorN") if i == event else exits[rng.randi_range(0, exits.size() - 1)]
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
			if not index in tiles[i].used:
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
