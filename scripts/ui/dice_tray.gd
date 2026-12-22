class_name DiceTray
extends Control
## Out of a fight, the dice are real and you see them: a tray, the dice tumbling in, then each roll's
## numbers, its total and whether it beat the target. It shows Journey.pending, the checks made since it
## last showed. Any button skips the tumbling, then closes it.
##
## A menu waiting underneath doesn't hear the presses meant for this. The game is paused under a menu, and
## so is physics, so the dice move on a small bounce of their own, not the physics engine.

signal closed

## How many are on screen: menus don't take Back while one is.
static var up := 0

const TRAY := Vector2(3.4, 2.0)           ## inside, in metres
const SIZE := 0.26                        ## a die's radius
const GRAVITY := 14.0
const COLORS: Array[Color] = [Color("e8dcc0"), Color("b8463c"), Color("4a7ab0"), Color("5f9a52"), Color("c99a3a"), Color("8a5ab0")]
const PASS := Color("9fc08a")
const FAIL := Color("c2452d")
const GOLD := Color("d8b65a")
const MIN_SECONDS := 0.4                  ## a press sooner than this is the one that made the menu

var rolls: Array = []

var _view := SubViewport.new()
var _dice: Array[Dictionary] = []
var _time := 0.0
var _settled := false
var _held := false
var _rng := RandomNumberGenerator.new()
## Shapes by sides: {points: PackedVector3Array, faces: [[a, b, c, normal]], rest: centre height face down}.
static var _shapes := {}


static func show_pending(parent: Node) -> DiceTray:
	if Journey.pending.is_empty():
		return null
	var tray := DiceTray.new()
	tray.rolls = Journey.pending.duplicate()
	Journey.pending.clear()
	parent.add_child(tray)
	return tray


func _ready() -> void:
	up += 1
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.randomize()
	var box := SubViewportContainer.new()
	box.stretch = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_view.own_world_3d = true
	_view.size = Vector2i(760, 430)
	_view.msaa_3d = Viewport.MSAA_4X
	box.add_child(_view)
	_build_tray()
	var dealt := 0
	for i in rolls.size():
		var roll: Dictionary = rolls[i]
		for die: Array in roll.dice:
			_throw(absi(die[0]), int(die[1]), bool(die[2]), COLORS[i % COLORS.size()], dealt)
			dealt += 1


func _exit_tree() -> void:
	up -= 1


func _build_tray() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("120e0c")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8a7a68")
	env.environment.ambient_light_energy = 0.5
	_view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-60.0), deg_to_rad(25.0), 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	_view.add_child(sun)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.2, 0.4)
	lamp.light_color = Color("ffcf8a")
	lamp.light_energy = 1.4
	lamp.omni_range = 5.0
	_view.add_child(lamp)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 3.3, 2.35)
	cam.fov = 50.0
	_view.add_child(cam)
	cam.look_at(Vector3(0, 0, 0.15))
	_slab(Vector3(TRAY.x, 0.1, TRAY.y), Vector3(0, -0.05, 0), Color("2f4a32"))  # the felt
	var wood := Color("5a3a22")
	_slab(Vector3(TRAY.x + 0.4, 0.4, 0.2), Vector3(0, 0.1, -TRAY.y / 2 - 0.1), wood)
	_slab(Vector3(TRAY.x + 0.4, 0.4, 0.2), Vector3(0, 0.1, TRAY.y / 2 + 0.1), wood)
	_slab(Vector3(0.2, 0.4, TRAY.y), Vector3(-TRAY.x / 2 - 0.1, 0.1, 0), wood)
	_slab(Vector3(0.2, 0.4, TRAY.y), Vector3(TRAY.x / 2 + 0.1, 0.1, 0), wood)


func _slab(size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	mesh.material_override = mat
	_view.add_child(mesh)


# --- Dice ---

func _throw(sides: int, value: int, kept: bool, color: Color, index: int) -> void:
	var shape := _shape(sides)
	var mesh := MeshInstance3D.new()
	mesh.mesh = _mesh_for(shape)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.35
	mat.metallic = 0.1
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	var body := Node3D.new()
	body.add_child(mesh)
	_view.add_child(body)
	var lane := (index % 4) * 0.4 - 0.6
	body.position = Vector3(-TRAY.x / 2 + 0.3, 0.9 + _rng.randf() * 0.4, lane + _rng.randf_range(-0.1, 0.1))
	body.rotation = Vector3(_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU)
	var label := Label3D.new()
	label.text = str(value)
	label.font = Ui.font()
	label.font_size = 96
	label.pixel_size = 0.004
	label.outline_size = 24
	label.modulate = Color.WHITE if kept else Color(1, 1, 1, 0.45)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.visible = false
	_view.add_child(label)
	_dice.append({"body": body, "mat": mat, "label": label, "shape": shape, "kept": kept,
		"velocity": Vector3(_rng.randf_range(3.5, 5.0), 0.0, _rng.randf_range(-1.0, 1.0)),
		"spin": Vector3(_rng.randf_range(-14, 14), _rng.randf_range(-14, 14), _rng.randf_range(-14, 14)), "rest": false})


func _process(delta: float) -> void:
	_time += delta
	if not _settled:
		var moving := false
		for die in _dice:
			if not die.rest:
				_tumble(die, minf(delta, 0.033))
				moving = moving or not die.rest
		if not moving or _time > 3.5:
			_settle()
	queue_redraw()


## One step of falling, bouncing off the felt and the walls, and spinning down.
func _tumble(die: Dictionary, delta: float) -> void:
	var body: Node3D = die.body
	die.velocity.y -= GRAVITY * delta
	body.position += die.velocity * delta
	body.rotate(die.spin.normalized() if die.spin.length() > 0.01 else Vector3.UP, die.spin.length() * delta)
	var floor_y: float = die.shape.rest
	if body.position.y < floor_y:
		body.position.y = floor_y
		if die.velocity.y < -1.2:
			die.velocity.y *= -0.42
			die.spin *= 0.7
		else:
			die.velocity.y = 0.0
		die.velocity.x *= 0.82
		die.velocity.z *= 0.82
		die.spin *= 0.9
	for axis in [0, 2]:
		var half: float = (TRAY.x if axis == 0 else TRAY.y) / 2 - SIZE
		if absf(body.position[axis]) > half:
			body.position[axis] = signf(body.position[axis]) * half
			die.velocity[axis] *= -0.5
			die.spin *= 0.8
	if body.position.y <= floor_y + 0.001 and Vector2(die.velocity.x, die.velocity.z).length() < 0.15 and absf(die.velocity.y) < 0.1:
		die.rest = true


## Everything down: each die falls flat on its nearest face, and shows its number.
func _settle() -> void:
	_settled = true
	_time = maxf(_time, 0.0)
	for die in _dice:
		var body: Node3D = die.body
		var basis := body.global_transform.basis.orthonormalized()
		var best := Vector3.DOWN
		var lowest := INF
		for face: Array in die.shape.faces:
			var n: Vector3 = (basis * (face[3] as Vector3)).normalized()
			if n.y < lowest:
				lowest = n.y
				best = n
		var turn := Quaternion(best, Vector3.DOWN) if best.dot(Vector3.DOWN) > -0.999 else Quaternion(Vector3.RIGHT, PI)
		var flat := Basis(turn) * basis
		var at := Vector3(body.position.x, die.shape.rest, body.position.z)
		var tween := create_tween().set_parallel()
		tween.tween_property(body, "quaternion", flat.get_rotation_quaternion(), 0.18)
		tween.tween_property(body, "position", at, 0.18)
		var label: Label3D = die.label
		label.position = at + Vector3(0, SIZE + 0.28, 0)
		label.visible = true
		if not die.kept:
			(die.mat as StandardMaterial3D).albedo_color = (die.mat as StandardMaterial3D).albedo_color.darkened(0.55)


# --- Input: everything meant for the menu underneath stops here ---

func _input(event: InputEvent) -> void:
	var press := event.is_action("ui_accept") or event.is_action("ui_cancel") or event.is_action("interact") \
		or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
	if event is InputEventMouseMotion or event is InputEventJoypadMotion:
		return
	get_viewport().set_input_as_handled()
	if not press:
		return
	if event.is_pressed():
		_held = _time >= MIN_SECONDS
	elif _held:
		_held = false
		if not _settled:
			for die in _dice:
				die.rest = true
			_settle()
		else:
			closed.emit()
			queue_free()


# --- Drawing ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	var box := get_child(0) as Control
	var area := Vector2(760, 430)
	box.position = Vector2((size.x - area.x) / 2, maxf(40.0, size.y * 0.5 - area.y + 30))
	box.size = area
	var y := box.position.y + area.y + 44
	for i in rolls.size():
		var roll: Dictionary = rolls[i]
		var color := COLORS[i % COLORS.size()]
		Ui.text(self, Vector2(size.x / 2, y), roll.label, 22, color, Ui.CENTER)
		if _settled:
			var parts := PackedStringArray()
			for die: Array in roll.dice:
				var sides: int = die[0]
				var piece := "%sd%d %d" % ["-" if sides < 0 else "", absi(sides), die[1]]
				parts.append(piece if die[2] else "(%s)" % piece)
			if roll.flat != 0:
				parts.append("%+d" % roll.flat)
			var line := "  ".join(parts) + "  =  %d" % roll.total
			var verdict := ""
			if int(roll.dc) > 0:
				verdict = "   vs %d   %s" % [roll.dc, "Success" if roll.total >= roll.dc else "Failure"]
			Ui.text(self, Vector2(size.x / 2, y + 30), line + verdict, 22,
				GOLD if int(roll.dc) <= 0 else (PASS if roll.total >= roll.dc else FAIL), Ui.CENTER)
		y += 68
	Ui.text(self, Vector2(size.x / 2, minf(y + 6, size.y - 24)), "[A / Enter] %s" % ("Go on" if _settled else "Skip"), 18, Color(Ui.BONE, 0.6), Ui.CENTER)


# --- Shapes ---

static func _shape(sides: int) -> Dictionary:
	if _shapes.has(sides):
		return _shapes[sides]
	var phi := (1.0 + sqrt(5.0)) / 2.0
	var pts := PackedVector3Array()
	match sides:
		4:
			for p in [Vector3(1, 1, 1), Vector3(1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, 1)]:
				pts.append(p)
		6:
			for x in [-1, 1]:
				for y in [-1, 1]:
					for z in [-1, 1]:
						pts.append(Vector3(x, y, z))
		8:
			for p in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
				pts.append(p)
		10:
			pts.append(Vector3(0, 1, 0))
			pts.append(Vector3(0, -1, 0))
			for k in 10:
				var a := k * TAU / 10.0
				pts.append(Vector3(cos(a), 0.11 if k % 2 == 0 else -0.11, sin(a)))
		12:
			for x in [-1, 1]:
				for y in [-1, 1]:
					for z in [-1, 1]:
						pts.append(Vector3(x, y, z))
			for a in [-1, 1]:
				for b in [-1, 1]:
					pts.append(Vector3(0, a / phi, b * phi))
					pts.append(Vector3(a / phi, b * phi, 0))
					pts.append(Vector3(a * phi, 0, b / phi))
		_:  # a d20, and anything odd
			for a in [-1, 1]:
				for b in [-1, 1]:
					pts.append(Vector3(0, a, b * phi))
					pts.append(Vector3(a, b * phi, 0))
					pts.append(Vector3(a * phi, 0, b))
	var biggest := 0.0
	for p in pts:
		biggest = maxf(biggest, p.length())
	for i in pts.size():
		pts[i] = pts[i] / biggest * SIZE
	var faces := _hull(pts)
	var rest := INF
	for face: Array in faces:
		rest = minf(rest, absf((face[3] as Vector3).dot(pts[face[0]])))
	_shapes[sides] = {"points": pts, "faces": faces, "rest": rest}
	return _shapes[sides]


## Every triangle whose plane has all the points on one side: the hull, with coplanar faces as overlapping
## triangles of the same plane. Fine for a few dozen points.
static func _hull(pts: PackedVector3Array) -> Array:
	var out: Array = []
	var n := pts.size()
	for i in n:
		for j in range(i + 1, n):
			for k in range(j + 1, n):
				var normal := (pts[j] - pts[i]).cross(pts[k] - pts[i])
				if normal.length() < 1e-6:
					continue
				normal = normal.normalized()
				var above := false
				var below := false
				for m in n:
					var d := normal.dot(pts[m] - pts[i])
					above = above or d > 1e-4
					below = below or d < -1e-4
				if above and below:
					continue
				if above:  # the points are on its far side: face it outwards
					out.append([i, k, j, -normal])
				else:
					out.append([i, j, k, normal])
	return out


static func _mesh_for(shape: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: PackedVector3Array = shape.points
	for face: Array in shape.faces:
		st.set_normal(face[3])
		for idx: int in [face[0], face[1], face[2]]:
			st.add_vertex(pts[idx])
	return st.commit()
