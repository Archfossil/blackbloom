class_name Torch
extends Interactable
## Wall torch. Light helps you see and helps them see you, so you can snuff it.

var lit := true

var _light := OmniLight3D.new()
var _flame: MeshInstance3D
var _sparks: GPUParticles3D
var _t := 0.0


func _build() -> void:
	add_to_group("torches")
	radius = 2.4
	block(Vector3(0.07, 0.5, 0.07), Vector3(0, -0.25, 0), Color("3a2818"))
	_flame = block(Vector3(0.11, 0.2, 0.11), Vector3(0, 0.08, 0), Color("ff9038"), 3.5)
	_sparks = Graphics.embers(self, Vector3(0, 0.15, 0), 6, 0.05)
	_light.light_color = Color("ff9d52")
	_light.omni_range = 7.5
	_light.omni_attenuation = 1.3
	_light.shadow_enabled = true
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = 26.0
	_light.distance_fade_shadow = 18.0
	_light.position = Vector3(0, 0.25, 0.25)
	Graphics.dress_light(_light)
	add_child(_light)
	_t = randf() * 10.0
	_apply()


func _process(delta: float) -> void:
	if lit:
		_t += delta
		_light.light_energy = 1.5 + sin(_t * 9.0) * 0.1 + sin(_t * 23.0) * 0.07


func can_use(_hero: Fighter) -> bool:
	return enabled


func prompt_for(_hero: Fighter) -> String:
	return "Snuff the torch" if lit else "Light the torch"


func use(_hero: Fighter) -> void:
	lit = not lit
	_apply()


func _apply() -> void:
	_light.visible = lit
	_flame.visible = lit
	_sparks.emitting = lit and Graphics.fancy()
