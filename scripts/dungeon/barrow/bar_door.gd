class_name BarDoor
extends Interactable
## The embalmers' door, which still has its bar. Barred, it lets the party camp and turns patrols away,
## or at least holds them up. Its origin is the doorway, with -Z pointing out.

var level: BarrowLevel
var barred := false
var broken := false

var _leaf := Node3D.new()
var _bar: MeshInstance3D
var _shape := CollisionShape3D.new()


func _build() -> void:
	radius = 2.4
	hold_seconds = 1.0
	add_child(_leaf)
	_leaf.position = Vector3(-1.45, 0, 0.3)
	for i in 5:
		block(Vector3(0.56, 2.9, 0.12), Vector3(0.3 + 0.58 * i, 1.46, 0), Color("4a3524").lightened(0.04 * (i % 2))).reparent(_leaf, false)
	for y: float in [0.6, 2.3]:
		block(Vector3(2.8, 0.14, 0.04), Vector3(1.45, y, 0.08), Color("3a3d42")).reparent(_leaf, false)
	_bar = block(Vector3(3.2, 0.2, 0.14), Vector3(0, 1.2, 0.5), Color("6b4a2b"))
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 3.0, 0.3)
	_shape.shape = box
	_shape.position = Vector3(0, 1.5, 0.3)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.add_child(_shape)
	add_child(body)
	_show()


func can_use(_hero: Fighter) -> bool:
	return enabled and not broken and not Tension.fighting


func prompt_for(_hero: Fighter) -> String:
	if barred:
		return "Hold to lift the bar"
	return "Hold to shut and bar the door" if level.all_with_you() else "Not everyone is in here yet"


func use(_hero: Fighter) -> void:
	if not barred and not level.all_with_you():
		return
	barred = not barred
	Sfx.play("block", self, -8.0)
	_show()


func smash() -> void:
	barred = false
	broken = true
	Sfx.play("block", self)
	Events.noise.emit(global_position, 20.0, null)
	_show()


func _show() -> void:
	_bar.visible = barred
	_shape.set_deferred("disabled", not barred)
	_leaf.rotation.y = 0.0 if barred else -PI * 0.47
	_leaf.visible = not broken
