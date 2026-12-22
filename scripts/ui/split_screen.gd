class_name SplitScreen
extends Control
## Sharing a screen: each player's own view of the same world, with their own HUD over it.
## Two players sit side by side; three or four take a corner each.

const SMALLEST := 0.7            ## a pane's HUD shrinks with it, but no smaller than this

var level: NodeLevel
## The main HUD: the panes show and hide along with it, as menus come and go.
var hud: Hud
var huds: Array[Hud] = []
var _boxes: Array[SubViewportContainer] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_lay_out)


func _process(_delta: float) -> void:
	if _boxes.is_empty():
		if level.ready_to_play and not level.players.is_empty():
			_build()
		return
	for pane in huds:
		pane.visible = hud == null or hud.visible


## The players changed: a fresh pane each. Cameras move across before the old panes go.
func rebuild() -> void:
	_build()


## Down to one player: the camera goes back to the main screen, and the panes go.
func dissolve() -> void:
	for p in level.players:
		if p.seat.is_remote():
			continue
		if is_instance_valid(p.camera) and p.camera.get_parent() != p:
			p.camera.reparent(p)
			p.camera.camera.make_current()
	queue_free()


func _build() -> void:
	var old := _boxes.duplicate()
	_boxes.clear()
	huds.clear()
	var root := get_viewport()
	for p in level.players:
		if p.seat.is_remote():
			continue  # online players see their own screens
		var box := SubViewportContainer.new()
		box.stretch = true
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(box)
		var view := SubViewport.new()
		view.size_2d_override_stretch = true
		view.msaa_3d = root.msaa_3d
		view.screen_space_aa = root.screen_space_aa
		view.positional_shadow_atlas_size = root.positional_shadow_atlas_size
		box.add_child(view)
		# The camera has to live in the pane it draws into. It goes on following its hero from there.
		p.camera.reparent(view)
		p.camera.camera.make_current()
		var pane := Hud.new()
		pane.level = level
		pane.player = p
		pane.process_mode = Node.PROCESS_MODE_PAUSABLE
		view.add_child(pane)
		huds.append(pane)
		_boxes.append(box)
	for box in old:
		box.queue_free()
	_lay_out()


func _lay_out() -> void:
	var n := _boxes.size()
	if n == 0:
		return
	var whole := size
	var cell := Vector2(whole.x / 2.0, whole.y) if n == 2 else (whole / 2.0 if n > 2 else whole)
	for i in n:
		var box := _boxes[i]
		box.position = Vector2(cell.x * (i % 2), cell.y * floori(i / 2.0)) if n > 1 else Vector2.ZERO
		box.size = cell
		var view: SubViewport = box.get_child(0)
		# The HUD is laid out for the whole screen: give it a canvas a little larger than the pane.
		var shrink := clampf(sqrt(cell.x * cell.y / (whole.x * whole.y)), SMALLEST, 1.0)
		view.size_2d_override = Vector2i(cell / shrink)
