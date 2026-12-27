class_name RottenTimbers
extends Interactable
## Pit props gone soft with rot. A heavy blow close by, or a big enough noise, brings the roof down on
## whoever stands under it: a trap for foes, if you're careful where you fight. Nobody uses it; it's an
## Interactable so a return visit remembers it fell.

const NEAR_BLOW := 3.0            ## a heavy blow this close sets it off
const NEAR_NOISE := 7.0           ## ...or a noise this loud (radius) this close
const LOUD := 12.0
const WARNING := 1.2              ## seconds of groaning before it comes down
const REACH := 3.2
const DAMAGE := 36.0

var level: NodeLevel

var _beam: MeshInstance3D
var _posts: Array[MeshInstance3D] = []
var _falling := -1.0
var _told := false


func _build() -> void:
	radius = 0.0
	for x in [-1.3, 1.3]:
		var prop := block(Vector3(0.24, 3.6, 0.24), Vector3(x, 1.8, 0), Color("3a3424"))
		prop.rotation.z = 0.06 * x
		_posts.append(prop)
	_beam = block(Vector3(3.2, 0.26, 0.28), Vector3(0, 3.55, 0), Color("3a3424"))
	_beam.rotation.z = 0.08
	Events.noise.connect(_on_noise)
	Events.hit_resolved.connect(_on_hit)


func can_use(_hero: Fighter) -> bool:
	return false


func _on_noise(at: Vector3, loud: float, _source: Node3D) -> void:
	if loud >= LOUD and at.distance_to(global_position) < NEAR_NOISE:
		_creak()


func _on_hit(attacker: Node3D, _victim: Node3D, _result: int, at: Vector3) -> void:
	var striker := attacker as Fighter
	if striker and striker.attack and striker.attack.heavy and at.distance_to(global_position) < NEAR_BLOW:
		_creak()


func _creak() -> void:
	if not enabled or _falling >= 0.0:
		return
	_falling = WARNING
	Events.say("The old timbers groan", Color("c8b090"))


func _process(delta: float) -> void:
	if not enabled:
		return
	if not _told and level:
		var hero := level.nearest_hero(global_position)
		if hero and hero.global_position.distance_to(global_position) < 4.0:
			_told = true
			Events.say("The pit props here are black with rot. Something heavy could bring it all down.", Color("c8b090"))
	if _falling < 0.0:
		return
	_falling -= delta
	_beam.position.y = 3.55 - (WARNING - _falling) * 0.15
	if _falling <= 0.0:
		_fall()


func _fall() -> void:
	enabled = false
	_falling = -1.0
	for f: Fighter in get_tree().get_nodes_in_group("fighters"):
		var gap := f.global_position - global_position
		gap.y = 0.0
		if f.is_up() and gap.length() < REACH:
			f.take_damage(Talents.trap_hurt(f, DAMAGE) if f.faction == Fighter.Faction.PARTY else DAMAGE, null, "Crush")
			if f.is_up():
				f.stagger(Heritage.KNOCKDOWN * Spells.control_share(f))
				Events.feature_used.emit(f, f, "CAVE-IN", Color("e8c070"))
	if level:
		level.rubble_at(global_position)
		level.rubble_at(global_position + global_basis.x * 1.5)
	Events.noise.emit(global_position, 18.0, null)
	Events.say("The roof comes down", Color("e0913a"))
	restore_used()


func restore_used() -> void:
	enabled = false
	_beam.position.y = 0.2
	_beam.rotation.z = 0.5
	for prop in _posts:
		prop.rotation.z = 1.2 * signf(prop.position.x)
		prop.position.y = 0.3
