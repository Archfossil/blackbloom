class_name Interactable
extends Node3D
## Something a hero can use with the interact button.

var radius := 2.2
var hold_seconds := 0.0
var enabled := true
var rng := RandomNumberGenerator.new()
var net_id := -1
## Metres added when choosing what the interact button goes to: things you can do some other way give way.
var yields := 0.0


func _ready() -> void:
	add_to_group("interactables")
	Net.register_prop(self)
	_build()


## The level this stands in.
func owning_level() -> NodeLevel:
	var at := get_parent()
	while at and not at is NodeLevel:
		at = at.get_parent()
	return at as NodeLevel


## Online: anything beyond used and seen that a guest's copy needs.
func net_extra() -> Array:
	return []


func net_apply_extra(_extra: Array) -> void:
	pass


func can_use(_hero: Fighter) -> bool:
	return enabled


func seconds_for(_hero: Fighter) -> float:
	return hold_seconds


## Put it back the way it was left, when the party returns to a node.
func restore_used() -> void:
	enabled = false


func prompt_for(_hero: Fighter) -> String:
	return "Use"


func use(_hero: Fighter) -> void:
	pass


func _build() -> void:
	pass


## Little helper so props can be a few lines of greybox.
func block(size: Vector3, at: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = glow
	mesh.material_override = mat
	add_child(mesh)
	return mesh
