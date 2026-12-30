class_name EstateLand
## The Estate's ground as a blueprint grid (Phase 3, batch b): the squares the party owns, what grows or
## lies on them, and where each building stands. Run.estate.land holds it:
## {cells: [[x, y]], features: [{kind, cells: [[x, y]], left}], lots (bought after the grant)}.
## A building in Run.estate.buildings has at: [x, y] (its top-left square) and turn (0-3, quarter turns).
## A work on a feature (a waterwheel, a quarry) is in Run.estate.works: [{id, at, ready}], and buildings
## and works still going up have ready: the Term they work from.
##
## Squares are twelve metres a side. The grant is 4 x 4 with the house on 2 x 2 of it; more ground comes
## in 2 x 2 lots touching what's owned. The Estate's size (Homestead to Demesne) follows the ground.

const CELL := 12.0                  ## metres a side: room round every building, and to fight in
const FIRST := Vector2i(4, 4)       ## the grant
const HOUSE_AT := Vector2i(1, 0)    ## the house's top-left square, 2 x 2
const HOUSE := Vector2i(2, 2)
const LOT := 2                      ## more land comes 2 x 2
const LOT_PRICE := 100
const LOT_RISE := 50
const NEIGHBOURS_FROM := 44         ## past a Hall, each lot buys out a neighbour
const NEIGHBOUR_INFLUENCE := 1
## The squares a size needs: Homestead, Manor, Hall, Keep, Demesne.
const TIER_AT: Array[int] = [16, 28, 44, 64, 88]

## Buildings' footprints, before turning: [across, down].
const FOOTPRINT := {
	"herb_garden": Vector2i(1, 1), "watchtower": Vector2i(1, 1), "vault": Vector2i(1, 1),
	"granary": Vector2i(2, 1), "stables": Vector2i(2, 1), "training_yard": Vector2i(2, 1),
	"barracks": Vector2i(2, 2), "bank": Vector2i(2, 2), "market_hall": Vector2i(2, 2), "forge": Vector2i(2, 2), "library": Vector2i(2, 2),
	"alchemy_lab": Vector2i(2, 1), "enchanting_table": Vector2i(1, 1),
	"abbey": Vector2i(3, 2), "atlas_guild": Vector2i(3, 2),
}

## The land's features, and how many Terms of work clear one (0: it stays).
const FEATURES := {
	"stream": {"name": "a stream", "clears": 0},
	"trees": {"name": "a stand of trees", "clears": 4},
	"outcrop": {"name": "a rocky outcrop", "clears": 4},
	"marsh": {"name": "a marshy spring", "clears": 0},
	"ruin": {"name": "an old ruin", "clears": 0},
	"clay": {"name": "a clay pit", "clears": 6},
}
## Works: built on a feature's square, 1 x 1. cost in Holdings, staff in Retainers. clears: working it wears
## the feature away, a Term at a time, and when it's gone the work's done and the ground is free.
const WORKS := {
	"waterwheel": {"name": "Waterwheel", "on": "stream", "cost": 1, "staff": 1,
		"text": "Turns for the building beside it: that building counts one upgrade higher (past two, if need be)."},
	"weir": {"name": "Fish Weir", "on": "stream", "cost": 1, "staff": 1, "text": "50 more Camp Supplies for the wagon each month."},
	"woodcutter": {"name": "Woodcutter's Hut", "on": "trees", "cost": 1, "staff": 2, "clears": true,
		"text": "A load of timber each Term toward the next building, felling the stand as it goes."},
	"lodge": {"name": "Hunting Lodge", "on": "trees", "cost": 1, "staff": 1, "text": "50 more Camp Supplies each month, and the trees left standing."},
	"quarry": {"name": "Quarry", "on": "outcrop", "cost": 1, "staff": 2, "clears": true,
		"text": "A load of building stone each Term, and now and then a Good Stone for the Vault, until the outcrop is quarried flat."},
	"herb_beds": {"name": "Herb Beds", "on": "marsh", "cost": 1, "staff": 1, "text": "A Good Flora each Term, kept in the stores."},
	"brickworks": {"name": "Brickworks", "on": "clay", "cost": 1, "staff": 2, "clears": true,
		"text": "A load of bricks each Term toward the next building, until the pit is dug out."},
}
const W_ORDER: Array[String] = ["waterwheel", "weir", "woodcutter", "lodge", "quarry", "herb_beds", "brickworks"]
const LOADS_PER_HOLDING := 3        ## timber, stone or bricks: this many loads pay a Holding of a building
const STONE_CHANCE := 0.5
const SUPPLIES := 50
## What the land is like, by the region its town is in: the features its plots are dealt from.
const REGION_FEATURES := {
	"": ["trees", "stream", "outcrop", "marsh", "clay", "ruin"],
	"crypt": ["trees", "stream", "marsh", "ruin", "clay"],
	"wildwood": ["trees", "trees", "stream", "marsh", "ruin"],
	"deep": ["outcrop", "outcrop", "stream", "clay", "ruin"],
}


static func key(c: Vector2i) -> Array:
	return [c.x, c.y]


static func cell(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


static func owned(land: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for a: Array in land.get("cells", []):
		out.append(cell(a))
	return out


static func owns(land: Dictionary, c: Vector2i) -> bool:
	return key(c) in land.get("cells", [])


## The grant: 4 x 4, the house on the north middle, two or three features from the region and the seed.
static func grant(seed_value: int, region := "") -> Dictionary:
	var land := {"cells": [], "features": [], "lots": 0}
	for y in FIRST.y:
		for x in FIRST.x:
			land.cells.append([x, y])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "estate land"])
	var free: Array[Vector2i] = []
	for c in owned(land):
		if not _in_house(c) and c.y < FIRST.y - 1:  # the south row stays open for the gate and the lane
			free.append(c)
	for n in rng.randi_range(2, 3):
		_deal(land, rng, free, region)
	return land


## One feature on one of these squares (a stream runs north to south, trees take two side by side).
static func _deal(land: Dictionary, rng: RandomNumberGenerator, free: Array[Vector2i], region: String) -> void:
	var taken := feature_cells(land)
	var open: Array[Vector2i] = free.filter(func(c: Vector2i) -> bool: return not c in taken)
	if open.is_empty():
		return
	var kinds: Array = REGION_FEATURES.get(region, REGION_FEATURES[""])
	var kind := String(kinds[rng.randi_range(0, kinds.size() - 1)])
	var at := open[rng.randi_range(0, open.size() - 1)]
	var cells: Array = [key(at)]
	var next := at + (Vector2i(0, 1) if kind == "stream" else Vector2i(1, 0))
	if kind in ["stream", "trees"] and next in open:
		cells.append(key(next))
	land.features.append({"kind": kind, "cells": cells, "left": int(FEATURES[kind].clears)})


static func _in_house(c: Vector2i) -> bool:
	return Rect2i(HOUSE_AT, HOUSE).has_point(c)


static func feature_cells(land: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for f: Dictionary in land.get("features", []):
		for a: Array in f.cells:
			out.append(cell(a))
	return out


## The feature on a square, or {}.
static func feature_at(land: Dictionary, c: Vector2i) -> Dictionary:
	for f: Dictionary in land.get("features", []):
		if key(c) in f.cells:
			return f
	return {}


## A footprint turned: odd quarter turns swap its sides.
static func turned(size: Vector2i, turn: int) -> Vector2i:
	return Vector2i(size.y, size.x) if posmod(turn, 2) == 1 else size


static func footprint(id: String) -> Vector2i:
	return FOOTPRINT.get(id, Vector2i(1, 1))


## The squares a building covers from its top-left, turned.
static func covers(at: Vector2i, size: Vector2i, turn: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var s := turned(size, turn)
	for y in s.y:
		for x in s.x:
			out.append(at + Vector2i(x, y))
	return out


## Every square something stands on: the house, the buildings and the works. skip: a building's id to leave out.
static func used(e: Dictionary, skip := "") -> Array[Vector2i]:
	var out := covers(HOUSE_AT, HOUSE, 0)
	for b: Dictionary in e.get("buildings", []):
		if b.has("at") and String(b.id) != skip:
			out.append_array(covers(cell(b.at), footprint(String(b.id)), int(b.get("turn", 0))))
	for w: Dictionary in e.get("works", []):
		out.append(cell(w.at))
	return out


## Why a building can't stand here, or "".
static func cant_place(e: Dictionary, id: String, at: Vector2i, turn: int) -> String:
	var land: Dictionary = e.get("land", {})
	var taken := used(e, id)
	for c in covers(at, footprint(id), turn):
		if not owns(land, c):
			return "That runs off your land."
		if c in taken:
			return "Something stands there already."
		if not feature_at(land, c).is_empty():
			return "%s is in the way." % String(FEATURES[feature_at(land, c).kind].name).capitalize()
	return ""


## Why a work can't go on this square, or "".
static func cant_work(e: Dictionary, id: String, at: Vector2i) -> String:
	var land: Dictionary = e.get("land", {})
	var f := feature_at(land, at)
	if f.is_empty() or String(f.kind) != String(WORKS[id].on):
		return "A %s needs %s." % [WORKS[id].name, FEATURES[WORKS[id].on].name]
	if at in used(e):
		return "Something stands there already."
	for w: Dictionary in e.get("works", []):
		if feature_at(land, cell(w.at)) == f and (WORKS[id].get("clears", false) or WORKS[w.id].get("clears", false)):
			return "Something works %s already." % FEATURES[f.kind].name
	return ""


## The ground's size: the most a tier can be with this much land (Demesne needs the House's Influence too).
static func tier_for(land: Dictionary) -> int:
	var n := (land.get("cells", []) as Array).size()
	var tier := 0
	for i in TIER_AT.size():
		if n >= TIER_AT[i]:
			tier = i
	return tier


## What the next 2 x 2 lot costs in coin.
static func lot_price(land: Dictionary) -> int:
	return LOT_PRICE + LOT_RISE * int(land.get("lots", 0))


## The lots that could be bought: 2 x 2, on the even grid, touching what's owned, not already owned.
static func lots(land: Dictionary) -> Array[Vector2i]:
	var have := owned(land)
	var out: Array[Vector2i] = []
	var seen := {}
	for c in have:
		var base := Vector2i(floori(c.x / float(LOT)) * LOT, floori(c.y / float(LOT)) * LOT)
		for step: Vector2i in [Vector2i(LOT, 0), Vector2i(-LOT, 0), Vector2i(0, LOT), Vector2i(0, -LOT)]:
			var lot := base + step
			if seen.has(lot):
				continue
			seen[lot] = true
			if lot.y >= FIRST.y:
				continue  # the road comes in on the south side
			if covers(lot, Vector2i(LOT, LOT), 0).all(func(s: Vector2i) -> bool: return not s in have):
				out.append(lot)
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or a.y == b.y and a.x < b.x)
	return out


## Past a Hall, a lot buys out a neighbour.
static func buys_out(land: Dictionary) -> bool:
	return (land.get("cells", []) as Array).size() >= NEIGHBOURS_FROM


## The lot is the party's. A new feature turns up on it half the time.
static func buy_lot(land: Dictionary, lot: Vector2i, seed_value: int, region := "") -> void:
	var fresh: Array[Vector2i] = []
	for c in covers(lot, Vector2i(LOT, LOT), 0):
		land.cells.append(key(c))
		fresh.append(c)
	land.lots = int(land.get("lots", 0)) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "estate lot", lot.x, lot.y])
	if rng.randf() < 0.5:
		_deal(land, rng, fresh, region)


## An Estate from before the grid: ground for its size, its buildings in a tidy row from the south-west.
static func carry_over(e: Dictionary, seed_value: int, region := "") -> void:
	if e.has("land"):
		return
	var land := grant(seed_value, region)
	land.features.clear()  # the old Estate's ground is cleared already
	var guard := 0
	while (land.cells as Array).size() < TIER_AT[int(e.tier)] and guard < 40:
		guard += 1
		var options := lots(land)
		buy_lot(land, options[guard % options.size()], seed_value, "")
	land.features.clear()
	land.lots = 0
	e["land"] = land
	e["works"] = []
	for b: Dictionary in e.buildings:
		b.erase("at")
	for b: Dictionary in e.buildings:
		var spot := first_fit(e, String(b.id))
		if spot.x >= 0:
			b["at"] = key(Vector2i(spot.x, spot.y))
			b["turn"] = spot.z


## The first place a building fits, scanning from the south row up: Vector3i(x, y, turn), or x = -1.
static func first_fit(e: Dictionary, id: String) -> Vector3i:
	var have := owned(e.land)
	var low := Vector2i(1000, 1000)
	var high := Vector2i(-1000, -1000)
	for c in have:
		low = Vector2i(mini(low.x, c.x), mini(low.y, c.y))
		high = Vector2i(maxi(high.x, c.x), maxi(high.y, c.y))
	for y in range(high.y, low.y - 1, -1):
		for x in range(low.x, high.x + 1):
			for turn in 2:
				if cant_place(e, id, Vector2i(x, y), turn).is_empty():
					return Vector3i(x, y, turn)
	return Vector3i(-1, -1, 0)


## Works up and running.
static func working_works(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var term := int(e.get("term", 0))
	for w: Dictionary in e.get("works", []):
		if int(w.get("ready", 0)) <= term:
			out.append(String(w.id))
	return out


## The building a waterwheel turns for: one touching its square, the first built. "" if none.
static func wheel_turns(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for w: Dictionary in e.get("works", []):
		if String(w.id) != "waterwheel" or int(w.get("ready", 0)) > int(e.get("term", 0)):
			continue
		var at := cell(w.at)
		for b: Dictionary in e.get("buildings", []):
			if not b.has("at"):
				continue
			var near := covers(cell(b.at), footprint(String(b.id)), int(b.get("turn", 0))).any(func(c: Vector2i) -> bool: return absi(c.x - at.x) + absi(c.y - at.y) == 1)
			if near and not String(b.id) in out:
				out.append(String(b.id))
				break
	return out


## How many Holdings the stockpile of timber, stone and bricks pays toward a building of this cost.
static func stock_pays(e: Dictionary, cost: int) -> int:
	return mini(int(e.get("stock", 0)) / LOADS_PER_HOLDING, cost)


# --- Defence by where things stand ---

const TOWER_REACH := 2              ## a Watchtower sees the squares within 2 of it
const SIDES := {"north": Vector2i.UP, "east": Vector2i.RIGHT, "west": Vector2i.LEFT, "south": Vector2i.DOWN}


## The land's outline: [square, the way out] for each side of a square with no land beyond it. The south
## edge of the grant's own row is the road's, and the gate's.
static func edges(land: Dictionary) -> Array:
	var have := owned(land)
	var out: Array = []
	for c in have:
		for way: String in SIDES:
			var step: Vector2i = SIDES[way]
			if c + step in have:
				continue
			if way == "south" and c.y == FIRST.y - 1 and Rect2i(Vector2i.ZERO, FIRST).has_point(c):
				continue
			out.append([c, way])
	return out


static func edge_key(edge: Array) -> Array:
	return [edge[0].x, edge[0].y, edge[1]]


## Squares a working Watchtower sees.
static func covered(e: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not Estate.has(e, "watchtower"):
		return out
	for b: Dictionary in e.buildings:
		if String(b.id) != "watchtower" or not b.has("at"):
			continue
		var at := cell(b.at)
		for y in range(-TOWER_REACH, TOWER_REACH + 1):
			for x in range(-TOWER_REACH, TOWER_REACH + 1):
				if not at + Vector2i(x, y) in out:
					out.append(at + Vector2i(x, y))
	return out


## How much of the outline the walls run along, 0 to 1.
static func wall_share(e: Dictionary) -> float:
	var all := edges(e.get("land", {}))
	if all.is_empty() or not e.get("walls", false):
		return 0.0
	var walled: Array = e.get("walled", [])
	return all.filter(func(edge: Array) -> bool: return edge_key(edge) in walled).size() / float(all.size())


## The walls go up round all the land there is now; ground bought later is open until it's walled too.
static func wall_round(e: Dictionary) -> void:
	e.walls = true
	var walled: Array = []
	for edge: Array in edges(e.get("land", {})):
		walled.append(edge_key(edge))
	e["walled"] = walled


## The side a Raid comes in from: the most open edge, neither walled nor watched. North on a tie.
static func open_side(e: Dictionary) -> String:
	var watched := covered(e)
	var walled: Array = e.get("walled", []) if e.get("walls", false) else []
	var open := {}
	for way: String in SIDES:
		open[way] = 0
	for edge: Array in edges(e.get("land", {})):
		if not edge[0] in watched and not edge_key(edge) in walled:
			open[edge[1]] = int(open[edge[1]]) + 1
	var best := "north"
	for way: String in ["north", "east", "west", "south"]:
		if int(open[way]) > int(open[best]):
			best = way
	return best


## The open squares on that side's edge, for raiders to come in by: never the house's or a building's.
## With that side all built over, any open square on the land's edge.
static func edge_squares(e: Dictionary, way: String) -> Array[Vector2i]:
	var taken := used(e)
	var out: Array[Vector2i] = []
	var anywhere: Array[Vector2i] = []
	for edge: Array in edges(e.get("land", {})):
		var c: Vector2i = edge[0]
		if c in taken:
			continue
		if edge[1] == way and not c in out:
			out.append(c)
		if not c in anywhere:
			anywhere.append(c)
	return out if not out.is_empty() else anywhere


## Where a duel's fought on the land: the open square nearest the Training Yard if one stands, or else
## nearest the house's door.
static func ring(e: Dictionary) -> Vector2i:
	var land: Dictionary = e.get("land", {})
	var toward := Vector2(HOUSE_AT) + Vector2(HOUSE.x / 2.0, HOUSE.y + 0.5)
	for b: Dictionary in e.get("buildings", []):
		if String(b.id) == "training_yard" and b.has("at"):
			var s := turned(footprint("training_yard"), int(b.get("turn", 0)))
			toward = Vector2(cell(b.at)) + Vector2(s) / 2.0
	var taken := used(e)
	var best := Vector2i(-1000, -1000)
	for c in owned(land):
		if c in taken or not feature_at(land, c).is_empty():
			continue
		if best.x == -1000 or (Vector2(c) + Vector2.ONE * 0.5).distance_to(toward) < (Vector2(best) + Vector2.ONE * 0.5).distance_to(toward):
			best = c
	return best if best.x != -1000 else HOUSE_AT + Vector2i(0, HOUSE.y)


## The old ruins on the land, by square.
static func ruins(e: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for f: Dictionary in e.get("land", {}).get("features", []):
		if String(f.kind) == "ruin":
			out.append(cell(f.cells[0]))
	return out


## A town's region, for its land's look: Board's names, "" for the rest.
static func region_of(town: String) -> String:
	return String(Board.REGION.get(town, ""))


## Stake out a building or a work on the blueprint: it goes up with the next Term of Estate Management.
## Placing is free. Why not, or "".
## moving: a building that stands already, staked out where it's to go (see moving()).
static func plan(e: Dictionary, id: String, at: Vector2i, turn: int, moving := false) -> String:
	if moving and (WORKS.has(id) or not Estate.built(e).has(id)):
		return "Only a building that stands can be moved."
	var why := cant_work(e, id, at) if WORKS.has(id) else cant_place(e, id, at, turn)
	if why:
		return why
	for p: Dictionary in e.get("plans", []):
		if String(p.id) == id:
			return "It's staked out already."
		if at in covers(cell(p.at), footprint(String(p.id)) if not WORKS.has(String(p.id)) else Vector2i.ONE, int(p.get("turn", 0))):
			return "Something else is staked out there."
	if not moving and not WORKS.has(id) and Estate.built(e).has(id):
		return "There's one already."
	if not e.has("plans"):
		e["plans"] = []
	var p := {"id": id, "at": key(at), "turn": turn}
	if moving:
		p["move"] = true
	e.plans.append(p)
	return ""


## A standing building staked out somewhere new, to be carried there.
static func moving(e: Dictionary, id: String) -> bool:
	for p: Dictionary in e.get("plans", []):
		if String(p.id) == id:
			return bool(p.get("move", false))
	return false


## What a plan costs in Holdings before the stockpile: a move, half the building's.
static func plan_cost(e: Dictionary, id: String) -> int:
	return cost(id) / 2 if moving(e, id) else cost(id)


static func unplan(e: Dictionary, id: String) -> void:
	for p: Dictionary in e.get("plans", []).duplicate():
		if String(p.id) == id:
			e.plans.erase(p)


static func cost(id: String) -> int:
	return int(WORKS[id].cost) if WORKS.has(id) else int(Estate.BUILDINGS[id].cost)


static func name_of(id: String) -> String:
	return String(WORKS[id].name) if WORKS.has(id) else String(Estate.BUILDINGS[id].name)


## Pulled down: half its Holdings back, rounded down. Returns them.
static func pull_down(e: Dictionary, id: String) -> int:
	unplan(e, id)  # a move staked for it, too
	for b: Dictionary in e.get("buildings", []).duplicate():
		if String(b.id) == id:
			e.buildings.erase(b)
			return cost(id) / 2
	for w: Dictionary in e.get("works", []).duplicate():
		if String(w.id) == id:
			e.works.erase(w)
			return cost(id) / 2
	return 0


## A Term of work on the land: loads for the stockpile, the features worn away, and what it turned up.
## Returns lines for the Estate's news. rng: the Term's own.
static func work_term(e: Dictionary, rng: RandomNumberGenerator, staffed: Array[String]) -> Array[String]:
	var said: Array[String] = []
	var land: Dictionary = e.get("land", {})
	var done: Array = []
	for w: Dictionary in e.get("works", []):
		var id := String(w.id)
		if not id in staffed:
			continue
		match id:
			"woodcutter", "quarry", "brickworks":
				e.stock = int(e.get("stock", 0)) + 1
				if id == "quarry" and rng.randf() < STONE_CHANCE:
					e.vault.append(Items.treasure(["a block of veined building stone", "Stones", "Good"]))
				var f := feature_at(land, cell(w.at))
				if not f.is_empty():
					f.left = int(f.left) - 1
					if int(f.left) <= 0:
						land.features.erase(f)
						done.append(w)
						said.append("The %s has worked %s out: the ground there is clear to build on." % [WORKS[id].name, FEATURES[f.kind].name])
			"herb_beds":
				e.herbs = int(e.get("herbs", 0)) + 1
	for w in done:
		e.works.erase(w)
	return said
