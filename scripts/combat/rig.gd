class_name Rig
extends Node3D
## Placeholder body built from primitives and posed in code, so every direction reads clearly
## before any real art exists. A real model only needs the same calls: setup(), pose(), flash().

## Weapon-hand poses: [hand position, blade direction]. Character faces -Z, right hand is +X.
const REST := [Vector3(0.36, 0.85, -0.12), Vector3(0.1, -0.55, -0.8)]
const GUARD := {
	Dir.TOP: [Vector3(0.18, 1.72, -0.28), Vector3(-0.15, 0.85, 0.35)],
	Dir.RIGHT: [Vector3(0.58, 1.25, -0.3), Vector3(0.8, 0.55, -0.15)],
	Dir.LEFT: [Vector3(-0.4, 1.25, -0.42), Vector3(-0.8, 0.55, -0.15)],
	Dir.LOW: [Vector3(0.36, 0.82, -0.2), Vector3(0.0, -0.12, -1.0)],
}
const WIND := {
	Dir.TOP: [Vector3(0.22, 1.98, 0.08), Vector3(0.0, 0.45, 0.9)],
	Dir.RIGHT: [Vector3(0.74, 1.38, 0.15), Vector3(0.75, 0.3, 0.65)],
	Dir.LEFT: [Vector3(-0.58, 1.38, -0.05), Vector3(-0.8, 0.3, 0.6)],
	Dir.LOW: [Vector3(0.42, 0.9, 0.35), Vector3(0.0, 0.0, -1.0)],
}
const MID := {
	Dir.TOP: [Vector3(0.12, 1.55, -0.7), Vector3(0.0, 0.35, -0.95)],
	Dir.RIGHT: [Vector3(0.3, 1.2, -0.75), Vector3(0.2, 0.05, -1.0)],
	Dir.LEFT: [Vector3(-0.05, 1.2, -0.78), Vector3(-0.2, 0.05, -1.0)],
	Dir.LOW: [Vector3(0.2, 1.0, -0.6), Vector3(0.0, 0.05, -1.0)],
}
const END := {
	Dir.TOP: [Vector3(0.05, 0.85, -0.7), Vector3(0.0, -0.6, -0.8)],
	Dir.RIGHT: [Vector3(-0.42, 1.05, -0.5), Vector3(-0.95, -0.1, -0.25)],
	Dir.LEFT: [Vector3(0.62, 1.05, -0.45), Vector3(0.95, -0.1, -0.25)],
	Dir.LOW: [Vector3(0.1, 1.1, -0.98), Vector3(0.0, 0.08, -1.0)],
}
const SHOULDER_R := Vector3(0.27, 1.42, 0.0)
const SHOULDER_L := Vector3(-0.27, 1.42, 0.0)

var _body := Node3D.new()
var _legs: Array[Node3D] = []
var _arm_r: MeshInstance3D
var _arm_l: MeshInstance3D
var _hand := Node3D.new()
var _off_hand := Node3D.new()
var _meshes: Array[MeshInstance3D] = []
var _hand_pos: Vector3 = REST[0]
var _blade: Vector3 = REST[1].normalized()
var _walk := 0.0
var _shield := false
var _paired := false
var _bow := false
var _arrow: MeshInstance3D
var _crystal: StandardMaterial3D
var _off_gear: Array[MeshInstance3D] = []   ## shield or second blade, put away while a torch is out
var _torch: MeshInstance3D
var _belt: MeshInstance3D
var _flash := 0.0
## A blow's jolt: x leans back (+) or forward, y leans to the side. It springs back by itself.
var _recoil := Vector2.ZERO
var _last_recoil := Vector2.ZERO
var _flash_mat := _overlay(Color(1, 0.85, 0.7, 0.75))
var _mark_mat := _overlay(Color(0.9, 0.25, 0.18, 0.28), true)
var _quarry_mat := _overlay(Color(0.45, 0.85, 0.35, 0.3), true)
var _challenge_mat := _overlay(Color(1.0, 0.85, 0.4, 0.22))
var _ghost_mat := _overlay(Color(0.4, 0.5, 0.6, 0.55))
var _risk_mats: Array[Material] = [null, _overlay(Color(0.95, 0.65, 0.2, 0.4)), _overlay(Color(0.95, 0.2, 0.12, 0.7))]
var _faded := 0.0

## FriendlyFire.Risk: whether the hero this player drives could hit this one.
var risk := 0


func setup(look: Dictionary, weapon_id: String) -> void:
	var bulk: float = look.bulk
	scale = Vector3.ONE * float(look.scale)
	add_child(_body)
	var cloth := _mat(look.body)
	var trim := _mat(look.trim)
	var skin := _mat(look.skin)
	_box(_body, Vector3(0.44 * bulk, 0.58, 0.27 * bulk), Vector3(0, 1.2, 0), cloth)
	_box(_body, Vector3(0.46 * bulk, 0.12, 0.3 * bulk), Vector3(0, 0.95, 0), trim)
	_box(_body, Vector3(0.66 * bulk, 0.14, 0.3 * bulk), Vector3(0, 1.46, 0), trim)
	var head := SphereMesh.new()
	head.radius = 0.145
	head.height = 0.31
	_mesh(_body, head, Vector3(0, 1.67, 0), skin)
	if look.helm:
		_box(_body, Vector3(0.31, 0.17, 0.33), Vector3(0, 1.79, 0.01), trim)
	if look.get("hood", false):
		_box(_body, Vector3(0.36, 0.3, 0.3), Vector3(0, 1.72, 0.05), cloth)
		_box(_body, Vector3(0.36, 0.08, 0.38), Vector3(0, 1.86, 0.0), cloth)
	if look.get("robe", false):
		var skirt := CylinderMesh.new()
		skirt.top_radius = 0.22
		skirt.bottom_radius = 0.36
		skirt.height = 0.78
		_mesh(_body, skirt, Vector3(0, 0.56, 0), cloth)
	if look.get("quiver", false):
		var quiver := _box(_body, Vector3(0.13, 0.5, 0.11), Vector3(0.08, 1.3, 0.2), trim)
		quiver.rotation.z = -0.35
		for x: float in [-0.03, 0.0, 0.03]:
			_box(quiver, Vector3(0.012, 0.16, 0.012), Vector3(x, 0.32, 0), _mat(Color("d9cfc0")))
	if look.eyes != Color(0, 0, 0):
		var glow := _mat(look.eyes)
		glow.emission_enabled = true
		glow.emission = look.eyes
		glow.emission_energy_multiplier = 2.0
		for x: float in [-0.055, 0.055]:
			_box(_body, Vector3(0.035, 0.022, 0.02), Vector3(x, 1.68, -0.145), glow)
	for x: float in [-0.12, 0.12]:
		var hip := Node3D.new()
		hip.position = Vector3(x * bulk, 0.9, 0)
		_body.add_child(hip)
		_box(hip, Vector3(0.16 * bulk, 0.86, 0.18 * bulk), Vector3(0, -0.43, 0), cloth)
		_box(hip, Vector3(0.17 * bulk, 0.1, 0.28), Vector3(0, -0.85, -0.04), trim)
		_legs.append(hip)
	_arm_r = _limb(skin)
	_arm_l = _limb(skin)
	_body.add_child(_hand)
	_body.add_child(_off_hand)
	_build_weapon(weapon_id)
	_build_lights()


func flash() -> void:
	_flash = 0.12


## Struck: thrown away from the blow. away: the way the blow pushes, in this body's own frame.
func recoil(away: Vector3, amount: float) -> void:
	var push := Vector2(away.z, -away.x)
	if push.length() > 0.01:
		_recoil = (_recoil + push.normalized() * amount).limit_length(0.6)


## 0 is solid, 1 gone. For a companion between the camera and the fight.
func see_through(amount: float) -> void:
	if amount == _faded:
		return
	_faded = amount
	for mesh in _meshes:
		mesh.transparency = amount


func faded() -> float:
	return _faded


func pose(f: Fighter, delta: float) -> void:
	var goal: Array = REST
	var sharp := 14.0
	var lean := 0.0
	var spinning := f.state == Fighter.State.WINDUP and f.attack.arc >= 360.0
	match f.state:
		Fighter.State.WINDUP:
			# The blade swings through in the last moments so contact lands on the impact frame.
			var striking := f.time_to_impact() <= 0.11
			goal = MID[f.attack.dir] if striking else WIND[f.attack.dir]
			sharp = 30.0 if striking else 11.0
			lean = -0.18 if striking else 0.12
		Fighter.State.RECOVER:
			goal = END[f.attack.dir]
			sharp = 26.0
			lean = -0.15
		Fighter.State.PARRY:
			goal = MID[f.guard]
			sharp = 35.0
		Fighter.State.STAGGER:
			goal = [Vector3(0.55, 1.0, 0.1), Vector3(0.7, -0.4, 0.5)]
			lean = 0.4
		Fighter.State.CAST:
			goal = [Vector3(0.3, 1.75, -0.35), Vector3(0.1, 1.0, -0.1)]
		Fighter.State.DODGE:
			goal = GUARD[f.guard]
			lean = -0.3
		_:
			if f.has_effect("brace") or f.has_effect("shield_up"):
				goal = [Vector3(0.1, 1.3, -0.5), Vector3(-0.7, 0.7, 0.0)]
			elif f.in_stance():
				goal = GUARD[f.guard]
	if f.ranged_mode and f.is_up() and f.state != Fighter.State.STAGGER and f.state != Fighter.State.CAST:
		goal = _ranged_pose(f)
		lean = 0.0
	_update_ranged_props(f)
	_update_lights(f)
	var k := 1.0 - exp(-sharp * delta)
	_hand_pos = _hand_pos.lerp(goal[0], k)
	_blade = (_blade.lerp((goal[1] as Vector3).normalized(), k) + Vector3(0.0, 0.0, -0.001)).normalized()
	_place(_hand, _hand_pos, _blade)
	_pose_off_hand(f, k)
	_pose_limb(_arm_r, SHOULDER_R, _hand_pos)
	_pose_limb(_arm_l, SHOULDER_L, _off_hand.position)
	if spinning:
		_body.rotation.y -= delta * (TAU / f.attack.windup)
	else:
		_body.rotation.y = lerp_angle(_body.rotation.y, 0.0, k)
	_pose_body(f, delta, lean)
	_update_overlay(f, delta)


## Where the shot will go leans the aim that way: up for high, down for low, and so on.
func _ranged_pose(f: Fighter) -> Array:
	var ready_up := f.in_stance() or f.state == Fighter.State.WINDUP or f.state == Fighter.State.RECOVER
	if not ready_up:
		return [Vector3(0.36, 1.0, -0.25), Vector3(-0.2, 0.75, -0.6)]
	var dir := f.attack.dir if f.state == Fighter.State.WINDUP else f.guard
	var v := Dir.to_screen(dir)
	var shift := Vector3(v.x * 0.14, -v.y * 0.14, 0)
	if _bow:
		# Upright, held out; the tilt shows the side.
		return [Vector3(0.12, 1.38, -0.62) + shift, Vector3(v.x * 0.45, 1.0, 0.0)]
	if f.state == Fighter.State.WINDUP and f.time_to_impact() > 0.1:
		return [Vector3(0.3, 1.45, -0.2) + shift, Vector3(v.x * 0.4, 0.9, -0.35)]
	return [Vector3(0.26, 1.2, -0.5) + shift, Vector3(v.x * 0.15, 0.25 - v.y * 0.15, -1.0)]


func _update_ranged_props(f: Fighter) -> void:
	if _arrow:
		_arrow.visible = f.ranged_mode and f.state == Fighter.State.WINDUP and f.attack.ranged
	if _crystal:
		var color := Color("6f86a8")
		if f.ranged_mode:
			color = f.weapon.ranged.dirs[f.attack.dir if f.state == Fighter.State.WINDUP and f.attack.ranged else f.guard].color
		_crystal.albedo_color = color
		_crystal.emission = color
		_crystal.emission_energy_multiplier = 0.4
		if f.ranged_mode:
			_crystal.emission_energy_multiplier = 5.0 if f.state == Fighter.State.WINDUP else 2.0


func _pose_off_hand(f: Fighter, k: float) -> void:
	var pos := _hand_pos - _blade * 0.32  # two-handed grip
	var dir := Vector3(0, 0, -1)
	if f.holds_torch:
		pos = Vector3(-0.46, 1.3, -0.34)
		dir = Vector3(-0.2, 0.9, -0.35)
	elif _shield:
		pos = Vector3(-0.34, 1.1, -0.38)
		if f.has_effect("brace") or f.has_effect("shield_up") or (f.in_stance() and f.state == Fighter.State.FREE):
			pos = Vector3(-0.22, 1.2, -0.5)
		if f.state == Fighter.State.WINDUP and f.attack.unblockable:
			pos = Vector3(0.0, 1.25, -0.8) if f.time_to_impact() < 0.12 else Vector3(-0.3, 1.2, 0.0)
	elif not _paired and not f.in_stance() and not f.ranged_mode and f.state == Fighter.State.FREE:
		pos = Vector3(-0.36, 0.88, -0.1)  # arm at ease
	elif _bow and f.ranged_mode:
		# Drawing hand: on the string, pulled back as the shot winds up.
		var pull := 0.12
		if f.state == Fighter.State.WINDUP and f.attack.ranged:
			pull = lerpf(0.12, 0.55, clampf(f.state_time / f.attack.windup * 1.4, 0.0, 1.0))
		pos = _hand_pos + Vector3(-0.04, 0.0, pull)
	elif _paired:
		pos = Vector3(-_hand_pos.x * 0.8 - 0.1, clampf(_hand_pos.y - 0.15, 0.8, 1.5), _hand_pos.z * 0.7)
		dir = Vector3(-_blade.x, _blade.y, _blade.z)
	_place(_off_hand, _off_hand.position.lerp(pos, k), dir)


func _pose_body(f: Fighter, delta: float, lean: float) -> void:
	if not f.is_up() or f.has_effect("sleep"):
		var down := 1.0 - exp(-7.0 * delta)
		_recoil = Vector2.ZERO
		_last_recoil = Vector2.ZERO
		# Downed heroes are face down and crawling. The dead and the sleeping lie on their backs.
		var crawling := f.state == Fighter.State.DOWNED
		rotation.x = lerp_angle(rotation.x, PI * (-0.47 if crawling else 0.47), down)
		position.y = lerpf(position.y, 0.16, down)
		if crawling:
			_walk += Vector2(f.velocity.x, f.velocity.z).length() * delta * 5.0
			_legs[0].rotation.x = sin(_walk) * 0.35
			_legs[1].rotation.x = -sin(_walk) * 0.35
		return
	var k := 1.0 - exp(-12.0 * delta)
	_recoil = _recoil.lerp(Vector2.ZERO, 1.0 - exp(-9.0 * delta))
	# The pose eases toward its lean; the jolt rides on top of it.
	rotation.x = lerp_angle(rotation.x - _last_recoil.x, lean, k) + _recoil.x
	rotation.z = lerp_angle(rotation.z - _last_recoil.y, 0.0, k) + _recoil.y
	_last_recoil = _recoil
	position.y = lerpf(position.y, 0.0, k)
	var speed := Vector2(f.velocity.x, f.velocity.z).length()
	_walk += speed * delta * 3.4
	var stride := sin(_walk) * clampf(speed * 0.2, 0.0, 0.75)
	var low := f.crouched or f.has_effect("kneeling")
	var crouch := 0.85 if low else 0.0
	_legs[0].rotation.x = stride + crouch
	_legs[1].rotation.x = -stride - crouch
	var drop := -0.36 if low else -absf(sin(_walk)) * 0.03 * minf(speed, 3.0)
	_body.position.y = lerpf(_body.position.y, drop, k)


func _update_overlay(f: Fighter, delta: float) -> void:
	_flash -= delta
	var overlay: Material = null
	if _flash > 0.0:
		overlay = _flash_mat
	elif risk > 0:
		overlay = _risk_mats[risk]
	elif f.has_effect("quarry") and f.is_up():
		overlay = _quarry_mat
	elif f.has_effect("challenged") and f.is_up():
		overlay = _challenge_mat
	elif f.has_effect("marked") and f.is_up():
		overlay = _mark_mat
	elif f.has_effect("vanish"):
		overlay = _ghost_mat
	if _meshes[0].material_overlay != overlay:
		for mesh in _meshes:
			mesh.material_overlay = overlay


func _build_weapon(id: String) -> void:
	var steel := _mat(Color("9aa0a6"), 0.8, 0.35)
	var rust := _mat(Color("7a5b45"), 0.6, 0.6)
	var wood := _mat(Color("4a3524"))
	match id:
		"sword_shield", "soldier_sword":
			_shield = true
			_box(_hand, Vector3(0.05, 0.02, 0.85), Vector3(0, 0, -0.55), steel)
			_box(_hand, Vector3(0.24, 0.04, 0.05), Vector3(0, 0, -0.11), wood)
			_build_shield(wood, steel)
		"mace_shield":
			_shield = true
			_box(_hand, Vector3(0.04, 0.04, 0.6), Vector3(0, 0, -0.28), wood)
			_box(_hand, Vector3(0.15, 0.15, 0.17), Vector3(0, 0, -0.62), steel)
			_box(_hand, Vector3(0.22, 0.05, 0.1), Vector3(0, 0, -0.62), steel)
			_box(_hand, Vector3(0.05, 0.22, 0.1), Vector3(0, 0, -0.62), steel)
			_build_shield(wood, steel)
		"grave_blade":
			_paired = true
			_box(_hand, Vector3(0.05, 0.02, 0.75), Vector3(0, 0, -0.5), rust)
			_box(_hand, Vector3(0.18, 0.04, 0.05), Vector3(0, 0, -0.11), rust)
		"barrow_sword":
			_box(_hand, Vector3(0.07, 0.025, 1.15), Vector3(0, 0, -0.72), steel)
			_box(_hand, Vector3(0.3, 0.05, 0.06), Vector3(0, 0, -0.13), _mat(Color("8a6a33"), 0.8, 0.4))
		"dead_hands", "ghoul_claws":
			_paired = true
			for hand: Node3D in [_hand, _off_hand]:
				for x: float in [-0.04, 0.0, 0.04]:
					_box(hand, Vector3(0.015, 0.015, 0.16 if id == "ghoul_claws" else 0.07), Vector3(x, 0, -0.08), _mat(Color("2b2622")))
		"twin_daggers":
			_paired = true
			for hand: Node3D in [_hand, _off_hand]:
				var blade := _box(hand, Vector3(0.035, 0.02, 0.42), Vector3(0, 0, -0.3), steel)
				var cross := _box(hand, Vector3(0.12, 0.03, 0.03), Vector3(0, 0, -0.08), wood)
				if hand == _off_hand:
					_off_gear.append_array([blade, cross])
		"battle_staff":
			_box(_hand, Vector3(0.045, 0.045, 1.75), Vector3(0, 0, -0.3), wood)
			for x: float in [-0.07, 0.07]:
				_box(_hand, Vector3(0.025, 0.03, 0.2), Vector3(x, 0, -1.22), steel)
			_crystal = _mat(Color("6f86a8"))
			_crystal.emission_enabled = true
			var gem := SphereMesh.new()
			gem.radius = 0.06
			gem.height = 0.2
			_mesh(_hand, gem, Vector3(0, 0, -1.25), _crystal).rotation.x = PI / 2.0
		"war_bow":
			_bow = true
			# The stave runs along the hand's Z; its belly faces +Y, toward the archer when raised.
			for side: float in [-1.0, 1.0]:
				_box(_hand, Vector3(0.04, 0.05, 0.36), Vector3(0, 0.02, side * 0.24), wood).rotation.x = -side * 0.12
				_box(_hand, Vector3(0.032, 0.035, 0.36), Vector3(0, 0.1, side * 0.56), wood).rotation.x = -side * 0.38
			_box(_hand, Vector3(0.05, 0.07, 0.16), Vector3.ZERO, _mat(Color("2c2018")))
			_box(_hand, Vector3(0.008, 0.008, 1.44), Vector3(0, 0.17, 0), _mat(Color("d9cfc0")))
			_arrow = _box(_hand, Vector3(0.015, 0.72, 0.015), Vector3(0, 0.12, 0), _mat(Color("d9cfc0")))
			_arrow.visible = false
		"light_crossbow":
			# The stock runs along the hand's Z, the prod across X at its tip.
			_box(_hand, Vector3(0.06, 0.07, 0.62), Vector3(0, 0, -0.22), wood)
			_box(_hand, Vector3(0.62, 0.04, 0.05), Vector3(0, 0, -0.5), wood)
			_box(_hand, Vector3(0.6, 0.008, 0.008), Vector3(0, 0.02, -0.38), _mat(Color("d9cfc0")))
			_box(_hand, Vector3(0.015, 0.015, 0.3), Vector3(0, 0.05, -0.45), steel)
		"rusty_cleaver":
			_paired = true
			_box(_hand, Vector3(0.03, 0.16, 0.5), Vector3(0, 0.03, -0.38), rust)
		"gutting_spear":
			_box(_hand, Vector3(0.035, 0.035, 1.9), Vector3(0, 0, -0.45), wood)
			_box(_hand, Vector3(0.07, 0.02, 0.28), Vector3(0, 0, -1.5), rust)
		"orc_axe":
			_box(_hand, Vector3(0.045, 0.045, 1.15), Vector3(0, 0, -0.35), wood)
			_box(_hand, Vector3(0.03, 0.36, 0.24), Vector3(0, -0.1, -0.85), steel)
		"war_maul":
			_box(_hand, Vector3(0.05, 0.05, 1.35), Vector3(0, 0, -0.4), wood)
			_box(_hand, Vector3(0.2, 0.36, 0.2), Vector3(0, 0, -1.1), rust)


func _build_shield(wood: Material, steel: Material) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 0.34
	disc.bottom_radius = 0.34
	disc.height = 0.05
	_off_gear.append(_mesh(_off_hand, disc, Vector3(0, 0, -0.08), wood))
	_off_gear[0].rotation.x = PI / 2.0
	var boss := SphereMesh.new()
	boss.radius = 0.09
	boss.height = 0.18
	_off_gear.append(_mesh(_off_hand, boss, Vector3(0, 0, -0.11), steel))


func _build_lights() -> void:
	_torch = _box(_off_hand, Vector3(0.05, 0.05, 0.55), Vector3(0, 0, -0.2), _mat(Color("4a3524")))
	var flame := _mat(Color("ff9038"))
	flame.emission_enabled = true
	flame.emission = Color("ff9038")
	flame.emission_energy_multiplier = 3.5
	_box(_torch, Vector3(0.12, 0.12, 0.2), Vector3(0, 0, -0.34), flame)
	var glass := _mat(Color("ffb469"))
	glass.emission_enabled = true
	glass.emission = Color("ffb469")
	glass.emission_energy_multiplier = 1.6
	_belt = _box(_body, Vector3(0.1, 0.14, 0.1), Vector3(-0.27, 0.86, -0.1), glass)
	_torch.visible = false
	_belt.visible = false


func _update_lights(f: Fighter) -> void:
	_torch.visible = f.holds_torch
	_belt.visible = f.lit_lantern() and f.state != Fighter.State.DEAD
	for part in _off_gear:
		part.visible = not f.holds_torch


func _place(node: Node3D, pos: Vector3, dir: Vector3) -> void:
	var up := Vector3.BACK if absf(dir.normalized().y) > 0.95 else Vector3.UP
	node.transform = Transform3D(Basis.looking_at(dir, up), pos)


func _limb(material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.055
	mesh.bottom_radius = 0.065
	mesh.height = 1.0
	return _mesh(_body, mesh, Vector3.ZERO, material)


## Stretch a unit cylinder between two points.
func _pose_limb(limb: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var span := to - from
	var length := maxf(span.length(), 0.05)
	var up := span / length
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.UP).normalized()
	limb.transform = Transform3D(Basis(side, up * length, side.cross(up)), (from + to) * 0.5)


func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	return _mesh(parent, box, pos, material)


func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	_meshes.append(instance)
	return instance


func _mat(color: Color, metallic := 0.0, roughness := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m


func _overlay(color: Color, through_walls := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = through_walls
	m.albedo_color = color
	return m
