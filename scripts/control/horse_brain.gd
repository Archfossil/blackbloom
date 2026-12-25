class_name HorseBrain
extends Brain
## A hero's horse with nobody on its back (Mounts). It keeps out of fights: while foes are about it waits
## by the wagon, and otherwise it walks a little way from its rider. It never attacks. Fallen and steadied,
## it gets up once the fighting stops. Ridden, it does nothing: its rider drives it.

const FOLLOW := 3.0               ## metres from its rider it keeps
const SHY := 9.0                  ## a foe this near sends it to the wagon

var rider: Fighter
var wagon := Vector3.INF


func _init(p_fighter: Fighter, p_level: NodeLevel, p_rider: Fighter) -> void:
	super(p_fighter, p_level)
	rider = p_rider


func _physics_process(_delta: float) -> void:
	if is_instance_valid(fighter.ridden_by):
		return
	if fighter.state == Fighter.State.DOWNED:
		if fighter.stable and not Tension.fighting:
			fighter.revive(0.0)
			fighter.hp = 1.0
			Events.say("%s gets back to its feet" % fighter.display_name, Mounts.COLOR)
		return
	if not fighter.is_up():
		return
	fighter.target = null
	var away := not is_instance_valid(rider) or not rider.is_up() or _foe_near()
	if away and wagon != Vector3.INF:
		steer_to(wagon, 1.5, true)
	elif not away and fighter.flat_distance(rider) > FOLLOW:
		steer_to(rider.global_position, FOLLOW * 0.7, fighter.flat_distance(rider) > FOLLOW * 3.0)


func _foe_near() -> bool:
	for other: Fighter in fighter.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and other.is_hostile_to(fighter) and other.flat_distance(fighter) < SHY:
			return true
	return false
