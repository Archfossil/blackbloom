class_name CameraRig
extends Node3D
## Over-the-shoulder camera. Free orbit when unlocked. Locked, it stands off your right
## shoulder and turns inward, so you and your foe sit side by side at about the same height.

const DISTANCE := 3.8
const LOCKED_DISTANCE := 3.4
const SHOULDER := 0.6
const LOCKED_SHOULDER := 0.8
const LOCKED_HEIGHT := 1.45       ## about chest height, so both chests stay level even when walls push it in
const LOCKED_PITCH := -0.06      ## nearly level: a steeper look puts your foe above you on screen
const FOE_AT := 0.05             ## radians right of centre to hold the foe
const COVER := 0.55              ## a companion this near a sight line is hiding what's behind them
const FADE := 0.75
const SQUEEZED := 1.3            ## walls holding the camera this close turn you see-through,
const CROWDED := 2.6             ## and any companion this near the camera too, or they'd pass for you
const FADE_AT_RISK := 0.4        ## one you could hit stays easier to see
const MAX_INWARD := 0.6          ## how far it may turn off the line between you, up close

var yaw := 0.0
var pitch := -0.2
var look_target: Fighter
var seat: Seat = Controls.seats[0]   ## whose controller shakes
var camera := Camera3D.new()

## Every camera in play. Sharing a screen there's one per player, and a companion in front of any
## of them fades for all: the most anyone asks for, a frame late.
static var _rigs: Array[CameraRig] = []
static var _wants := {}
static var _wants_frame := -1

var _subject: Fighter
## Following your own hero, not watching somebody else's.
var driving := true
## Walking whoever leads the marching order: a little further back, so your own hero shows too.
var wide := false
const WIDE := 1.4                 ## times the usual distance
## On this screen. An online player's camera on the host only aims for them, and draws nothing.
var shown := true
var _arm := SpringArm3D.new()
var _shake := 0.0
## A blow's push on the view, along the blow, in the screen's right and up. Springs back.
var _kick := Vector2.ZERO
const KICK := 0.11                ## metres the view is pushed by a heavy blow you land or take
var _reach := LOCKED_DISTANCE    ## how far back the walls let it sit, smoothed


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
	if shown:
		camera.make_current()
	Events.hit_resolved.connect(_on_hit)
	_rigs.append(self)


func _exit_tree() -> void:
	_rigs.erase(self)
	if _rigs.is_empty():
		_wants.clear()


## Someone's own hero: only their own camera fades them.
static func driven(who: Fighter) -> bool:
	return _rigs.any(func(c: CameraRig) -> bool: return c.driving and c._subject == who)


func follow(subject: Fighter) -> void:
	var first := _subject == null
	if is_instance_valid(_subject):
		_subject.rig.visible = true
	_subject = subject
	if driving:
		_subject.rig.see_through(0.0)
	look_target = null
	if first:
		yaw = subject.rotation.y
		global_position = subject.global_position + Vector3.UP * 1.6


## Which way "forward" on the stick goes: at your foe when locked, not where the camera points.
func heading() -> float:
	if is_instance_valid(look_target) and is_instance_valid(_subject):
		var to := look_target.global_position - _subject.global_position
		return atan2(-to.x, -to.z)
	return yaw


## How far to turn inward so a foe this far away lands on FOE_AT.
func inward(distance: float) -> float:
	var across := _shoulder() * cos(FOE_AT) + _reach * sin(FOE_AT)
	return minf(FOE_AT + asin(minf(across / maxf(distance, 0.1), 1.0)), MAX_INWARD)


## Closer in, less to the side, so you keep your place on screen.
func _shoulder() -> float:
	return LOCKED_SHOULDER * _reach / LOCKED_DISTANCE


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
	_reach = lerpf(_reach, clampf(_arm.get_hit_length(), 1.0, LOCKED_DISTANCE), 1.0 - exp(-8.0 * delta))
	if locked:
		yaw = lerp_angle(yaw, heading() + inward(_subject.flat_distance(look_target)), 1.0 - exp(-9.0 * delta))
		pitch = lerpf(pitch, LOCKED_PITCH, 1.0 - exp(-6.0 * delta))
	var height := 1.15 if _subject.crouched else (0.8 if not _subject.is_up() else (LOCKED_HEIGHT if locked else 1.6))
	var side := Vector3.RIGHT.rotated(Vector3.UP, yaw) * (_shoulder() if locked else SHOULDER)
	# Don't let the shoulder offset poke through a wall.
	var base := _subject.global_position + Vector3.UP * height
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(base, base + side * 1.4, 1))
	if hit:
		side = side.normalized() * maxf(0.0, base.distance_to(hit.position) - 0.3) * 0.7
	global_position = global_position.lerp(base + side, 1.0 - exp(-16.0 * delta))
	rotation = Vector3(pitch, yaw, 0.0)
	_arm.spring_length = lerpf(_arm.spring_length, LOCKED_DISTANCE if locked else DISTANCE * (WIDE if wide else 1.0), 1.0 - exp(-5.0 * delta))
	# Backed against a wall the camera ends up on top of you, then inside your head. Sharing the screen,
	# the others still need to see you: see-through will have to do.
	if not shown:
		return
	if driving:
		_subject.rig.visible = _arm.get_hit_length() > 0.6 or _rigs.size() > 1
		_subject.rig.see_through(move_toward(_subject.rig.faded(), FADE if _squeezed() else 0.0, delta * 4.0))
	_fade_companions(delta)
	_shake = maxf(_shake - delta * 2.5, 0.0)
	_kick = _kick.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	camera.h_offset = randf_range(-1.0, 1.0) * _shake * 0.06 + _kick.x
	camera.v_offset = randf_range(-1.0, 1.0) * _shake * 0.06 + _kick.y


## Companions between the camera and you, or you and your foe, turn see-through.
func _fade_companions(delta: float) -> void:
	var frame := Engine.get_physics_frames()
	if frame != _wants_frame:
		for other: Variant in _wants:
			if is_instance_valid(other):
				(other as Fighter).rig.see_through(move_toward(other.rig.faded(), _wants[other], delta * 4.0))
		_wants.clear()
		_wants_frame = frame
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other == _subject or other.faction != _subject.faction or driven(other):
			continue
		var hiding := other.is_up() and (_covers(other, _subject) or _crowds(other) or (is_instance_valid(look_target) and _covers(other, look_target)))
		var goal := 0.0
		if hiding:
			goal = FADE_AT_RISK if other.rig.risk > 0 else FADE
		_wants[other] = maxf(_wants.get(other, 0.0), goal)


func _squeezed() -> bool:
	return _arm.get_hit_length() < SQUEEZED


func _crowds(other: Fighter) -> bool:
	var to := other.chest() - camera.global_position
	return _squeezed() and to.length() < CROWDED and to.dot(-camera.global_basis.z) > 0.0


func _covers(other: Fighter, what: Fighter) -> bool:
	var body := other.body_line()
	var near := Geometry3D.get_closest_points_between_segments(camera.global_position, what.chest(), body[0], body[1])
	return near[0].distance_to(near[1]) < COVER * maxf(1.0, float(other.data.look.scale) * float(other.data.look.get("bulk", 1.0)))


func _on_hit(attacker: Node3D, victim: Node3D, result: int, _at: Vector3) -> void:
	if attacker != _subject and victim != _subject:
		return
	if result in [Fighter.Result.HIT, Fighter.Result.GUARD_BROKEN, Fighter.Result.PARRIED] and is_instance_valid(attacker) and is_instance_valid(victim):
		var along := (victim.global_position - attacker.global_position).normalized()
		var heavy: bool = attacker is Fighter and (attacker as Fighter).attack != null and (attacker as Fighter).attack.heavy
		var push := KICK * (1.0 if heavy else 0.5)
		_kick += Vector2(along.dot(camera.global_basis.x), -0.4) * push
	match result:
		Fighter.Result.HIT, Fighter.Result.GUARD_BROKEN:
			_shake = 1.0 if victim == _subject else 0.5
			seat.rumble(0.3, 0.8 if victim == _subject else 0.3, 0.18)
		Fighter.Result.BLOCKED:
			_shake = 0.35
			seat.rumble(0.4, 0.1, 0.1)
		Fighter.Result.PARRIED:
			_shake = 0.8
			seat.rumble(0.8, 0.4, 0.2)
