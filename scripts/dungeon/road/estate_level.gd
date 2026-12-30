class_name EstateLevel
extends TownLevel
## The party's Estate (scripts/data/estate.gd), a short ride from its town: the house, bigger with each
## size, and a building on each plot that's been built, in plain shapes with their names over the door.
## Marks, through landmark_requested as in town: "estate_hall" (the Steward and the Treasury),
## "estate_terms" (a Term at home), "estate_leave" (back to town), and at the buildings that do
## something you walk up to: "estate_vault", "estate_granary", "estate_herbs", "wainwright" and
## "wagons" at the Stables & Yard, "train" at the Training Yard or the Library.

## The house by size: [width, depth, height]. It stands on its 2 x 2 squares with room all round.
const HOUSE := [[9.0, 6.0, 3.2], [12.0, 7.5, 4.2], [15.0, 8.5, 5.4], [16.5, 9.5, 7.0], [18.0, 10.0, 8.5]]
## Clear ground left round a building on its squares, at its sides.
const MARGIN := 3.0
## In front of its door: a dooryard, so the door's prompts never stand against a hedge. And behind it.
const DOORYARD := 5.0
const BACKING := 2.0
## Names hang over the roofs and fade out when the camera's this close, so they never fill the screen.
const SIGN_NEAR := 7.0
## A building's [width (along the lane), depth, height, wall colour, roof colour].
const LOOK := {
	"granary": [3.4, 3.4, 3.6, Color("8a6a44"), Color("6a5030")],
	"herb_garden": [3.6, 4.0, 0.5, Color("4f7a3a"), Color("4f7a3a")],
	"watchtower": [2.2, 2.2, 7.0, Color("8a8478"), Color("4a3a2a")],
	"vault": [2.8, 2.8, 2.4, Color("5a5e62"), Color("3a3e42")],
	"stables": [3.6, 5.0, 3.0, Color("7a5a3a"), Color("8a7444")],
	"training_yard": [3.8, 4.6, 1.1, Color("7a5a3a"), Color("7a5a3a")],
	"barracks": [3.6, 5.6, 3.2, Color("7a7468"), Color("4a3a2a")],
	"bank": [3.2, 3.6, 3.6, Color("c9c2b4"), Color("26262a")],
	"market_hall": [3.8, 6.0, 3.8, Color("a8977a"), Color("8a4a3a")],
	"forge": [3.2, 3.8, 3.0, Color("5a5048"), Color("26262a")],
	"alchemy_lab": [3.4, 3.4, 3.2, Color("8a8070"), Color("3f5a4a")],
	"enchanting_table": [3.0, 3.0, 3.4, Color("6a6080"), Color("3a2e4a")],
	"library": [3.4, 4.6, 4.2, Color("d8d0c0"), Color("4f6a8a")],
	"abbey": [3.6, 5.6, 4.6, Color("d8d0c0"), Color("8a7444")],
	"atlas_guild": [3.4, 4.4, 4.0, Color("a8977a"), Color("4f8a6a")],
}
## The marks a working building puts at its door: [what, words].
const DOORS := {
	"vault": [["estate_vault", "Hold to open the Vault"]],
	"granary": [["estate_granary", "Hold to see what the Granary has put by"]],
	"herb_garden": [["estate_herbs", "Hold to see what's grown in the Herb Garden"]],
	"alchemy_lab": [["estate_lab", "Hold to tend the cauldron"]],
	"enchanting_table": [["estate_table", "Hold to sit at the Enchanting Table"]],
	"stables": [["wainwright", "Hold to see your own wainwright"], ["wagons", "Hold to look over the yard's wagons"]],
	"training_yard": [["train", "Hold to train in the yard"]],
	"library": [["train", "Hold to study and train in the Library"]],
}


static func open_estate() -> EstateLevel:
	var level := EstateLevel.new()
	level.town = String(Run.estate.town)
	level.setup({"id": 0, "kind": "town", "name": Estate.title(Run.estate), "seed": hash([Run.seed_value, "estate"]), "chain": 1,
		"threat": 0, "race": "", "shrine": false, "omens": [], "boons": []})
	return level


func _tile() -> String:
	return "estate"


## The house, the buildings and the works, put up with the land before the navigation is baked, so
## everyone walks round them. Their doors, by building, for the marks.
var _doors := {}


func _raise() -> void:
	var e := Run.estate
	var size: Array = HOUSE[int(e.tier)]
	_building(house_door(), size[0], size[1], size[2], Color("a8977a"), Color("6a5030"), Estate.size(e).name)
	var work := Estate.working(e)
	for b: Dictionary in e.buildings:
		var id := String(b.id)
		if not b.has("at"):
			continue
		var going_up := int(b.get("ready", 0)) > int(e.get("term", 0))
		var name: String = Estate.BUILDINGS[id].name + (" (going up)" if going_up else "" if id in work else " (too few hands)")
		_doors[id] = _grid_building(EstateLand.cell(b.at), EstateLand.footprint(id), int(b.get("turn", 0)), LOOK[id], name, going_up, Estate.ups(e, id), id)
	for w: Dictionary in e.get("works", []):
		_work(String(w.id), EstateLand.cell(w.at), int(w.get("ready", 0)) > int(e.get("term", 0)))


func _spawn_props() -> void:
	var e := Run.estate
	var hall := house_door()
	_mark_at(hall, "estate_hall", "Hold to see the Steward about the Estate")
	_mark_at(hall * Transform3D(Basis.IDENTITY, Vector3(3.0, 0, 0.4)), "estate_terms", "Hold to spend a Term at home (%d days)" % Lifestyles.DAYS)
	_mark("Gate", "estate_leave", "Hold to ride back into %s" % town)
	var work := Estate.working(e)
	var marked: Array[String] = []
	for b: Dictionary in e.buildings:
		var id := String(b.id)
		if not _doors.has(id):
			continue
		var door: Transform3D = _doors[id]
		if id == String(e.get("haunted", "")):
			_mark_at(door, "estate_haunt", "Hold to go down under the %s, after what's stirring there" % Estate.BUILDINGS[id].name)
		if not id in work:
			continue
		var shift := 0.0
		for mark: Array in DOORS.get(id, []):
			if mark[0] in marked:
				continue  # one training mark is enough
			marked.append(mark[0])
			_mark_at(door * Transform3D(Basis.IDENTITY, Vector3(shift, 0, 0)), mark[0], mark[1])
			shift += 3.0
	var ruins := EstateLand.ruins(e)
	if not ruins.is_empty():
		_mark_at(Transform3D(Basis.IDENTITY, _ground(square(ruins[0]) + Vector3(0, 0, 3.4))), "estate_ruin", "Hold to go down into the old ruin")
	for p: Dictionary in e.get("plans", []):
		var id := String(p.id)
		_stakes(EstateLand.cell(p.at), Vector2i.ONE if EstateLand.WORKS.has(id) else EstateLand.turned(EstateLand.footprint(id), int(p.get("turn", 0))), EstateLand.name_of(id))
	# Retainers about the yard: a figure for every few of them.
	var coats: Array = []
	for i in clampi(int(e.retainers) / 3 + 1, 1, 5):
		coats.append([Color("7a5a3a"), Color("5a6a4a"), Color("8a7a9a"), Color("6a5a48"), Color("a06a3a")][i])
	_folk(Transform3D(Basis.IDENTITY, hall.origin + Vector3(-4.5, 0, 2.5)), coats)


# --- The land (EstateLand), laid before the navigation is baked ---

## Square (0, 0)'s north-west corner in the tile: the grant centred across it, its south edge where the
## strip the road comes in by begins (the gate's at the tile's south end).
const LAND_SOUTH := 14.0
const CORNER := Vector3(-EstateLand.FIRST.x * EstateLand.CELL / 2.0, 0, LAND_SOUTH - EstateLand.FIRST.y * EstateLand.CELL)
const STRIP := 4.0
const HEDGE := 2.4
const WALL := 3.2
const LANE := 2.4


## The house's door, facing out of it to the south: the house stands behind it on its own squares.
func house_door() -> Transform3D:
	var front := (square(EstateLand.HOUSE_AT) + square(EstateLand.HOUSE_AT + EstateLand.HOUSE - Vector2i.ONE)) / 2.0
	front.z += EstateLand.HOUSE.y * EstateLand.CELL / 2.0 - MARGIN
	return Transform3D(Basis(Vector3.UP, PI), front)  # the land is flat


## A square's centre, in the world.
func square(c: Vector2i) -> Vector3:
	return tiles[0].node.global_transform * (CORNER + Vector3((c.x + 0.5) * EstateLand.CELL, 0, (c.y + 0.5) * EstateLand.CELL))


func _before_bake() -> void:
	Run.estate_land()
	var node: MapTile = tiles[0].node
	# The yard's fixed plots, furrows, lone trees, lane and banks go: the land is drawn from the blueprint.
	for child in node.get_children() + node.get_node("Geometry").get_children():
		var named := String(child.name)
		for word: String in ["Plot", "Furrow", "Crown", "Trunk", "Bank", "Lane", "Ground", "Yard", "Footings"]:
			if named.begins_with(word):
				child.get_parent().remove_child(child)
				child.free()
				break
	var land: Dictionary = Run.estate.land
	var have := EstateLand.owned(land)
	for c in have:  # the land's own ground, square by square (the tile's ground is gone)
		_solid(square(c) + Vector3(0, -0.25, 0), Vector3(EstateLand.CELL, 0.5, EstateLand.CELL), "grass")
	var t := tiles[0].node.global_transform
	var wide := EstateLand.FIRST.x * EstateLand.CELL
	_solid(t * Vector3(0, -0.25, LAND_SOUTH + STRIP / 2.0), Vector3(wide, 0.5, STRIP), "grass")
	# Hedges round the land, stone where the walls run, and hedges round the strip by the gate.
	var half := EstateLand.CELL / 2.0
	var walled: Array = Run.estate.get("walled", []) if Run.estate.get("walls", false) else []
	for edge: Array in EstateLand.edges(land):
		var side: Vector2i = EstateLand.SIDES[edge[1]]
		var wall := EstateLand.edge_key(edge) in walled
		var high := WALL if wall else HEDGE
		var mid := square(edge[0]) + Vector3(side.x, 0, side.y) * half
		var long := Vector3(EstateLand.CELL + 0.4, high, 0.8 if wall else 0.6) if side.y != 0 else Vector3(0.8 if wall else 0.6, high, EstateLand.CELL + 0.4)
		_solid(mid + Vector3(0, high / 2.0, 0), long, "wall" if wall else "hedge")
	var gap := 1.8  # the gateposts stand either side of it
	_solid(t * Vector3(-wide / 2.0, HEDGE / 2.0, LAND_SOUTH + STRIP / 2.0), Vector3(0.6, HEDGE, STRIP), "hedge")
	_solid(t * Vector3(wide / 2.0, HEDGE / 2.0, LAND_SOUTH + STRIP / 2.0), Vector3(0.6, HEDGE, STRIP), "hedge")
	for way: float in [-1.0, 1.0]:
		_solid(t * Vector3(way * (gap + wide / 2.0) / 2.0, HEDGE / 2.0, LAND_SOUTH + STRIP - 0.2), Vector3(wide / 2.0 - gap + 0.3, HEDGE, 0.6), "hedge")
	for f: Dictionary in land.get("features", []):
		for a: Array in f.cells:
			_feature(String(f.kind), EstateLand.cell(a))
	_paths()
	_raise()


## A solid box on the land: it turns feet and counts for the navigation.
func _solid(centre: Vector3, extent: Vector3, material: String, rough := false) -> CSGBox3D:
	var box := CSGBox3D.new()
	box.size = extent
	box.use_collision = true
	box.collision_layer = 1
	box.material = load("res://materials/%s.tres" % material)
	_region.add_child(box)
	box.global_position = centre
	if rough:
		box.rotation.y = _rng.randf_range(-0.4, 0.4)
	return box


## Flat ground with a look: walked over.
func _patch(centre: Vector3, extent: Vector2, material: String, lift := 0.02) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(extent.x, 0.02, extent.y)
	mesh.mesh = box
	mesh.material_override = load("res://materials/%s.tres" % material)
	add_child(mesh)
	mesh.global_position = centre + Vector3(0, lift, 0)


func _feature(kind: String, c: Vector2i) -> void:
	var at := square(c)
	var cell := EstateLand.CELL
	var k := cell / 8.0  # spread over the square
	match kind:
		"stream":
			_patch(at, Vector2(2.6, cell), "water", 0.03)
			_patch(at, Vector2(3.6, cell), "mud", 0.015)
		"trees":
			for n in 6:
				var spot := at + Vector3(_rng.randf_range(-2.8, 2.8), 0, _rng.randf_range(-2.8, 2.8)) * k
				_solid(spot + Vector3(0, 1.4, 0), Vector3(0.5, 2.8, 0.5), "bark")
				var crown := MeshInstance3D.new()
				var ball := SphereMesh.new()
				ball.radius = 1.6
				ball.height = 2.8
				crown.mesh = ball
				crown.material_override = load("res://materials/leaf.tres")
				add_child(crown)
				crown.global_position = spot + Vector3(0, 3.6, 0)
		"outcrop":
			for n in 4:
				var rock := Vector3(_rng.randf_range(1.6, 3.0), _rng.randf_range(1.0, 2.2), _rng.randf_range(1.6, 3.0))
				_solid(at + Vector3(_rng.randf_range(-2.0, 2.0) * k, rock.y / 2.0, _rng.randf_range(-2.0, 2.0) * k), rock, "scree", true)
		"marsh":
			_patch(at, Vector2(cell - 1.5, cell - 1.5), "moss", 0.015)
			_patch(at, Vector2(2.4, 2.0), "spring_water", 0.03)
		"ruin":
			_patch(at, Vector2(cell - 2.0, cell - 2.0), "ruinfloor", 0.015)
			for n in 4:
				var wall := Vector3(_rng.randf_range(1.5, 4.0), _rng.randf_range(0.8, 2.4), 0.6)
				var piece := _solid(at + Vector3(_rng.randf_range(-2.5, 2.5) * k, wall.y / 2.0, _rng.randf_range(-2.5, 2.5) * k), wall, "ruinstone", true)
				piece.rotation.y += PI / 2.0 * (n % 2)
		"clay":
			_patch(at, Vector2(cell - 2.0, cell - 2.0), "clay", 0.015)


## Lanes from the gate to the house and to each building's door, over open squares (the house's own too).
func _paths() -> void:
	var e := Run.estate
	var land: Dictionary = e.land
	var blocked: Array[Vector2i] = []
	for b: Dictionary in e.buildings:
		if b.has("at"):
			blocked.append_array(EstateLand.covers(EstateLand.cell(b.at), EstateLand.footprint(String(b.id)), int(b.get("turn", 0))))
	for f: Dictionary in land.get("features", []):
		if String(f.kind) in ["trees", "outcrop", "ruin"]:
			for a: Array in f.cells:
				blocked.append(EstateLand.cell(a))
	var gate := Vector2i(1, EstateLand.FIRST.y - 1)
	var goals: Array[Vector2i] = [Vector2i(1, 1)]
	for b: Dictionary in e.buildings:
		if b.has("at"):
			goals.append(_door_square(EstateLand.cell(b.at), EstateLand.footprint(String(b.id)), int(b.get("turn", 0))))
	var laid := {}
	for goal in goals:
		var route := _route(gate, goal, EstateLand.owned(land), blocked)
		for i in range(route.size() - 1):
			var key := [route[i], route[i + 1]]
			if laid.has(key):
				continue
			laid[key] = true
			var a := square(route[i])
			var b2 := square(route[i + 1])
			var mid := (a + b2) / 2.0
			var along := absf(b2.x - a.x) > 0.1
			_patch(mid, Vector2(EstateLand.CELL + LANE if along else LANE, LANE if along else EstateLand.CELL + LANE), "road", 0.025)
	# From the land's south edge out through the gate.
	var t := tiles[0].node.global_transform
	_patch(t * Vector3(0, 0, 14.0 + STRIP / 2.0), Vector2(LANE + 1.0, STRIP), "road", 0.025)
	_patch(square(gate) + Vector3(EstateLand.CELL / 2.0, 0, EstateLand.CELL / 4.0), Vector2(LANE + 1.0, EstateLand.CELL / 2.0), "road", 0.025)


## The square in front of a building's door.
func _door_square(at: Vector2i, size: Vector2i, turn: int) -> Vector2i:
	var s := EstateLand.turned(size, turn)
	match posmod(turn, 4):
		0:
			return at + Vector2i(s.x / 2, s.y)
		1:
			return at + Vector2i(-1, s.y / 2)
		2:
			return at + Vector2i(s.x / 2, -1)
	return at + Vector2i(s.x, s.y / 2)


## The shortest way over open squares, by steps north, south, east and west. Empty if there's none.
func _route(from: Vector2i, to: Vector2i, open: Array[Vector2i], blocked: Array[Vector2i]) -> Array[Vector2i]:
	var came := {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == to:
			var out: Array[Vector2i] = [c]
			while c != from:
				c = came[c]
				out.push_front(c)
			return out
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n := c + step
			if n in open and not came.has(n) and (not n in blocked or n == to):
				came[n] = c
				queue.append(n)
	return []


## A building on its squares, its door on the side it was turned to. Returns where its door is (facing out).
func _grid_building(at: Vector2i, size: Vector2i, turn: int, look: Array, label: String, going_up: bool, ups: int, id := "") -> Transform3D:
	var s := EstateLand.turned(size, turn)
	var centre := (square(at) + square(at + s - Vector2i.ONE)) / 2.0
	var facing: float = [0.0, -PI / 2.0, PI, PI / 2.0][posmod(turn, 4)]  # door to the south, west, north, east
	var width := size.x * EstateLand.CELL - MARGIN * 2.0
	var depth := size.y * EstateLand.CELL - DOORYARD - BACKING
	var back := (BACKING - DOORYARD) / 2.0  # the body sits back from the door side
	var height: float = look[2] * (0.45 if going_up else 1.0) + 0.6 * ups
	var holder := Node3D.new()
	_region.add_child(holder)  # baked into the navigation: walked round
	holder.global_transform = Transform3D(Basis(Vector3.UP, facing), centre)
	if look[2] <= 1.5 and not going_up:
		_open_ground(holder, id, width, depth, back, look)
	else:
		var body := CSGBox3D.new()
		body.use_collision = look[2] > 1.5
		body.size = Vector3(width, height, depth)
		body.position = Vector3(0, height * 0.5, back)
		body.material = _plain(Color("b8a27a") if going_up else look[3])
		holder.add_child(body)
	if look[2] > 1.5 and not going_up:
		var top := CSGBox3D.new()
		top.size = Vector3(width + 0.5, 0.35, depth + 0.5)
		top.position = Vector3(0, height + 0.17, back)
		top.material = _plain(look[4])
		holder.add_child(top)
		var door := CSGBox3D.new()
		door.size = Vector3(1.2, 2.1, 0.08)
		door.position = Vector3(0, 1.05, back + depth / 2.0 + 0.02)
		door.material = _plain(Color("4a3226"))
		holder.add_child(door)
		if id == "alchemy_lab":
			_lab_dressing(holder, width, depth, height, back)
		elif id == "enchanting_table":
			_table_dressing(holder, width, depth, back)
	if going_up:  # scaffolding
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var pole := CSGBox3D.new()
			pole.size = Vector3(0.18, look[2], 0.18)
			pole.position = Vector3(corner.x * (width / 2.0 + 0.3), look[2] / 2.0, back + corner.y * (depth / 2.0 + 0.3))
			pole.material = load("res://materials/timber.tres")
			holder.add_child(pole)
	var sign := _sign(label, 56)
	sign.position = Vector3(0, maxf(height, 2.0) + 1.4, back)
	holder.add_child(sign)
	return holder.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0, back + depth / 2.0 + 1.6))


## The Alchemist's Lab: a brick chimney at the back, and the cauldron out by the door on its fire, glowing.
func _lab_dressing(holder: Node3D, width: float, depth: float, height: float, back: float) -> void:
	var chimney := CSGBox3D.new()
	chimney.size = Vector3(0.9, 2.0, 0.9)
	chimney.position = Vector3(width / 2.0 - 1.0, height + 1.0, back - depth / 2.0 + 0.8)
	chimney.material = _plain(Color("7a4a3a"))
	holder.add_child(chimney)
	var front := back + depth / 2.0
	var pot := CSGCylinder3D.new()
	pot.radius = 0.55
	pot.height = 0.7
	pot.sides = 16
	pot.position = Vector3(-width / 4.0, 0.55, front + 1.0)
	pot.material = _plain(Color("2a2a2e"))
	holder.add_child(pot)
	var brew := CSGCylinder3D.new()
	brew.radius = 0.47
	brew.height = 0.04
	brew.sides = 16
	brew.position = pot.position + Vector3(0, 0.34, 0)
	var glow := _plain(Color("7ad08a"))
	glow.emission_enabled = true
	glow.emission = Color("5ab86a")
	glow.emission_energy_multiplier = 1.5
	brew.material = glow
	holder.add_child(brew)
	for k in 3:  # the legs of the stand, over the fire
		var leg := CSGBox3D.new()
		leg.size = Vector3(0.08, 0.5, 0.08)
		var a := k * TAU / 3.0
		leg.position = pot.position + Vector3(cos(a) * 0.5, -0.3, sin(a) * 0.5)
		leg.material = _plain(Color("2a2a2e"))
		holder.add_child(leg)
	var light := OmniLight3D.new()
	light.light_color = Color("8ae09a")
	light.light_energy = 0.8
	light.omni_range = 3.0
	light.position = pot.position + Vector3(0, 0.8, 0)
	holder.add_child(light)


## The Enchanting Table: a dark slab out by the door, scored with a glowing circle, and a lamp.
func _table_dressing(holder: Node3D, width: float, depth: float, back: float) -> void:
	var front := back + depth / 2.0
	var at := Vector3(-width / 4.0, 0, front + 1.1)
	var slab := CSGBox3D.new()
	slab.size = Vector3(1.4, 0.16, 0.9)
	slab.position = at + Vector3(0, 0.82, 0)
	slab.material = _plain(Color("2e2430"))
	holder.add_child(slab)
	for side: float in [-1.0, 1.0]:
		var leg := CSGBox3D.new()
		leg.size = Vector3(0.14, 0.75, 0.7)
		leg.position = at + Vector3(side * 0.55, 0.37, 0)
		leg.material = _plain(Color("2e2430"))
		holder.add_child(leg)
	var circle := CSGTorus3D.new()
	circle.inner_radius = 0.26
	circle.outer_radius = 0.32
	circle.sides = 6
	circle.ring_sides = 24
	circle.position = at + Vector3(0, 0.91, 0)
	var glow := _plain(Color("b89cff"))
	glow.emission_enabled = true
	glow.emission = Color("9a7ae0")
	glow.emission_energy_multiplier = 1.6
	circle.material = glow
	holder.add_child(circle)
	var light := OmniLight3D.new()
	light.light_color = Color("b89cff")
	light.light_energy = 0.7
	light.omni_range = 2.6
	light.position = at + Vector3(0, 1.4, 0)
	holder.add_child(light)


## A building that's open ground: the Herb Garden's beds in rows with paths between, or the Training
## Yard's fenced mud with a practice post. Fenced on three sides, open to the door side (+Z).
func _open_ground(holder: Node3D, id: String, width: float, depth: float, back: float, look: Array) -> void:
	var piece := func(size: Vector3, at: Vector3, colour: Color, solid: bool) -> void:
		var box := CSGBox3D.new()
		box.size = size
		box.position = at + Vector3(0, 0, back)
		box.material = _plain(colour)
		box.use_collision = solid
		holder.add_child(box)
	if id == "herb_garden":
		piece.call(Vector3(width, 0.06, depth), Vector3(0, 0.03, 0), Color("4a3a2a"), false)  # tilled earth
		var rows := maxi(2, int(width / 1.6))
		for i in rows:
			var x := -width / 2.0 + (i + 0.5) * width / rows
			piece.call(Vector3(0.7, 0.22, depth - 0.8), Vector3(x, 0.11, 0), Color("3a2e22"), false)  # the bed
			for k in int((depth - 1.2) / 0.9):
				var z := -depth / 2.0 + 0.9 + k * 0.9
				var green: Color = [Color("4f7a3a"), Color("6a8a3a"), Color("3f6a4a")][(i + k) % 3]
				piece.call(Vector3(0.34, 0.25 + 0.12 * ((i * 3 + k) % 3), 0.34), Vector3(x, 0.32, z), green, false)
	else:
		piece.call(Vector3(width, 0.04, depth), Vector3(0, 0.02, 0), Color("6a5440"), false)  # trodden mud
		var post := look[3] as Color
		piece.call(Vector3(width, 1.1, 0.16), Vector3(0, 0.55, -depth / 2.0), post, true)
		for side: float in [-1.0, 1.0]:
			piece.call(Vector3(0.16, 1.1, depth), Vector3(side * width / 2.0, 0.55, 0), post, true)
		piece.call(Vector3(0.24, 1.8, 0.24), Vector3(-width / 4.0, 0.9, -depth / 6.0), Color("4a3a2a"), true)  # the post
		piece.call(Vector3(1.4, 0.15, 0.16), Vector3(-width / 4.0, 1.3, -depth / 6.0), Color("4a3a2a"), false)
		piece.call(Vector3(0.44, 0.4, 0.44), Vector3(-width / 4.0, 2.0, -depth / 6.0), Color("8a7444"), false)
		piece.call(Vector3(1.2, 1.6, 0.2), Vector3(width / 4.0, 0.8, -depth / 3.0), Color("8a7444"), true)  # a straw target


## A work on its feature's square: a hut, and what it does.
func _work(id: String, at: Vector2i, going_up: bool) -> void:
	var centre := square(at)
	var hut := Vector3(-1.0, 0, -1.0) * (EstateLand.CELL / 2.0 - 2.4)  # in a corner, clear of what it works
	_solid(centre + hut + Vector3(0, 1.2 if not going_up else 0.6, 0), Vector3(2.6, 2.4 if not going_up else 1.2, 2.6), "timber")
	match id:
		"waterwheel":
			var wheel := CSGCylinder3D.new()
			wheel.radius = 2.0
			wheel.height = 0.5
			wheel.material = load("res://materials/wood.tres")
			add_child(wheel)
			wheel.global_position = centre + Vector3(0, 2.0, 0)
			wheel.rotation = Vector3(0, 0, PI / 2.0)
		"weir":
			for k in 5:
				_solid(centre + Vector3(-1.6 + k * 0.8, 0.4, 0), Vector3(0.2, 0.8, 0.2), "timber")
		"woodcutter":
			for k in 3:
				_solid(centre + Vector3(1.5, 0.3 + k * 0.55, 1.5), Vector3(2.4, 0.5, 0.5), "bark")
		"quarry", "brickworks":
			for k in 4:
				_solid(centre + Vector3(1.2 + (k % 2) * 1.1, 0.4 + (k / 2) * 0.8, 1.6), Vector3(1.0, 0.8, 1.0), "stone" if id == "quarry" else "clay")
		"herb_beds":
			for k in 3:
				_patch(centre + Vector3(1.6, 0, -1.6 + k * 1.6), Vector2(3.0, 1.0), "moss", 0.08)
		"lodge":
			_solid(centre + Vector3(1.6, 0.8, 1.6), Vector3(1.6, 1.6, 0.2), "hide")
	var sign := _sign(EstateLand.WORKS[id].name + (" (going up)" if going_up else ""), 48)
	add_child(sign)
	sign.global_position = centre + hut + Vector3(0, 3.8, 0)


## A building staked out on the blueprint: posts at its corners and a cord between.
func _stakes(at: Vector2i, size: Vector2i, label: String) -> void:
	var a := square(at) - Vector3(EstateLand.CELL, 0, EstateLand.CELL) / 2.0 + Vector3(0.8, 0, 0.8)
	var b := square(at + size - Vector2i.ONE) + Vector3(EstateLand.CELL, 0, EstateLand.CELL) / 2.0 - Vector3(0.8, 0, 0.8)
	for p: Vector3 in [a, Vector3(b.x, 0, a.z), b, Vector3(a.x, 0, b.z)]:
		var post := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 0.9, 0.12)
		post.mesh = box
		post.material_override = load("res://materials/timber.tres")
		add_child(post)
		post.global_position = Vector3(p.x, a.y + 0.45, p.z)
	var sign := _sign("%s (staked out)" % label, 48)
	add_child(sign)
	sign.global_position = (a + b) / 2.0 + Vector3(0, 1.4, 0)


## A mark at a door, not at one of the tile's spots.
func _mark_at(at: Transform3D, what: String, words: String) -> void:
	var mark := RoadMark.new()
	mark.words = words
	mark.on_use = func(hero: Fighter) -> void: landmark_requested.emit(what, hero)
	add_child(mark)
	mark.global_transform = at
	marks[what] = mark


## A plain building on a spot: it stands along the spot's +Z, its door at the spot. A flat one (the
## garden, the yard) is a fenced bed instead. Its name hangs over the door.
func _building(at: Transform3D, width: float, depth: float, height: float, walls: Color, roof: Color, label: String) -> void:
	var holder := Node3D.new()
	_region.add_child(holder)  # baked into the navigation: walked round
	holder.global_transform = at
	var body := CSGBox3D.new()
	body.use_collision = height > 1.5
	body.size = Vector3(width, height, depth)
	body.position = Vector3(0, height * 0.5, 0.8 + depth * 0.5)
	body.material = _plain(walls)
	holder.add_child(body)
	if height > 1.5:
		var top := CSGBox3D.new()
		top.size = Vector3(width + 0.5, 0.35, depth + 0.5)
		top.position = Vector3(0, height + 0.17, 0.8 + depth * 0.5)
		top.material = _plain(roof)
		holder.add_child(top)
		var door := CSGBox3D.new()
		door.size = Vector3(1.2, 2.1, 0.08)
		door.position = Vector3(0, 1.05, 0.78)
		door.material = _plain(Color("4a3226"))
		holder.add_child(door)
	var sign := _sign(label, 64)
	sign.position = Vector3(0, height + 1.6, 0.8 + depth * 0.5)
	holder.add_child(sign)


## A name hung in the air: over the roofs, and gone when the camera's close under it.
func _sign(text: String, size_px: int) -> Label3D:
	var sign := Label3D.new()
	sign.text = text
	sign.font_size = size_px
	sign.pixel_size = 0.004
	sign.outline_size = 10
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.visibility_range_begin = SIGN_NEAR
	sign.visibility_range_begin_margin = 2.0
	sign.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return sign


func _plain(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m


# --- A Raid, fought on the land ---

var raiders_here: Pack
var _raid_done := false
var _raid_check := 0.0
const MILITIA_PER := 3              ## a Retainer takes up arms for every this many
const MILITIA_MOST := 4


func _physics_process(delta: float) -> void:
	super(delta)
	if not ready_to_play:
		return
	_raid_check -= delta
	if _raid_check > 0.0:
		return
	_raid_check = 0.5
	if Run.estate.has("raid") and raiders_here == null and not _raid_done:
		raid_comes()
	elif raiders_here and not _raid_done and raiders_here.active_members().is_empty():
		_raid_done = true
		Events.say("The raiders are dead or fled", Color("9fc08a"))
		landmark_requested.emit("estate_raid_won", player.fighter if player else null)


## Raiders over the hedge on the most open side, and Retainers coming from the house with what they can find.
func raid_comes() -> void:
	var raid: Dictionary = Run.estate.raid
	var squares := EstateLand.edge_squares(Run.estate, String(raid.side))
	if squares.is_empty():
		squares = EstateLand.edge_squares(Run.estate, "north")
	var way: Vector2i = EstateLand.SIDES[String(raid.side)]
	var spots: Array = []
	var ids: Array[String] = []
	for i in int(raid.count):
		ids.append("bandit_captain" if i == 0 and int(Run.estate.tier) >= 2 else "bandit")
		var c := squares[i % squares.size()]
		spots.append(_ground(square(c) + Vector3(way.x, 0, way.y) * (EstateLand.CELL / 2.0 - 1.4) + Vector3(_rng.randf_range(-2.0, 2.0), 0, _rng.randf_range(-2.0, 2.0))))
	raiders_here = _make_pack("bandit", ids, spots)
	raiders_here.turn_hostile(nearest_hero(spots[0]))
	var militia := mini(int(Run.estate.retainers) / MILITIA_PER, MILITIA_MOST)
	var hall := house_door()
	for i in militia:
		var f := {"template": "sellsword", "name": "Retainer", "level": 1, "health": 1.0, "post": "", "loyalty": 0}
		spawn_follower(f, _ground(hall.origin + Vector3(-2.0 + i * 1.4, 0, 2.5)), hall.basis.get_euler().y)
	Events.say("Raiders over the hedge to the %s! %s" % [raid.side, "%d Retainers take up whatever's to hand." % militia if militia > 0 else ""], Color("c2452d"))


## Everyone down in a Raid: they take what they came for, and the heroes come to on their own land.
func give_in() -> void:
	if raiders_here and not _raid_done and not anyone_up():
		_raid_done = true
		landmark_requested.emit("estate_raid_lost", null)
		return
	super()


func _announce() -> void:
	var named := Estate.title(Run.estate)
	Events.say(named.left(1).to_upper() + named.substr(1), Color("d9cfc0"))


func banner() -> String:
	return "Your Estate"


func objective() -> String:
	return "Your land. The Steward is at the house; the gate goes back to %s." % town


func air() -> String:
	return "town"


## Back to town, not out on the road.
func travel_on() -> void:
	landmark_requested.emit("estate_leave", player.fighter if player else null)


## A rival's champion: a duel in the lane, as in the Arena's ring (TownLevel.start_bout), the others
## watching from further down. It ends in landmark "bout_won" or "bout_lost".
func start_bout(hero: Fighter) -> Pack:
	var ring := square(EstateLand.ring(Run.estate))
	hero.global_position = _ground(ring + Vector3(0, 0, 2.5))
	for other in heroes:
		if other != hero and other.is_up():
			other.global_position = _ground(ring + Vector3(_rng.randf_range(-3.0, 3.0), 0, _rng.randf_range(5.5, 6.5)))
	var ids: Array[String] = ["pit_fighter"]
	bout = _make_pack("arena", ids, [_ground(ring + Vector3(0, 0, -2.5))])
	bout.bout = true
	bout_hero = hero
	bout.begin_duel(hero)
	Events.say("The neighbour's champion steps out %s. %s draws." % ["in the yard" if Estate.built(Run.estate).has("training_yard") else "on the green", hero.display_name], Color("d8b65a"))
	return bout
