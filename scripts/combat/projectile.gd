class_name Projectile
extends Node3D
## A thrown axe, knife or dart.

var source: Fighter
var spec := {}
var direction := Vector3.FORWARD
var _life := 1.6


func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.05, 0.14, 0.32)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = spec.color
	mat.metallic = 0.6
	mesh.material_override = mat
	add_child(mesh)


func _physics_process(delta: float) -> void:
	_life -= delta
	var step := direction * float(spec.speed) * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, global_position + step, 1))
	if hit or _life <= 0.0 or not is_instance_valid(source):
		Events.noise.emit(global_position, 5.0, null)
		queue_free()
		return
	global_position += step
	rotate_object_local(Vector3.RIGHT, delta * 20.0)
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and source.is_hostile_to(other) and other.chest().distance_to(global_position) < 0.6:
			_strike(other)
			queue_free()
			return


func _strike(victim: Fighter) -> void:
	var unaware := victim.is_unaware()
	Sfx.play("hit", victim)
	if spec.get("sleep", false) and unaware:
		# A clean dart raises no alarm.
		victim.add_effect("sleep", 25.0)
		Events.say("%s slumps over" % victim.display_name, Color("7fb6c9"))
		return
	victim.take_damage(float(spec.damage) * (float(spec.get("unaware_mult", 1.5)) if unaware else 1.0), source)
	if victim.is_up():
		victim.stagger(spec.stagger)
		victim.attacked_by.emit(source)
	Events.hit_resolved.emit(source, victim, Fighter.Result.HIT, victim.chest())
