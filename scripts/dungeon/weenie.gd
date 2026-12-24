class_name Weenie
extends RefCounted
## Something seen from afar that draws you on (Disney's "weenie": people won't go down a long
## corridor unless there's something promising at the end of it). In a place: warm light round
## the far door, a glint of gold down a side room, and a draught of light past a barred grate.
## See docs/DESIGN.md (Jaquaysed dungeons).

const BEACON := Color("ffcf86")
const GLINT := Color("ffd760")
const DRAUGHT := Color("a8c8e0")


static func light_the_way(level: NodeLevel) -> void:
	_beacon(level)
	for prop in level.get_children():
		var chest := prop as Chest
		if chest and level.tiles.any(func(p: Stitcher.Placed) -> bool: return p.branch and p.box.grow(0.3).has_point(chest.global_position + Vector3.UP * 0.3)):
			_glint(chest)
	for bar in level.shortcuts:
		_draught(bar)


## Daylight, or lamplight, round the far door: the way on, seen from the way in.
static func _beacon(level: NodeLevel) -> void:
	var last := level.tiles[int(level.info.chain) - 1]
	var door := Stitcher.door(last, last.exit)
	var light := _light(BEACON, 2.6, 11.0)
	light.name = "Beacon"
	level.add_child(light)
	light.global_position = door * Vector3(0, 2.2, 1.0)
	# The bright crack round the door itself.
	for side in [-1.0, 1.0]:
		var crack := _glow(Vector3(0.08, 2.8, 0.08), BEACON, 4.0)
		level.add_child(crack)
		crack.global_position = door * Vector3(side * 1.45, 1.4, 0.3)
	var sill := _glow(Vector3(2.9, 0.06, 0.08), BEACON, 4.0)
	level.add_child(sill)
	sill.global_position = door * Vector3(0, 0.05, 0.3)


static func _glint(chest: Chest) -> void:
	var light := _light(GLINT, 0.9, 3.5)
	light.name = "Glint"
	chest.add_child(light)
	light.position = Vector3(0, 0.9, 0)


## Cool air and a little light on the far side of a barred grate: there's a way round to it.
static func _draught(bar: ShortcutBar) -> void:
	var light := _light(DRAUGHT, 0.7, 3.2)
	light.name = "Draught"
	bar.add_child(light)
	light.global_position = bar.global_position + bar.outward * 1.4 + Vector3.UP * 0.7


static func _light(color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	Graphics.dress_light(light)
	return light


static func _glow(size: Vector3, color: Color, energy: float) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh
