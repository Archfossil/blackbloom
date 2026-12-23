class_name Caltrops
extends Node3D
## Iron spikes scattered at the Rogue's feet. Foes who cross them are slowed and nicked, each once.

const REACH := 1.3
const HURT := 8.0
const SLOWED := 4.0

var _life := Exploits.CALTROPS_FOR
var _struck: Array[Fighter] = []


func _ready() -> void:
	for i in 7:
		var mesh := MeshInstance3D.new()
		var spike := PrismMesh.new()
		spike.size = Vector3(0.12, 0.12, 0.12)
		mesh.mesh = spike
		mesh.position = Vector3(cos(i * 2.4) * 0.7 * (i % 3 + 1) / 3.0, 0.05, sin(i * 2.4) * 0.7 * (i % 3 + 1) / 3.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("6f6f74")
		mat.metallic = 0.6
		mesh.material_override = mat
		add_child(mesh)


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if fighter.faction == Fighter.Faction.DENIZEN and fighter.is_up() and not fighter.pacified and not fighter in _struck \
				and fighter.global_position.distance_to(global_position) < REACH:
			_struck.append(fighter)
			fighter.take_damage(HURT)
			fighter.add_effect("slowed", SLOWED)
