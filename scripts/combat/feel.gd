class_name Feel
## How a blow lands: hit-stop, sparks and spray, and the struck body jerking away. One place to tune
## it all from playtests. The camera's kick and the pads' rumble are in CameraRig._on_hit.
## Nothing here changes what a blow does, only how it feels; hit-stop does hold both fighters a few frames.

## Seconds both fighters hold still when a blow connects, by how it landed.
const HITSTOP := {"light": 0.045, "heavy": 0.085, "blocked": 0.035, "parried": 0.11, "broken": 0.09, "kill": 0.13}
## How far a struck body is thrown back or aside, in radians of lean.
const RECOIL := {"light": 0.22, "heavy": 0.42, "blocked": 0.1}
## Sparks and spray: [count, speed, colour].
const SPRAY := {
	"blood": [10, 3.2, Color("7a1610")],
	"dust": [12, 2.4, Color("b9b2a0")],      # the dead have no blood to give
	"sparks": [9, 5.0, Color("ffb050")],
	"parry": [18, 6.5, Color("fff2c0")],
}
const BLOODLESS: Array[String] = ["undead", "wight", "ooze", "construct"]
const LIFETIME := 0.4

static var _shared_mesh: Mesh
static var _materials := {}


## Events.hit_resolved: the level connects this. result: Fighter.Result.
static func on_hit(attacker: Node3D, victim: Node3D, result: int, at: Vector3) -> void:
	if not attacker is Fighter or not victim is Fighter:
		return
	var a := attacker as Fighter
	var v := victim as Fighter
	var heavy := a.attack != null and a.attack.heavy
	var away := (v.global_position - a.global_position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.01 else -v.global_basis.z
	match result:
		Fighter.Result.HIT:
			var hold: float = HITSTOP.kill if not v.is_up() else (HITSTOP.heavy if heavy else HITSTOP.light)
			_hold(a, v, hold)
			v.rig.recoil(v.global_basis.inverse() * away, RECOIL.heavy if heavy else RECOIL.light)
			_spray(v, at, away, "dust" if str(v.data.get("race", "")) in BLOODLESS else "blood")
		Fighter.Result.GUARD_BROKEN:
			_hold(a, v, HITSTOP.broken)
			v.rig.recoil(v.global_basis.inverse() * away, RECOIL.heavy)
			_spray(v, at, away, "sparks")
		Fighter.Result.BLOCKED:
			_hold(a, v, HITSTOP.blocked)
			v.rig.recoil(v.global_basis.inverse() * away, RECOIL.blocked)
			_spray(v, at, -away, "sparks")
		Fighter.Result.PARRIED:
			_hold(a, v, HITSTOP.parried)
			_spray(v, at, -away, "parry", true)


## A shot or a burst far off doesn't hold the one who loosed it.
static func _hold(a: Fighter, v: Fighter, seconds: float) -> void:
	if a.attack == null or not a.attack.ranged:
		a.hitstop = maxf(a.hitstop, seconds)
	v.hitstop = maxf(v.hitstop, seconds)


## A one-shot burst at the point of contact, flying along `toward`. Nothing in a headless run.
static func _spray(near: Node3D, at: Vector3, toward: Vector3, kind: String, flare := false) -> void:
	if DisplayServer.get_name() == "headless" or not near.is_inside_tree():
		return
	var look: Array = SPRAY[kind]
	var burst := CPUParticles3D.new()
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = int(look[0])
	burst.lifetime = LIFETIME
	burst.local_coords = false
	burst.direction = toward + Vector3.UP * 0.35
	burst.spread = 38.0
	burst.initial_velocity_min = float(look[1]) * 0.5
	burst.initial_velocity_max = float(look[1])
	burst.gravity = Vector3(0, -9.8, 0)
	burst.scale_amount_min = 0.5
	burst.scale_amount_max = 1.0
	burst.mesh = _mesh()
	burst.material_override = _material(look[2])
	near.get_tree().current_scene.add_child(burst)
	burst.global_position = at
	burst.emitting = true
	if flare:
		var light := OmniLight3D.new()
		light.light_color = look[2]
		light.light_energy = 3.0
		light.omni_range = 4.0
		burst.add_child(light)
		light.create_tween().tween_property(light, "light_energy", 0.0, 0.12)
	burst.get_tree().create_timer(LIFETIME + 0.1, false).timeout.connect(burst.queue_free)


static func _mesh() -> Mesh:
	if _shared_mesh == null:
		var box := BoxMesh.new()
		box.size = Vector3(0.035, 0.035, 0.035)
		_shared_mesh = box
	return _shared_mesh


static func _material(colour: Color) -> Material:
	if not _materials.has(colour):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = colour
		_materials[colour] = mat
	return _materials[colour]
