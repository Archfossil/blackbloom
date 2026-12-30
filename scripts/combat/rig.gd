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
const WAIST := 0.95                ## the spine bends here: a hunch leans everything above it
const UPPER_ARM := 0.31
const FOREARM := 0.31
const THIGH := 0.45
const SHIN := 0.43
## A people's build, where the look doesn't say: [arm length, hunch in radians, ears, tusks].
const PEOPLES := {
	"goblin": [1.2, 0.2, true, false],
	"hobgoblin": [1.05, 0.05, true, false],
	"orc": [1.12, 0.3, false, true],
	"dead": [1.05, 0.12, false, false],
}

static var _grime: NoiseTexture2D

var _body := Node3D.new()
var _spine := Node3D.new()         ## everything above the waist
var _legs: Array[Node3D] = []      ## hips; each holds its thigh and a knee
var _knees: Array[Node3D] = []
var _arm_r: Array[MeshInstance3D] = []   ## [upper arm, forearm]
var _arm_l: Array[MeshInstance3D] = []
var _cloak: Node3D
var _reach := 1.0                  ## arm length, by people
var _hunch := 0.0
var _hand := Node3D.new()
var _off_hand := Node3D.new()
var _meshes: Array[MeshInstance3D] = []
var _hand_pos: Vector3 = REST[0]
var _blade: Vector3 = REST[1].normalized()
var _walk := 0.0
var _footfall := 0   ## which half-stride the last footstep sounded on
var _shield := false
var _paired := false
var _bow := false
var _arrow: MeshInstance3D
var _crystal: StandardMaterial3D
var _off_gear: Array[MeshInstance3D] = []   ## shield or second blade, put away while a torch is out
var _torch: MeshInstance3D
var _belt: MeshInstance3D
var _arrows: Array[MeshInstance3D] = []   ## in the quiver on the back, thinning as it empties (Ammo.show)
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
	var bulk: float = look.get("bulk", 1.0)
	scale = Vector3.ONE * float(look.scale)
	var people: Array = PEOPLES.get(look.get("people", ""), [1.0, 0.0, false, false])
	_reach = float(look.get("arms", people[0]))
	_hunch = float(look.get("hunch", people[1]))
	var calling: String = look.get("calling", "")
	var armoured: bool = look.get("helm", false) or calling in ["Fighter", "Paladin"]
	add_child(_body)
	_spine.position.y = WAIST
	_spine.rotation.x = -_hunch
	_body.add_child(_spine)
	var cloth := _mat(look.body)
	var trim := _mat(look.trim if look.has("trim") else look.body)
	var skin := _mat(look.skin)
	var plate := _mat(Color(look.body).lightened(0.15), 0.65, 0.45)
	var dark := _mat(Color("0c0a0b"))
	var bone := _mat(Color("d8cfb8"))
	var w := bulk
	# Hips and legs: a thigh, a knee, a shin and a boot each.
	_taper(_body, 0.15 * w, 0.17 * w, 0.2, Vector3(0, 0.93, 0), trim).scale.z = 0.75
	for x: float in [-0.1, 0.1]:
		var hip := Node3D.new()
		hip.position = Vector3(x * w, 0.92, 0)
		_body.add_child(hip)
		_taper(hip, 0.07 * w, 0.095 * w, THIGH, Vector3(0, -THIGH * 0.5, 0), cloth)
		var knee := Node3D.new()
		knee.position.y = -THIGH
		hip.add_child(knee)
		_taper(knee, 0.06 * w, 0.075 * w, SHIN, Vector3(0, -SHIN * 0.5, 0), cloth)
		_box(knee, Vector3(0.13 * w, 0.12, 0.25), Vector3(0, -SHIN + 0.02, -0.04), trim)  # boot
		_legs.append(hip)
		_knees.append(knee)
	if look.get("robe", false) or calling == "Wizard":
		_taper(_body, 0.36 * w, 0.18 * w, 0.82, Vector3(0, 0.5, 0), cloth, 8)
	elif calling == "Fighter" or look.get("mail", false):
		_taper(_body, 0.25 * w, 0.18 * w, 0.32, Vector3(0, 0.78, 0), _mat(Color("6b6e72"), 0.7, 0.5), 8)  # mail skirt
	# The torso, from the waist up, leaning with the spine.
	var chest := _taper(_spine, 0.23 * w, 0.17 * w, 0.52, Vector3(0, 0.27, 0), plate if armoured else cloth)
	chest.scale.z = 0.68
	_taper(_spine, 0.175 * w, 0.18 * w, 0.07, Vector3(0, 0.03, 0), trim).scale.z = 0.72  # belt
	_box(_spine, Vector3(0.1, 0.1, 0.06), Vector3(0.12 * w, -0.02, -0.12 * w), trim)  # pouch
	if look.get("bones", false):
		for i in 4:
			_box(_spine, Vector3(0.3 * w, 0.025, 0.03), Vector3(0, 0.15 + i * 0.08, -0.13 * w), bone)
	if look.get("tabard", false) or calling in ["Paladin", "Cleric"]:
		_box(_spine, Vector3(0.26 * w, 0.82, 0.02), Vector3(0, 0.07, -0.165 * w), trim)
	if calling == "Cleric":
		var sash := _box(_spine, Vector3(0.07, 0.62, 0.02), Vector3(0, 0.3, -0.18 * w), _mat(Color("d2b45c")))
		sash.rotation.z = 0.7
	if armoured or look.get("pauldrons", false):
		for side: float in [-1.0, 1.0]:
			var pad := _orb(_spine, 0.12 * w, Vector3(side * 0.25 * w, 0.49, 0), plate, true)
			pad.scale = Vector3(1.25, 0.8, 1.1)
			pad.rotation.z = -side * 0.35
	# Neck and head.
	_taper(_spine, 0.06, 0.07, 0.1, Vector3(0, 0.6, -0.02), skin)
	var head_at := Vector3(0, 0.72, -0.03)
	var head := _orb(_spine, 0.125, head_at, skin)
	head.scale.y = 1.12
	var hooded: bool = (look.get("hood", false) or calling == "Rogue") and calling != "Wizard"
	var helmed: bool = look.get("helm", false)
	if look.get("ears", people[2]) and not hooded and not helmed:
		for side: float in [-1.0, 1.0]:
			var ear := _taper(_spine, 0.035, 0.0, 0.2, head_at + Vector3(side * 0.15, 0.03, 0.02), skin, 4)
			ear.rotation = Vector3(0.4, 0, -side * 1.25)
	if look.get("tusks", people[3]):
		for side: float in [-1.0, 1.0]:
			_taper(_spine, 0.018, 0.0, 0.08, head_at + Vector3(side * 0.05, -0.07, -0.11), bone, 4)
	if helmed:
		# A great helm down to the jaw, its crown rounded off.
		_taper(_spine, 0.15, 0.14, 0.26, head_at + Vector3(0, -0.01, 0), plate, 8)
		_orb(_spine, 0.14, head_at + Vector3(0, 0.12, 0), plate, true)
		_box(_spine, Vector3(0.2, 0.025, 0.02), head_at + Vector3(0, 0.03, -0.148), dark)  # visor slit
		_box(_spine, Vector3(0.025, 0.1, 0.02), head_at + Vector3(0, -0.04, -0.148), dark)
		if look.get("crest", false):
			_box(_spine, Vector3(0.035, 0.12, 0.3), head_at + Vector3(0, 0.29, 0.01), _mat(Color("8f2f2a")))
	elif hooded:
		# A rounded cowl over the head, its point falling down the back.
		var cowl := _orb(_spine, 0.16, head_at + Vector3(0, 0.025, 0.025), cloth)
		cowl.scale = Vector3(1.0, 1.05, 1.12)
		var tail := _taper(_spine, 0.07, 0.0, 0.2, head_at + Vector3(0, -0.02, 0.19), cloth, 5)
		tail.rotation.x = 2.3
		_taper(_spine, 0.27 * w, 0.15, 0.13, Vector3(0, 0.52, 0), cloth, 8)  # mantle
		_box(_spine, Vector3(0.17, 0.17, 0.02), head_at + Vector3(0, -0.01, -0.125), dark)  # the face in shadow
	elif calling == "Wizard":
		_taper(_spine, 0.3, 0.3, 0.02, head_at + Vector3(0, 0.1, 0), cloth, 10)  # brim
		var crown := _taper(_spine, 0.14, 0.06, 0.28, head_at + Vector3(0, 0.25, 0.02), cloth, 7)
		crown.rotation.x = 0.15
		var tip := _taper(_spine, 0.06, 0.0, 0.22, head_at + Vector3(0, 0.46, 0.08), cloth, 6)
		tip.rotation.x = 0.55
		_box(_spine, Vector3(0.2, 0.1, 0.02), head_at + Vector3(0, -0.01, -0.125), dark)
	if look.get("mask", false) or calling == "Rogue":
		_box(_spine, Vector3(0.2, 0.08, 0.03), head_at + Vector3(0, -0.06, -0.12), dark)
	if look.get("crown", false):  # a circlet of points, on the brow or round the helm
		var gold := _mat(Color("b8963a"), 0.8, 0.4)
		var ring_at := head_at + Vector3(0, 0.2 if helmed else 0.12, 0)
		var r := 0.155 if helmed else 0.135
		_taper(_spine, r, r + 0.01, 0.06, ring_at, gold, 8)
		for i in 6:
			var a := TAU * i / 6.0
			_taper(_spine, 0.025, 0.0, 0.08, ring_at + Vector3(r * cos(a), 0.07, r * sin(a)), gold, 4)
	if Color(look.get("eyes", Color(0, 0, 0))) != Color(0, 0, 0):
		var glow := _mat(look.eyes)
		glow.emission_enabled = true
		glow.emission = look.eyes
		glow.emission_energy_multiplier = 2.0
		for x: float in [-0.045, 0.045]:
			_box(_spine, Vector3(0.035, 0.02, 0.02), head_at + Vector3(x, 0.01, -0.135 if not hooded else -0.14), glow)
	if look.get("apron", false):  # a Rune-Scribe's leather apron, belt to knee
		_box(_body, Vector3(0.3 * w, 0.5, 0.02), Vector3(0, 0.66, -0.15 * w), trim)
	if look.get("satchel", false):  # and the satchel of pens, lenses and rules, on a strap across the chest
		_box(_body, Vector3(0.08, 0.2, 0.22), Vector3(0.24 * w, 0.82, 0.02), trim)
		var strap := _box(_spine, Vector3(0.05, 0.66, 0.02), Vector3(0, 0.27, -0.165 * w), _mat(Color("2c2018")))
		strap.rotation.z = -0.75
	if look.get("quiver", false):
		var quiver := _box(_spine, Vector3(0.12, 0.5, 0.1), Vector3(0.08, 0.37, 0.19 * w), trim)
		quiver.rotation.z = -0.35
		for x: float in [-0.036, -0.018, 0.0, 0.018, 0.036]:
			_arrows.append(_box(quiver, Vector3(0.012, 0.16, 0.012), Vector3(x, 0.32, 0), bone))
	var cloak_length := float(look.get("cloak", {"Ranger": 1.15, "Rogue": 0.7, "Paladin": 0.95}.get(calling, 0.0)))
	if cloak_length > 0.0:
		_cloak = Node3D.new()
		_cloak.position = Vector3(0, 0.5, 0.13 * w)
		_spine.add_child(_cloak)
		# Narrow at the shoulders, wide at the hem, and curved round the back.
		var drape := _taper(_cloak, 0.34 * w, 0.21 * w, cloak_length, Vector3(0, -cloak_length * 0.5, 0.0), trim if calling == "Paladin" else cloth, 10)
		drape.scale.z = 0.3
	# Arms: an upper arm and a forearm each, bent at the elbow to reach the hand.
	for arm: Array[MeshInstance3D] in [_arm_r, _arm_l]:
		arm.append(_limb(plate if armoured else cloth, 0.06 * w, 0.055 * w))
		arm.append(_limb(skin, 0.05 * w, 0.045 * w))
	_body.add_child(_hand)
	_body.add_child(_off_hand)
	for hand: Node3D in [_hand, _off_hand]:
		_box(hand, Vector3(0.08, 0.08, 0.1), Vector3.ZERO, plate if armoured else skin)
	if look.get("stone", false):
		_turn_to_stone(look.body)
	if look.has("model"):
		_wear_model(look.model)
	_build_weapon(weapon_id)
	_build_lights()


## How many arrows stick out of the quiver, 0 to 5.
func show_arrows(n: int) -> void:
	for i in _arrows.size():
		_arrows[i].visible = i < n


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
	_pose_arm(_arm_r, _spine.transform * (SHOULDER_R - Vector3(0, WAIST, 0)), _hand_pos, 1.0)
	_pose_arm(_arm_l, _spine.transform * (SHOULDER_L - Vector3(0, WAIST, 0)), _off_hand.position, -1.0)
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
	elif _shows_shield(f):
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
		_spine.rotation.x = lerp_angle(_spine.rotation.x, 0.0, down)
		for knee in _knees:
			knee.rotation.x = lerp_angle(knee.rotation.x, -0.2, down)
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
	var riding := f.has_effect("riding")
	position.y = lerpf(position.y, Mounts.SADDLE if riding else 0.0, k)
	var speed := Vector2(f.velocity.x, f.velocity.z).length()
	_walk += speed * delta * 3.4
	if speed > 0.6 and floori(_walk / PI) != _footfall:
		Sfx.step(f)
	_footfall = floori(_walk / PI)
	var stride := sin(_walk) * clampf(speed * 0.2, 0.0, 0.75)
	var low := f.crouched or f.has_effect("kneeling")
	var amp := clampf(speed * 0.2, 0.0, 0.75)
	for i in 2:  # astride, the legs part round the horse
		_legs[i].rotation.z = lerp_angle(_legs[i].rotation.z, (0.42 if i == 0 else -0.42) if riding else 0.0, k)
	if riding:
		for i in 2:
			_legs[i].rotation.x = lerp_angle(_legs[i].rotation.x, 1.15, k)
			_knees[i].rotation.x = lerp_angle(_knees[i].rotation.x, -1.45, k)
	elif low:
		# One knee down, one foot forward; a crouched walk still steps.
		_legs[0].rotation.x = lerp_angle(_legs[0].rotation.x, 1.25 + stride * 0.5, k)
		_knees[0].rotation.x = lerp_angle(_knees[0].rotation.x, -1.35, k)
		_legs[1].rotation.x = lerp_angle(_legs[1].rotation.x, -0.15 - stride * 0.5, k)
		_knees[1].rotation.x = lerp_angle(_knees[1].rotation.x, -1.75, k)
	else:
		for i in 2:
			var phase := _walk + PI * float(i)
			_legs[i].rotation.x = sin(phase) * amp
			# The knee bends as the leg comes through, and straightens to land.
			_knees[i].rotation.x = -maxf(0.0, cos(phase)) * amp * 1.3 - 0.05
	var drop := -0.36 if low else (0.0 if riding else -absf(sin(_walk)) * 0.03 * minf(speed, 3.0))
	_body.position.y = lerpf(_body.position.y, drop, k)
	# The spine keeps its hunch, bows lower when crouched, and breathes at rest.
	var breath := sin(Time.get_ticks_msec() * 0.0025) * 0.015 * (1.0 if speed < 0.3 else 0.0)
	_spine.rotation.x = lerp_angle(_spine.rotation.x, -_hunch - (0.3 if low else 0.0) + breath, k)
	if _cloak:
		# It hangs straight down whatever the spine does, and streams back as you move.
		var swing := clampf(speed * 0.14, 0.0, 0.7) + sin(_walk * 0.5) * 0.05 * minf(speed, 2.0)
		_cloak.rotation.x = lerp_angle(_cloak.rotation.x, -_spine.rotation.x - rotation.x - swing, 1.0 - exp(-5.0 * delta))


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
		"sword_shield", "soldier_sword", "hob_sword":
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
		"war_bow", "grave_bow":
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
		"thorn_staff":
			_box(_hand, Vector3(0.045, 0.045, 1.6), Vector3(0, 0, -0.3), wood)
			var leaf := _mat(Color("5f7f3a"))
			for i in 3:
				_box(_hand, Vector3(0.1, 0.015, 0.06), Vector3(0.04 * (i - 1), 0.02, -1.0 - 0.06 * i), leaf).rotation.y = 0.6 * (i - 1)
		"rune_rod":
			_box(_hand, Vector3(0.035, 0.035, 0.7), Vector3(0, 0, -0.3), _mat(Color("3a2c22")))
			_crystal = _mat(Color("9fd0ff"))
			_crystal.emission_enabled = true
			_box(_hand, Vector3(0.07, 0.07, 0.1), Vector3(0, 0, -0.68), _crystal)
		"hex_hand":
			var hex := _mat(Color("b05ad0"))
			hex.emission_enabled = true
			hex.emission = Color("b05ad0")
			hex.emission_energy_multiplier = 1.5
			_box(_hand, Vector3(0.06, 0.06, 0.06), Vector3(0, 0, -0.08), hex)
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
	# An enchanted weapon: a thread of its colour along the blade, and a little light (Sunlit's is real light).
	_rune_mat = _mat(Color.WHITE)
	_rune_mat.emission_enabled = true
	_rune_mat.emission_energy_multiplier = 2.2
	_rune_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_rune = _box(_hand, Vector3(0.05, 0.03, 0.5), Vector3(0, 0, -0.32), _rune_mat)
	_rune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rune_light = OmniLight3D.new()
	_rune_light.omni_range = 2.2
	_rune_light.light_energy = 0.6
	_rune_light.shadow_enabled = false
	_rune.add_child(_rune_light)
	_rune.visible = false


var _rune: MeshInstance3D
var _rune_mat: StandardMaterial3D
var _rune_light: OmniLight3D


func _update_lights(f: Fighter) -> void:
	_torch.visible = f.holds_torch
	_belt.visible = f.lit_lantern() and f.state != Fighter.State.DEAD
	var glow := Enchants.weapon_glow(f) if f.is_up() and not f.ranged_mode else Color.TRANSPARENT
	_rune.visible = glow.a > 0.0
	if _rune.visible and _rune_mat.emission != glow:
		_rune_mat.albedo_color = Color(glow, 0.45)
		_rune_mat.emission = glow
		_rune_light.light_color = glow
		_rune_light.omni_range = Enchants.SUNLIT_REACH if Enchants.has(f, "sunlit") else 2.2
		_rune_light.light_energy = 1.2 if Enchants.has(f, "sunlit") else 0.5
	for part in _off_gear:
		part.visible = not f.holds_torch and (not _shield or _shows_shield(f))


## A hero's figure carries a shield only when there's one in the off hand (the look alone isn't enough).
## Foes' looks are what they carry.
func _shows_shield(f: Fighter) -> bool:
	return _shield and (not f.data.has("sheet") or bool(f.gear_tags.get("shield", false)))


func _place(node: Node3D, pos: Vector3, dir: Vector3) -> void:
	var up := Vector3.BACK if absf(dir.normalized().y) > 0.95 else Vector3.UP
	node.transform = Transform3D(Basis.looking_at(dir, up), pos)


func _limb(material: Material, top := 0.055, bottom := 0.065) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 1
	return _mesh(_body, mesh, Vector3.ZERO, material)


## Shoulder to hand with the elbow out, down and back: two-bone IK. Past full reach, the arm stretches.
func _pose_arm(arm: Array[MeshInstance3D], shoulder: Vector3, hand: Vector3, side: float) -> void:
	var a := UPPER_ARM * _reach
	var b := FOREARM * _reach
	var span := hand - shoulder
	var d := maxf(span.length(), 0.01)
	var along := span / d
	var elbow: Vector3
	if d >= a + b - 0.001:
		elbow = shoulder + along * d * a / (a + b)
	else:
		var x := (a * a - b * b + d * d) / (2.0 * d)
		var h := sqrt(maxf(a * a - x * x, 0.0))
		var pole := Vector3(side, -0.7, 0.45)
		var out := pole - along * pole.dot(along)
		out = out.normalized() if out.length() > 0.001 else Vector3(side, 0, 0)
		elbow = shoulder + along * x + out * h
	_pose_limb(arm[0], shoulder, elbow)
	_pose_limb(arm[1], elbow, hand)


## Stretch a unit cylinder between two points.
func _pose_limb(limb: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var span := to - from
	var length := maxf(span.length(), 0.05)
	var up := span / length
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.UP).normalized()
	limb.transform = Transform3D(Basis(side, up * length, side.cross(up)), (from + to) * 0.5)


## A tapered post (or a cone, with top 0): torsos, limbs, hoods and hats. Few sides, for the low-poly look.
func _taper(parent: Node3D, bottom: float, top: float, height: float, pos: Vector3, material: Material, sides := 7) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return _mesh(parent, mesh, pos, material)


func _orb(parent: Node3D, radius: float, pos: Vector3, material: Material, half := false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * (1.0 if half else 2.0)
	mesh.is_hemisphere = half
	mesh.radial_segments = 8
	mesh.rings = 3 if half else 6
	return _mesh(parent, mesh, pos, material)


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
	m.albedo_color = color.lightened(0.08)  # the grime takes a little back off
	m.metallic = metallic
	m.roughness = roughness
	m.albedo_texture = grime()
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 2.5
	return m


## Mottled wear and dirt over everything a body wears: one small seamless noise, shared.
## Pieces built in Blender (tools/models) over the code-built body: what's under the model's "Spine"
## node leans with the spine. The arms and legs stay code-built, for the poses.
func _wear_model(id: String) -> void:
	var made: Node3D = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	var on_spine: Node3D = made.find_child("Spine", true, false)
	if on_spine:
		for part: Node in [on_spine] + on_spine.find_children("*", "", true, false):
			part.owner = null  # it leaves the model's scene, so the scene no longer owns it
		on_spine.reparent(_spine, false)
		on_spine.transform = Transform3D.IDENTITY
		for mesh: MeshInstance3D in on_spine.find_children("*", "MeshInstance3D", true, false):
			_meshes.append(mesh)
	made.free()


## Everything but what glows made of the dungeon's own masonry, the blocks fixed to the body as it moves.
func _turn_to_stone(color: Color) -> void:
	var stone := (load("res://materials/wall.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	stone.set_shader_parameter("object_space", true)
	stone.set_shader_parameter("base_color", color)
	stone.set_shader_parameter("block", Vector2(0.32, 0.16))
	stone.set_shader_parameter("flag", Vector2(0.3, 0.3))
	stone.set_shader_parameter("mortar", 0.012)
	for mesh in _meshes:
		var was := mesh.material_override as StandardMaterial3D
		if was != null and not was.emission_enabled:
			mesh.material_override = stone


static func grime() -> NoiseTexture2D:
	if _grime == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.06
		noise.fractal_octaves = 4
		var ramp := Gradient.new()
		ramp.set_color(0, Color(0.68, 0.66, 0.64))
		ramp.set_color(1, Color(1, 1, 1))
		_grime = NoiseTexture2D.new()
		_grime.width = 128
		_grime.height = 128
		_grime.seamless = true
		_grime.noise = noise
		_grime.color_ramp = ramp
	return _grime


func _overlay(color: Color, through_walls := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = through_walls
	m.albedo_color = color
	return m
