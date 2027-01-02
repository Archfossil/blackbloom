class_name ItemCard
extends Node
## The card for the item under the backpack's cursor (CaseScreen): its grade, name and kind, its numbers
## beside a turning model of it, what it does, its tags and where it goes. What it says is ItemCards.card();
## the model is ItemModel's, lit in a little world of its own. The screen draws it with draw_on().

const WIDTH := 440.0
const PAD := 22.0
const PICTURE := 220.0
const STAT_W := 130.0
const CHALK := Color("e8e2d6")
const FAINT := Color(0.91, 0.89, 0.84, 0.55)
const PAPER := Color(0.05, 0.06, 0.06, 0.97)
## Seconds the cursor rests before the card comes up.
const DELAY := 0.25
const TURN := 0.6   ## the model's turn, radians a second

var data := {}
var _read_at := 0
const REREAD_MS := 500  ## how often the card's numbers are worked out again while it stays up
var _item := {}
var _view: SubViewport
var _pivot: Node3D
var _tilt: Node3D   ## long things lie corner to corner
var _model: Node3D
## A card with no picture, only numbers and words: the one for what's worn now, beside the main card.
var plain := false
## The card for what the item would replace, when something's worn there (its own ItemCard, plain).
var beside: ItemCard
## What the item is set against: [slot, worn piece or {}] (ItemCards.worn_against), [] for nothing.
var _against: Array = []


func _ready() -> void:
	if plain:
		return
	beside = ItemCard.new()
	beside.plain = true
	add_child(beside)
	_view = SubViewport.new()
	_view.size = Vector2i(384, 384)
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8a8478")
	env.environment.ambient_light_energy = 1.1
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	_view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.6, 0)
	sun.light_energy = 1.3
	sun.light_color = Color("fff0d8")
	_view.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation = Vector3(-0.2, PI + 0.5, 0)
	rim.light_energy = 0.6
	rim.light_color = Color("a8c0e0")
	_view.add_child(rim)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0, 2.2)
	camera.fov = 32.0
	_view.add_child(camera)
	_pivot = Node3D.new()
	_view.add_child(_pivot)
	_tilt = Node3D.new()
	_pivot.add_child(_tilt)


func _process(delta: float) -> void:
	if _pivot and _model and not plain:
		_pivot.rotation.y += TURN * delta


## The card for this item (an empty one puts it away). The model is only rebuilt when the item changes.
## hero: whose hands it'd be in, for a weapon's damage each way. against: what it'd replace on the figure
## (ItemCards.worn_against): its numbers are marked against that piece's, whose card goes beside it.
func show_item(item: Dictionary, proficiency := {}, hero: Fighter = null, against: Array = []) -> void:
	if item.is_empty():
		hide_card()
		return
	var same_against := against == _against
	_against = against.duplicate()
	if item == _item and (_model or plain):
		if Time.get_ticks_msec() - _read_at > REREAD_MS or not same_against:
			_read_at = Time.get_ticks_msec()
			data = ItemCards.card(item, proficiency, hero)  # a hero tires, or puts a torch in hand
			_compare(proficiency, hero)
		return
	data = ItemCards.card(item, proficiency, hero)
	_compare(proficiency, hero)
	_read_at = Time.get_ticks_msec()
	_item = item.duplicate()
	if plain:
		return
	if _model:
		_model.free()
	_model = ItemModel.build(item)
	_tilt.add_child(_model)
	_pivot.rotation = Vector3(0.2, 0.6, 0)
	_fit()
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS


## Marks the numbers against what's worn, and fills the card beside with it.
func _compare(proficiency: Dictionary, hero: Fighter) -> void:
	if plain:
		return
	if _against.is_empty():
		beside.hide_card()
		return
	var where: String = Items.SLOT_NAME.get(String(_against[0]), String(_against[0]))
	var worn: Dictionary = _against[1]
	if worn.is_empty():
		beside.hide_card()
		data.uses.append("Nothing is worn on the %s now" % where)
		return
	beside.show_item(worn, proficiency, hero)
	ItemCards.compare(data, beside.data)
	beside.data.grade = ["WORN NOW · %s" % where.to_upper(), beside.data.grade[1]]
	data.uses.append("Set against the %s on the %s" % [Items.name_of(worn), where])


func hide_card() -> void:
	if beside:
		beside.hide_card()
	_against = []
	data = {}
	_item = {}
	if _model:
		_model.free()
		_model = null
	if _view:
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED


func showing() -> bool:
	return not data.is_empty()


## Scaled and centred to fill the picture whatever its size and however it turns: a dagger as big as a
## spear. Long things are laid corner to corner, where there's most room.
func _fit() -> void:
	var box := AABB()
	var first := true
	for child in _model.get_children():
		if child is MeshInstance3D:
			var m := child as MeshInstance3D
			var b := m.transform * m.get_aabb()
			box = b if first else box.merge(b)
			first = false
	if first:
		return
	var sides := [box.size.x, box.size.y, box.size.z]
	sides.sort()
	var long: bool = sides[2] > sides[1] * 2.5
	_tilt.rotation.z = -PI / 4.0 if long else 0.0
	var k := (1.55 if long else 1.1) / maxf(box.size.length(), 0.05)
	_model.scale = Vector3.ONE * k
	_model.position = -box.get_center() * k


# --- Drawing ---

## How tall it'll be, drawn at this width.
func height(compact := false) -> float:
	if data.is_empty():
		return 0.0
	return _layout(null, Vector2.ZERO, compact)


## Drawn on `on` (in its own coordinates) with its top-left at `at`.
func draw_on(on: CanvasItem, at: Vector2, compact := false) -> void:
	if data.is_empty():
		return
	var h := _layout(null, at, compact)
	var r := Rect2(at, Vector2(WIDTH, h))
	on.draw_rect(r, PAPER)
	on.draw_rect(r, Color(CHALK, 0.8), false, 2.0)
	on.draw_rect(r.grow(-6), Color(CHALK, 0.18), false, 1.0)
	var grade: Color = data.grade[1]
	for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		on.draw_rect(Rect2(corner - Vector2(4, 4), Vector2(8, 8)), grade)
	_layout(on, at, compact)


## Lays the card out from the top; draws it too when `on` is given. Returns the height.
func _layout(on: CanvasItem, at: Vector2, compact: bool) -> float:
	var inner := WIDTH - PAD * 2.0
	var x := at.x + PAD
	var mid := at.x + WIDTH / 2.0
	var y := at.y + 30.0
	var grade: Array = data.grade
	if on:
		var word := String(grade[0])
		var w := Ui.width(word, 14)
		Ui.text(on, Vector2(mid, y), word, 14, grade[1], Ui.CENTER)
		for side: float in [-1.0, 1.0]:
			var from := mid + side * (w / 2.0 + 10.0)
			on.draw_line(Vector2(from, y - 5), Vector2(from + side * 46.0, y - 5), Color(grade[1], 0.7), 1.5)
	y += 36.0
	for line in _wrap(String(data.name), inner, 30).slice(0, 2):
		if on:
			Ui.text(on, Vector2(mid, y), line, 30, CHALK, Ui.CENTER)
		y += 34.0
	if on:
		Ui.text(on, Vector2(mid, y - 6), String(data.kind), 16, FAINT, Ui.CENTER)
	y += 16.0
	# The numbers, beside the picture (or in a row, when it's small).
	var stats: Array = data.stats.slice(0, 4)
	if compact or plain:
		if not stats.is_empty():
			var cell := inner / stats.size()
			for i in stats.size():
				_stat(on, Rect2(x + i * cell, y, cell, 58.0), stats[i])
			y += 66.0
		if not data.badge.is_empty():
			if on:
				_badge(on, Vector2(x, y), data.badge)
			y += 34.0
	else:
		var pic := Rect2(x, y, inner, PICTURE)
		if not stats.is_empty():
			var cell_h := minf(PICTURE / stats.size(), 74.0)
			for i in stats.size():
				_stat(on, Rect2(x, y + i * cell_h, STAT_W, cell_h), stats[i])
			pic = Rect2(x + STAT_W + 10.0, y, inner - STAT_W - 10.0, PICTURE)
		if on:
			on.draw_rect(pic, Color(0.0, 0.0, 0.0, 0.45))
			on.draw_rect(pic, Color(CHALK, 0.25), false, 1.0)
			var side := minf(pic.size.x, pic.size.y)
			var square := Rect2(pic.get_center() - Vector2(side, side) / 2.0, Vector2(side, side))
			on.draw_texture_rect(_view.get_texture(), square, false)
			if not data.badge.is_empty():
				_badge(on, pic.position + Vector2(8, 8), data.badge)
		y += PICTURE + 14.0
	# A weapon's blows: each way, light and heavy, as this hero would land them.
	if not data.get("blows", []).is_empty():
		y = _blows(on, x, y, inner)
	# What it does.
	if String(data.text) != "":
		if on:
			Ui.text(on, Vector2(x, y + 12), "WHAT IT DOES", 12, Color(data.grade[1], 0.9))
		y += 22.0
		for line in _wrap(String(data.text), inner, 17).slice(0, 6):
			if on:
				Ui.text(on, Vector2(x, y + 16), line, 17, CHALK)
			y += 22.0
		y += 8.0
	# Tags, flowing.
	if not data.tags.is_empty():
		var tx := x
		for tag: String in data.tags:
			var w := Ui.width(tag, 13) + 18.0
			if tx + w > x + inner:
				tx = x
				y += 28.0
			if on:
				var pill := Rect2(tx, y, w, 22.0)
				on.draw_rect(pill, Color(CHALK, 0.08))
				on.draw_rect(pill, Color(CHALK, 0.35), false, 1.0)
				Ui.text(on, Vector2(tx + 9.0, y + 16.0), tag, 13, CHALK)
			tx += w + 6.0
		y += 32.0
	# Where it goes and what it's for.
	for use: String in data.uses:
		for line in _wrap("› " + use, inner, 15):
			if on:
				Ui.text(on, Vector2(x, y + 14), line, 15, FAINT)
			y += 20.0
	return y + PAD - at.y


## The damage table: a row a way of swinging (or shot), its type, and the light and heavy ranges.
func _blows(on: CanvasItem, x: float, y: float, inner: float) -> float:
	var marked: bool = data.blows[0].has("light_delta")
	var light_x := x + inner * (0.5 if marked else 0.62)
	var heavy_x := x + inner * (0.78 if marked else 0.86)
	if on:
		Ui.text(on, Vector2(x, y + 12), "DAMAGE", 12, Color(data.grade[1], 0.9))
		Ui.text(on, Vector2(light_x, y + 12), "LIGHT", 12, FAINT, Ui.CENTER)
		Ui.text(on, Vector2(heavy_x, y + 12), "HEAVY", 12, FAINT, Ui.CENTER)
	y += 20.0
	for row: Dictionary in data.blows:
		if on:
			on.draw_rect(Rect2(x, y + 2, inner, 24), Color(CHALK, 0.05))
			Ui.text(on, Vector2(x + 8, y + 20), String(row.name), 17, CHALK)
			Ui.text(on, Vector2(x + 8 + Ui.width(String(row.name), 17) + 10, y + 20), String(row.type), 14, FAINT)
			Ui.text(on, Vector2(light_x, y + 20), "%d–%d" % row.light, 18, CHALK, Ui.CENTER)
			Ui.text(on, Vector2(heavy_x, y + 20), "%d–%d" % row.heavy, 18, CHALK, Ui.CENTER)
			if marked:
				for k: Array in [[light_x, row.light, row.light_delta], [heavy_x, row.heavy, row.heavy_delta]]:
					if int(k[2]) != 0:
						Ui.text(on, Vector2(float(k[0]) + Ui.width("%d–%d" % k[1], 18) / 2.0 + 5.0, y + 19), "%+d" % int(k[2]), 14,
							ItemCards.GOOD if int(k[2]) > 0 else ItemCards.WARN)
		y += 27.0
	return y + 10.0


func _stat(on: CanvasItem, r: Rect2, stat: Array) -> void:
	if on == null:
		return
	on.draw_rect(r.grow(-2), Color(CHALK, 0.05))
	on.draw_rect(r.grow(-2), Color(CHALK, 0.18), false, 1.0)
	var value := String(stat[0])
	var size := 24
	while size > 13 and Ui.width(value, size) > r.size.x - 14:
		size -= 2
	if Ui.width(value, size) > r.size.x - 14 and value.contains(" or "):  # "1d10 Slash or Pierce": the die, then the choice
		var parts := value.split(" ", false)
		Ui.text(on, Vector2(r.get_center().x, r.position.y + r.size.y * 0.5 - 8), parts[0], 20, CHALK, Ui.CENTER)
		value = " ".join(parts.slice(1))
		size = 13
	Ui.text(on, Vector2(r.get_center().x, r.position.y + r.size.y * 0.5 + 4), value, size, CHALK, Ui.CENTER)
	if stat.size() > 3:  # set against what's worn: "+2", "-1" beside the number; "was Light" above it
		var mark := String(stat[2])
		if mark.begins_with("was"):
			Ui.text(on, Vector2(r.get_center().x, r.position.y + 15.0), mark, 13, stat[3], Ui.CENTER)
		else:
			Ui.text(on, Vector2(minf(r.get_center().x + Ui.width(value, size) / 2.0 + 6.0, r.end.x - 6.0 - Ui.width(mark, 17)), r.position.y + r.size.y * 0.5 + 2), mark, 17, stat[3])
	Ui.text(on, Vector2(r.get_center().x, r.position.y + r.size.y * 0.5 + 22), String(stat[1]), 11, FAINT, Ui.CENTER)


func _badge(on: CanvasItem, at: Vector2, badge: Array) -> void:
	var w := Ui.width(String(badge[0]), 13) + 16.0
	var r := Rect2(at, Vector2(w, 24))
	on.draw_rect(r, Color(0, 0, 0, 0.8))
	on.draw_rect(r, badge[1], false, 1.5)
	Ui.text(on, at + Vector2(8, 17), String(badge[0]), 13, badge[1])


## Words broken into lines that fit.
static func _wrap(text: String, room: float, size: int) -> Array[String]:
	var lines: Array[String] = []
	var line := ""
	for word in text.split(" ", false):
		var tried := word if line == "" else line + " " + word
		if Ui.width(tried, size) > room and line != "":
			lines.append(line)
			line = word
		else:
			line = tried
	if line != "":
		lines.append(line)
	return lines
