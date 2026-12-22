class_name JoinScreen
extends Control
## The host's address and port, typed in, then Join.

signal joining(address: String, port: int)
signal back

static var last_address := "127.0.0.1"

var _address := LineEdit.new()
var _port := LineEdit.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.position = Vector2(size.x * 0.12, size.y * 0.32)
	column.custom_minimum_size = Vector2(460, 0)
	add_child(column)
	for pair: Array in [["The host's address", _address, last_address], ["Port", _port, str(Net.PORT)]]:
		var label := Label.new()
		label.text = pair[0]
		label.add_theme_font_override("font", Ui.font())
		label.add_theme_font_size_override("font_size", 20)
		label.add_theme_color_override("font_color", Color(Ui.BONE, 0.75))
		column.add_child(label)
		var field: LineEdit = pair[1]
		field.text = pair[2]
		field.custom_minimum_size = Vector2(460, 48)
		field.add_theme_font_override("font", Ui.font())
		field.add_theme_font_size_override("font_size", 24)
		field.text_submitted.connect(func(_t: String) -> void: _join())
		column.add_child(field)
	column.add_child(Ui.menu_button("Join", _join))
	column.add_child(Ui.menu_button("Back", func() -> void: back.emit()))
	_address.grab_focus()
	resized.connect(func() -> void: column.position = Vector2(size.x * 0.12, size.y * 0.32))


func _join() -> void:
	last_address = _address.text.strip_edges()
	joining.emit(last_address, int(_port.text) if _port.text.is_valid_int() else Net.PORT)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05))
	Ui.text(self, Vector2(size.x * 0.12, size.y * 0.16), "Join a game", 54, Ui.BONE)
	Ui.text(self, Vector2(size.x * 0.12, size.y * 0.16 + 52), "Ask the host for their address. On the same network it's their local one; over the internet, their public one.", 20, Color(Ui.BONE, 0.75))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back.emit()
