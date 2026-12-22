class_name CaravanWagon
extends StaticBody3D
## The steward's wagon, its two horses and its crew. Greybox: swap for a model.

const WOOD := Color("6b4a2b")


func _ready() -> void:
	collision_layer = 1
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
	for i in Run.journey.crew if Run.journey else 0:  # the crew, standing by
		var at := Vector3(1.5 + 0.6 * (i % 2), 0, -0.8 + 0.9 * i)
		_block(Vector3(0.45, 1.1, 0.3), at + Vector3(0, 0.95, 0), Color("6a5a48"))
		_block(Vector3(0.28, 0.28, 0.28), at + Vector3(0, 1.65, 0), Color("c8a888"))
		_block(Vector3(0.14, 0.8, 0.14), at + Vector3(-0.1, 0.4, 0), Color("3a3028"))
		_block(Vector3(0.14, 0.8, 0.14), at + Vector3(0.1, 0.4, 0), Color("3a3028"))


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
