class_name Brain
extends Node
## Shared AI: walking paths, reading swings, taking turns to attack.
## EnemyBrain and AllyBrain decide WHO and WHEN; this decides HOW.

## target -> {attacker: seconds left}. Limits how many swing at one target at once.
static var tokens := {}

## Metres an AI leaves between its shots and a friend, who will have moved by the time it lands.
const CLEAR_LANE := 0.4

var fighter: Fighter
var level: NodeLevel
var rng := RandomNumberGenerator.new()

# Skill, filled in from data.
var block_chance := 0.4
var parry_chance := 0.05
var react_time := 0.28
var heavy_chance := 0.35
var rest_range := Vector2(1.0, 2.0)
var dir_weights: Array = [1.0, 1.0, 1.0, 1.0]

var _path := PackedVector3Array()
var _path_index := 0
var _path_goal := Vector3.INF
var _repath := 0.0
var _rest := 0.8
var _plan := {}
var _seen_attack: Attack
var _react := 0.0
var _answer := ""
var _shuffle := 0.0
var _circle := 1.0
var _swung := false


func _init(p_fighter: Fighter, p_level: NodeLevel) -> void:
	fighter = p_fighter
	level = p_level
	name = "Brain"
	rng.randomize()


## Walk toward a point along the navmesh. Returns true once within `stop` metres.
func steer_to(point: Vector3, stop := 0.6, sprint := false) -> bool:
	var here := fighter.global_position
	var flat := Vector3(point.x - here.x, 0, point.z - here.z)
	if flat.length() <= stop and absf(point.y - here.y) < 1.2:
		return true  # not when they're on the gallery overhead or down in the pit
	_repath -= get_physics_process_delta_time()
	if _repath <= 0.0 or _path_goal.distance_to(point) > 1.5:
		_repath = rng.randf_range(0.3, 0.5)
		_path_goal = point
		_path = NavigationServer3D.map_get_path(fighter.get_world_3d().navigation_map, here, point, true)
		_path_index = 0
	while _path_index < _path.size() - 1 and Vector2(_path[_path_index].x - here.x, _path[_path_index].z - here.z).length() < 0.45:
		_path_index += 1
	var next := _path[_path_index] if _path_index < _path.size() else point
	var dir := Vector3(next.x - here.x, 0, next.z - here.z)
	fighter.intent.move = dir.normalized() if dir.length() > 0.02 else flat.normalized()
	fighter.intent.sprint = sprint
	return false


## Bow or staff: keep away, keep shooting, and drop to melee when someone gets through.
func fight_at_range(foe: Fighter, delta: float) -> void:
	fighter.target = foe
	_defend(foe, delta)
	_rest -= delta
	if fighter.state != Fighter.State.FREE:
		return
	var distance := fighter.flat_distance(foe)
	if not fighter.can_see(foe.chest()) or distance > float(fighter.weapon.ranged.range) * 0.8:
		steer_to(foe.global_position, 2.0, distance > 10.0)
		return
	if _rest <= 0.0 and not fighter.exhausted:
		if not FriendlyFire.caught_by_attack(fighter, Attack.from_shot(fighter.weapon, fighter.guard, false), CLEAR_LANE).is_empty():
			# A friend is in the line of fire: go round until it's clear.
			fighter.intent.move = fighter.global_position.direction_to(foe.global_position).cross(Vector3.UP) * _circle
			return
		fighter.guard = rng.rand_weighted(PackedFloat32Array(dir_weights))  # each direction is a different shot
		if rng.randf() < heavy_chance and distance > 5.0:
			fighter.intent.heavy = true
		else:
			fighter.intent.light = true
		_rest = rng.randf_range(0.3, 1.0)
		return
	var to := foe.global_position - fighter.global_position
	to.y = 0.0
	to = to.normalized()
	fighter.intent.move = to.cross(Vector3.UP) * _circle * 0.5 - to * (0.9 if distance < 6.0 else 0.0)


## One tick of a duel.
func fight(foe: Fighter, delta: float) -> void:
	fighter.target = foe
	_defend(foe, delta)
	_rest -= delta
	if fighter.state == Fighter.State.WINDUP:
		return
	if fighter.state != Fighter.State.FREE:
		if _swung and fighter.state == Fighter.State.STAGGER:
			_end_turn()
		return
	if _swung:
		# Follow up sometimes, otherwise step off and let someone else in.
		_swung = false
		if rng.randf() < 0.35 and fighter.stamina > fighter.max_stamina * 0.4:
			_plan = _choose_plan(foe)
		else:
			_end_turn()
	var distance := fighter.flat_distance(foe)
	if _rest <= 0.0 and not fighter.exhausted and _take_turn(foe):
		if _plan.is_empty():
			_plan = _choose_plan(foe)
		fighter.intent.guard = _plan.dir
		var reach: float = fighter.weapon.reach * float(Weapons.mod_for(fighter.weapon, _plan.dir).reach)
		if distance > reach * 0.95 or not fighter.can_see(foe.chest()):
			steer_to(foe.global_position, 0.8, distance > 6.0)
		elif fighter._faces(foe, 40.0) and not _find_clear_swing():
			# Every swing would catch a friend: step round the foe, away from them.
			var side := fighter.global_position.direction_to(foe.global_position).cross(Vector3.UP)
			var friend: Fighter = FriendlyFire.caught_by_attack(fighter, Attack.from_weapon(fighter.weapon, _plan.dir, _plan.heavy))[0]
			fighter.intent.move = side * (-1.0 if side.dot(friend.global_position - fighter.global_position) > 0.0 else 1.0)
		elif fighter._faces(foe, 40.0):
			fighter.guard = _plan.dir
			fighter.intent.heavy = _plan.heavy
			fighter.intent.light = not _plan.heavy
			_swung = true
		return
	_circle_around(foe, distance, delta)


## Changes the planned direction if that swing would hit a friend. False if they all would.
func _find_clear_swing() -> bool:
	var dirs := [_plan.dir] + Dir.ALL.filter(func(d: int) -> bool: return d != _plan.dir)
	for dir: int in dirs:
		if FriendlyFire.caught_by_attack(fighter, Attack.from_weapon(fighter.weapon, dir, _plan.heavy)).is_empty():
			_plan.dir = dir
			return true
	return false


func _choose_plan(foe: Fighter) -> Dictionary:
	var weights := dir_weights.duplicate()
	for dir in Dir.ALL:
		if Dir.mirror(dir) == foe.guard:
			weights[dir] *= 0.35  # swing where the guard isn't
	if not fighter.is_inside_tree():
		return {"dir": Dir.TOP, "heavy": false}
	for dir: int in [Dir.LEFT, Dir.RIGHT]:
		var probe := Attack.from_weapon(fighter.weapon, dir, false)
		if fighter._clangs_on_wall(probe):
			weights[dir] *= 0.05  # no room to swing
	var heavy := rng.randf() < heavy_chance or foe.state == Fighter.State.STAGGER
	return {"dir": rng.rand_weighted(PackedFloat32Array(weights)), "heavy": heavy}


func _defend(foe: Fighter, delta: float) -> void:
	if foe.state == Fighter.State.WINDUP:
		if foe.attack != _seen_attack:
			_seen_attack = foe.attack
			_react = react_time * rng.randf_range(0.8, 1.3)
			_answer = ""
			var roll := rng.randf()
			if foe.attack.unblockable or foe.attack.arc >= 360.0:
				_answer = "dodge" if roll < block_chance * 0.7 else ""
			elif roll < parry_chance and foe.attack.heavy:
				_answer = "parry"
			elif roll < block_chance:
				_answer = "block"
		_react -= delta
		if _react <= 0.0 and fighter.flat_distance(foe) < foe.attack.reach + 1.2:
			match _answer:
				"dodge":
					if foe.time_to_impact() < 0.22:
						fighter.intent.dodge = true
						_answer = ""
				"block":
					fighter.intent.guard = Dir.mirror(foe.attack.dir)
				"parry":
					fighter.intent.guard = Dir.mirror(foe.attack.dir)
					if foe.time_to_impact() < Fighter.PARRY_WINDOW * 0.7:
						fighter.intent.heavy = true
						_answer = ""
		return
	_shuffle -= delta
	if _shuffle <= 0.0:
		_shuffle = rng.randf_range(0.8, 1.8)
		_circle = -_circle if rng.randf() < 0.4 else _circle
		fighter.intent.guard = Dir.ALL[rng.randi_range(0, 3)]


func _circle_around(foe: Fighter, distance: float, _delta: float) -> void:
	var keep: float = fighter.weapon.reach + 1.1
	if distance > keep + 1.2:
		steer_to(foe.global_position, keep, distance > 7.0)
		return
	var to := (foe.global_position - fighter.global_position)
	to.y = 0.0
	to = to.normalized()
	var move := to.cross(Vector3.UP) * _circle * 0.55
	if distance < keep:
		move -= to * 0.7
	fighter.intent.move = move


## Only a few attackers may commit at once. Tension raises the limit.
func _take_turn(foe: Fighter) -> bool:
	if fighter.faction == Fighter.Faction.PARTY:
		return true
	var key := foe.get_instance_id()
	var now := Time.get_ticks_msec() if level == null else int(level.clock * 1000.0)
	var holders: Dictionary = tokens.get_or_add(key, {})
	for id: int in holders.keys():
		if holders[id] < now or not is_instance_id_valid(id):
			holders.erase(id)
	var me := fighter.get_instance_id()
	if holders.has(me):
		return true
	if holders.size() >= Tension.attackers_per_target() + int(fighter.data.get("swarm", false)):
		return false
	holders[me] = now + 3500
	return true


func _end_turn() -> void:
	if fighter.data.get("slippery", false) and is_instance_valid(fighter.target) and fighter.flat_distance(fighter.target) < 3.0:
		fighter.slip_away(fighter.target.global_position)  # the goblins' Slippery
	_plan = {}
	_swung = false
	_rest = rng.randf_range(rest_range.x, rest_range.y)
	for holders: Dictionary in tokens.values():
		holders.erase(fighter.get_instance_id())
