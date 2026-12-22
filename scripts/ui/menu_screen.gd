class_name MenuScreen
extends Control
## Title, pause, end-of-run and controls: a heading, some lines, some buttons.
## B / Esc runs `back`, if the screen has one.

var heading := ""
var lines: Array[String] = []
## [[label, Callable]]
var buttons: Array = []
var dim := 1.0
var back := Callable()
## The button that starts focused: a list rebuilt after a press keeps its place.
var focus := 0
var _column: VBoxContainer
## Long lists (your saved characters) scroll with the focus.
var _scroll: ScrollContainer
var _back_held := false
## The press that opened this screen must not also close it.
var _stale_press := false


static func create(p_heading: String, p_lines: Array[String], p_buttons: Array, p_back := Callable(), p_dim := 1.0) -> MenuScreen:
	var m := MenuScreen.new()
	m.heading = p_heading
	m.lines = p_lines
	m.buttons = p_buttons
	m.back = p_back
	m.dim = p_dim
	return m


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_stale_press = _back_pressed()
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_scroll.add_child(_column)
	for entry: Array in buttons:
		_column.add_child(Ui.menu_button(entry[0], entry[1]))
	if _column.get_child_count() > 0:
		(_column.get_child(mini(focus, _column.get_child_count() - 1)) as Button).grab_focus()


## Which button has the focus, or -1.
func focused() -> int:
	if _column == null:
		return -1
	var owner := get_viewport().gui_get_focus_owner()
	return owner.get_index() if owner and owner.get_parent() == _column else -1


func show_focus(i: int) -> void:
	focus = i
	if _column and i >= 0 and i < _column.get_child_count():
		(_column.get_child(i) as Button).grab_focus()


func _process(_delta: float) -> void:
	_scroll.position = Vector2(size.x * 0.12, size.y * 0.3 + lines.size() * 29.0)
	_scroll.size = Vector2(460, size.y - _scroll.position.y - 70)
	queue_redraw()
	_check_back()


func _back_pressed() -> bool:
	return Input.is_action_pressed("ui_cancel") or Input.is_action_just_pressed("ui_cancel")


## Acts on release, like the buttons do, so the same press can't reach whatever comes next
## (a dodge after resuming, or the node chart's own B).
func _check_back() -> void:
	var pressed := _back_pressed()
	if DiceTray.up > 0:
		_stale_press = true  # the dice have this press, and its release
		return
	if _stale_press:
		_stale_press = pressed
	elif pressed:
		_back_held = true
	elif _back_held:
		_back_held = false
		if back.is_valid() and not is_queued_for_deletion():
			Sfx.play("tick")
			back.call()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.045, dim))
	var x := size.x * 0.12
	Ui.text(self, Vector2(x, size.y * 0.2), heading, 64, Ui.BONE)
	var y := size.y * 0.2 + 52
	for line in lines:
		# "key | meaning" lines become two columns.
		var parts := line.split(" | ")
		Ui.text(self, Vector2(x, y), parts[0], 20, Color("d8b65a") if parts.size() > 1 else Color(Ui.BONE, 0.8))
		if parts.size() > 1:
			Ui.text(self, Vector2(x + 330, y), parts[1], 20, Color(Ui.BONE, 0.85))
		y += 29
	if back.is_valid():
		Ui.text(self, Vector2(x, size.y - 40), "[%s]  Back" % ("B" if Controls.using_pad else "Esc"), 19, Color(Ui.BONE, 0.6))
