class_name AreaStrike
extends Node3D
## Arrows out of the dark: a warning ring, then everything inside it is hit, friends too.

const RADIUS := 3.0
const DELAY := 0.8
const DAMAGE := 26.0

var source: Fighter

var _time := 0.0
var _arrows: Array[MeshInstance3D] = []


func _ready() -> void:
	add_to_group("area_strikes")
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("d9cfc0")
	mat.emission_enabled = true
	mat.emission = Color("6b5230")
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = RADIUS - 0.06
	torus.outer_radius = RADIUS
	ring.mesh = torus
	ring.position.y = 0.04
	ring.material_override = mat
	add_child(ring)
	for i in 14:
		var arrow := MeshInstance3D.new()
		var shaft := BoxMesh.new()
		shaft.size = Vector3(0.03, 0.7, 0.03)
		arrow.mesh = shaft
		arrow.material_override = mat
		var spot := Vector2.from_angle(i * 2.4) * RADIUS * sqrt(float(i + 1) / 14.0) * 0.92
		arrow.position = Vector3(spot.x, 4.2, spot.y)
		add_child(arrow)
		_arrows.append(arrow)


func _physics_process(delta: float) -> void:
	var before := _time
	_time += delta
	for arrow in _arrows:
		arrow.position.y = lerpf(4.2, 0.3, clampf((_time - DELAY + 0.2) / 0.2, 0.0, 1.0))
	if before < DELAY and _time >= DELAY and is_instance_valid(source):
		Events.noise.emit(global_position, 8.0, null)
		for other in FriendlyFire.everyone_within(source, 80.0):
			if other.global_position.distance_to(global_position) < RADIUS + 0.3:
				FriendlyFire.hurt(source, other, DAMAGE, 0.5, {}, "Pierce")
	if _time >= DELAY:
		remove_from_group("area_strikes")
	if _time > DELAY + 2.0:
		queue_free()
