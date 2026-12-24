class_name RoomDoor
extends Interactable
## A heavy door between two rooms, so one fight doesn't spill into the next. Shut, it blocks sight,
## and so muffles noise (see EnemyBrain._on_noise). Anyone walking into it pushes it open; heroes can
## shut it again to cut a fight off or slip by unseen. Denizens open doors too, so shutting one
## only slows a hunt down.

const WIDTH := 3.0
const HEIGHT := 3.0
const PUSH_X := 1.7       ## how close, along the doorway, a body must be to push it
const PUSH_Z := 1.0       ## and how close to its face
const SWING := 1.75       ## radians the leaf turns
const CREAK := 5.0        ## metres the creak carries

var shut := true
var _hinge := Node3D.new()
var _leaf := StaticBody3D.new()
var _turn_to := 0.0


func net_extra() -> Array:
	return [shut, _turn_to]


func net_apply_extra(extra: Array) -> void:
	if bool(extra[0]) != shut:
		_set_shut(bool(extra[0]), float(extra[1]))


func restore_used() -> void:
	pass  # a door is never used up


func _build() -> void:
	add_to_group("room_doors")
	radius = 2.2
	yields = 3.0  # walking pushes it open; a trap in its doorway gets the button first
	_hinge.position = Vector3(-WIDTH * 0.5, 0, 0)
	add_child(_hinge)
	_hinge.add_child(_leaf)
	_leaf.position = Vector3(WIDTH * 0.5, HEIGHT * 0.5, 0)
	_leaf.collision_layer = 1
	_leaf.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(WIDTH - 0.1, HEIGHT - 0.05, 0.16)
	shape.shape = box
	_leaf.add_child(shape)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("4a3322")
	wood.roughness = 0.9
	var mesh := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = box.size
	slab.material = wood
	mesh.mesh = slab
	_leaf.add_child(mesh)
	# Iron bands, so it reads as a door and not a wall.
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("2a2a2c")
	iron.metallic = 0.7
	iron.roughness = 0.5
	for y in [-0.9, 0.9]:
		var band := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(WIDTH - 0.2, 0.12, 0.2)
		bar.material = iron
		band.mesh = bar
		band.position.y = y
		_leaf.add_child(band)


func can_use(_hero: Fighter) -> bool:
	return enabled


func prompt_for(_hero: Fighter) -> String:
	return "Open the door" if shut else "Shut the door"


func use(hero: Fighter) -> void:
	if shut:
		push(hero)
	else:
		# Not on someone standing in the way.
		for f: Fighter in get_tree().get_nodes_in_group("fighters"):
			if f.is_up() and _in_doorway(f.global_position, PUSH_Z + 0.1):
				return
		_set_shut(true, 0.0)
		Sfx.play("door", self, -10.0)


## Someone walks into it: it swings away from them.
func push(by: Node3D) -> void:
	if not shut:
		return
	var side := signf(to_local(by.global_position).z)
	_set_shut(false, -SWING * (side if side != 0.0 else 1.0))
	Sfx.play("door", self, -10.0)
	if by is Fighter:
		Events.noise.emit(global_position, CREAK, by)


func _set_shut(to: bool, turn: float) -> void:
	shut = to
	_turn_to = turn
	_leaf.collision_layer = 1 if shut else 0
	if is_inside_tree():
		var swing := create_tween()
		swing.tween_property(_hinge, "rotation:y", 0.0 if shut else turn, 0.35)
	else:
		_hinge.rotation.y = 0.0 if shut else turn


func _in_doorway(point: Vector3, depth: float) -> bool:
	var at := to_local(point)
	return absf(at.x) < PUSH_X and absf(at.z) < depth


func _physics_process(_delta: float) -> void:
	if not shut:
		return
	var level := owning_level()
	for f: Fighter in get_tree().get_nodes_in_group("fighters"):
		if f.state == Fighter.State.DEAD or not _in_doorway(f.global_position, PUSH_Z):
			continue  # the fallen crawl through too
		# A player pushes by walking at it; everyone else just by arriving.
		var toward := -signf(to_local(f.global_position).z) * global_basis.z.dot(f.wish_dir)
		if level == null or level.driver(f) == null or toward > 0.3:
			push(f)
			return
