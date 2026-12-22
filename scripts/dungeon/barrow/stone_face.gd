class_name StoneFace
extends Interactable
## One of three faces beside the sealed alcove. Press them in the order of the king's life.

const LABEL: Array[String] = ["the face with wheat in its hair", "the face biting a spear", "the face wearing a crown"]
const SUNK := -0.16

var step := 0                    ## 0 wheat, 1 spear, 2 crown
var level: BarrowLevel

var _face := Node3D.new()


func _build() -> void:
	radius = 1.5
	add_child(_face)
	var stone := Color("7d7974")
	_piece(Vector3(0.5, 0.65, 0.35), Vector3(0, 1.4, 0.12), stone)
	_piece(Vector3(0.12, 0.2, 0.12), Vector3(0, 1.4, 0.34), stone.lightened(0.1))
	for x: float in [-0.13, 0.13]:
		_piece(Vector3(0.1, 0.06, 0.04), Vector3(x, 1.52, 0.3), Color("26221f"))
	match step:
		0:
			for i in 5:
				_piece(Vector3(0.05, 0.3, 0.05), Vector3(-0.2 + 0.1 * i, 1.85, 0.12), Color("a08c4a"))
		1:
			_piece(Vector3(0.95, 0.06, 0.06), Vector3(0, 1.22, 0.32), Color("4f4a45"))
		2:
			_piece(Vector3(0.56, 0.12, 0.4), Vector3(0, 1.78, 0.12), Color("8a7a4a"))
			for x: float in [-0.2, 0.0, 0.2]:
				_piece(Vector3(0.08, 0.16, 0.08), Vector3(x, 1.9, 0.26), Color("8a7a4a"))


func _piece(size: Vector3, at: Vector3, color: Color) -> void:
	block(size, at, color).reparent(_face, false)


func prompt_for(_hero: Fighter) -> String:
	return "Press %s" % LABEL[step]


func use(_hero: Fighter) -> void:
	level.press(self)


func sink(pressed: bool) -> void:
	enabled = not pressed
	create_tween().tween_property(_face, "position:z", SUNK if pressed else 0.0, 0.35)


## Pressed but never solved: they came back out while the party was away.
func restore_used() -> void:
	if not level.info.get("solved", false):
		return
	enabled = false
	_face.position.z = SUNK
