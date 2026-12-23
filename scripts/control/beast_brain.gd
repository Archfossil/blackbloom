class_name BeastBrain
extends Brain
## A Master of Hounds' beast (Beasts). It bites whatever its Ranger has marked as quarry; with no quarry
## it follows, and defends itself from whatever comes at it. It uses its own kind's moves (a spider webs,
## an ooze engulfs). Fallen and stabilised, it limps up again once the fighting stops.

const FOLLOW := 2.0               ## metres from its Ranger it keeps
const HUNT_REACH := 30.0          ## a quarry further off than this is left alone
const GUARD_REACH := 4.0          ## a foe this near coming at it is bitten back
const HURT_MEMORY := 5.0          ## seconds it remembers who bit it

var master: Fighter
var _hurt_by: Fighter
var _hurt_for := 0.0


func _init(p_fighter: Fighter, p_level: NodeLevel, p_master: Fighter) -> void:
	super(p_fighter, p_level)
	master = p_master
	var d := p_fighter.data
	block_chance = float(d.get("block", 0.2))
	parry_chance = float(d.get("parry", 0.0))
	react_time = float(d.get("react", 0.3))
	heavy_chance = float(d.get("heavy", 0.3))
	var rest: Array = d.get("rest", [0.8, 1.6])
	rest_range = Vector2(rest[0], rest[1])
	dir_weights = d.get("dirs", [1.0, 1.0, 1.0, 1.0])


func _ready() -> void:
	fighter.attacked_by.connect(_on_attacked)


func _on_attacked(source: Fighter) -> void:
	if is_instance_valid(source) and source.is_hostile_to(fighter):
		_hurt_by = source
		_hurt_for = HURT_MEMORY


func _physics_process(delta: float) -> void:
	_hurt_for -= delta
	if fighter.state == Fighter.State.DOWNED:
		if fighter.stable and not Tension.fighting:
			fighter.revive(0.0)
			fighter.hp = 1.0
			Events.say("%s limps back to its feet" % fighter.display_name, Beasts.CALM)
		return
	if not fighter.is_up():
		return
	if fighter.has_effect("grabbed") and rng.randf() < delta * 3.0:
		fighter.intent.dodge = true  # held: wriggle
	var foe := pick_foe()
	if foe:
		var move := MonsterMoves.pick(fighter, foe, rng, delta)
		if not move.is_empty():
			fighter.monster_cast(move, foe)
			return
		fight(foe, delta)
		return
	fighter.target = null
	if not is_instance_valid(master) or master.state == Fighter.State.DEAD or master.escaped:
		return
	var gap := fighter.flat_distance(master)
	fighter.intent.crouch = master.crouched
	if gap > FOLLOW:
		steer_to(master.global_position, FOLLOW, gap > 6.0)


## The quarry first, then whatever is biting it.
func pick_foe() -> Fighter:
	if is_instance_valid(master):
		var quarry := master.singled_out
		if quarry and quarry.is_up() and fighter.is_hostile_to(quarry) and master.feature("quarry") > 0.0 \
				and fighter.flat_distance(quarry) < HUNT_REACH:
			return quarry
	if _hurt_for > 0.0 and is_instance_valid(_hurt_by) and _hurt_by.is_up() and fighter.is_hostile_to(_hurt_by) \
			and fighter.flat_distance(_hurt_by) < GUARD_REACH * 2.0:
		return _hurt_by
	for foe in AbilityRunner.foes_within(fighter, GUARD_REACH):
		if foe.target == fighter:
			return foe
	return null
