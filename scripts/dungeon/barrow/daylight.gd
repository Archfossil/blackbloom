class_name Daylight
extends Torch
## The sky over the mound. Counts as a light nobody can put out.


func _build() -> void:
	add_to_group("torches")
	_light.light_color = Color("b9c4d6")
	_light.light_energy = 2.2
	_light.omni_range = 16.0
	_light.omni_attenuation = 0.6
	_light.position.y = 5.0
	add_child(_light)


func _process(_delta: float) -> void:
	pass


func can_use(_hero: Fighter) -> bool:
	return false
