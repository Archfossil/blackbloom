class_name BlueprintScreen
extends Control
## The blueprint table in the Estate's house (EstateLand): the land drawn in chalk from above. Move over
## the squares, pick what to stake out with the shoulder buttons, turn it, and set it down. Staking out is
## free: a Term of Estate Management builds it. The same table buys more ground, 2 x 2 at a time, and
## clears a stake or pulls a building down.

signal closed

const DESIGN := Vector2(1920, 1080)
const BOARD := Rect2(80, 120, 1160, 880)
const PAPER := Color("1c2a3a")
const CHALK := Color("e8e2d6")
const FAINT := Color(0.91, 0.89, 0.84, 0.3)
const GOOD := Color("9fd08a")
const BAD := Color("e0603a")
const PLAN := Color("d8b65a")
const FEATURE_COLOR := {"stream": Color("5f8fc0"), "trees": Color("4f7a3a"), "outcrop": Color("8a8478"), "marsh": Color("6c8a5a"),
	"ruin": Color("9a8a70"), "clay": Color("b0733f")}
const MOVES := {"case_left": Vector2i.LEFT, "case_right": Vector2i.RIGHT, "case_up": Vector2i.UP, "case_down": Vector2i.DOWN}
const REPEAT_FIRST := 0.3
const REPEAT := 0.1
const LETTER := 8.5                 ## about how wide a letter of a block's label is, at 16 px
const LAND := "land"
const CLEAR := "clear"
const MOVE := "move"

var cursor := Vector2i(1, 3)
var turn := 0
## What's in hand: a building's id, a work's id, LAND (buy a lot), MOVE (pick a building up, set it down
## elsewhere) or CLEAR (lift a stake, pull down).
var pen := ""
var note := ""
var _seat: Seat
var _repeat := 0.0
var _opened_frame := 0
var _pulling := ""                  ## pressed once to pull this down; again to do it
var _carrying := ""                 ## MOVE: the building picked up
var _scale := 1.0
var _offset := Vector2.ZERO


static func create(seat: Seat = null) -> BlueprintScreen:
	var s := BlueprintScreen.new()
	s._seat = Seat.new(seat.device if seat else Controls.seats[0].device)
	s._seat.poll()
	s._seat.poll()
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s._opened_frame = Engine.get_process_frames()
	var pens := s.pens()
	s.pen = pens[0] if not pens.is_empty() else LAND
	return s


## What can be picked up, in order: buildings not yet up or staked, the works, buying land, clearing.
func pens() -> Array[String]:
	var e := Run.estate
	var out: Array[String] = []
	var staked: Array = e.get("plans", []).map(func(p: Dictionary) -> String: return String(p.id))
	for id: String in Estate.ORDER:
		if not id in Estate.built(e) and not id in staked:
			out.append(id)
	for id: String in EstateLand.W_ORDER:
		if not id in staked:
			out.append(id)
	out.append(LAND)
	if not Estate.built(e).is_empty():
		out.append(MOVE)
	out.append(CLEAR)
	return out


func _process(delta: float) -> void:
	if not Run.estate.has("land"):
		return
	_seat.poll()
	if Engine.get_process_frames() == _opened_frame:
		return
	var dir := Vector2i.ZERO
	var fresh := false
	for action: String in MOVES:
		if _seat.pressed(action):
			dir = MOVES[action]
			fresh = fresh or _seat.just_pressed(action)
	if dir != Vector2i.ZERO:
		_repeat -= delta
		if fresh or _repeat <= 0.0:
			move(dir)
			_repeat = REPEAT_FIRST if fresh else REPEAT
	if _seat.just_pressed("case_grab"):
		press()
	elif _seat.just_pressed("case_turn"):
		turn = (turn + 1) % 4
	elif _seat.just_pressed("case_prev"):
		cycle(-1)
	elif _seat.just_pressed("case_next"):
		cycle(1)
	elif _seat.just_pressed("case_close"):
		closed.emit()
	queue_redraw()


func move(dir: Vector2i) -> void:
	var view := view_rect()
	cursor = Vector2i(clampi(cursor.x + dir.x, view.position.x, view.end.x - 1), clampi(cursor.y + dir.y, view.position.y, view.end.y - 1))
	_pulling = ""


func cycle(step: int) -> void:
	var all := pens()
	pen = all[posmod(all.find(pen) + step, all.size())] if pen in all else all[0]
	_pulling = ""
	_carrying = ""
	note = ""


## The squares drawn: the land and a lot's width round it.
func view_rect() -> Rect2i:
	var low := Vector2i(1000, 1000)
	var high := Vector2i(-1000, -1000)
	for c in EstateLand.owned(Run.estate.land):
		low = Vector2i(mini(low.x, c.x), mini(low.y, c.y))
		high = Vector2i(maxi(high.x, c.x), maxi(high.y, c.y))
	low -= Vector2i(EstateLand.LOT, EstateLand.LOT)
	high += Vector2i(EstateLand.LOT, EstateLand.LOT)
	return Rect2i(low, high - low + Vector2i.ONE)


## The lot under the cursor, if it can be bought, or (-1000, -1000).
func lot_here() -> Vector2i:
	for lot in EstateLand.lots(Run.estate.land):
		if Rect2i(lot, Vector2i(EstateLand.LOT, EstateLand.LOT)).has_point(cursor):
			return lot
	return Vector2i(-1000, -1000)


## Do what's in hand at the cursor.
func press() -> void:
	var e := Run.estate
	match pen:
		LAND:
			var lot := lot_here()
			if lot.x == -1000:
				note = "Pick ground just off your land: 2 x 2, touching what you own."
				return
			var why := Run.cant_buy_lot()
			if why:
				note = why
				return
			var lines := Run.buy_lot(lot)
			Sfx.play("coin")
			note = "The ground is yours. " + " ".join(lines)
		MOVE:
			if _carrying.is_empty():
				var here := _standing_at(cursor)
				if here.is_empty() or EstateLand.WORKS.has(here):
					note = "Pick up a building that stands: a work stays on what it works."
					return
				if EstateLand.moving(e, here):
					note = "The %s is staked to move already: lift that stake with Clear first." % EstateLand.name_of(here)
					return
				_carrying = here
				for b: Dictionary in e.buildings:
					if String(b.id) == here:
						turn = int(b.get("turn", 0))
				note = "The %s, in hand. Set it down where it should stand." % EstateLand.name_of(here)
				return
			var why := EstateLand.plan(e, _carrying, cursor, turn, true)
			if why:
				note = why
				return
			note = "Staked out: the %s, to move here. A hero's Term of Estate Management at the house door moves it, for half its Holdings." % EstateLand.name_of(_carrying)
			_carrying = ""
		CLEAR:
			for p: Dictionary in e.get("plans", []):
				if cursor in _plan_cells(p):
					EstateLand.unplan(e, String(p.id))
					note = "The stakes for the %s come up." % EstateLand.name_of(String(p.id))
					return
			var here := _standing_at(cursor)
			if here.is_empty():
				note = "Nothing staked or standing there."
				return
			if _pulling != here:
				_pulling = here
				note = "Press again to pull the %s down: half its Holdings come back." % EstateLand.name_of(here)
				return
			var back := EstateLand.pull_down(e, here)
			Run.holdings += back
			note = "The %s comes down. %d Holding%s back." % [EstateLand.name_of(here), back, "" if back == 1 else "s"]
			_pulling = ""
		_:
			var why := EstateLand.plan(e, pen, cursor, turn)
			if why:
				note = why
				return
			note = "Staked out: the %s. A hero's Term of Estate Management at the house door builds it." % EstateLand.name_of(pen)
			var all := pens()
			pen = all[0] if not all.is_empty() else LAND


func _plan_cells(p: Dictionary) -> Array[Vector2i]:
	var id := String(p.id)
	return EstateLand.covers(EstateLand.cell(p.at), Vector2i.ONE if EstateLand.WORKS.has(id) else EstateLand.footprint(id), int(p.get("turn", 0)))


## The building or work standing on a square, or "".
func _standing_at(c: Vector2i) -> String:
	var e := Run.estate
	for b: Dictionary in e.buildings:
		if b.has("at") and c in EstateLand.covers(EstateLand.cell(b.at), EstateLand.footprint(String(b.id)), int(b.get("turn", 0))):
			return String(b.id)
	for w: Dictionary in e.get("works", []):
		if EstateLand.cell(w.at) == c:
			return String(w.id)
	return ""


# --- Drawing ---

func _draw() -> void:
	if not Run.estate.has("land"):
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.04, 0.9))
	_scale = minf(size.x / DESIGN.x, size.y / DESIGN.y)
	_offset = (size - DESIGN * _scale) / 2.0
	draw_set_transform(_offset, 0.0, Vector2.ONE * _scale)
	draw_rect(BOARD, PAPER)
	var view := view_rect()
	var side := minf(BOARD.size.x / view.size.x, BOARD.size.y / view.size.y)
	var origin := BOARD.position + (BOARD.size - Vector2(view.size) * side) / 2.0
	var at := func(c: Vector2i) -> Vector2: return origin + Vector2(c - view.position) * side
	var e := Run.estate
	var land: Dictionary = e.land
	# Lots for sale, faint; the land, in chalk.
	if pen == LAND:
		for lot in EstateLand.lots(land):
			draw_rect(Rect2(at.call(lot) + Vector2.ONE * 3, Vector2.ONE * (side * EstateLand.LOT - 6)), Color(PLAN, 0.25), false, 2.0)
	for c in EstateLand.owned(land):
		draw_rect(Rect2(at.call(c), Vector2.ONE * side), Color(CHALK, 0.06))
		draw_rect(Rect2(at.call(c), Vector2.ONE * side), FAINT, false, 1.0)
	var worked: Array = e.get("works", []).map(func(w: Dictionary) -> Vector2i: return EstateLand.cell(w.at))
	for f: Dictionary in land.get("features", []):
		for a: Array in f.cells:
			var r := Rect2(at.call(EstateLand.cell(a)) + Vector2.ONE * 4, Vector2.ONE * (side - 8))
			draw_rect(r, Color(FEATURE_COLOR[f.kind], 0.55))
			if not EstateLand.cell(a) in worked:  # the work's own name says what it's on
				Ui.text(self, r.get_center() + Vector2(0, 6), String(f.kind).capitalize(), 15, CHALK, Ui.CENTER)
	# The house, the buildings and the works.
	_block(at.call(EstateLand.HOUSE_AT), Vector2(EstateLand.HOUSE) * side, Estate.size(e).name, CHALK, false)
	for b: Dictionary in e.buildings:
		if b.has("at"):
			var s := EstateLand.turned(EstateLand.footprint(String(b.id)), int(b.get("turn", 0)))
			var up := int(b.get("ready", 0)) > int(e.get("term", 0))
			_block(at.call(EstateLand.cell(b.at)), Vector2(s) * side, Estate.BUILDINGS[b.id].name + (" (going up)" if up else ""), CHALK if not up else FAINT, false)
	for w: Dictionary in e.get("works", []):
		_block(at.call(EstateLand.cell(w.at)), Vector2.ONE * side, EstateLand.WORKS[w.id].name, CHALK, false)
	for p: Dictionary in e.get("plans", []):
		var id := String(p.id)
		var s := Vector2i.ONE if EstateLand.WORKS.has(id) else EstateLand.turned(EstateLand.footprint(id), int(p.get("turn", 0)))
		_block(at.call(EstateLand.cell(p.at)), Vector2(s) * side, "%s (%s)" % [EstateLand.name_of(id), "moving here" if p.get("move", false) else "staked"], PLAN, true)
	# What's in hand, at the cursor.
	var ghost := Vector2i.ONE
	var ok := true
	if pen == LAND:
		var lot := lot_here()
		ok = lot.x != -1000 and Run.cant_buy_lot().is_empty()
		if lot.x != -1000:
			draw_rect(Rect2(at.call(lot), Vector2.ONE * side * EstateLand.LOT), GOOD if ok else BAD, false, 3.0)
	elif pen == MOVE and _carrying:
		ghost = EstateLand.turned(EstateLand.footprint(_carrying), turn)
		ok = EstateLand.cant_place(e, _carrying, cursor, turn).is_empty()
		draw_rect(Rect2(at.call(cursor), Vector2(ghost) * side), Color(GOOD if ok else BAD, 0.3))
	elif pen != CLEAR and pen != MOVE:
		ghost = Vector2i.ONE if EstateLand.WORKS.has(pen) else EstateLand.turned(EstateLand.footprint(pen), turn)
		ok = (EstateLand.cant_work(e, pen, cursor) if EstateLand.WORKS.has(pen) else EstateLand.cant_place(e, pen, cursor, turn)).is_empty()
		draw_rect(Rect2(at.call(cursor), Vector2(ghost) * side), Color(GOOD if ok else BAD, 0.3))
	draw_rect(Rect2(at.call(cursor), Vector2(ghost) * side), GOOD if ok else BAD, false, 3.0)
	_draw_side()


func _block(pos: Vector2, extent: Vector2, label: String, color: Color, dashed: bool) -> void:
	var r := Rect2(pos + Vector2.ONE * 5, extent - Vector2.ONE * 10)
	if dashed:
		for edge: Array in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
			draw_dashed_line(edge[0], edge[1], color, 2.0, 8.0)
	else:
		draw_rect(r, Color(color, 0.12))
		draw_rect(r, color, false, 2.0)
	# Too wide for its block: a word a line, and smaller if a word still won't fit.
	var words: PackedStringArray = [label]
	if label.length() * LETTER > r.size.x:
		words = label.split(" ")
	var longest := 0
	for word in words:
		longest = maxi(longest, word.length())
	var size_px := clampi(int(16.0 * r.size.x / maxf(longest * LETTER, 1.0)), 11, 16)
	var top := r.get_center().y + 6.0 - (words.size() - 1) * size_px * 0.6
	for i in words.size():
		Ui.text(self, Vector2(r.get_center().x, top + i * size_px * 1.2), words[i], size_px, color, Ui.CENTER)


func _draw_side() -> void:
	var e := Run.estate
	var x := BOARD.end.x + 50.0
	var y := BOARD.position.y + 10.0
	Ui.text(self, Vector2(DESIGN.x / 2.0, 70), "The blueprint table: %s" % Estate.title(e), 28, CHALK, Ui.CENTER)
	Ui.text(self, Vector2(x, y), "[%s]  In hand  [%s]" % [_seat.label("case_prev"), _seat.label("case_next")], 18, FAINT)
	y += 40.0
	var title := ""
	var lines: Array[String] = []
	match pen:
		LAND:
			title = "Buy land"
			lines.append("The next lot of 2 x 2: %d coin. You have %d." % [EstateLand.lot_price(e.land), Run.coins])
			if EstateLand.buys_out(e.land):
				lines.append("Past a Hall, a lot buys out a neighbour: 1 Influence in %s, or they remember it." % e.town)
			var tier := int(e.tier)
			if tier < Estate.SIZES.size() - 1:
				lines.append("%d of %d squares for a %s." % [(e.land.cells as Array).size(), EstateLand.TIER_AT[tier + 1], Estate.SIZES[tier + 1].name])
		MOVE:
			title = "Move a building" + (": the %s" % EstateLand.name_of(_carrying) if _carrying else "")
			lines.append("Pick a building up and set it down elsewhere on your land. A Term of Estate Management carries it there for half its Holdings; it keeps its improvements and stands idle the Term it moves.")
			if _carrying:
				lines.append("[%s] turns it." % _seat.label("case_turn"))
		CLEAR:
			title = "Clear"
			lines.append("Lift a stake for nothing, or pull a building down for half its Holdings back.")
		_:
			var info: Dictionary = EstateLand.WORKS[pen] if EstateLand.WORKS.has(pen) else Estate.BUILDINGS[pen]
			title = String(info.name)
			var cost := EstateLand.cost(pen)
			lines.append("%d Holding%s, %d Retainers to staff it." % [cost, "" if cost == 1 else "s", info.staff])
			if EstateLand.WORKS.has(pen):
				lines.append("Goes on %s." % EstateLand.FEATURES[EstateLand.WORKS[pen].on].name)
			else:
				var s := EstateLand.footprint(pen)
				lines.append("%d x %d squares. [%s] turns it." % [s.x, s.y, _seat.label("case_turn")])
			lines.append(String(info.text))
	Ui.text(self, Vector2(x, y), title, 26, PLAN)
	y += 36.0
	for line in lines:
		y = _wrapped(Vector2(x, y), line, 17, CHALK)
	y += 20.0
	if note:
		y = _wrapped(Vector2(x, y), note, 17, GOOD)
	var feature := EstateLand.feature_at(e.land, cursor)
	if not feature.is_empty():
		y += 10.0
		var said := "Here: %s." % EstateLand.FEATURES[feature.kind].name
		if int(EstateLand.FEATURES[feature.kind].clears) > 0:
			said += " Worked, it clears in %d Terms." % int(feature.left)
		y = _wrapped(Vector2(x, y), said, 16, FAINT)
	Ui.text(self, Vector2(x, BOARD.end.y), "Holdings %d   Coin %d   Stockpile %d" % [Run.holdings, Run.coins, int(e.get("stock", 0))], 18, CHALK)
	Ui.text(self, Vector2(x, BOARD.end.y + 34), "[%s] set it down   [%s] done" % [_seat.label("case_grab"), _seat.label("case_close")], 16, FAINT)


## Words wrapped to the side panel. Returns the next line's y.
func _wrapped(at: Vector2, text: String, size_px: int, color: Color) -> float:
	var width := DESIGN.x - at.x - 60.0
	var line := ""
	var y := at.y
	for word in text.split(" "):
		var next := word if line.is_empty() else line + " " + word
		if Ui.font().get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x > width and not line.is_empty():
			Ui.text(self, Vector2(at.x, y), line, size_px, color)
			y += size_px + 8.0
			line = word
		else:
			line = next
	if line:
		Ui.text(self, Vector2(at.x, y), line, size_px, color)
		y += size_px + 8.0
	return y
