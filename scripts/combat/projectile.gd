class_name Projectile
extends Node3D
## An arrow, a bolt of magic, or something thrown. Keys in `spec`:
##   speed, color, damage, stagger   always, unless `attack` carries the numbers
##   attack        a ranged Attack: can be dodged, and blocked unless unblockable
##   effects       {effect: seconds} on a clean hit
##   chain         jumps to this many more foes
##   pierce        keeps going through bodies
##   blast         radius: hurts everyone near wherever it lands, friends too, but not the thrower
##   sleep, unaware_mult, range
##   type          damage type. Pierce unless it says otherwise.
##   drops         a thrown weapon: it lands where it stops, as a pile to pick up

var source: Fighter
var spec := {}
var direction := Vector3.FORWARD
## Online, on a guest's screen: the host's shot, drawn. It flies and stops at walls, and hurts nobody.
var ghost := false
var net_id := -1

var _life := 1.6
var _struck: Array[Fighter] = []


## Release a ranged attack.
static func loose(from: Fighter, swing: Attack) -> void:
	var spec_now := swing.shot.duplicate()
	spec_now["attack"] = swing
	Sfx.play(shot_sound(from, spec_now), from, -10.0)
	launch(from, spec_now)


## The sound of letting go: a bow, a crossbow, or a whoosh for anything thrown or conjured.
static func shot_sound(from: Fighter, spec_now: Dictionary) -> String:
	if spec_now.has("drops"):
		return "throw"
	var ranged: Dictionary = from.weapon.get("ranged", {})
	var label := String(spec_now.get("label", ranged.get("label", from.weapon.get("name", "")))).to_lower()
	if "crossbow" in label:
		return "crossbow"
	if "bow" in label:
		return "bow"
	return {"thorns": "cast_green", "spark": "cast_blue", "hex": "cast_black", "magic": "cast_red"}.get(label, "throw")


static func launch(from: Fighter, p_spec: Dictionary) -> Projectile:
	var p := Projectile.new()
	p.source = from
	p.spec = p_spec
	p.direction = from.aim_direction()
	from.get_parent().add_child(p)
	p.global_position = from.chest() + p.direction * 0.5
	p.look_at(p.global_position + p.direction, Vector3.BACK if absf(p.direction.y) > 0.95 else Vector3.UP)
	Net.shot(p)
	return p


## What a guest needs to draw it.
func look() -> Dictionary:
	var out := {"color": spec.color, "speed": spec.speed, "magic": _magic()}
	for key: String in ["range", "blast", "effects"]:
		if spec.has(key):
			out[key] = {} if key == "effects" else spec[key]
	return out


func _magic() -> bool:
	if spec.has("magic"):
		return spec.magic
	return spec.has("blast") or (spec.has("attack") and spec.attack.unblockable and not spec.get("pierce", false))


func _ready() -> void:
	add_to_group("projectiles")
	if spec.has("range"):
		_life = float(spec.range) / float(spec.speed)
	var magic := _magic()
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
	if ghost:
		_fly(delta)
		return
	if not is_instance_valid(source):
		queue_free()
		return
	_life -= delta
	var mark: Variant = spec.get("seek")
	if mark is Fighter and is_instance_valid(mark) and (mark as Fighter).is_up():
		direction = direction.slerp(global_position.direction_to((mark as Fighter).chest()), minf(delta * 10.0, 1.0))  # Arcane Darts
		_life = maxf(_life, 0.2)
	var step := direction * float(spec.speed) * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, global_position + step, 1))
	if hit or _life <= 0.0:
		Events.noise.emit(global_position, 5.0, null)
		_finish()
		return
	global_position += step
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other in _struck or not other.is_up() or not FriendlyFire.can_hurt(source, other):
			continue
		if _body_distance(other) < FriendlyFire.body(source, other):
			_struck.append(other)
			_strike(other)
			if not spec.get("pierce", false):
				_finish()
				return


func _fly(delta: float) -> void:
	_life -= delta
	var step := direction * float(spec.speed) * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, global_position + step, 1))
	if hit or _life <= 0.0:
		queue_free()
		return
	global_position += step


## Distance to the victim's whole body, so leg shots and short goblins both connect.
func _body_distance(victim: Fighter) -> float:
	var body := victim.body_line()
	return Geometry3D.get_closest_point_to_segment(global_position, body[0], body[1]).distance_to(global_position)


func _finish() -> void:
	if spec.has("blast"):
		Sfx.play("hit_magic", self, -4.0)
		for other: Fighter in get_tree().get_nodes_in_group("fighters"):
			if not other in _struck and other.is_up() and FriendlyFire.can_hurt(source, other) \
					and other.global_position.distance_to(global_position) < float(spec.blast) + 0.6:
				_wound(other)
	if spec.get("returns", false) and is_instance_valid(source) and source.is_up():
		Thrown.take_back(source, spec.drops)  # Returning: back to the hand
		if source.pack and source.pack.in_slot("main") == String(spec.drops.get("name", "")):
			Events.feature_used.emit(source, source, "RETURNS", Enchants.COLOR)
	elif spec.has("drops") and get_parent() is NodeLevel:
		(get_parent() as NodeLevel).drop_pile([spec.drops], global_position)
	Net.shot_done(self)
	queue_free()


func _strike(victim: Fighter) -> void:
	if spec.has("attack"):
		var result := victim.receive_attack(source, spec.attack)
		Events.hit_resolved.emit(source, victim, result, victim.chest())
		Luck.blow_result(source, result)
		if result == Fighter.Result.DODGED and spec.get("potent", false):
			victim.take_damage(spec.attack.damage * 0.5, source, spec.attack.type)  # the Evoker's Potent Cantrip
		if result == Fighter.Result.HIT:
			_apply_effects(victim)
			_arc_onward(victim)
			if spec.has("spell"):
				Spells.bolt_hit(source, victim, spec.spell)
		return
	if spec.get("sleep", false) and victim.is_unaware():
		# A clean dart raises no alarm.
		victim.add_effect("sleep", 25.0)
		Events.say("%s slumps over" % victim.display_name, Color("7fb6c9"))
		return
	_wound(victim)


func _wound(victim: Fighter) -> void:
	var unaware := victim.is_unaware()
	var mult: float = spec.get("unaware_mult", 1.5) if unaware else 1.0
	# Knives and arrows are weapons. Bursts aren't.
	var extra := 0.0 if spec.has("blast") else ClassFeatures.extra_damage(source, victim, false, unaware or victim.has_effect("guided"), true)
	Sfx.play(Sfx.hit_for(spec.get("type", "Pierce")), victim, -8.0)
	victim._blasted = spec.has("blast")
	FriendlyFire.hurt(source, victim, float(spec.damage) * mult + extra, spec.stagger, spec.get("effects", {}), spec.get("type", "Pierce"))
	victim._blasted = false


func _apply_effects(victim: Fighter) -> void:
	if victim.is_up():
		for effect: String in spec.get("effects", {}):
			victim.add_effect(effect, spec.effects[effect] * FriendlyFire.share(source, victim))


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
		FriendlyFire.hurt(source, next, float(spec.attack.damage) * 0.6, 0.25, {}, spec.attack.type)
		from = next
