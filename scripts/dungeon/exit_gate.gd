class_name ExitGate
extends Interactable
## The far door. Using it ends the node, whatever state you leave it in.

var level: NodeLevel


func _build() -> void:
	radius = 2.6
	hold_seconds = 1.0
	var light := OmniLight3D.new()
	light.light_color = Color("7fa8c9")
	light.light_energy = 0.7
	light.omni_range = 4.0
	light.position = Vector3(0, 2.4, 0.3)
	add_child(light)


func can_use(_hero: Fighter) -> bool:
	return enabled


func prompt_for(_hero: Fighter) -> String:
	if Tension.fighting:
		return "Can't leave mid-fight. Lose them or finish it."
	return "Hold to move on" if level.enemies_left() == 0 else "Hold to slip through (node stays unsafe)"


func use(_hero: Fighter) -> void:
	if Tension.fighting:
		return
	enabled = false
	level.leave()
