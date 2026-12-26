class_name CreatureRig
extends Rig
## Placeholder bodies for things that aren't people. look.form picks one: "rat", "ooze", "hound", "wolf" or "spider".
## Same calls as Rig, so a Fighter doesn't know the difference.

var _form := "rat"
var _tail: Node3D
var _jaw: Node3D


func setup(look: Dictionary, _weapon_id: String) -> void:
	_form = look.form
	scale = Vector3.ONE * float(look.scale)
	add_child(_body)
	_body.add_child(_hand)  # unused, but a node left outside the tree is never freed
	_body.add_child(_off_hand)
	if _form == "ooze":
		_build_ooze(look)
	elif _form == "hound":
		_build_hound(look)
	elif _form == "wolf":
		_build_wolf(look)
	elif _form == "spider":
		_build_spider(look)
	elif _form == "horse":
		_build_model(look.model)  # tools/models/horse.py
		_recolour(look)
	elif _form == "beast":
		_build_model(look.model)  # a Blender body as it is: lion, griffon, werewolf
	else:
		_build_rat(look)


## Built at twice life size, like the people, and scaled down by look.scale.
func _build_rat(look: Dictionary) -> void:
	var fur := _mat(look.body)
	var bare := _mat(look.skin)
	_ball(Vector3(0.42, 0.4, 0.8), Vector3(0, 0.42, 0.1), fur)
	_ball(Vector3(0.3, 0.3, 0.36), Vector3(0, 0.46, -0.3), fur)       # the haunches of its neck
	_snout(Vector3(0, 0.47, -0.42), 0.15, 0.03, 0.4, fur)
	_ball(Vector3(0.07, 0.06, 0.07), Vector3(0, 0.45, -0.66), bare)    # the nose
	for x: float in [-0.12, 0.12]:
		_ball(Vector3(0.14, 0.15, 0.04), Vector3(x, 0.62, -0.34), bare)
		_glow_box(Vector3(x * 0.62, 0.54, -0.52), look.eyes)
		for z: float in [-0.22, 0.36]:
			_leg(Vector3(x * 1.3, 0.3, z), 0.3, 0.045, bare, bare, z > 0.0)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.4, 0.48)
	_body.add_child(_tail)
	_taper(_tail, 0.045, 0.012, 0.75, Vector3(0, 0, 0.37), bare).rotation.x = PI * 0.5
	if look.get("crown", false):
		var gold := _mat(Color("c9a03a"), 0.8, 0.4)
		_taper(_body, 0.11, 0.13, 0.08, Vector3(0, 0.66, -0.3), gold, 6)
		for i in 5:
			var a := TAU * i / 5.0
			_taper(_body, 0.025, 0.0, 0.08, Vector3(0.12 * cos(a), 0.74, -0.3 + 0.12 * sin(a)), gold, 4)


## A hound the size of a cart, of black roots and smoke. Moves like the rat: legs and a tail.
func _build_hound(look: Dictionary) -> void:
	var hide := _mat(look.body, 0.0, 0.95)
	var root := _mat(look.trim)
	var smoke := _mat(Color(look.skin, 0.55))
	smoke.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if look.has("model"):
		_build_model(look.model)
		for i in 5:  # smoke coming off its back
			_ball(Vector3(0.5, 0.4, 0.5) * (1.0 - 0.1 * i), Vector3(0.2 * sin(i * 2.0), 1.95 + 0.12 * i, 0.4 - 0.3 * i), smoke)
		return
	_ball(Vector3(0.95, 0.95, 1.9), Vector3(0, 1.25, 0.1), hide)
	_ball(Vector3(1.05, 1.05, 0.9), Vector3(0, 1.45, -0.55), hide)        # the shoulders
	_ball(Vector3(0.6, 0.6, 0.7), Vector3(0, 1.75, -1.1), hide)           # the head, low and forward
	_snout(Vector3(0, 1.62, -1.3), 0.25, 0.13, 0.55, hide)                # the muzzle
	var jaw := _snout(Vector3(0, 1.48, -1.28), 0.17, 0.09, 0.45, root)
	jaw.rotation.x = -PI * 0.5 + 0.25
	for x: float in [-0.17, 0.17]:
		_glow_box(Vector3(x, 1.86, -1.4), look.eyes)
		_taper(_body, 0.1, 0.0, 0.38, Vector3(x * 1.4, 2.12, -1.0), hide, 4).rotation = Vector3(0.3, 0, -x * 1.2)   # ears
		for z: float in [-0.55, 0.65]:
			_leg(Vector3(x * 2.4, 1.05, z), 1.05, 0.15, hide, root, z > 0.0)
	for i in 7:  # roots twisting through the hide
		var strand := _taper(_body, 0.05, 0.02, 0.9, Vector3(0.42 * sin(i * 1.7), 1.15 + 0.1 * (i % 4), 0.35 - 0.12 * i), root, 5)
		strand.rotation = Vector3(PI * 0.5 + 0.15 * cos(i * 2.3), 0.2 * sin(i * 1.3), 0.0)
	for i in 5:  # smoke coming off its back
		_ball(Vector3(0.5, 0.4, 0.5) * (1.0 - 0.1 * i), Vector3(0.2 * sin(i * 2.0), 1.85 + 0.12 * i, 0.5 - 0.3 * i), smoke)
	for i in 4:  # a ridge of root along its spine
		_taper(_body, 0.08, 0.0, 0.35, Vector3(0, 1.95 - 0.08 * i, -0.4 + 0.35 * i), root, 4).rotation.x = 0.5
	_tail = Node3D.new()
	_tail.position = Vector3(0, 1.4, 0.95)
	_body.add_child(_tail)
	_taper(_tail, 0.12, 0.03, 1.0, Vector3(0, 0.15, 0.45), root, 5).rotation.x = PI * 0.5 - 0.4


## Lean and long-legged, head low, tail out behind.
func _build_wolf(look: Dictionary) -> void:
	var fur := _mat(look.body, 0.0, 0.95)
	var dark := _mat(look.skin, 0.0, 0.95)
	_ball(Vector3(0.46, 0.5, 1.05), Vector3(0, 0.8, 0.12), fur)
	_ball(Vector3(0.54, 0.6, 0.52), Vector3(0, 0.88, -0.3), fur)         # the ruff
	_ball(Vector3(0.3, 0.3, 0.34), Vector3(0, 0.98, -0.6), fur)          # the head
	_snout(Vector3(0, 0.93, -0.7), 0.12, 0.05, 0.3, dark)                # the muzzle
	for x: float in [-0.09, 0.09]:
		_glow_box(Vector3(x, 1.03, -0.74), look.eyes)
		_taper(_body, 0.055, 0.0, 0.18, Vector3(x * 1.2, 1.18, -0.56), dark, 4).rotation.z = -x * 2.0   # ears
		for z: float in [-0.3, 0.42]:
			_leg(Vector3(x * 1.7, 0.68, z), 0.68, 0.07, fur, dark, z > 0.0)
	if look.has("collar"):
		_taper(_body, 0.24, 0.22, 0.07, Vector3(0, 0.9, -0.5), _mat(look.collar), 8).rotation.x = 1.2
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.88, 0.6)
	_body.add_child(_tail)
	_taper(_tail, 0.08, 0.03, 0.6, Vector3(0, -0.12, 0.25), fur, 6).rotation.x = PI * 0.5 + 0.5


## A body the size of a pony's, slung low between eight bent legs.
func _build_spider(look: Dictionary) -> void:
	var shell := _mat(look.body, 0.2, 0.6)
	var hair := _mat(look.skin)
	_ball(Vector3(0.9, 0.7, 1.1), Vector3(0, 0.75, 0.55), shell)          # the abdomen
	_ball(Vector3(0.6, 0.45, 0.6), Vector3(0, 0.65, -0.2), shell)         # the head and thorax
	_ball(Vector3(0.7, 0.45, 0.6), Vector3(0, 0.98, 0.8), shell)          # the hump of the abdomen
	for i in 6:  # bristles along its back
		_taper(_body, 0.03, 0.0, 0.18, Vector3(0.18 * sin(i * 2.1), 1.12, 0.3 + 0.15 * i), hair, 3).rotation.x = 0.4
	for i in 4:
		_glow_box(Vector3(-0.12 + 0.08 * i, 0.78, -0.48), look.eyes)
	_glow_box(Vector3(-0.06, 0.84, -0.44), look.eyes)
	_glow_box(Vector3(0.06, 0.84, -0.44), look.eyes)
	for x: float in [-1.0, 1.0]:
		for i in 4:
			var hip := Node3D.new()
			hip.position = Vector3(x * 0.25, 0.7, -0.4 + 0.22 * i)
			hip.rotation = Vector3(0, x * (0.75 - 0.5 * i), x * 0.9)   # fore legs reach forward, hind legs back
			_body.add_child(hip)
			_orb(hip, 0.05, Vector3.ZERO, shell)
			_taper(hip, 0.06, 0.045, 0.6, Vector3(x * 0.3, 0, 0), hair, 5).rotation.z = PI * 0.5
			_orb(hip, 0.04, Vector3(x * 0.6, 0, 0), shell)
			_taper(hip, 0.015, 0.045, 1.25, Vector3(x * 0.221, -0.497, 0), hair, 5).rotation.z = -x * 0.65   # splayed out, down to the floor
			_legs.append(hip)
	_tail = Node3D.new()        # the fangs
	_tail.position = Vector3(0, 0.55, -0.5)
	_body.add_child(_tail)
	for x: float in [-0.08, 0.08]:
		_taper(_tail, 0.035, 0.005, 0.2, Vector3(x, -0.09, -0.02), hair, 4).rotation.x = PI - 0.3


func _build_ooze(look: Dictionary) -> void:
	var slime := _mat(look.body, 0.2, 0.15)
	slime.emission_enabled = true  # a faint sheen of the Bloom, so it reads in torchlight
	slime.emission = look.trim
	slime.emission_energy_multiplier = 0.12
	var core := _mat(look.trim)
	core.emission_enabled = true
	core.emission = look.trim
	core.emission_energy_multiplier = 0.8
	_ball(Vector3(1.3, 0.9, 1.3), Vector3(0, 0.4, 0), slime)
	_ball(Vector3(0.8, 0.9, 0.8), Vector3(0.12, 0.75, 0.05), slime)
	_ball(Vector3(0.55, 0.5, 0.55), Vector3(-0.35, 0.45, 0.3), slime)
	_ball(Vector3(0.3, 0.3, 0.3), Vector3(0.05, 0.9, -0.36), core)
	_tail = Node3D.new()        # the arm it strikes with
	_tail.position = Vector3(0, 0.7, -0.2)
	_body.add_child(_tail)
	_mesh(_tail, _sphere(), Vector3(0, 0, -0.35), slime).scale = Vector3(0.3, 0.3, 0.9)


func pose(f: Fighter, delta: float) -> void:
	_update_overlay(f, delta)
	if f.lurking:
		scale = Vector3(1.5, 0.04, 1.5) * float(f.data.look.scale)
		return
	scale = scale.lerp(Vector3.ONE * float(f.data.look.scale) * _bulk(f), 1.0 - exp(-4.0 * delta))
	var k := 1.0 - exp(-14.0 * delta)
	if not f.is_up() or f.has_effect("sleep"):
		if _form == "ooze":
			_body.scale = _body.scale.lerp(Vector3(1.3, 0.12, 1.3), k)
		else:
			_body.rotation.z = lerp_angle(_body.rotation.z, PI * 0.5, k)
			_body.position.y = lerpf(_body.position.y, 0.15, k)
		return
	# It rears back towards the side the blow comes from, then springs.
	var lunge := Vector3.ZERO
	var tilt := Vector3.ZERO
	if f.state == Fighter.State.WINDUP:
		var side := Dir.to_screen(f.attack.dir)
		var striking := f.time_to_impact() <= 0.12
		lunge = Vector3(0, 0, -0.5) if striking else Vector3(side.x * 0.22, maxf(-side.y, 0.0) * 0.3, 0.22)
		tilt = Vector3(-0.3 if striking else 0.35, 0, -side.x * 0.4)
	elif f.state == Fighter.State.STAGGER:
		tilt = Vector3(0.3, 0, 0.5)
	_body.position = _body.position.lerp(lunge, k)
	_body.rotation.x = lerp_angle(_body.rotation.x, tilt.x, k)
	_body.rotation.z = lerp_angle(_body.rotation.z, tilt.z, k)
	var speed := Vector2(f.velocity.x, f.velocity.z).length()
	_walk += speed * delta * 7.0
	if _form != "ooze" and speed > 0.6 and floori(_walk / TAU) != _footfall:
		Sfx.step(f)  # a paw every stride, not every foot: four would patter
	_footfall = floori(_walk / TAU)
	if _form == "ooze":
		var breath := sin(Time.get_ticks_msec() * 0.003 + _walk) * 0.06
		_body.scale = Vector3(1.0 - breath, 1.0 + breath, 1.0 - breath)
		var reach := 1.6 if f.state == Fighter.State.WINDUP and f.time_to_impact() <= 0.15 else 0.4
		_tail.scale.z = lerpf(_tail.scale.z, reach, k)
		return
	if _jaw:  # it gapes as it lunges
		_jaw.rotation.x = lerp_angle(_jaw.rotation.x, -0.6 if f.state == Fighter.State.WINDUP else -0.05, k)
	var stride := clampf(speed * 0.3, 0.0, 0.8)
	for i in _legs.size():
		var phase := _walk + PI * float(i % 4 == 1 or i % 4 == 2)
		var hind: bool = _legs[i].get_meta("hind", false)
		_legs[i].rotation.x = sin(phase) * stride + (0.35 if hind else 0.0)
		if i < _knees.size():   # the foot lifts as the leg swings forward, and the hock stays bent
			var lift := maxf(0.0, cos(phase)) * stride * 1.4
			_knees[i].rotation.x = (-0.7 - lift * 0.5) if hind else -lift
	_tail.rotation.y = sin(_walk * 0.5 + Time.get_ticks_msec() * 0.002) * 0.4


## A horse's coat and mane, from its look: the model's Coat and Mane materials take them.
func _recolour(look: Dictionary) -> void:
	for mesh: MeshInstance3D in _meshes:
		for s in mesh.get_surface_override_material_count():
			var mat := mesh.mesh.surface_get_material(s)
			if mat == null:
				continue
			var key := String(mat.resource_name)
			if key.begins_with("Coat") or key.begins_with("Mane"):
				var own := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var base: Color = look.body if key.begins_with("Coat") else look.skin
				own.albedo_color = base.darkened(0.15) if key.ends_with("Dark") else base
				mesh.set_surface_override_material(s, own)


## A body built in Blender (tools/models): its joints are named HipLF, HipLB, HipRF, HipRB (each with
## a Knee.. below it), Tail, and optionally Jaw. Legs go in the same order as the code-built ones.
func _build_model(id: String) -> void:
	var made: Node3D = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	_body.add_child(made)
	for leg: String in ["LF", "LB", "RF", "RB"]:
		var hip: Node3D = made.find_child("Hip" + leg, true, false)
		hip.set_meta("hind", leg.ends_with("B"))
		_legs.append(hip)
		_knees.append(hip.find_child("Knee" + leg, true, false))
	_tail = made.find_child("Tail", true, false)
	_jaw = made.find_child("Jaw", true, false)
	for mesh: MeshInstance3D in made.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)


## A leg from the hip down: thigh, knee and shin, and a paw on the floor. Hind legs stand with the thigh
## forward and the hock back, the way a dog's do.
func _leg(hip_at: Vector3, length: float, radius: float, material: Material, paw: Material, hind: bool) -> void:
	var hip := Node3D.new()
	hip.position = hip_at
	_body.add_child(hip)
	var upper := length * (0.55 if hind else 0.5) / (0.94 if hind else 1.0)
	var lower := length * (0.45 if hind else 0.5) / (0.94 if hind else 1.0)
	_taper(hip, radius * 0.9, radius * 1.5, upper, Vector3(0, -upper * 0.5, 0), material, 6)
	var knee := Node3D.new()
	knee.position = Vector3(0, -upper, 0)
	hip.add_child(knee)
	_orb(knee, radius * 0.95, Vector3.ZERO, material)
	_taper(knee, radius * 0.7, radius * 0.95, lower, Vector3(0, -lower * 0.5, 0), material, 6)
	_box(knee, Vector3(radius * 2.4, radius * 0.9, radius * 3.2), Vector3(0, -lower + radius * 0.45, -radius * 0.7), paw)
	hip.set_meta("hind", hind)
	_legs.append(hip)
	_knees.append(knee)


## A muzzle, pointing forward from where it meets the head.
func _snout(at: Vector3, thick: float, tip: float, length: float, material: Material) -> MeshInstance3D:
	var snout := _taper(_body, thick, tip, length, at + Vector3(0, 0, -length * 0.5), material, 6)
	snout.rotation.x = -PI * 0.5
	return snout


## An ooze shrinks as it's cut in half.
func _bulk(f: Fighter) -> float:
	return lerpf(0.55, 1.0, clampf(f.max_hp / float(f.data.hp), 0.0, 1.0)) if _form == "ooze" else 1.0


func _sphere() -> SphereMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 10   # chunky facets, like the people
	ball.rings = 6
	return ball


func _ball(size: Vector3, at: Vector3, material: Material) -> void:
	_mesh(_body, _sphere(), at, material).scale = size


func _glow_box(at: Vector3, color: Color) -> void:
	var glow := _mat(color)
	glow.emission_enabled = true
	glow.emission = color
	glow.emission_energy_multiplier = 2.0
	_box(_body, Vector3(0.035, 0.03, 0.03), at, glow)
