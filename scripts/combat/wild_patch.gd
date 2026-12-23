class_name WildPatch
extends Node3D
## Primordial ground where a Ranger aimed: Mold Earth's churned earth, Grasping Roots, Spike Growth,
## and Glowmoss Dust's spores. A held spell's patch lasts while the caster holds it; Mold Earth's,
## its time. Foes in churned, rooted or spiked ground are slowed.

const RADIUS := 3.0
const SPIKE_STEP := 1.5            ## metres walked through spikes for each wound
const SPIKE_DIE := 5.0             ## 2d4
const ROOTS_EVERY := 2.0           ## a rooted foe may try to break free this often
const ROOTS_BREAK := 0.5
const COLOURS := {"mold": Color("8a6a43"), "roots": Color("5f7d3a"), "spikes": Color("6b6152"), "glowmoss": Color("b6f07a")}

var kind := ""
var caster: Fighter
var spell := ""                    ## the held spell this patch lasts for, or "" for its time
var life := Spells.MINUTE
var held := {}                     ## Grasping Roots: foe -> seconds until it may break free
var _walked := {}                  ## Spike Growth: foe -> [where it was, metres since its last wound]


static func lay(f: Fighter, p_kind: String, at: Vector3, p_spell: String) -> WildPatch:
	for old: Node in f.get_tree().get_nodes_in_group("wild_patches"):
		if (old as WildPatch).caster == f and (old as WildPatch).kind == p_kind:
			old.queue_free()
	var patch := WildPatch.new()
	patch.kind = p_kind
	patch.caster = f
	patch.spell = p_spell
	f.get_parent().add_child(patch)
	patch.global_position = at
	return patch


func _ready() -> void:
	add_to_group("wild_patches")
	var mesh := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = RADIUS
	disc.bottom_radius = RADIUS
	disc.height = 0.04
	mesh.mesh = disc
	mesh.position.y = 0.03
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(COLOURS[kind], 0.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if kind == "glowmoss":
		mat.emission_enabled = true
		mat.emission = COLOURS[kind]
		var light := OmniLight3D.new()
		light.light_color = COLOURS[kind]
		light.omni_range = RADIUS * 2.0
		light.position.y = 1.0
		add_child(light)
	mesh.material_override = mat
	add_child(mesh)


## Grasping Roots: this foe didn't dodge.
func hold(foe: Fighter) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	held[foe] = ROOTS_EVERY * Spells.control_share(foe)
	foe.add_effect("rooted", 0.3)
	Events.feature_used.emit(caster, foe, "ROOTED", Spells.GREEN)


func _physics_process(delta: float) -> void:
	life -= delta
	var lasting := Spells.holding(caster, spell) if spell and is_instance_valid(caster) else life > 0.0
	if not is_instance_valid(caster) or not caster.is_up() or not lasting:
		queue_free()
		return
	for foe: Fighter in held.keys():
		if not is_instance_valid(foe) or not foe.is_up():
			held.erase(foe)
			continue
		foe.add_effect("rooted", 0.3)
		held[foe] -= delta
		if held[foe] <= 0.0:
			if caster.rng.randf() < ROOTS_BREAK:
				held.erase(foe)
				Events.feature_used.emit(foe, foe, "BREAKS FREE", Color("8d8a80"))
			else:
				held[foe] = ROOTS_EVERY * Spells.control_share(foe)
	if kind == "glowmoss":
		return
	for foe: Fighter in get_tree().get_nodes_in_group("fighters"):
		if not foe.is_up() or foe.pacified or not caster.is_hostile_to(foe):
			continue
		var at := foe.global_position * Vector3(1, 0, 1)
		var inside := at.distance_to(global_position * Vector3(1, 0, 1)) <= RADIUS
		if not inside:
			_walked.erase(foe)
			continue
		foe.add_effect("slowed", 0.3)
		if kind != "spikes":
			continue
		var walk: Array = _walked.get(foe, [at, 0.0])
		walk[1] += at.distance_to(walk[0])
		walk[0] = at
		while walk[1] >= SPIKE_STEP and foe.is_up():
			walk[1] -= SPIKE_STEP
			foe.take_damage(SPIKE_DIE * HeroKits.HP_SCALE * caster.vigour(), caster, "Pierce")
		_walked[foe] = walk
