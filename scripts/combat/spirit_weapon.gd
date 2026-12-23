class_name SpiritWeapon
extends Node3D
## A floating blade of light that fights its caster's foe for a while: Spirit Weapon.
## The first strike adds the Mana Roll; the rest the Divine Source's proficiency bonus.
## A dodge in time slips a strike. One to a caster.

const REACH := 18.0
const HOVER := Vector3(0.6, 1.6, 0.0)

var caster: Fighter
var foe: Fighter
var first := 0.0
var _life := Spells.MINUTE
var _wait := 0.4
var _struck := false


static func summon(f: Fighter, at: Fighter, roll: int) -> SpiritWeapon:
	for old: Node in f.get_tree().get_nodes_in_group("spirit_weapons"):
		if (old as SpiritWeapon).caster == f:
			old.queue_free()
	var blade := SpiritWeapon.new()
	blade.caster = f
	blade.foe = at
	blade.first = roll
	f.get_parent().add_child(blade)
	blade.global_position = at.global_position + HOVER
	return blade


func _ready() -> void:
	add_to_group("spirit_weapons")
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.08, 1.0, 0.04)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Spells.WHITE
	mat.emission_enabled = true
	mat.emission = Spells.WHITE
	mat.emission_energy_multiplier = 3.0
	mesh.material_override = mat
	add_child(mesh)
	var glow := OmniLight3D.new()
	glow.light_color = Spells.WHITE
	glow.light_energy = 1.2
	glow.omni_range = 4.0
	add_child(glow)


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0 or not is_instance_valid(caster) or not caster.is_up():
		queue_free()
		return
	if not is_instance_valid(foe) or not foe.is_up() or foe.pacified:
		foe = _next_foe()
		if foe == null:
			return
	global_position = global_position.lerp(foe.global_position + HOVER, 1.0 - exp(-6.0 * delta))
	rotation.y += delta * 4.0
	_wait -= delta
	if _wait <= 0.0:
		_wait = Spells.BLADE_EVERY
		_strike()


func _strike() -> void:
	if foe.state == Fighter.State.DODGE and foe.state_time <= Fighter.IFRAMES.y:
		Events.feature_used.emit(caster, foe, "SLIPS IT", Color("8d8a80"))
		return
	var dice := Spells.SMITE_DIE + (first if not _struck else Spells.SOURCE_PB)
	_struck = true
	Sfx.play("hit", foe)
	foe.take_damage(dice * HeroKits.HP_SCALE * caster.vigour(), caster, "Radiant")


func _next_foe() -> Fighter:
	if is_instance_valid(caster.target) and caster.is_hostile_to(caster.target) and caster.target.is_up():
		return caster.target
	var best: Fighter = null
	for other in AbilityRunner.foes_within(caster, REACH):
		if best == null or caster.flat_distance(other) < caster.flat_distance(best):
			best = other
	return best
