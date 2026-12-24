class_name SecretDoor
extends Interactable
## A stretch of wall that isn't. Heroes notice it in passing if their eyes are good and the light
## allows (PER (Awareness) against its Hidden rating), or find it by searching: crouch while no
## fight is on, keep still, and PER (Investigation) sweeps everything near. Found, it shows, and
## anyone can push it open. Denizens know their own walls: open, it's a way through for them too.

const SIGHT := 0.6        ## of a hero's trap sight: a hidden door is harder to notice than a trap
const SEARCH := 1.6       ## of a hero's trap sight: how far a search reaches
const FOUND_GLOW := Color("8fb6c9")

var wall: CSGBox3D        ## the tile's own block, kept solid until opened
var found := false
var open := false
var _link := NavigationLink3D.new()


func net_extra() -> Array:
	return [found, open]


func net_apply_extra(extra: Array) -> void:
	if extra[0] and not found:
		reveal(null)
	if extra[1] and not open:
		swing_open()


func restore_used() -> void:
	reveal(null, false)
	swing_open(false)


func _build() -> void:
	add_to_group("secrets")
	radius = 2.6
	hold_seconds = 0.8
	_link.bidirectional = true
	_link.enabled = false
	add_child(_link)


## Stand at the foot of a tile's secret block, with a way through it for pathing once it's open:
## along the block's thinnest side, ending just clear of the wall each way.
func fit(block: CSGBox3D) -> void:
	wall = block
	var basis := block.global_basis.orthonormalized()
	global_position = block.global_position - basis.y * block.size.y * 0.5
	var through := basis.x if block.size.x < block.size.z else basis.z
	var reach := minf(block.size.x, block.size.z) * 0.5 + 1.0
	_link.global_position = global_position
	_link.start_position = _link.to_local(global_position + through * reach)
	_link.end_position = _link.to_local(global_position - through * reach)


func can_use(_hero: Fighter) -> bool:
	return enabled and found and not open


func prompt_for(_hero: Fighter) -> String:
	return "Push the hidden door open"


func use(_hero: Fighter) -> void:
	swing_open()


func _physics_process(_delta: float) -> void:
	if found:
		return
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if fighter.faction != Fighter.Faction.PARTY or not fighter.is_up() or not Trap.looks_out(fighter):
			continue
		if global_position.distance_to(fighter.global_position) < Trap.sight(fighter) * SIGHT and in_view_of(fighter):
			reveal(fighter)
			return


## Within a searching hero's reach?
func searchable_by(hero: Fighter) -> bool:
	return not found and global_position.distance_to(hero.global_position) < Trap.sight(hero) * SEARCH and in_view_of(hero)


## Can they see this face of the wall? The first thing their eye meets must be the block itself.
func in_view_of(hero: Fighter) -> bool:
	var to := global_position + Vector3.UP * 1.2
	var query := PhysicsRayQueryParameters3D.create(hero.global_position + Vector3.UP * 1.5, to, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == wall


func reveal(by: Fighter, say := true) -> void:
	if found:
		return
	found = true
	if wall and wall.material is ShaderMaterial:
		var stone := wall.material.duplicate() as ShaderMaterial  # dressed stone (materials/stone.gdshader)
		stone.set_shader_parameter("glow", FOUND_GLOW)
		stone.set_shader_parameter("glow_energy", 0.35)
		wall.material = stone
	elif wall:
		var mat := (wall.material as StandardMaterial3D).duplicate() as StandardMaterial3D if wall.material is StandardMaterial3D else StandardMaterial3D.new()
		mat.emission_enabled = true
		mat.emission = FOUND_GLOW
		mat.emission_energy_multiplier = 0.35
		wall.material = mat
	if say:
		Events.say("%s finds a hidden door." % by.display_name if by else "A hidden door.", FOUND_GLOW)


func swing_open(slow := true) -> void:
	if open:
		return
	open = true
	enabled = false
	_link.enabled = true
	if wall:
		wall.use_collision = false
		if slow and is_inside_tree():
			var sink := create_tween()
			sink.tween_property(wall, "position:y", wall.position.y - wall.size.y, 1.2)
			sink.tween_callback(wall.hide)
		else:
			wall.hide()
	if slow:
		Sfx.play("door", self, -6.0)
