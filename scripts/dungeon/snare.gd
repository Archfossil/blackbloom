class_name Snare
extends Node3D
## A trap of our own. Snares root the first denizen across; glyphs burst under it,
## and catch any hero standing too close.

var explosive := false

var _life := 90.0


func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.45
	ring.outer_radius = 0.5
	mesh.mesh = ring
	mesh.position.y = 0.03
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("9a5bd0") if explosive else Color("9fc08a")
	mat.emission_enabled = true
	mat.emission = Color("6a35a0") if explosive else Color("3f5a36")
	mesh.material_override = mat
	add_child(mesh)


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if fighter.faction == Fighter.Faction.DENIZEN and fighter.is_up() and not fighter.pacified \
				and fighter.global_position.distance_to(global_position) < 0.9:
			if explosive:
				_burst()
				return
			fighter.add_effect("root", 4.0)
			fighter.add_effect("exposed", 6.0)
			Events.say("The snare bites", Color("9fc08a"))
			Events.noise.emit(global_position, 5.0, null)
			queue_free()
			return


func _burst() -> void:
	Events.say("Your glyph bursts", Color("9a5bd0"))
	Sfx.play("alarm", self)
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if not fighter.pacified and fighter.global_position.distance_to(global_position) < 3.2:
			var part := FriendlyFire.SHARE if fighter.faction == Fighter.Faction.PARTY else 1.0
			fighter.take_damage(32.0 * part)
			fighter.stagger(1.1 * part)
	Events.noise.emit(global_position, 16.0, null)
	queue_free()
