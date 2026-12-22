class_name DungeonDoor
extends Interactable
## The arched double doors at either end of a node.
##   EXIT      iron-bound, cold light: on to the next node.
##   ENTRANCE  old oak, lantern-lit: back the way you came, even mid-fight, for Tension.
## The node's origin is where you stand to use it; the doorway itself is SET_BACK behind.

enum Kind { EXIT, ENTRANCE }

const SET_BACK := 0.9
const HALF_WIDTH := 1.12         ## of the arched opening
const SPRING := 1.55             ## height where the arch starts to curve
const PLANKS := 5                ## per leaf

var kind := Kind.EXIT
var level: NodeLevel

var _leaves: Array[Node3D] = []
var _back := Node3D.new()


func _build() -> void:
	var exit := kind == Kind.EXIT
	radius = 2.6 if exit else 1.35
	hold_seconds = 1.0 if exit else 1.2
	_back.position.z = -SET_BACK
	add_child(_back)
	_build_solid()
	_build_stone()
	for side: float in [-1.0, 1.0]:
		_leaves.append(_build_leaf(side, exit))
	if exit:
		_build_bloom()
	else:
		_build_lantern()
	var light := OmniLight3D.new()
	light.light_color = Color("7fa8c9") if exit else Color("ffb05c")
	light.light_energy = 2.2 if exit else 1.3
	light.omni_range = 5.0
	light.position = Vector3(0, 2.75, 1.5) if exit else Vector3(1.75, 1.9, 1.15)
	_back.add_child(light)


func prompt_for(hero: Fighter) -> String:
	var clear := level.enemies_left() == 0
	if kind == Kind.EXIT and Tension.fighting and not Tension.only_the_nemesis:
		return "Can't go on mid-fight. Lose them, finish it, or fall back."
	var staying := level.staying_inside(hero)
	if not staying.is_empty():
		return "Hold to get out. Still inside: %s" % ", ".join(staying.map(func(h: Fighter) -> String: return h.display_name))
	if kind == Kind.ENTRANCE:
		return "Hold to go back the way you came" if clear else "Hold to retreat (Tension +%d)" % int(Tension.RETREAT)
	return "Hold to move on" if clear else "Hold to slip through (node stays unsafe)"


func use(hero: Fighter) -> void:
	if not enabled or (kind == Kind.EXIT and Tension.fighting and not Tension.only_the_nemesis):
		return
	enabled = false
	Sfx.play("block", self, -14.0)
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var seconds := 0.8 if kind == Kind.EXIT else 0.45
	for i in 2:
		tween.tween_property(_leaves[i], "rotation:y", deg_to_rad(-78.0 if i == 0 else 78.0), seconds)
	tween.chain().tween_callback(_step_out.bind(hero))


## With others still in there the door shuts again, and can be used again.
func _step_out(hero: Fighter) -> void:
	if hero.is_up() and level.go_out(hero, kind == Kind.EXIT):
		return
	enabled = true
	var tween := create_tween().set_parallel()
	for leaf in _leaves:
		tween.tween_property(leaf, "rotation:y", 0.0, 0.5)


# --- Greybox carpentry. Swap this for a model by replacing everything below. ---

func _build_solid() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.1, 3.1, 0.45)
	shape.shape = box
	shape.position = Vector3(0, 1.5, 0.25)
	body.add_child(shape)
	_back.add_child(body)


## A wall with an arch cut through it, dressed with jambs, voussoirs and a step.
func _build_stone() -> void:
	var wall: Material = load("res://materials/wall.tres")
	var dressed := _surface(Color("6a6663"), 0.0, 0.8)
	var cut := CSGCombiner3D.new()
	_back.add_child(cut)
	var slab := CSGBox3D.new()
	slab.size = Vector3(3.0, 3.0, 0.4)
	slab.position = Vector3(0, 1.5, 0.22)
	slab.material = wall
	cut.add_child(slab)
	var lower := CSGBox3D.new()
	lower.operation = CSGShape3D.OPERATION_SUBTRACTION
	lower.size = Vector3(HALF_WIDTH * 2.0, SPRING * 2.0, 1.0)
	lower.position = Vector3(0, 0, 0.22)
	lower.material = wall
	cut.add_child(lower)
	var upper := CSGCylinder3D.new()
	upper.operation = CSGShape3D.OPERATION_SUBTRACTION
	upper.radius = HALF_WIDTH
	upper.height = 1.0
	upper.sides = 32
	upper.position = Vector3(0, SPRING, 0.22)
	upper.rotation.x = PI / 2.0
	upper.material = wall
	cut.add_child(upper)
	# Darkness beyond.
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color.BLACK
	_part(_back, Vector3(2.9, 2.9, 0.02), Vector3(0, 1.45, 0.02), dark)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var wide := 0.3 if i % 2 == 0 else 0.24
			_part(_back, Vector3(wide, SPRING / 4.0 - 0.015, 0.34), Vector3(side * (HALF_WIDTH + wide * 0.5), SPRING * (i + 0.5) / 4.0, 0.42), dressed)
	for i in 11:
		var angle := PI * (i + 0.5) / 11.0
		var key := i == 5
		var stone := _part(_back, Vector3(0.42 if key else 0.3, 0.3, 0.42 if key else 0.34),
			Vector3(cos(angle) * (HALF_WIDTH + 0.16), SPRING + sin(angle) * (HALF_WIDTH + 0.16), 0.44), dressed)
		stone.rotation.z = angle
	_part(_back, Vector3(2.7, 0.07, 0.75), Vector3(0, 0.035, 0.55), dressed)


## One leaf, hinged at its outer edge, its planks cut to follow the arch.
func _build_leaf(side: float, exit: bool) -> Node3D:
	var hinge := Node3D.new()
	hinge.position = Vector3(side * HALF_WIDTH, 0, 0.3)
	_back.add_child(hinge)
	var iron := _surface(Color("3a3d42"), 0.75, 0.45)
	var plank_width := HALF_WIDTH / PLANKS
	for i in PLANKS:
		var x := HALF_WIDTH - plank_width * (i + 0.5)        # from the centre of the doorway
		# Cut to the plank's inner edge, so the arch stones hide the step and no gap shows.
		var reach := maxf(x - plank_width * 0.5, 0.0)
		var top := SPRING + sqrt(maxf(HALF_WIDTH * HALF_WIDTH - reach * reach, 0.0))
		var tone := (Color("1d1a1f") if exit else Color("5d422b")).lightened(0.05 * float((i * 7) % 3))
		_part(hinge, Vector3(plank_width - 0.012, top - 0.08, 0.09), Vector3(side * (x - HALF_WIDTH), 0.08 + (top - 0.08) * 0.5, 0), _surface(tone, 0.0, 0.85))
	for y: float in ([0.4, 1.0, 1.6] if exit else [0.45, 1.55]):
		_part(hinge, Vector3(HALF_WIDTH - 0.06, 0.11, 0.025), Vector3(-side * HALF_WIDTH * 0.5, y, 0.055), iron)
		for i in 4:
			_part(hinge, Vector3(0.045, 0.045, 0.03), Vector3(-side * HALF_WIDTH * (0.16 + 0.23 * i), y, 0.075), iron)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.07
	torus.outer_radius = 0.1
	ring.mesh = torus
	ring.material_override = _surface(Color("8d7a4a"), 0.85, 0.35)
	ring.position = Vector3(-side * (HALF_WIDTH - 0.16), 1.15, 0.09)
	ring.rotation.x = PI / 2.0
	hinge.add_child(ring)
	return hinge


## The Bloom has taken the keystone over the way down.
func _build_bloom() -> void:
	var petal := _surface(Color("7a3fa6"), 0.0, 0.6)
	petal.emission_enabled = true
	petal.emission = Color("7a3fa6")
	petal.emission_energy_multiplier = 1.4
	var flower := Node3D.new()
	flower.position = Vector3(0, SPRING + HALF_WIDTH + 0.17, 0.68)
	_back.add_child(flower)
	for i in 6:
		var leaf := _part(flower, Vector3(0.09, 0.2, 0.03), Vector3.ZERO, petal)
		leaf.rotation.z = TAU * i / 6.0
		leaf.position = leaf.basis.y * 0.13
	_part(flower, Vector3(0.1, 0.1, 0.06), Vector3(0, 0, 0.02), _surface(Color("17101c"), 0.0, 0.5))


func _build_lantern() -> void:
	var iron := _surface(Color("3a3d42"), 0.75, 0.45)
	var flame := _surface(Color("ffb05c"), 0.0, 0.5)
	flame.emission_enabled = true
	flame.emission = Color("ffb05c")
	flame.emission_energy_multiplier = 3.0
	var spot := Vector3(1.4, 1.95, 0.75)
	_part(_back, Vector3(0.05, 0.05, 0.4), spot + Vector3(0, 0.24, -0.16), iron)
	_part(_back, Vector3(0.1, 0.18, 0.1), spot, flame)
	for y: float in [-0.12, 0.12]:
		_part(_back, Vector3(0.18, 0.04, 0.18), spot + Vector3(0, y, 0), iron)


func _part(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	mesh.material_override = material
	parent.add_child(mesh)
	return mesh


func _surface(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m
