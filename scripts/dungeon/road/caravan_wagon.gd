class_name CaravanWagon
extends AnimatableBody3D
## The steward's wagon, its two horses and its crew. Greybox: swap for a model.
## On a stitched card it rolls along the road at walking pace while a hero is near it, waits at
## whatever blocks the road, and stops for a fight. At the far end, with the party by it, the card is done.

const WOOD := Color("6b4a2b")
const PACE := 1.4          ## metres a second: the oxen's walk
const NEAR := 15.0         ## a hero this close keeps it rolling
const TURN := 2.5          ## how fast it swings round a bend
const END_SHORT := 4.0     ## where it stops, short of the far opening
const FIGHT_NEAR := 25.0   ## a foe this near, up for a fight, halts it
const DOUBLE_TIME := 2.0   ## Double Time's pace

## Its way, and how far along it it is. Empty: it stands where it was put.
var road := PackedVector3Array()
var along := 0.0
## Where it waits while the level says the road is blocked.
var hold_at := INF
var level: JourneyLevel
var rolling := false
var _through := false
## On the ground round it: how near a hero has to be to keep it rolling.
var ring: MeshInstance3D
var _ring_mat: StandardMaterial3D


func _ready() -> void:
	collision_layer = 1
	sync_to_physics = false  # synced, the physics body keeps putting it back where it was
	_make_ring()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.6, 3.4)
	shape.shape = box
	shape.position = Vector3(0, 0.8, 0)
	add_child(shape)
	_block(Vector3(1.7, 0.5, 3.2), Vector3(0, 0.8, 0), WOOD)
	_block(Vector3(1.8, 0.9, 3.0), Vector3(0, 1.5, 0), Color("d8cfb8"))  # the canvas
	for x: float in [-0.95, 0.95]:
		for z: float in [-1.1, 1.1]:
			var wheel := _block(Vector3(0.12, 0.9, 0.9), Vector3(x, 0.45, z), Color("3a2818"))
			wheel.rotation.x = PI / 4.0
	for x: float in [-0.45, 0.45]:  # two horses in the traces
		_block(Vector3(0.45, 0.7, 1.5), Vector3(x, 1.2, -2.7), Color("5a4030"))
		_block(Vector3(0.3, 0.45, 0.6), Vector3(x, 1.6, -3.6), Color("5a4030"))
		for z: float in [-2.2, -3.2]:
			_block(Vector3(0.12, 0.85, 0.12), Vector3(x, 0.42, z), Color("4a3226"))
	var fitted: Array[String] = []
	if Run.journey:
		fitted = Caravan.fitted(Run.journey.kit)
	elif Run.wagon_rolls():
		fitted = Caravan.fitted(Run.own_wagon)
	_fittings(fitted)
	for i in Run.journey.crew if Run.journey else 0:  # the crew, standing by
		var at := Vector3(1.5 + 0.6 * (i % 2), 0, -0.8 + 0.9 * i)
		_block(Vector3(0.45, 1.1, 0.3), at + Vector3(0, 0.95, 0), Color("6a5a48"))
		_block(Vector3(0.28, 0.28, 0.28), at + Vector3(0, 1.65, 0), Color("c8a888"))
		_block(Vector3(0.14, 0.8, 0.14), at + Vector3(-0.1, 0.4, 0), Color("3a3028"))
		_block(Vector3(0.14, 0.8, 0.14), at + Vector3(0.1, 0.4, 0), Color("3a3028"))


## What's fitted to it, where you'd see it (Caravan): lamps, plating, a nest, trunks, the ram, the bolt-throwers,
## a sail, a second pair of horses.
func _fittings(ups: Array[String]) -> void:
	var iron := Color("5a5e64")
	for id in ups:
		match id:
			"lamps", "ornate_torch":
				for x: float in [-0.95, 0.95]:
					_block(Vector3(0.14, 0.22, 0.14), Vector3(x, 1.9, -1.6), Color("f0c060") if id == "lamps" else Color("ffa040"))
			"plating", "iron_wheels":
				for x: float in [-0.88, 0.88]:
					_block(Vector3(0.05, 0.45, 3.1), Vector3(x, 0.8, 0), iron)
			"crows_nest":
				_block(Vector3(0.1, 1.6, 0.1), Vector3(0, 2.7, 1.2), WOOD)
				_block(Vector3(0.7, 0.35, 0.7), Vector3(0, 3.5, 1.2), WOOD)
			"trunk", "deep_trunk", "smugglers_trunk", "strongbox", "deep_strongbox", "cabinet":
				var at := Vector3(0, 0.85, 1.75 + 0.05 * ups.find(id))
				_block(Vector3(1.2, 0.55, 0.45), at, iron if id.ends_with("strongbox") else Color("5a3a22"))
			"ram":
				_block(Vector3(1.4, 0.3, 0.5), Vector3(0, 0.6, -1.85), iron)
				for x: float in [-0.5, 0.0, 0.5]:
					_block(Vector3(0.1, 0.1, 0.5), Vector3(x, 0.6, -2.2), Color("c8ccd0"))
			"ballistae":
				for x: float in [-0.6, 0.6]:
					_block(Vector3(0.6, 0.12, 0.2), Vector3(x, 2.05, 0.6), WOOD)
					_block(Vector3(0.08, 0.08, 0.9), Vector3(x, 2.1, 0.6), iron)
			"sail":
				_block(Vector3(0.08, 1.8, 0.08), Vector3(0, 2.8, -0.6), WOOD)
				_block(Vector3(0.05, 1.2, 1.2), Vector3(0.05, 3.0, -0.6), Color("b8d0e8"))
			"double_hitch":
				for x: float in [-0.45, 0.45]:
					_block(Vector3(0.45, 0.7, 1.5), Vector3(x, 1.2, -4.4), Color("4a3428"))
					_block(Vector3(0.3, 0.45, 0.6), Vector3(x, 1.6, -5.3), Color("4a3428"))
			"pennant":
				_block(Vector3(0.06, 1.4, 0.06), Vector3(-0.8, 2.6, -1.3), WOOD)
				_block(Vector3(0.04, 0.4, 0.7), Vector3(-0.8, 3.1, -1.0), Color("a8322c"))


func _make_ring() -> void:
	ring = MeshInstance3D.new()
	var band := SurfaceTool.new()  # a flat band on the ground, 40 cm wide
	band.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 96
	for i in steps:
		var a := TAU * i / steps
		var b := TAU * (i + 1) / steps
		var inner_a := Vector3(cos(a), 0, sin(a)) * (NEAR - 0.2)
		var outer_a := Vector3(cos(a), 0, sin(a)) * (NEAR + 0.2)
		var inner_b := Vector3(cos(b), 0, sin(b)) * (NEAR - 0.2)
		var outer_b := Vector3(cos(b), 0, sin(b)) * (NEAR + 0.2)
		for v: Vector3 in [inner_a, outer_b, outer_a, inner_a, inner_b, outer_b]:
			band.set_normal(Vector3.UP)
			band.add_vertex(v)
	ring.mesh = band.commit()
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ring_mat.albedo_color = Color(1.0, 0.86, 0.45, 0.55)
	ring.material_override = _ring_mat
	ring.visible = false
	ring.top_level = true  # flat on the ground whichever way the wagon leans
	add_child(ring)


## The length of its way.
func length() -> float:
	var total := 0.0
	for i in range(1, road.size()):
		total += road[i - 1].distance_to(road[i])
	return total


## The point `distance` along the way, and which way it faces there.
func point_at(distance: float) -> Array:
	var left := distance
	for i in range(1, road.size()):
		var leg := road[i - 1].distance_to(road[i])
		if left <= leg or i == road.size() - 1:
			var t := clampf(left / maxf(leg, 0.001), 0.0, 1.0)
			return [road[i - 1].lerp(road[i], t), road[i - 1].direction_to(road[i])]
		left -= leg
	return [road[0] if not road.is_empty() else Vector3.ZERO, Vector3.FORWARD]


## Set it down `distance` along its way, facing on.
func set_along(distance: float) -> void:
	along = distance
	var here: Array = point_at(along)
	global_position = here[0]
	global_basis = Basis.looking_at(here[1], Vector3.UP)


## Whether it has reached the far end.
func at_end() -> bool:
	return road.size() >= 2 and along >= length() - END_SHORT - 0.01


## How far it will go now: the far end, or where something blocks the road.
func limit() -> float:
	var end := length() - END_SHORT
	if Run.journey and Run.journey.held:
		return minf(along, end)  # told to wait
	return minf(end, hold_at) if level.blocked() else end


## Its pace now: Double Time doubles it, torn up halves it.
func pace() -> float:
	var j := Run.journey
	if j == null:
		return PACE
	return PACE * (DOUBLE_TIME if j.double else 1.0) * (0.5 if j.limping else 1.0)


## Where someone riding sits: on the tailboard, then along the sides. -Z is the way it faces.
func seat(i: int) -> Transform3D:
	var spots := [Vector3(-0.45, 1.0, 2.0), Vector3(0.45, 1.0, 2.0), Vector3(-1.2, 1.0, 0.6), Vector3(1.2, 1.0, 0.6)]
	var yaws := [0.0, 0.0, -PI / 2, PI / 2]
	var k := i % spots.size()
	return global_transform * Transform3D(Basis(Vector3.UP, yaws[k]), spots[k])


func _physics_process(delta: float) -> void:
	rolling = false
	if ring:
		ring.visible = road.size() >= 2 and not at_end()
		ring.global_position = global_position + Vector3.UP * 0.07
	if road.size() < 2 or level == null or not level.ready_to_play:
		return
	for horse in level.horses:
		if is_instance_valid(horse) and horse.brain is HorseBrain:
			(horse.brain as HorseBrain).wagon = global_position
	if ring:  # bright while it rolls, faint while it waits
		_ring_mat.albedo_color.a = move_toward(_ring_mat.albedo_color.a, 0.6 if along < limit() and not _fight_near() and _hero_near() else 0.28, delta)
	if _fight_near() or not _hero_near():
		return
	var to := limit()
	if along < to:
		along = minf(along + pace() * delta, to)
		if Run.journey and Run.journey.double and not level.mirror:
			Run.journey.hurried = true
		rolling = true
		var here: Array = point_at(along)
		global_position = here[0]
		var facing := Basis.looking_at(here[1], Vector3.UP)
		global_basis = global_basis.slerp(facing, minf(TURN * delta, 1.0)).orthonormalized()
	elif to >= length() - END_SHORT - 0.01 and not _through and not level.mirror and _all_here():
		_through = true
		level.wagon_through()


func _hero_near() -> bool:
	for hero in level.heroes:
		if hero.is_up() and _flat(hero.global_position) < NEAR:
			return true
	return false


## Everyone still standing is with it: the card can end.
func _all_here() -> bool:
	for hero in level.heroes:
		if hero.is_up() and _flat(hero.global_position) >= NEAR:
			return false
	return true


func _fight_near() -> bool:
	if level == null:
		return false
	for pack in level.packs:
		if pack.state != Pack.State.HOSTILE:
			continue
		for foe in pack.active_members():
			if _flat(foe.global_position) < FIGHT_NEAR:
				return true
	return false


func _flat(at: Vector3) -> float:
	return Vector2(at.x - global_position.x, at.z - global_position.z).length()


func _block(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	mesh.material_override = mat
	add_child(mesh)
	return mesh
