class_name PlayersScreen
extends Control
## Who's playing: each controller, or the keyboard, takes a seat with its own button.
## A or Enter joins. B or Esc gives up your own seat, or goes back if nobody else has one. The first to
## join is the host: Start or Enter from them begins, and X or Backspace takes out the last to join. The
## mouse can take anyone out, and go back. Two or more players share the screen.

signal done
## Back out: the seats stay as they were before this screen.
signal cancelled

const MAX := 4

var devices: Array[int] = []
var _removes: Array[Button] = []
var _back: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for seat in Controls.local_seats():
		if seat.device != Seat.ANY:
			devices.append(seat.device)
	for i in MAX:
		_removes.append(_mouse_button("Remove", remove.bind(i)))
	_back = _mouse_button("Back", _cancel)


## For the mouse only: every other button on this screen means something about the seat of whoever pressed it.
func _mouse_button(text: String, action: Callable) -> Button:
	var b := Ui.menu_button(text, action)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(130, 54)
	add_child(b)
	return b


func remove(i: int) -> void:
	if i >= 0 and i < devices.size():
		devices.remove_at(i)
		Sfx.play("tick")


func _cancel() -> void:
	Sfx.play("tick")
	cancelled.emit()


func _input(event: InputEvent) -> void:
	var device := -99
	var joining := false
	var leaving := false
	var starting := false
	var removing := false
	if event is InputEventKey and event.pressed and not event.echo:
		device = Seat.KEYBOARD
		joining = event.physical_keycode in [KEY_ENTER, KEY_E, KEY_SPACE]
		leaving = event.physical_keycode == KEY_ESCAPE
		starting = event.physical_keycode == KEY_ENTER
		removing = event.physical_keycode in [KEY_BACKSPACE, KEY_DELETE]
	elif event is InputEventJoypadButton and event.pressed:
		device = event.device
		joining = event.button_index == JOY_BUTTON_A
		leaving = event.button_index == JOY_BUTTON_B
		starting = event.button_index == JOY_BUTTON_START
		removing = event.button_index == JOY_BUTTON_X
	else:
		return
	get_viewport().set_input_as_handled()
	var host := not devices.is_empty() and devices[0] == device
	if starting and host:
		_finish()
	elif joining and not device in devices and devices.size() < MAX:
		devices.append(device)
		Sfx.play("tick")
	elif removing and host and devices.size() > 1:
		remove(devices.size() - 1)
	elif leaving and device in devices and devices.size() > 1:
		remove(devices.find(device))
	elif leaving:
		_cancel()
	queue_redraw()


func _finish() -> void:
	Controls.set_seats(devices)
	done.emit()


static func device_name(device: int) -> String:
	if device == Seat.KEYBOARD:
		return "Keyboard and mouse"
	var name := Input.get_joy_name(device)
	return "Controller %d%s" % [device + 1, (": " + name) if not name.is_empty() else ""]


func _process(_delta: float) -> void:
	for i in _removes.size():
		_removes[i].visible = i < devices.size()
		_removes[i].position = Vector2(size.x * 0.12 + 736, size.y * 0.42 + i * 64 - 38)
	_back.position = Vector2(size.x * 0.12, size.y * 0.42 + MAX * 64 - 14)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05))
	var x := size.x * 0.12
	Ui.text(self, Vector2(x, size.y * 0.16), "Who's playing?", 54, Ui.BONE)
	var lines := [
		"Press A on a controller, or Enter on the keyboard, to take a seat. B or Esc gives up your own.",
		"Player 1 is the host: the menus and the cards between places are theirs to choose.",
		"Two or more of you share the screen, a corner each. Heroes nobody holds fight alongside you.",
	]
	for i in lines.size():
		Ui.text(self, Vector2(x, size.y * 0.16 + 52 + i * 29), lines[i], 20, Color(Ui.BONE, 0.75))
	for i in MAX:
		var at := Vector2(x, size.y * 0.42 + i * 64)
		var taken := i < devices.size()
		draw_rect(Rect2(at - Vector2(0, 38), Vector2(720, 54)), Color(0, 0, 0, 0.5) if taken else Color(0, 0, 0, 0.25))
		if taken:
			draw_rect(Rect2(at - Vector2(0, 38), Vector2(4, 54)), Color("d8b65a"))
		Ui.text(self, at + Vector2(20, -4), "Player %d" % (i + 1), 24, Color("d8b65a") if taken else Color(Ui.BONE, 0.3))
		Ui.text(self, at + Vector2(180, -4), device_name(devices[i]) + ("   (host)" if i == 0 else "") if taken else "press A to join", 22, Ui.BONE if taken else Color(Ui.BONE, 0.3))
	var foot := "Esc or B: back"
	if devices.size() == 1:
		foot = "Host: Start or Enter to begin        Esc or B: back"
	elif devices.size() > 1:
		foot = "Host: Start or Enter to begin, X or Backspace to take out Player %d        Esc or B: give up your seat" % devices.size()
	Ui.text(self, Vector2(x, size.y - 50), foot, 20, Color(Ui.BONE, 0.6))
