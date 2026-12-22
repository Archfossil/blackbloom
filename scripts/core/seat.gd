class_name Seat
extends RefCounted
## One player's hands: a keyboard and mouse, or one controller. Alone, you play on anything:
## the input map answers to every device. Sharing a screen, each seat reads only its own.

const ANY := -2         ## alone: whatever was touched
const KEYBOARD := -1    ## the keyboard and mouse
const REMOTE := -3      ## someone else's machine: the host hears their buttons over the network

var device := ANY
## A controller that has dropped out. The AI has its hero until it's back.
var connected := true
## Online: whose machine, and which of the seats there.
var peer := 0
var slot := 0
## What came over the network: buttons held, presses so far, sticks and where their camera looks.
var remote_pad := false
var yaw := 0.0
var pitch := 0.0
var _held := 0
var _counts := PackedInt32Array()
var _seen := PackedInt32Array()
var _fresh := {}
var _move := Vector2.ZERO
var _aim := Vector2.ZERO
var _flicks := 0
var _flick_dir := -1
var _flicks_seen := 0
var _was := {}
var _now := {}


func _init(p_device := ANY) -> void:
	device = p_device


static func remote(p_peer: int, p_slot: int) -> Seat:
	var s := Seat.new(REMOTE)
	s.peer = p_peer
	s.slot = p_slot
	return s


func is_remote() -> bool:
	return device == REMOTE


func is_pad() -> bool:
	if device == REMOTE:
		return remote_pad
	return Controls.using_pad if device == ANY else device >= 0


## The same seat, here or over there.
func same_as(other: Seat) -> bool:
	if is_remote() or other.is_remote():
		return is_remote() and other.is_remote() and peer == other.peer and slot == other.slot
	return device == other.device and device != ANY


## A remote player's latest packet. Presses are counted, so one lost packet loses no press.
func receive(held: int, counts: PackedInt32Array, move: Vector2, aim: Vector2, p_yaw: float, p_pitch: float, flicks: int, flick_dir: int, pad: bool) -> void:
	_held = held
	_counts = counts
	_move = move
	_aim = aim
	yaw = p_yaw
	pitch = p_pitch
	_flicks = flicks
	_flick_dir = flick_dir
	remote_pad = pad


## A guard set by flicking the mouse over there, once: -1 if none.
func take_flick() -> int:
	if _flicks == _flicks_seen:
		return -1
	_flicks_seen = _flicks
	return _flick_dir


## What a local seat sends: buttons held as bits, in BINDINGS order.
func held_bits() -> int:
	var bits := 0
	var i := 0
	for action: String in Controls.BINDINGS:
		if pressed(action):
			bits |= 1 << i
		i += 1
	return bits


## Read the device once a physics frame, so "just pressed" means the same thing everywhere.
func poll() -> void:
	if device == ANY:
		return
	_was = _now
	_now = {}
	if device == REMOTE:
		_fresh = {}
		if _seen.size() != _counts.size():
			_seen = _counts.duplicate()
		var i := 0
		for action: String in Controls.BINDINGS:
			if i < _counts.size() and _counts[i] > _seen[i]:
				_fresh[action] = true
				_now[action] = true
			if _held & (1 << i):
				_now[action] = true
			i += 1
		_seen = _counts.duplicate()
		return
	for action: String in Controls.BINDINGS:
		if _down(action):
			_now[action] = true


func pressed(action: String) -> bool:
	if device == ANY:
		return Input.is_action_pressed(action)
	return _now.has(action)


func just_pressed(action: String) -> bool:
	if device == ANY:
		return Input.is_action_just_pressed(action)
	if device == REMOTE:
		return _fresh.has(action)
	return _now.has(action) and not _was.has(action)


func label(action: String) -> String:
	return Controls.BINDINGS[action][4 if is_pad() else 3]


func move_vector() -> Vector2:
	if device == ANY:
		return Controls.move_vector()
	if device == REMOTE:
		return _move
	return _vector("move_left", "move_right", "move_forward", "move_back", JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)


func aim_vector() -> Vector2:
	if device == ANY:
		return Controls.aim_vector()
	if device == REMOTE:
		return _aim
	return _vector("aim_left", "aim_right", "aim_up", "aim_down", JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)


## 0-3 for the plain D-Pad, 4-7 with the modifier held, -1 for nothing pressed.
func ability_pressed() -> int:
	for i in Controls.ABILITY_ACTIONS.size():
		if just_pressed(Controls.ABILITY_ACTIONS[i]):
			return i + (4 if pressed("modifier") else 0)
	return -1


## Mouse movement belongs to whoever has the keyboard.
func owns_mouse() -> bool:
	return device == ANY or device == KEYBOARD


## Is this event from this seat's device?
func owns(event: InputEvent) -> bool:
	if device == ANY:
		return true
	if device == REMOTE:
		return false
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return event.device == device
	return device == KEYBOARD


func rumble(weak: float, strong: float, seconds: float) -> void:
	if device == ANY:
		Controls.rumble(weak, strong, seconds)
	elif device >= 0:
		Input.start_joy_vibration(device, weak, strong, seconds)
	elif device == REMOTE:
		Net.rumble(self, weak, strong, seconds)


func _down(action: String) -> bool:
	var b: Array = Controls.BINDINGS[action]
	if device == KEYBOARD:
		for code: int in b[0]:
			if code < 0 and Input.is_mouse_button_pressed((-code) as MouseButton):
				return true
			if code > 0 and Input.is_physical_key_pressed(code as Key):
				return true
		return false
	if b[1] >= 0 and Input.is_joy_button_pressed(device, b[1] as JoyButton):
		return true
	if not b[2].is_empty():
		return Input.get_joy_axis(device, b[2][0] as JoyAxis) * float(b[2][1]) > float(Controls.DEADZONES.get(action, 0.5))
	return false


func _vector(left: String, right: String, up: String, down: String, axis_x: JoyAxis, axis_y: JoyAxis) -> Vector2:
	var v := Vector2.ZERO
	if device == KEYBOARD:
		v = Vector2(float(_now.has(right)) - float(_now.has(left)), float(_now.has(down)) - float(_now.has(up)))
		return v.limit_length(1.0)
	v = Vector2(Input.get_joy_axis(device, axis_x), Input.get_joy_axis(device, axis_y))
	if v.length() < 0.2:
		return Vector2.ZERO
	# Rescale past the deadzone, as the input map does.
	return v.normalized() * minf((v.length() - 0.2) / 0.8, 1.0)
