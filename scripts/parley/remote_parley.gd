class_name RemoteParley
extends ParleySession
## A guest's side of a talk the host is running: it shows what the host sends,
## and sends the guest's choices back. No rules here.

var _state := {}


func apply(state: Dictionary) -> void:
	_state = state
	race = state.race
	disposition = state.disposition
	patience = state.patience
	mood = state.mood
	reply = state.reply
	updated.emit()


func speaker_name() -> String:
	return _state.name


func mood_is_clear() -> bool:
	return _state.clear


func said() -> String:
	return _state.said


func fluency() -> float:
	return _state.fluency


func slots() -> Array:
	return _state.slots


func verdict() -> bool:
	return _state.verdict


func want_line() -> String:
	return _state.want


func cut_short() -> String:
	return ""


func can_choose(kind: String) -> bool:
	return not over and _state.kinds.has(kind) and _state.kinds[kind][1]


func label(kind: String) -> String:
	return _state.kinds[kind][0]


func choose(kind: String) -> void:
	if can_choose(kind):
		Net.parley_say(kind)


func walk_away() -> void:
	if not over:
		Net.parley_say("")


func abort() -> void:
	pass
