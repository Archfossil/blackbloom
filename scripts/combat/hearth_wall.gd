class_name HearthWall
extends Node3D
## Wall of Hearthfire: a line of fire across the caster's way, while they hold it. Foes in it burn,
## half if they dodge; friends passing through heal. Each once every few seconds.

const LENGTH := 10.0
const AHEAD := 4.0
const DEPTH := 0.9               ## how near the line counts as in it
const EVERY := Spells.TURN
const HEAL_DIE := 4.5            ## 1d8

var caster: Fighter
var roll := 0
var _waits := {}


static func raise(f: Fighter, p_roll: int) -> HearthWall:
	for old: Node in f.get_tree().get_nodes_in_group("hearth_walls"):
		if (old as HearthWall).caster == f:
			old.queue_free()
	var wall := HearthWall.new()
	wall.caster = f
	wall.roll = p_roll
	f.get_parent().add_child(wall)
	wall.global_position = f.global_position + f.forward() * AHEAD
	wall.rotation.y = f.rotation.y
	return wall


func _ready() -> void:
	add_to_group("hearth_walls")
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(LENGTH, 1.8, 0.3)
	mesh.mesh = box
	mesh.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(Spells.RED, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Spells.RED
	mat.emission_energy_multiplier = 2.5
	mesh.material_override = mat
	add_child(mesh)
	var glow := OmniLight3D.new()
	glow.light_color = Spells.RED
	glow.light_energy = 2.0
	glow.omni_range = 8.0
	glow.position.y = 1.2
	add_child(glow)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(caster) or not caster.is_up() or not caster.has_effect("hearthfire"):
		queue_free()
		return
	for who: Fighter in _waits.keys():
		_waits[who] -= delta
		if _waits[who] <= 0.0:
			_waits.erase(who)
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if not other.is_up() or _waits.has(other) or not touches(other.global_position):
			continue
		if caster.is_hostile_to(other):
			_waits[other] = EVERY
			var half := 0.5 if other.state == Fighter.State.DODGE else 1.0
			other.take_damage((Spells.SPIRIT_DIE + roll) * HeroKits.HP_SCALE * half * caster.vigour(), caster, "Heat")
		elif other.faction == caster.faction:
			_waits[other] = EVERY
			other.heal(HEAL_DIE * HeroKits.HP_SCALE + caster.feature("divine_healer"))


## Is this point in the fire?
func touches(point: Vector3) -> bool:
	var local := to_local(point)
	return absf(local.x) <= LENGTH / 2.0 and absf(local.z) <= DEPTH
