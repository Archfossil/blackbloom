class_name CameraRig
extends Node3D
## Over-the-shoulder camera. Free orbit when unlocked; swings behind you and frames the duel when locked.

const DISTANCE := 3.8
const LOCKED_DISTANCE := 3.6
const SHOULDER := 0.6
const LOCKED_SHOULDER := 1.05    ## wide enough that your own back never hides the duel

var yaw := 0.0
var pitch := -0.2
var look_target: Fighter
var camera := Camera3D.new()

var _subject: Fighter
var _arm := SpringArm3D.new()
var _shake := 0.0


func _ready() -> void:
	top_level = true
	_arm.collision_mask = 3  # walls and ceiling
	_arm.margin = 0.2
	var ball := SphereShape3D.new()
	ball.radius = 0.2
	_arm.shape = ball
	add_child(_arm)
	camera.fov = 68.0
	camera.near = 0.08
	_arm.add_child(camera)
	camera.make_current()
	Events.hit_resolved.connect(_on_hit)


func follow(subject: Fighter) -> void:
	var first := _subject == null
	if is_instance_valid(_subject):
		_subject.rig.visible = true
	_subject = subject
	look_target = null
	if first:
		yaw = subject.rotation.y
		global_position = subject.global_position + Vector3.UP * 1.6


func turn(yaw_by: float, pitch_by: float) -> void:
	yaw = wrapf(yaw + yaw_by, -PI, PI)
	pitch = clampf(pitch + pitch_by, -1.1, 0.55)


## What the crosshair is on: the first wall or foe past your own shoulder.
func aim_point(me: Fighter) -> Vector3:
	var dir := -camera.global_transform.basis.z
	var from := camera.global_position + dir * _arm.get_hit_length()
	var far := from + dir * 40.0
	var skip: Array[RID] = []
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other.faction == me.faction:
			skip.append(other.get_rid())
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, far, 5, skip))
	return hit.position if hit else far


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_subject):
		return
	var locked := is_instance_valid(look_target)
	if locked:
		var to := look_target.global_position - _subject.global_position
		yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1.0 - exp(-9.0 * delta))
		pitch = lerpf(pitch, -0.22, 1.0 - exp(-6.0 * delta))
	var height := 1.15 if _subject.crouched else (0.8 if not _subject.is_up() else (1.95 if locked else 1.6))
	var side := Vector3.RIGHT.rotated(Vector3.UP, yaw) * (LOCKED_SHOULDER if locked else SHOULDER)
	# Don't let the shoulder offset poke through a wall.
	var base := _subject.global_position + Vector3.UP * height
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(base, base + side * 1.4, 1))
	if hit:
		side = side.normalized() * maxf(0.0, base.distance_to(hit.position) - 0.3) * 0.7
	global_position = global_position.lerp(base + side, 1.0 - exp(-16.0 * delta))
	rotation = Vector3(pitch, yaw, 0.0)
	_arm.spring_length = lerpf(_arm.spring_length, LOCKED_DISTANCE if locked else DISTANCE, 1.0 - exp(-5.0 * delta))
	# Backed against a wall the camera ends up inside your head, so get the body out of the way.
	_subject.rig.visible = _arm.get_hit_length() > 1.3
	_shake = maxf(_shake - delta * 2.5, 0.0)
	camera.h_offset = randf_range(-1.0, 1.0) * _shake * 0.06
	camera.v_offset = randf_range(-1.0, 1.0) * _shake * 0.06


func _on_hit(attacker: Node3D, victim: Node3D, result: int, _at: Vector3) -> void:
	if attacker != _subject and victim != _subject:
		return
	match result:
		Fighter.Result.HIT, Fighter.Result.GUARD_BROKEN:
			_shake = 1.0 if victim == _subject else 0.5
			Controls.rumble(0.3, 0.8 if victim == _subject else 0.3, 0.18)
		Fighter.Result.BLOCKED:
			_shake = 0.35
			Controls.rumble(0.4, 0.1, 0.1)
		Fighter.Result.PARRIED:
			_shake = 0.8
			Controls.rumble(0.8, 0.4, 0.2)
