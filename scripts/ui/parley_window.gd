class_name ParleyWindow
extends Control
## Mass Effect style conversation: letterbox, one line of speech, and a wheel of approaches.
## Point with either stick, WASD, arrows or the mouse. Interact confirms, back walks away.

signal closed

const RADIUS := 78.0
const MOOD_TEXT := {
	"proud": "They stand tall. Proud.",
	"greedy": "Their eyes are on your purse.",
	"nervous": "They are frightened of something.",
	"curious": "They lean in. Curious.",
}

var session: ParleySession
## Somebody playing elsewhere has the words: this screen only follows the talk. Who, to show.
var watching := ""

var _slots: Array = []           ## the wheel, from the session: it changes as you learn what they want
var _selected := 1
var _speech := RichTextLabel.new()
var _open := 0.0
var _closing := ""
var _close_time := 0.0
var _armed := false
## The speaker's controller, read on its own.
var _seat: Seat


func _ready() -> void:
	_seat = Seat.new(session.seat.device)
	_seat.poll()
	_seat.poll()
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_speech.bbcode_enabled = true
	_speech.fit_content = true
	_speech.scroll_active = false
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.add_theme_font_override("normal_font", Ui.font())
	_speech.add_theme_font_override("italics_font", Ui.font())
	_speech.add_theme_font_size_override("normal_font_size", 30)
	_speech.add_theme_font_size_override("italics_font_size", 30)
	_speech.add_theme_color_override("default_color", Ui.BONE)
	add_child(_speech)
	session.updated.connect(_refresh)
	session.ended.connect(_on_ended)
	_refresh()


func _refresh() -> void:
	_speech.text = "[center]%s[/center]" % session.said()
	_slots = session.slots()
	_selected = mini(_selected, _slots.size() - 1)


func _on_ended(how: String) -> void:
	_closing = {
		"passage": "They stand aside. The way is yours.",
		"duel": "He bows, and draws. One of you, against him alone.",
		"fled": "They break and scatter into the dark.",
		"walked_away": "You part, for now. Don't linger.",
		"hostile": "Enough talk. Steel it is.",
		"released": "They go, and don't look back.",
		"robbed": "They go, lighter than they came.",
		"questioned": "They tell you what they will, and go.",
		"left_kneeling": "They stay on their knees, and watch you.",
	}[how]
	_close_time = 0.6 if how == "hostile" else 1.8


func _process(delta: float) -> void:
	_seat.poll()
	_open = minf(_open + delta * 4.0, 1.0)
	# Ignore the press that opened the window.
	if not _seat.pressed("interact"):
		_armed = true
	_speech.position = Vector2(size.x * 0.15, size.y - 330)
	_speech.size = Vector2(size.x * 0.7, 60)
	if not _closing.is_empty():
		_speech.visible = false
		_close_time -= delta
		if _close_time <= 0.0:
			closed.emit()
			queue_free()
		queue_redraw()
		return
	var cut := session.cut_short()
	if cut == "blood":
		session.over = true
		session.ended.emit("hostile")
		return
	if cut == "down":
		session.abort()
		return
	if not watching.is_empty():
		queue_redraw()
		return
	_point()
	if _armed and _seat.just_pressed("interact"):
		_confirm()
	elif _seat.just_pressed("back"):
		session.walk_away()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _seat.owns_mouse() or not watching.is_empty():
		return
	if event is InputEventMouseMotion:
		var to: Vector2 = event.position - _centre()
		if to.length() > 25.0:
			_select_angle(rad_to_deg(to.angle()))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _closing.is_empty():
		_confirm()


func _confirm() -> void:
	_armed = false
	Sfx.play("tick")
	session.choose(_slots[_selected].kind)


func _point() -> void:
	var v := _seat.move_vector()
	if v.length() < 0.5:
		v = _seat.aim_vector()
	if v.length() < 0.5:
		v = Vector2(float(_seat.pressed("ability_right")) - float(_seat.pressed("ability_left")), float(_seat.pressed("ability_down")) - float(_seat.pressed("ability_up")))
	if v.length() >= 0.5:
		_select_angle(rad_to_deg(v.angle()))


func _select_angle(degrees: float) -> void:
	var best := _selected
	var best_gap := 999.0
	for i in _slots.size():
		var gap := absf(wrapf(degrees - float(_slots[i].angle), -180.0, 180.0))
		if gap < best_gap:
			best_gap = gap
			best = i
	if best != _selected:
		_selected = best
		Sfx.play("tick", null, -20.0)


func _centre() -> Vector2:
	return Vector2(size.x / 2, size.y - 130)


func _draw() -> void:
	var bar := 70.0 * _open
	draw_rect(Rect2(0, 0, size.x, bar), Color.BLACK)
	draw_rect(Rect2(0, size.y - 380 * _open, size.x, 380), Color(0.02, 0.02, 0.03, 0.88))
	if not _closing.is_empty():
		Ui.text(self, Vector2(size.x / 2, size.y - 180), _closing, 34, Ui.BONE, Ui.CENTER)
		return
	var tint: Color = Lexicon.COLOR[session.race]
	Ui.text(self, Vector2(size.x / 2, size.y - 340), session.speaker_name(), 22, tint, Ui.CENTER)
	if session.verdict():
		Ui.text(self, Vector2(60, size.y - 75), "[%s] Leave them there" % _seat.label("back"), 16, Color(Ui.BONE, 0.6))
		_draw_wheel()
		return
	# What you can make of them.
	var mood_text: String = MOOD_TEXT[session.mood] if session.mood_is_clear() else "You can't follow enough to read them."
	var left := Vector2(60, size.y - 215)
	Ui.text(self, left, mood_text, 19, Ui.BONE if session.mood_is_clear() else Color(Ui.BONE, 0.5))
	if not session.reply.is_empty():
		Ui.text(self, left + Vector2(0, -28), session.reply, 19, Color("d8b65a"))
	elif session.want_line() != "":
		Ui.text(self, left + Vector2(0, -28), session.want_line(), 19, Color("d8b65a"))
	Ui.text(self, left + Vector2(0, 36), "Disposition", 16, Color(Ui.BONE, 0.7))
	var track := Rect2(left + Vector2(0, 44), Vector2(300, 10))
	draw_rect(track, Color(0, 0, 0, 0.8))
	var x := track.position.x + track.size.x * (session.disposition + 100.0) / 200.0
	var zero := track.position.x + track.size.x * 0.5
	draw_rect(Rect2(minf(x, zero), track.position.y, absf(x - zero), 10), Color("9fc08a") if x > zero else Ui.BLOOD)
	var goal := track.position.x + track.size.x * (ParleySession.PASSAGE_AT + 100.0) / 200.0
	draw_line(Vector2(goal, track.position.y - 4), Vector2(goal, track.end.y + 4), Ui.BONE, 2.0)
	var speech := "Speaks Madaic"
	if Lexicon.has_tongue(session.race):
		speech = "%s fluency %d%%" % [Lexicon.TONGUE[session.race], roundi(session.fluency() * 100.0)]
	Ui.text(self, left + Vector2(0, 84), "%s   Patience %s" % [speech, "I".repeat(maxi(session.patience, 0))], 17, tint)
	Ui.text(self, left + Vector2(0, 112), "%s has the words" % watching if not watching.is_empty() else "[%s] Walk away" % _seat.label("back"), 16, Color(Ui.BONE, 0.6))
	_draw_wheel()


func _draw_wheel() -> void:
	var c := _centre()
	draw_circle(c, RADIUS, Color(0, 0, 0, 0.7))
	draw_arc(c, RADIUS, 0, TAU, 64, Color(Ui.BONE, 0.4), 2.0, true)
	for i in _slots.size():
		var slot: Dictionary = _slots[i]
		var a := deg_to_rad(slot.angle)
		var dir := Vector2.from_angle(a)
		var allowed := session.can_choose(slot.kind)
		var chosen := i == _selected
		if chosen:
			var wedge := PackedVector2Array([c + dir * 16.0])
			for step in 9:
				wedge.append(c + Vector2.from_angle(a + deg_to_rad(-18.0 + 4.5 * step)) * (RADIUS - 5))
			draw_colored_polygon(wedge, Color("d8b65a") if allowed else Color(Ui.BONE, 0.25))
		else:
			draw_circle(c + dir * (RADIUS - 14), 4, Color(Ui.BONE, 0.6 if allowed else 0.2))
		var at := c + dir * (RADIUS + 20)
		var align := Ui.CENTER if absf(dir.x) < 0.3 else (Ui.RIGHT if dir.x < 0 else Ui.LEFT)
		if align == Ui.CENTER:
			at.y += 10
		var color := Color("d8b65a") if chosen else Ui.BONE
		Ui.text(self, at + Vector2(0, 7), session.label(slot.kind), 21, Color(color, 1.0 if allowed else 0.35), align)
	Ui.text(self, Vector2(size.x - 60, size.y - 215), str(ParleyLines.approach(session.race, _slots[_selected].kind)[1]), 19, Color(Ui.BONE, 0.8), Ui.RIGHT)
