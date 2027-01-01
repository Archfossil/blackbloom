extends Node
## Every binding in the game, in one table. Edit BINDINGS to rebind.
## Controller layout (Xbox names):
##   LT lock-on | RT heavy | RB light | LB ability modifier
##   X special 1 | Y special 2 (a caster's cantrip; LB + Y the next) | A dodge, or interact when unlocked and prompted
##   B pressed: next target, while locked on. B held: the D-Pad gives the party orders
##   LB + B held: the D-Pad picks who they are for, down for everyone
##   D-Pad 4 abilities, LB + D-Pad 4 more | L3 sprint | R3 crouch, LB + R3 torch or lantern (hold: douse) | View swap hero | Menu pause

signal device_changed(using_pad: bool)
## A seat's controller was unplugged, or ran flat; and came back.
signal seat_dropped(seat: Seat)
signal seat_returned(seat: Seat)

## action: [keyboard/mouse events, pad button or -1, pad axis as [axis, sign] or [], kb label, pad label]
const BINDINGS := {
	"move_left": [[KEY_A], -1, [JOY_AXIS_LEFT_X, -1.0], "A", "LS"],
	"move_right": [[KEY_D], -1, [JOY_AXIS_LEFT_X, 1.0], "D", "LS"],
	"move_forward": [[KEY_W], -1, [JOY_AXIS_LEFT_Y, -1.0], "W", "LS"],
	"move_back": [[KEY_S], -1, [JOY_AXIS_LEFT_Y, 1.0], "S", "LS"],
	"aim_left": [[KEY_LEFT], -1, [JOY_AXIS_RIGHT_X, -1.0], "Left", "RS"],
	"aim_right": [[KEY_RIGHT], -1, [JOY_AXIS_RIGHT_X, 1.0], "Right", "RS"],
	"aim_up": [[KEY_UP], -1, [JOY_AXIS_RIGHT_Y, -1.0], "Up", "RS"],
	"aim_down": [[KEY_DOWN], -1, [JOY_AXIS_RIGHT_Y, 1.0], "Down", "RS"],
	"lock_on": [[], -1, [JOY_AXIS_TRIGGER_LEFT, 1.0], "Tab", "LT"],
	"lock_toggle": [[KEY_TAB, -MOUSE_BUTTON_MIDDLE], -1, [], "Tab", "LT"],
	"light": [[-MOUSE_BUTTON_LEFT], JOY_BUTTON_RIGHT_SHOULDER, [], "LMB", "RB"],
	"heavy": [[-MOUSE_BUTTON_RIGHT], -1, [JOY_AXIS_TRIGGER_RIGHT, 1.0], "RMB", "RT"],
	"special_1": [[KEY_Q], JOY_BUTTON_X, [], "Q", "X"],
	"special_2": [[KEY_R], JOY_BUTTON_Y, [], "R", "Y"],
	"dodge": [[KEY_SPACE], JOY_BUTTON_A, [], "Space", "A"],
	"focus": [[KEY_F], JOY_BUTTON_B, [], "F", "B"],
	"back": [[KEY_SPACE], JOY_BUTTON_B, [], "Space", "B"],  # on the chart and in talks
	"interact": [[KEY_E], JOY_BUTTON_A, [], "E", "A"],
	"ability_up": [[KEY_1], JOY_BUTTON_DPAD_UP, [], "1", "D-Up"],
	"ability_right": [[KEY_2], JOY_BUTTON_DPAD_RIGHT, [], "2", "D-Right"],
	"ability_down": [[KEY_3], JOY_BUTTON_DPAD_DOWN, [], "3", "D-Down"],
	"ability_left": [[KEY_4], JOY_BUTTON_DPAD_LEFT, [], "4", "D-Left"],
	"modifier": [[KEY_ALT], JOY_BUTTON_LEFT_SHOULDER, [], "Alt", "LB"],
	"sprint": [[KEY_SHIFT], JOY_BUTTON_LEFT_STICK, [], "Shift", "L3"],
	"crouch": [[KEY_C], JOY_BUTTON_RIGHT_STICK, [], "C", "R3"],
	"light_swap": [[KEY_G], -1, [], "G", "LB+R3"],  # on a pad, crouch with the modifier held
	"swap_hero": [[KEY_V], JOY_BUTTON_BACK, [], "V", "View"],
	"pause": [[KEY_ESCAPE], JOY_BUTTON_START, [], "Esc", "Menu"],
	"open_case": [[KEY_I], -1, [], "I", "LB+View"],  # on a pad, swap heroes with the modifier held
	"road_chart": [[KEY_M], -1, [], "M", "LB+Menu"],  # on a pad, pause with the modifier held
	# In an open backpack.
	"case_up": [[KEY_W, KEY_UP], JOY_BUTTON_DPAD_UP, [JOY_AXIS_LEFT_Y, -1.0], "W", "LS"],
	"case_down": [[KEY_S, KEY_DOWN], JOY_BUTTON_DPAD_DOWN, [JOY_AXIS_LEFT_Y, 1.0], "S", "LS"],
	"case_left": [[KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT, [JOY_AXIS_LEFT_X, -1.0], "A", "LS"],
	"case_right": [[KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, [JOY_AXIS_LEFT_X, 1.0], "D", "LS"],
	"case_grab": [[KEY_E, KEY_ENTER, -MOUSE_BUTTON_LEFT], JOY_BUTTON_A, [], "E", "A"],
	"case_turn": [[KEY_R, -MOUSE_BUTTON_RIGHT], JOY_BUTTON_Y, [], "R", "Y"],
	"case_drop": [[KEY_Q], JOY_BUTTON_X, [], "Q", "X"],
	"case_sort": [[KEY_V], JOY_BUTTON_BACK, [], "V", "View"],
	"case_prev": [[KEY_Z], JOY_BUTTON_LEFT_SHOULDER, [], "Z", "LB"],
	"case_next": [[KEY_C], JOY_BUTTON_RIGHT_SHOULDER, [], "C", "RB"],
	"case_close": [[KEY_ESCAPE, KEY_I], JOY_BUTTON_B, [], "Esc", "B"],
}
const DEADZONES := {"lock_on": 0.35, "heavy": 0.4}
## No controller has this number: a device for events nobody should send.
const NO_PAD := 99
const ABILITY_ACTIONS: Array[String] = ["ability_up", "ability_right", "ability_down", "ability_left"]

var using_pad := false
## false = hold LT to stay locked (For Honor style), true = LT toggles.
var lock_is_toggle := false
var mouse_sensitivity := 0.0028
var stick_sensitivity := 2.8
## Who is playing, and on what. Alone, one seat that answers to anything.
var seats: Array[Seat] = [Seat.new()]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection)
	_bind(-1)
	# Menus must always answer to A and B, whatever the engine defaults are.
	InputMap.action_add_event("ui_accept", _button(JOY_BUTTON_A))
	InputMap.action_add_event("ui_cancel", _button(JOY_BUTTON_B))


## Several players on one screen, one device each: [Seat.KEYBOARD, 0] is the keyboard and the
## first controller. The first seat is the host: menus, cards and pausing answer to them alone.
## Online players' seats stay where they are, after the local ones.
func set_seats(devices: Array[int]) -> void:
	var away := remote_seats()
	seats.clear()
	for device in devices:
		seats.append(Seat.new(device if devices.size() > 1 else Seat.ANY))
	if seats.is_empty():
		seats.append(Seat.new())
	seats.append_array(away)
	hand_menus_to(seats[0].device)


func local_seats() -> Array[Seat]:
	var out: Array[Seat] = []
	out.assign(seats.filter(func(s: Seat) -> bool: return not s.is_remote()))
	return out


func remote_seats() -> Array[Seat]:
	var out: Array[Seat] = []
	out.assign(seats.filter(func(s: Seat) -> bool: return s.is_remote()))
	return out


## Someone online brought these seats, or took them away.
func set_remote_seats(peer: int, count: int) -> void:
	var kept: Array[Seat] = []
	kept.assign(seats.filter(func(s: Seat) -> bool: return not (s.is_remote() and s.peer == peer)))
	seats = kept
	for i in count:
		seats.append(Seat.remote(peer, i))


## Only this device's controller drives the menus: the host's, or for a moment, whoever is
## choosing their own hero. The keyboard always can.
func hand_menus_to(device: int) -> void:
	var pads := -1 if device == Seat.ANY else (device if device >= 0 else NO_PAD)
	_bind(pads)
	for action in InputMap.get_actions():
		if str(action).begins_with("ui_"):
			for event in InputMap.action_get_events(action):
				if event is InputEventJoypadButton or event is InputEventJoypadMotion:
					event.device = pads


## More than one player on this screen.
func sharing() -> bool:
	return local_seats().size() > 1


func _on_joy_connection(device: int, connected: bool) -> void:
	for seat in seats:
		if seat.device == device and seat.connected != connected:
			seat.connected = connected
			if connected:
				seat_returned.emit(seat)
			else:
				seat_dropped.emit(seat)


## The input map's controller events answer to this device: -1 is any.
func _bind(pads: int) -> void:
	for action: String in BINDINGS:
		var b: Array = BINDINGS[action]
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, DEADZONES.get(action, 0.25))
		for code: int in b[0]:
			InputMap.action_add_event(action, _mouse(-code) if code < 0 else _key(code))
		if b[1] >= 0:
			var button := _button(b[1])
			button.device = pads
			InputMap.action_add_event(action, button)
		if not b[2].is_empty():
			var motion := InputEventJoypadMotion.new()
			motion.device = pads
			motion.axis = b[2][0]
			motion.axis_value = b[2][1]
			InputMap.action_add_event(action, motion)


func _input(event: InputEvent) -> void:
	var pad := using_pad
	if event is InputEventJoypadButton:
		pad = true
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.4:
			pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		pad = false
	elif event is InputEventMouseMotion and event.relative.length() > 4.0:
		pad = false
	if pad != using_pad:
		using_pad = pad
		device_changed.emit(pad)


## The on-screen name of an action for whichever device was touched last.
func label(action: String) -> String:
	return BINDINGS[action][4 if using_pad else 3]


func move_vector() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back", 0.2)


func aim_vector() -> Vector2:
	return Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down", 0.2)


## 0-3 for the plain D-Pad, 4-7 with the modifier held, -1 for nothing pressed.
func ability_pressed() -> int:
	for i in ABILITY_ACTIONS.size():
		if Input.is_action_just_pressed(ABILITY_ACTIONS[i]):
			return i + (4 if Input.is_action_pressed("modifier") else 0)
	return -1


func rumble(weak: float, strong: float, seconds: float) -> void:
	if using_pad:
		for pad in Input.get_connected_joypads():
			Input.start_joy_vibration(pad, weak, strong, seconds)


func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code as Key
	return e


func _mouse(index: int) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = index as MouseButton
	return e


func _button(index: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = -1
	e.button_index = index as JoyButton
	return e
