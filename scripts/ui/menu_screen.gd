class_name MenuScreen
extends Control
## Title, pause, end-of-run, every choice in town and on the road: a heading, some lines, some buttons.
## B / Esc runs `back`, if the screen has one.
##
## An entry is [label, Callable] or [label, Callable, detail]. The detail, if any, shows in a panel beside
## the list while that entry is highlighted, so a button can stay short. A long "Name: what it does"
## label with no detail is split the same way: "Name" on the button, all of it in the panel.
## An entry with no Callable (Callable()) is a heading inside the list, not a button.

## Longer labels than this, with a ": ", are split into a short button and the panel.
const SPLIT_AT := 46
const LIST_WIDTH := 520.0

var heading := ""
var lines: Array[String] = []
## [[label, Callable, detail?]]
var buttons: Array = []
var dim := 1.0
var back := Callable()
## The entry that starts focused: a list rebuilt after a press keeps its place.
var focus := 0
var _column: VBoxContainer
## Long lists (your saved characters) scroll with the focus.
var _scroll: ScrollContainer
var _text: RichTextLabel
var _detail: RichTextLabel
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


## The short text on an entry's button. Given the whole list, a short text two buttons would share
## stays long (cut off at the edge), so no two buttons look the same.
static func short_label(entry: Array, all: Array = []) -> String:
	var label := str(entry[0])
	if label.length() > SPLIT_AT and label.contains(": "):
		var short := label.get_slice(": ", 0)
		for other: Array in all:
			if other != entry and not is_heading(other) and str(other[0]) != label and str(other[0]).length() > SPLIT_AT \
					and str(other[0]).get_slice(": ", 0) == short:
				return label
		return short
	return label


## What the panel says about an entry: a long label in full, then its detail. "" for nothing.
static func detail_of(entry: Array) -> String:
	var parts: Array[String] = []
	var label := str(entry[0])
	if label.length() > SPLIT_AT and label.contains(": "):
		parts.append("[color=#d8b65a]%s[/color]\n%s" % [label.get_slice(": ", 0), label.substr(label.find(": ") + 2)])
	if entry.size() > 2 and str(entry[2]) != "":
		parts.append(str(entry[2]))
	return "\n\n".join(parts)


static func is_heading(entry: Array) -> bool:
	return entry.size() < 2 or not (entry[1] as Callable).is_valid()


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_stale_press = _back_pressed()
	_text = _rich(20)
	_text.fit_content = true
	_text.scroll_active = false
	_text.text = _lines_text()
	add_child(_text)
	_detail = _rich(19)
	add_child(_detail)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 8)
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_scroll.add_child(_column)
	var details := false
	for i in buttons.size():
		var entry: Array = buttons[i]
		if is_heading(entry):
			var title := Label.new()
			title.text = str(entry[0])
			title.add_theme_font_override("font", Ui.font())
			title.add_theme_font_size_override("font_size", 20)
			title.add_theme_color_override("font_color", Color("d8b65a"))
			title.custom_minimum_size = Vector2(LIST_WIDTH, 34)
			title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			_column.add_child(title)
			continue
		var b := Ui.menu_button(short_label(entry, buttons), entry[1])
		b.custom_minimum_size = Vector2(LIST_WIDTH, 52)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.set_meta("entry", i)
		var about := detail_of(entry)
		details = details or about != ""
		b.focus_entered.connect(func() -> void: _detail.text = about)
		_column.add_child(b)
	_detail.visible = details
	show_focus(focus)


func _rich(font_size: int) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.focus_mode = Control.FOCUS_NONE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("normal_font", Ui.font())
	label.add_theme_font_override("bold_font", Ui.font())
	label.add_theme_font_size_override("normal_font_size", font_size)
	label.add_theme_font_size_override("bold_font_size", font_size)
	label.add_theme_color_override("default_color", Color(Ui.BONE, 0.85))
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	return label


## The lines, wrapped. "key | meaning" lines become a two-column table.
func _lines_text() -> String:
	var out := ""
	var table := false
	for line in lines:
		var parts := line.replace("[", "[lb]").split(" | ")
		if parts.size() > 1:
			if not table:
				out += "[table=2]"
				table = true
			out += "[cell][color=#d8b65a]%s[/color]      [/cell][cell]%s[/cell]" % [parts[0], parts[1]]
			continue
		if table:
			out += "[/table]\n"
			table = false
		out += parts[0] + "\n"
	if table:
		out += "[/table]"
	return out


## Which entry has the focus (its place in `buttons`), or -1.
func focused() -> int:
	if _column == null:
		return -1
	var owner := get_viewport().gui_get_focus_owner()
	return int(owner.get_meta("entry", -1)) if owner and owner.get_parent() == _column else -1


func show_focus(i: int) -> void:
	focus = i
	if _column == null:
		return
	var first: Button = null
	var best: Button = null
	for child in _column.get_children():
		if not child is Button:
			continue
		if first == null:
			first = child
		if int(child.get_meta("entry", -1)) <= i:
			best = child
	var chosen := best if best else first
	if chosen:
		chosen.grab_focus()


func _process(_delta: float) -> void:
	var x := size.x * 0.12
	var wide := size.x - x * 2.0
	var text_top := size.y * 0.2 + 22
	_text.position = Vector2(x, text_top)
	_text.size = Vector2(minf(wide, 1100.0), 0)
	var top := minf(text_top + _text.get_content_height() + 26, size.y * 0.62)
	_scroll.position = Vector2(x, top)
	_scroll.size = Vector2(LIST_WIDTH + 24, size.y - top - 70)
	_detail.position = Vector2(x + LIST_WIDTH + 70, top)
	_detail.size = Vector2(maxf(size.x - _detail.position.x - 60, 200.0), size.y - top - 70)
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
	if _detail and _detail.visible:
		draw_rect(Rect2(_detail.position - Vector2(24, 14), Vector2(3, minf(_detail.get_content_height() + 28, _detail.size.y))), Color("d8b65a", 0.5))
	if back.is_valid():
		Ui.text(self, Vector2(x, size.y - 40), "[%s]  Back" % ("B" if Controls.using_pad else "Esc"), 19, Color(Ui.BONE, 0.6))
