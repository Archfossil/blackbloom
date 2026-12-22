class_name CreatureRig
extends Rig
## Placeholder bodies for things that aren't people. look.form picks one: "rat", "ooze", "hound", "wolf" or "spider".
## Same calls as Rig, so a Fighter doesn't know the difference.

var _form := "rat"
var _tail: Node3D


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
	else:
		_build_rat(look)


## Built at twice life size, like the people, and scaled down by look.scale.
func _build_rat(look: Dictionary) -> void:
	var fur := _mat(look.body)
	var bare := _mat(look.skin)
	_ball(Vector3(0.42, 0.4, 0.8), Vector3(0, 0.42, 0.1), fur)
	_ball(Vector3(0.28, 0.27, 0.42), Vector3(0, 0.5, -0.45), fur)
	_ball(Vector3(0.12, 0.11, 0.2), Vector3(0, 0.45, -0.68), bare)
	for x: float in [-0.12, 0.12]:
		_ball(Vector3(0.13, 0.15, 0.04), Vector3(x, 0.66, -0.36), bare)
		_glow_box(Vector3(x * 0.75, 0.55, -0.62), look.eyes)
		for z: float in [-0.22, 0.36]:
			var hip := Node3D.new()
			hip.position = Vector3(x * 1.3, 0.3, z)
			_body.add_child(hip)
			_box(hip, Vector3(0.08, 0.3, 0.1), Vector3(0, -0.15, 0), bare)
			_legs.append(hip)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.4, 0.48)
	_body.add_child(_tail)
	_box(_tail, Vector3(0.05, 0.05, 0.7), Vector3(0, 0, 0.35), bare)
	if look.get("crown", false):
		_box(_body, Vector3(0.2, 0.1, 0.2), Vector3(0, 0.72, -0.42), _mat(Color("c9a03a"), 0.8, 0.4))


## A hound the size of a cart, of black roots and smoke. Moves like the rat: legs and a tail.
func _build_hound(look: Dictionary) -> void:
	var hide := _mat(look.body, 0.0, 0.95)
	var root := _mat(look.trim)
	var smoke := _mat(Color(look.skin, 0.55))
	smoke.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ball(Vector3(0.95, 0.95, 1.9), Vector3(0, 1.25, 0.1), hide)
	_ball(Vector3(1.05, 1.05, 0.9), Vector3(0, 1.45, -0.55), hide)        # the shoulders
	_ball(Vector3(0.6, 0.6, 0.75), Vector3(0, 1.75, -1.15), hide)         # the head, low and forward
	_ball(Vector3(0.38, 0.3, 0.55), Vector3(0, 1.58, -1.55), hide)        # the muzzle
	for x: float in [-0.17, 0.17]:
		_glow_box(Vector3(x, 1.85, -1.45), look.eyes)
		_box(_body, Vector3(0.12, 0.3, 0.1), Vector3(x * 1.3, 2.1, -1.05), hide)   # ears
		for z: float in [-0.55, 0.65]:
			var hip := Node3D.new()
			hip.position = Vector3(x * 2.4, 1.0, z)
			_body.add_child(hip)
			_box(hip, Vector3(0.22, 1.0, 0.26), Vector3(0, -0.5, 0), hide)
			_box(hip, Vector3(0.28, 0.12, 0.38), Vector3(0, -0.96, -0.08), root)
			_legs.append(hip)
	for i in 7:  # roots twisting through the hide
		var strand := _box(_body, Vector3(0.07, 0.07, 1.4), Vector3(0.36 * sin(i * 1.7), 1.1 + 0.12 * (i % 4), 0.1 - 0.12 * i), root)
		strand.rotation = Vector3(0.4 * cos(i * 2.3), 0.6 * sin(i * 1.3), 0.0)
	for i in 5:  # smoke coming off its back
		_ball(Vector3(0.5, 0.4, 0.5) * (1.0 - 0.1 * i), Vector3(0.2 * sin(i * 2.0), 1.85 + 0.12 * i, 0.5 - 0.3 * i), smoke)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 1.4, 0.95)
	_body.add_child(_tail)
	_box(_tail, Vector3(0.12, 0.12, 0.9), Vector3(0, 0.15, 0.45), root).rotation.x = -0.4


## Lean and long-legged, head low, tail out behind.
func _build_wolf(look: Dictionary) -> void:
	var fur := _mat(look.body, 0.0, 0.95)
	var dark := _mat(look.skin, 0.0, 0.95)
	_ball(Vector3(0.48, 0.5, 1.05), Vector3(0, 0.78, 0.1), fur)
	_ball(Vector3(0.52, 0.56, 0.5), Vector3(0, 0.86, -0.32), fur)        # the ruff
	_ball(Vector3(0.32, 0.32, 0.4), Vector3(0, 0.98, -0.62), fur)        # the head
	_ball(Vector3(0.16, 0.14, 0.3), Vector3(0, 0.9, -0.86), dark)        # the muzzle
	for x: float in [-0.09, 0.09]:
		_glow_box(Vector3(x, 1.03, -0.78), look.eyes)
		_box(_body, Vector3(0.07, 0.16, 0.05), Vector3(x * 1.2, 1.2, -0.56), dark)   # ears
		for z: float in [-0.3, 0.42]:
			var hip := Node3D.new()
			hip.position = Vector3(x * 1.6, 0.62, z)
			_body.add_child(hip)
			_box(hip, Vector3(0.1, 0.62, 0.12), Vector3(0, -0.31, 0), fur)
			_box(hip, Vector3(0.12, 0.06, 0.16), Vector3(0, -0.6, -0.03), dark)
			_legs.append(hip)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.85, 0.6)
	_body.add_child(_tail)
	_box(_tail, Vector3(0.12, 0.12, 0.55), Vector3(0, -0.1, 0.25), dark).rotation.x = 0.5


## A body the size of a pony's, slung low between eight bent legs.
func _build_spider(look: Dictionary) -> void:
	var shell := _mat(look.body, 0.2, 0.6)
	var hair := _mat(look.skin)
	_ball(Vector3(0.9, 0.7, 1.1), Vector3(0, 0.75, 0.55), shell)          # the abdomen
	_ball(Vector3(0.6, 0.45, 0.6), Vector3(0, 0.65, -0.2), shell)         # the head and thorax
	for i in 4:
		_glow_box(Vector3(-0.12 + 0.08 * i, 0.78, -0.48), look.eyes)
	for x: float in [-1.0, 1.0]:
		for i in 4:
			var hip := Node3D.new()
			hip.position = Vector3(x * 0.25, 0.7, -0.4 + 0.22 * i)
			hip.rotation.z = x * 0.9
			_body.add_child(hip)
			_box(hip, Vector3(0.07, 0.07, 0.07), Vector3.ZERO, hair)
			_box(hip, Vector3(0.6, 0.06, 0.06), Vector3(x * 0.3, 0, 0), hair)
			_box(hip, Vector3(0.06, 0.75, 0.06), Vector3(x * 0.6, -0.35, 0), hair).rotation.z = -x * 0.9
			_legs.append(hip)
	_tail = Node3D.new()        # the fangs
	_tail.position = Vector3(0, 0.55, -0.5)
	_body.add_child(_tail)
	for x: float in [-0.08, 0.08]:
		_box(_tail, Vector3(0.05, 0.18, 0.05), Vector3(x, -0.08, -0.02), hair)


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
	if _form == "ooze":
		var breath := sin(Time.get_ticks_msec() * 0.003 + _walk) * 0.06
		_body.scale = Vector3(1.0 - breath, 1.0 + breath, 1.0 - breath)
		var reach := 1.6 if f.state == Fighter.State.WINDUP and f.time_to_impact() <= 0.15 else 0.4
		_tail.scale.z = lerpf(_tail.scale.z, reach, k)
		return
	for i in _legs.size():
		_legs[i].rotation.x = sin(_walk + PI * float(i == 1 or i == 2)) * clampf(speed * 0.3, 0.0, 0.8)
	_tail.rotation.y = sin(_walk * 0.5 + Time.get_ticks_msec() * 0.002) * 0.4


## An ooze shrinks as it's cut in half.
func _bulk(f: Fighter) -> float:
	return lerpf(0.55, 1.0, clampf(f.max_hp / float(f.data.hp), 0.0, 1.0)) if _form == "ooze" else 1.0


func _sphere() -> SphereMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	return ball


func _ball(size: Vector3, at: Vector3, material: Material) -> void:
	_mesh(_body, _sphere(), at, material).scale = size


func _glow_box(at: Vector3, color: Color) -> void:
	var glow := _mat(color)
	glow.emission_enabled = true
	glow.emission = color
	glow.emission_energy_multiplier = 2.0
	_box(_body, Vector3(0.035, 0.03, 0.03), at, glow)
