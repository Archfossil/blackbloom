class_name Projectile
extends Node3D
## An arrow, a bolt of magic, or something thrown. Keys in `spec`:
##   speed, color, damage, stagger   always, unless `attack` carries the numbers
##   attack        a ranged Attack: can be dodged, and blocked unless unblockable
##   effects       {effect: seconds} on a clean hit
##   chain         jumps to this many more foes
##   pierce        keeps going through bodies
##   blast         radius: hurts everyone near wherever it lands
##   sleep, unaware_mult, range

var source: Fighter
var spec := {}
var direction := Vector3.FORWARD

var _life := 1.6
var _struck: Array[Fighter] = []


## Release a ranged attack.
static func loose(from: Fighter, swing: Attack) -> void:
	var spec_now := swing.shot.duplicate()
	spec_now["attack"] = swing
	launch(from, spec_now)


static func launch(from: Fighter, p_spec: Dictionary) -> Projectile:
	var p := Projectile.new()
	p.source = from
	p.spec = p_spec
	p.direction = from.aim_direction()
	from.get_parent().add_child(p)
	p.global_position = from.chest() + p.direction * 0.5
	p.look_at(p.global_position + p.direction, Vector3.BACK if absf(p.direction.y) > 0.95 else Vector3.UP)
	return p


func _ready() -> void:
	if spec.has("range"):
		_life = float(spec.range) / float(spec.speed)
	var magic: bool = spec.has("blast") or (spec.has("attack") and spec.attack.unblockable and not spec.get("pierce", false))
	var mesh := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = spec.color
	if magic:
		var ball := SphereMesh.new()
		ball.radius = 0.24 if spec.has("blast") else 0.12
		ball.height = ball.radius * 2.0
		mesh.mesh = ball
		mat.emission_enabled = true
		mat.emission = spec.color
		mat.emission_energy_multiplier = 4.0
		var glow := OmniLight3D.new()
		glow.light_color = spec.color
		glow.light_energy = 1.6
		glow.omni_range = 5.0
		add_child(glow)
	else:
		var shaft := BoxMesh.new()
		shaft.size = Vector3(0.03, 0.03, 0.7) if spec.has("effects") else Vector3(0.05, 0.14, 0.32)
		mesh.mesh = shaft
		mat.metallic = 0.3
	mesh.material_override = mat
	add_child(mesh)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(source):
		queue_free()
		return
	_life -= delta
	var step := direction * float(spec.speed) * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, global_position + step, 1))
	if hit or _life <= 0.0:
		Events.noise.emit(global_position, 5.0, null)
		_finish()
		return
	global_position += step
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other in _struck or not other.is_up() or not source.is_hostile_to(other):
			continue
		if _body_distance(other) < 0.5:
			_struck.append(other)
			_strike(other)
			if not spec.get("pierce", false):
				_finish()
				return


## Distance to the victim's whole body, so leg shots and short goblins both connect.
func _body_distance(victim: Fighter) -> float:
	var feet := victim.global_position + Vector3.UP * 0.3
	var head := victim.global_position + Vector3.UP * (1.1 if victim.crouched else 1.7) * float(victim.data.look.scale)
	return Geometry3D.get_closest_point_to_segment(global_position, feet, head).distance_to(global_position)


func _finish() -> void:
	if spec.has("blast"):
		Sfx.play("hit", self)
		for other: Fighter in get_tree().get_nodes_in_group("fighters"):
			if not other in _struck and other.is_up() and source.is_hostile_to(other) \
					and other.global_position.distance_to(global_position) < float(spec.blast) + 0.6:
				_wound(other)
	queue_free()


func _strike(victim: Fighter) -> void:
	if spec.has("attack"):
		var result := victim.receive_attack(source, spec.attack)
		Events.hit_resolved.emit(source, victim, result, victim.chest())
		if result == Fighter.Result.HIT:
			_apply_effects(victim)
			_arc_onward(victim)
		return
	if spec.get("sleep", false) and victim.is_unaware():
		# A clean dart raises no alarm.
		victim.add_effect("sleep", 25.0)
		Events.say("%s slumps over" % victim.display_name, Color("7fb6c9"))
		return
	_wound(victim)


func _wound(victim: Fighter) -> void:
	var mult: float = spec.get("unaware_mult", 1.5) if victim.is_unaware() else 1.0
	Sfx.play("hit", victim)
	victim.take_damage(float(spec.damage) * mult, source)
	if victim.is_up():
		victim.stagger(spec.stagger)
		_apply_effects(victim)
		victim.attacked_by.emit(source)
	Events.hit_resolved.emit(source, victim, Fighter.Result.HIT, victim.chest())


func _apply_effects(victim: Fighter) -> void:
	if victim.is_up():
		for effect: String in spec.get("effects", {}):
			victim.add_effect(effect, spec.effects[effect])


## Lightning leaps to the nearest foe it hasn't touched.
func _arc_onward(from: Fighter) -> void:
	for i in int(spec.get("chain", 0)):
		var next: Fighter = null
		for foe in AbilityRunner.foes_within(source, 60.0):
			if not foe in _struck and foe.flat_distance(from) < 5.0 and (next == null or foe.flat_distance(from) < next.flat_distance(from)):
				next = foe
		if next == null:
			return
		_struck.append(next)
		next.take_damage(float(spec.attack.damage) * 0.6, source)
		next.stagger(0.25)
		next.attacked_by.emit(source)
		Events.hit_resolved.emit(source, next, Fighter.Result.HIT, next.chest())
		from = next
