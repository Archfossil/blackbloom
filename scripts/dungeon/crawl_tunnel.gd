class_name CrawlTunnel
extends RefCounted
## A loop in a stitched place: a low, dark tunnel from one room's spare doorway to another's further
## on, round the room between, so you can come out behind a guard post. Anyone inside has to crawl
## (Terrain.crawl); unlike the Barrow's Crawlway, you go through it on your own feet. Some are barred
## at the near end: a shortcut, opened from the deep side, back to ground already taken.
## See docs/DESIGN.md (Jaquaysed dungeons).

const WIDE := 2.1          ## outside, wall to wall
const INSIDE := 1.7        ## the way through: wide enough for the navmesh's half-metre agents
const HIGH := 1.3          ## to the low ceiling
const STUB := 1.6          ## straight out of each doorway before it turns
const SHORTCUT_CHANCE := 0.5
const CHANCE := 0.5               ## a place has any at all
const CHANCE_STEALTHY := 0.75     ## in places that lean to stealth (caches, crossings)
const STEALTHY := ["cache", "crossing"]
const CLEAR := 0.15        ## how far its boxes stay off the rooms'
const LONGEST := 44.0      ## metres: past this it's no shortcut

## A planned crawlway: rooms a and b (indices into tiles), their doorways, the corner points of its
## line on the floor, and whether it's barred at a's end.
class Way:
	var a := 0
	var a_door := 0
	var b := 0
	var b_door := 0
	var points: Array[Vector3] = []
	var barred := false


## A stitched place's crawlways, from its own roll so the rest of its draws don't shift. The
## level and the chart both ask, so they agree on whether there's a back way in.
static func dig(info: Dictionary, tiles: Array[Stitcher.Placed]) -> Array[Way]:
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([int(info.get("seed", 0)), "crawl"])
	var stealthy := str(info.get("kind", "")) in STEALTHY
	if roll.randf() >= (CHANCE_STEALTHY if stealthy else CHANCE):
		return []
	return plan(tiles, int(info.chain), roll, 2 if stealthy else 1)


## For the chart: lays the place out on paper, as the level will, and looks for one.
static func has_back_way(info: Dictionary) -> bool:
	if str(info.get("kind", "")) in ["barrow", "cellar"] or not info.has("chain") or not info.has("seed"):
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = int(info.seed)
	return not dig(info, Stitcher.plan(rng, int(info.chain), info.kind == "camp")).is_empty()


## Up to `most` crawlways between rooms on the main road one or two apart, through doorways the
## layout left spare. Marks the doorways used, so they aren't sealed. Never from the first room.
static func plan(tiles: Array[Stitcher.Placed], chain: int, rng: RandomNumberGenerator, most: int) -> Array[Way]:
	var out: Array[Way] = []
	var boxes: Array[AABB] = []
	var pairs: Array = []
	for i in range(1, chain):
		for skip in [2, 1]:
			if i + skip < chain:
				pairs.append([i, i + skip])
	_shuffle(pairs, rng)
	for pair: Array in pairs:
		if out.size() >= most:
			break
		var way := _connect(tiles, pair[0], pair[1], boxes)
		if way == null:
			continue
		way.barred = rng.randf() < SHORTCUT_CHANCE
		tiles[way.a].used.append(way.a_door)
		tiles[way.b].used.append(way.b_door)
		for k in way.points.size() - 1:
			boxes.append(_segment_box(way.points[k], way.points[k + 1]))
		out.append(way)
	return out


static func _connect(tiles: Array[Stitcher.Placed], a: int, b: int, taken: Array[AABB]) -> Way:
	for da in _spare(tiles[a]):
		for db in _spare(tiles[b]):
			var ta := Stitcher.door(tiles[a], da)
			var tb := Stitcher.door(tiles[b], db)
			if absf(ta.origin.y - tb.origin.y) > 0.1:
				continue
			var p0 := ta.origin
			var q0 := tb.origin
			var p1 := p0 - ta.basis.z * STUB
			var q1 := q0 - tb.basis.z * STUB
			for corner: Vector3 in [Vector3(q1.x, p0.y, p1.z), Vector3(p1.x, p0.y, q1.z)]:
				var points: Array[Vector3] = [p0, p1, corner, q1, q0]
				if _length(points) <= LONGEST and _clear(points, tiles, taken):
					var way := Way.new()
					way.a = a
					way.a_door = da
					way.b = b
					way.b_door = db
					way.points = _tidy(points)
					return way
	return null


static func _spare(placed: Stitcher.Placed) -> Array:
	return range(Stitcher.blueprint(placed.path).doors.size()).filter(func(i: int) -> bool: return not i in placed.used)


## No box of it runs into a room or another crawlway, except where it meets its own two doorways.
static func _clear(points: Array[Vector3], tiles: Array[Stitcher.Placed], taken: Array[AABB]) -> bool:
	for k in points.size() - 1:
		var from := points[k]
		var to := points[k + 1]
		# The stubs start at a doorway, on a room's edge: test them from clear of it.
		if k == 0:
			from = from.move_toward(to, WIDE * 0.5 + 0.1)
		if k == points.size() - 2:
			to = to.move_toward(from, WIDE * 0.5 + 0.1)
		if from.distance_to(to) < 0.05:
			continue
		var box := _segment_box(from, to).grow(-CLEAR)
		for placed in tiles:
			if placed.box.intersects(box):
				return false
		for other in taken:
			if other.intersects(box):
				return false
	return true


static func _length(points: Array[Vector3]) -> float:
	var total := 0.0
	for k in points.size() - 1:
		total += points[k].distance_to(points[k + 1])
	return total


## Drop corners that turn nothing.
static func _tidy(points: Array[Vector3]) -> Array[Vector3]:
	var out: Array[Vector3] = [points[0]]
	for k in range(1, points.size()):
		if points[k].distance_to(out[-1]) > 0.05:
			out.append(points[k])
	return out


static func _segment_box(from: Vector3, to: Vector3) -> AABB:
	var low := Vector3(minf(from.x, to.x), from.y, minf(from.z, to.z)) - Vector3(WIDE * 0.5, 0, WIDE * 0.5)
	var high := Vector3(maxf(from.x, to.x), from.y + HIGH + 0.3, maxf(from.z, to.z)) + Vector3(WIDE * 0.5, 0, WIDE * 0.5)
	return AABB(low, high - low)


## Walls and floor (solid, walked and baked), a low ceiling the camera can't pass, plugs in the two
## doorways with a hole the size of the way through, and, if barred, a grate in a's hole.
## Hands back [crawl zone, the bar's grate or null].
static func build(way: Way, tiles: Array[Stitcher.Placed], parent: Node3D) -> Array:
	var walls := CSGCombiner3D.new()
	walls.name = "Crawlway"
	walls.use_collision = true
	walls.collision_layer = 1
	parent.add_child(walls)
	var stone: Material = load("res://materials/rubble.tres")
	var zone := Area3D.new()
	zone.name = "Crawling"
	zone.collision_layer = 0
	zone.collision_mask = 4  # fighters
	zone.monitorable = false
	parent.add_child(zone)
	var last := way.points.size() - 2
	for k in way.points.size() - 1:
		var from := way.points[k]
		var to := way.points[k + 1]
		# Its walls stop at the room's doorway, where the plug takes over.
		if k == 0:
			from = from.move_toward(to, WIDE * 0.5 - 0.1)
		if k == last:
			to = to.move_toward(from, WIDE * 0.5 - 0.1)
		var box := _segment_box(from, to)
		var outer := CSGBox3D.new()
		outer.size = Vector3(box.size.x, HIGH + 0.3, box.size.z)
		outer.material = stone
		walls.add_child(outer)
		outer.global_position = box.get_center() + Vector3.DOWN * 0.15
		var shape := CollisionShape3D.new()
		var space := BoxShape3D.new()
		space.size = Vector3(box.size.x - (WIDE - INSIDE), HIGH, box.size.z - (WIDE - INSIDE))
		shape.shape = space
		zone.add_child(shape)
		shape.global_position = box.get_center() + Vector3.DOWN * 0.15
		var roof := CSGBox3D.new()
		roof.size = Vector3(box.size.x, 0.2, box.size.z)
		roof.use_collision = true
		roof.collision_layer = 2  # the camera's, not the bodies'
		roof.material = stone
		parent.add_child(roof)
		roof.global_position = Vector3(box.get_center().x, way.points[0].y + HIGH + 0.1, box.get_center().z)
	# Hollow it out: the way through, open at the top under the roof, and out through both doorways.
	for k in way.points.size() - 1:
		var from := way.points[k]
		var to := way.points[k + 1]
		if k == 0:
			from = from.move_toward(to, -0.5)
		if k == way.points.size() - 2:
			to = to.move_toward(from, -0.5)
		var box := _segment_box(from, to)
		var hollow := CSGBox3D.new()
		hollow.operation = CSGShape3D.OPERATION_SUBTRACTION
		hollow.size = Vector3(box.size.x - (WIDE - INSIDE), HIGH + 2.0, box.size.z - (WIDE - INSIDE))
		walls.add_child(hollow)
		hollow.global_position = Vector3(box.get_center().x, way.points[0].y + 1.0 + HIGH * 0.5 + 0.02, box.get_center().z)
	var grate: CSGBox3D = null
	for end in [[way.a, way.a_door], [way.b, way.b_door]]:
		var at := Stitcher.door(tiles[end[0]], end[1])
		var plug := CSGBox3D.new()
		plug.name = "CrawlMouth"
		plug.size = Vector3(3.1, 3.1, 0.4)
		plug.use_collision = true
		plug.collision_layer = 1
		plug.material = stone
		# A slot for bodies and the navmesh; the low lintel over it is only for the eye and the camera.
		var hole := CSGBox3D.new()
		hole.operation = CSGShape3D.OPERATION_SUBTRACTION
		hole.size = Vector3(INSIDE, 3.2, 1.0)
		plug.add_child(hole)
		parent.add_child(plug)
		plug.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 1.55, 0.25))
		var lintel := CSGBox3D.new()
		lintel.size = Vector3(INSIDE, 3.1 - HIGH, 0.4)
		lintel.use_collision = true
		lintel.collision_layer = 2
		lintel.material = stone
		parent.add_child(lintel)
		lintel.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, HIGH + (3.1 - HIGH) * 0.5, 0.25))
		if way.barred and end[0] == way.a:
			grate = CSGBox3D.new()
			grate.name = "Bar"
			grate.size = Vector3(INSIDE, HIGH, 0.15)
			grate.use_collision = true
			grate.collision_layer = 1
			var iron := StandardMaterial3D.new()
			iron.albedo_color = Color("2c2a28")
			iron.metallic = 0.6
			iron.roughness = 0.55
			iron.albedo_texture = Rig.grime()
			iron.uv1_triplanar = true
			grate.material = iron
			# Bars, not a slab: slots between them show the light past it.
			for i in 5:
				var slot := CSGBox3D.new()
				slot.operation = CSGShape3D.OPERATION_SUBTRACTION
				slot.size = Vector3(0.17, HIGH - 0.24, 0.4)
				slot.position = Vector3(-INSIDE * 0.5 + 0.2 + i * 0.33, 0, 0)
				grate.add_child(slot)
			parent.add_child(grate)
			grate.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, HIGH * 0.5, -0.4))
	return [zone, grate]


static func _shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = list[i]
		list[i] = list[j]
		list[j] = held
