class_name Trap
extends Interactable
## Hidden until someone with a good eye gets close, or the room is cased.
## Once spotted, anyone can hold interact to disarm it safely; how long depends on the hero.
## TRIPWIRE rings bells, SPIKES hurt, WARD explodes.

enum Kind { TRIPWIRE, SPIKES, WARD }

const LABEL: Array[String] = ["tripwire", "spike plate", "warding glyph"]
const SIZE: Array[Vector2] = [Vector2(3.0, 0.35), Vector2(1.5, 1.5), Vector2(1.7, 1.7)]
const COLOR: Array[Color] = [Color("a89c7c"), Color("8c8f94"), Color("9a5bd0")]

const GLOW: Array[float] = [1.4, 0.12, 0.5]   ## a whole plate lit like a wire turns into a white slab

const SPRINT_SIGHT := 0.35

var kind := Kind.TRIPWIRE
var armed := true
var spotted := false

var _mesh := MeshInstance3D.new()
var _mat := StandardMaterial3D.new()


func label() -> String:
	return LABEL[kind]


func can_use(_hero: Fighter) -> bool:
	return armed and spotted


## Scouts are quick with anything, mages with wards.
func seconds_for(hero: Fighter) -> float:
	return hero.data.disarm[kind] / hero.vigour()


func prompt_for(_hero: Fighter) -> String:
	return "Hold to disarm the %s" % label()


func use(_hero: Fighter) -> void:
	disable()
	Sfx.play("tick", self)
	Events.say("%s disarmed" % label().capitalize(), Color("9fc08a"))


func _build() -> void:
	add_to_group("traps")
	radius = 2.5
	var box := BoxMesh.new()
	box.size = Vector3(SIZE[kind].x, 0.015, 0.02 if kind == Kind.TRIPWIRE else SIZE[kind].y)
	_mesh.mesh = box
	_mesh.position.y = 0.22 if kind == Kind.TRIPWIRE else 0.012
	_mat.albedo_color = COLOR[kind].darkened(0.65)
	_mat.emission = COLOR[kind]
	_mesh.material_override = _mat
	add_child(_mesh)


func _physics_process(_delta: float) -> void:
	if not armed:
		return
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if fighter.faction != Fighter.Faction.PARTY or not fighter.is_up():
			continue
		# AI heroes step over traps: only a human can blunder into one. Sent ahead, they point them out.
		var is_ai: bool = fighter.brain is AllyBrain and fighter.brain.active
		if is_ai and fighter.brain.order != Squad.Order.FORWARD:
			continue
		var at := to_local(fighter.global_position)
		if not spotted and at.length() < sight(fighter) and fighter.can_see(global_position + Vector3.UP * 0.3):
			spot()
			Events.say("%s spots a %s" % [fighter.display_name, label()], COLOR[kind])
		if is_ai:
			continue
		if fighter.state != Fighter.State.DODGE and absf(at.x) < SIZE[kind].x * 0.5 and absf(at.z) < SIZE[kind].y * 0.5 + 0.15:
			_spring(fighter)
			return


## How near this hero has to be to notice a trap. Good light helps; haste, exhaustion and dread don't.
static func sight(hero: Fighter) -> float:
	return float(hero.data.spot_traps) * hero.vigour() * float(Run.TRAP_SIGHT[hero.sees_by()]) * (SPRINT_SIGHT if hero.sprinting else 1.0)


func spot() -> void:
	spotted = true
	_mat.albedo_color = COLOR[kind]
	_mat.emission_enabled = true
	_mat.emission_energy_multiplier = GLOW[kind]


func disable() -> void:
	armed = false
	_mesh.visible = false


func _spring(victim: Fighter) -> void:
	disable()
	Tension.add(Tension.TRAP, "A trap springs")
	match kind:
		Kind.TRIPWIRE:
			Run.omen += 1
			Events.say("Bells clatter in the dark. The dungeon gains Omen.", COLOR[kind])
			Sfx.play("parry", self)
			Events.noise.emit(global_position, 30.0, null)
		Kind.SPIKES:
			Events.say("Spikes!", Color("c2452d"))
			victim.take_damage(28.0)
			victim.stagger(0.8)
			Events.noise.emit(global_position, 9.0, null)
		Kind.WARD:
			Events.say("The ward bursts", COLOR[kind])
			Sfx.play("alarm", self)
			Events.noise.emit(global_position, 18.0, null)
			for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
				if fighter.global_position.distance_to(global_position) < 3.5:
					fighter.take_damage(24.0)
					fighter.stagger(1.0)
