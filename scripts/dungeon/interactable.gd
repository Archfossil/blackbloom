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


## A model built in Blender (tools/models), from models/<name>.glb.
func model(id: String, parent: Node3D = null) -> Node3D:
	var made: Node3D = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	(self if parent == null else parent).add_child(made)
	return made


## Little helpers so props can be a few lines: a box, or a tapered post (a cone with top 0).
func block(size: Vector3, at: Vector3, color: Color, glow := 0.0, parent: Node3D = null) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	return piece(box, at, color, glow, parent)


func post(bottom: float, top: float, height: float, at: Vector3, color: Color, glow := 0.0, parent: Node3D = null, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return piece(mesh, at, color, glow, parent)


## Worn like everything else (Rig.grime), unless it glows.
func piece(shape: Mesh, at: Vector3, color: Color, glow := 0.0, parent: Node3D = null) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = shape
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = glow
	else:
		mat.albedo_color = color.lightened(0.08)
		mat.albedo_texture = Rig.grime()
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 2.5
	mesh.material_override = mat
	(parent if parent else self).add_child(mesh)
	return mesh
