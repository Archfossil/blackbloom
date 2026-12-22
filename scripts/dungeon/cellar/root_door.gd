class_name RootDoor
extends Interactable
## The seed vault's plank door, grown over by the old roots. Nobody sees it at a run: someone has to
## take their time near it with a light. Knowing it's "behind the old roots" makes that quick.
## Found, the roots can be torn away. Its origin is the doorway, with -Z pointing out.

const SEARCH := 4.0              ## seconds near it, unhurried and with a light, to see the door
const KNOWING := 4.0             ## how much faster when you know where to look
const NEAR := 3.4

var level: CellarLevel
var found := false
var open := false

var _search := 0.0
var _roots := Node3D.new()
var _planks := Node3D.new()
var _body := StaticBody3D.new()


func _build() -> void:
	radius = 2.6
	hold_seconds = 2.0
	add_child(_planks)
	for i in 5:
		block(Vector3(0.56, 2.9, 0.1), Vector3(-1.16 + 0.58 * i, 1.46, 0.05), Color("4a3a28").lightened(0.05 * (i % 2))).reparent(_planks, false)
	_planks.visible = false
	add_child(_roots)
	for i in 9:
		var root := block(Vector3(0.22 + 0.08 * (i % 3), 3.0, 0.22), Vector3(-1.4 + 0.35 * i, 1.5, 0.25 + 0.08 * (i % 2)), Color("2a2018"))
		root.rotation.z = 0.12 * sin(i * 2.1)
		root.reparent(_roots, false)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 3.0, 0.4)
	shape.shape = box
	shape.position = Vector3(0, 1.5, 0.25)
	_body.collision_layer = 1
	_body.add_child(shape)
	add_child(_body)


func _physics_process(delta: float) -> void:
	if found or open or level == null:
		return
	for hero in level.heroes:
		if hero.is_up() and not hero.sprinting and hero.sees_by() != Run.Light.DARK \
				and hero.global_position.distance_to(global_position) < NEAR:
			_search += delta * (KNOWING if level.info.get("knows_door", false) else 1.0)
			if _search >= SEARCH:
				reveal(hero)
			return


func reveal(hero: Fighter = null) -> void:
	found = true
	level.info.door_found = true
	_planks.visible = true
	if hero:
		Events.say("%s finds the edge of a plank door behind the roots" % hero.display_name, Color("d8b65a"))


func can_use(_hero: Fighter) -> bool:
	return found and not open and not Tension.fighting


func prompt_for(_hero: Fighter) -> String:
	return "Hold to tear the roots away from the door"


func use(_hero: Fighter) -> void:
	open_up()
	level.info.door_open = true
	Sfx.play("block", self, -8.0)
	Events.noise.emit(global_position, 8.0, null)


## Torn open: the roots are gone and the door swings in.
func open_up() -> void:
	found = true
	open = true
	enabled = false
	_roots.visible = false
	_body.collision_layer = 0
	_planks.visible = true
	_planks.position = Vector3(-1.45, 0, 0)
	for plank in _planks.get_children():
		(plank as Node3D).position.x += 1.45
	_planks.rotation.y = -PI * 0.55
