class_name MenuScreen
extends Control
## Title, pause, end-of-run and controls: a heading, some lines, some buttons.

var heading := ""
var lines: Array[String] = []
## [[label, Callable]]
var buttons: Array = []
var dim := 1.0
var _column := VBoxContainer.new()


static func create(p_heading: String, p_lines: Array[String], p_buttons: Array, p_dim := 1.0) -> MenuScreen:
	var m := MenuScreen.new()
	m.heading = p_heading
	m.lines = p_lines
	m.buttons = p_buttons
	m.dim = p_dim
	return m


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_column.add_theme_constant_override("separation", 10)
	add_child(_column)
	for entry: Array in buttons:
		_column.add_child(Ui.menu_button(entry[0], entry[1]))
	if _column.get_child_count() > 0:
		(_column.get_child(0) as Button).grab_focus.call_deferred()


func _process(_delta: float) -> void:
	_column.position = Vector2(size.x * 0.12, size.y * 0.3 + lines.size() * 29.0)
	queue_redraw()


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
