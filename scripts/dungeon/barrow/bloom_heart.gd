class_name BloomHeart
extends Interactable
## The black flower: the Bloom's heart. Cut it down and the dungeon is banished, whoever is still
## fighting. You stand at the origin; it grows out of whatever is behind (a sarcophagus, a seed chest).

var level: FixedLevel
## What it's called in the prompt.
var what := "the black flower"
## What leaving says, once it's cut.
var way_out := "Hold to walk out into the day"

var _flower := Node3D.new()
var _light := OmniLight3D.new()
var _t := 0.0


func _build() -> void:
	radius = 1.9
	hold_seconds = 4.0
	add_child(_flower)
	_flower.position = Vector3(0, 0.9, -1.4)
	_part(_flower, Vector3(0.12, 1.1, 0.12), Vector3(0, 0.5, 0), Color("1c2a1c"), 0.0)
	for i in 8:
		var hinge := Node3D.new()
		hinge.position.y = 1.15
		hinge.rotation.y = TAU * i / 8.0
		_flower.add_child(hinge)
		_part(hinge, Vector3(0.34, 0.06, 0.8), Vector3(0, 0.12, -0.42), Color("150f1a"), 0.0).rotation.x = 0.5
	_part(_flower, Vector3(0.3, 0.3, 0.3), Vector3(0, 1.25, 0), Color("9a4fd0"), 2.5)
	_light.light_color = Color("9a4fd0")
	_light.light_energy = 1.6
	_light.omni_range = 8.0
	_light.position = Vector3(0, 2.4, -1.0)
	add_child(_light)


func _part(parent: Node3D, size: Vector3, at: Vector3, color: Color, glow: float) -> MeshInstance3D:
	var mesh := block(size, at, color, glow)
	mesh.reparent(parent, false)
	return mesh


## Its petals turn slowly.
func _process(delta: float) -> void:
	_t += delta
	_flower.rotation.y += delta * 0.15
	_light.light_energy = 1.6 + sin(_t * 1.3) * 0.5


func prompt_for(_hero: Fighter) -> String:
	return way_out if level.banished else "Hold to cut down %s" % what


func seconds_for(_hero: Fighter) -> float:
	return 1.0 if level.banished else hold_seconds


func can_use(_hero: Fighter) -> bool:
	return not (level.banished and Tension.fighting)


func use(hero: Fighter) -> void:
	if level.banished:
		level.go_out(hero, true)
		return
	_flower.visible = false
	_light.light_color = Color("d9e2ee")
	level.banish()
