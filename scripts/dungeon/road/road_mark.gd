class_name RoadMark
extends Interactable
## Something on the road to stop at: the waystone, the travellers, the ruts, the campfire, the
## way on. What happens is the level's business: it hands over on_use.

var words := ""
var on_use: Callable
## A campfire to sit at, with its light.
var fire := false


func _build() -> void:
	hold_seconds = 0.6
	radius = 2.6
	if fire:
		for i in 5:
			var log_mesh := block(Vector3(0.12, 0.12, 0.8), Vector3(0, 0.08, 0), Color("3a2818"))
			log_mesh.rotation = Vector3(0.25, TAU * i / 5.0, 0)
		block(Vector3(0.25, 0.3, 0.25), Vector3(0, 0.25, 0), Color("ff8a30"), 3.0)
		var light := OmniLight3D.new()
		light.light_color = Color("ff9a4a")
		light.light_energy = 2.2
		light.omni_range = 9.0
		light.shadow_enabled = true
		light.position.y = 1.0
		add_child(light)


func can_use(hero: Fighter) -> bool:
	return enabled and not Tension.fighting and super(hero)


func prompt_for(_hero: Fighter) -> String:
	return words


func use(hero: Fighter) -> void:
	on_use.call(hero)
