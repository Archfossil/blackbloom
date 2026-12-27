class_name TrappedMiners
extends Interactable
## A fall of rock with some of the night shift alive behind it, tapping. Dug out, they know the way up
## and go, lamps lit; the Quarrymasters pay for each one at the report (Run.rescued).

const DIG := 7.0
const DIG_TRAINED := 4.0
const TAP_EVERY := 6.0

var level: NodeLevel
var count := 1

var _rocks := Node3D.new()
var _body := StaticBody3D.new()
var _tap := 2.0


func _build() -> void:
	radius = 2.6
	hold_seconds = DIG
	add_child(_rocks)
	for i in 9:
		var rock := block(Vector3(0.9, 0.7, 0.8) * (0.7 + 0.1 * (i % 4)), Vector3(-1.3 + 0.33 * i, 0.35 + 0.45 * (i % 3), -0.4 - 0.15 * (i % 2)),
			Color("5a4a3e").darkened(0.05 * (i % 3)))
		rock.rotation = Vector3(0.3 * sin(i), i * 0.7, 0.2 * cos(i))
		rock.reparent(_rocks, false)
	var beam := block(Vector3(2.8, 0.22, 0.22), Vector3(0, 1.3, -0.3), Color("4a3a28"))
	beam.rotation.z = 0.35
	beam.reparent(_rocks, false)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 2.0, 1.0)
	shape.shape = box
	shape.position = Vector3(0, 1.0, -0.5)
	_body.add_child(shape)
	add_child(_body)


func _process(delta: float) -> void:
	if not enabled or level == null:
		return
	_tap -= delta
	if _tap <= 0.0:
		_tap = TAP_EVERY
		var hero := level.nearest_hero(global_position)
		if hero and hero.global_position.distance_to(global_position) < 9.0:
			Events.say("Tapping, from behind the rubble: three knocks, and three again.", Color("9fc0d8"))
			_tap = TAP_EVERY * 4.0


func seconds_for(hero: Fighter) -> float:
	return DIG_TRAINED if MineWork.trained(hero, "STR (Athletics)") else DIG


func can_use(hero: Fighter) -> bool:
	return super(hero) and not Tension.fighting


func prompt_for(_hero: Fighter) -> String:
	return "Hold to dig out whoever is behind the rubble"


func use(_hero: Fighter) -> void:
	restore_used()
	Run.rescued += count
	if level:
		level.info.freed = int(level.info.get("freed", 0)) + count
	Events.noise.emit(global_position, 10.0, null)
	Sfx.play("block", self)
	Events.say("%s of the night shift, grey with dust and blinking at your light. \"We know the way up.\" They go, lamps lit."
		% ("One" if count == 1 else ("Two" if count == 2 else "Three")), Color("9fc0d8"))


func restore_used() -> void:
	enabled = false
	_rocks.visible = false
	_body.process_mode = Node.PROCESS_MODE_DISABLED
	_body.collision_layer = 0
