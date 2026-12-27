class_name MineCart
extends Interactable
## An ore cart on rails. One good shove sends it rumbling down the line to the buffers, and anyone
## standing in the way is run down.

const TOP_SPEED := 8.0
const PICK_UP := 6.0              ## metres a second gained each second
const HITS := 1.15                ## how close to the cart counts as in the way
const DAMAGE := 32.0

var to := Vector3.ZERO            ## the buffers at the end of the line, in global space

var _rolling := false
var _speed := 0.0
var _by: Fighter
var _hit: Array[Fighter] = []


func _build() -> void:
	radius = 2.0
	block(Vector3(1.1, 0.75, 1.5), Vector3(0, 0.75, 0), Color("4a3a2c"))
	block(Vector3(1.0, 0.2, 1.4), Vector3(0, 1.08, 0), Color("6a6e72"), 0.15)  # a heap of ore in it
	for side in [-0.5, 0.5]:
		for end in [-0.55, 0.55]:
			post(0.2, 0.2, 0.1, Vector3(side, 0.2, end), Color("2a2a2c")).rotation.z = PI / 2


func prompt_for(_hero: Fighter) -> String:
	return "Shove the cart down the line"


func use(hero: Fighter) -> void:
	enabled = false
	_rolling = true
	_by = hero
	Sfx.play("block", self, -4.0)
	Events.noise.emit(global_position, 12.0, hero)


func _physics_process(delta: float) -> void:
	if not _rolling:
		return
	_speed = minf(_speed + PICK_UP * delta, TOP_SPEED)
	var way := to - global_position
	way.y = 0.0
	var step := _speed * delta
	if way.length() <= step:
		global_position = Vector3(to.x, global_position.y, to.z)
		_rolling = false
		Sfx.play("block", self)
		Events.noise.emit(global_position, 12.0, _by)
		return
	global_position += way.normalized() * step
	look_at(Vector3(to.x, global_position.y, to.z), Vector3.UP)
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other in _hit or not other.is_up() or other.faction == Fighter.Faction.PARTY:
			continue
		var gap := other.global_position - global_position
		gap.y = 0.0
		if gap.length() < HITS:
			_hit.append(other)
			other.take_damage(DAMAGE, _by, "Crush")
			Heritage.knock_down(_by, other, "RUN DOWN")


## Already sent down the line.
func restore_used() -> void:
	enabled = false
	global_position = Vector3(to.x, global_position.y, to.z)
