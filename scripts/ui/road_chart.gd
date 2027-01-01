class_name RoadChart
extends MenuScreen
## The road chart: where the road runs from and to, a step for each card, face down until it's known, the
## fork where a side path leaves it, and the wagon on it. The choices between cards sit beside it, and the
## trip so far underneath. Opened between cards, at the end of one, from the wagon or from the pause menu.

const INK := Color("d9cfc0")
const FADED := Color("8a8070")
const GOLD := Color("d8b65a")
const SUIT_COLOR := {"Hazard": Color("c98a4a"), "Threat": Color("c2452d"), "Wayfarer": Color("7aa0c8"), "Wonder": Color("a88ad8")}
const LOG_LINES := 6

var journey: Journey
## The card underway, if any: the wagon's place along it.
var level: JourneyLevel


static func make(p_heading: String, p_lines: Array[String], p_buttons: Array, p_journey: Journey, p_level: JourneyLevel = null,
		p_back := Callable(), p_dim := 1.0) -> RoadChart:
	var m := RoadChart.new()
	m.heading = p_heading
	m.lines = p_lines
	m.buttons = p_buttons
	m.back = p_back
	m.dim = p_dim
	m.journey = p_journey
	m.level = p_level
	return m


## A step for each card, walked and ahead: {id, state, label, note}. state: walked, here (the card
## underway), known (named), suit (only its kind is known) or unknown.
static func steps(j: Journey, underway: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in j.behind.size():
		var id := j.behind[i]
		out.append({"id": id, "state": "here" if underway and i == j.behind.size() - 1 else "walked", "label": _name(id, j),
			"note": str(j.notes.get(id, "")), "suit": _suit(id) if j.is_uncovered(id) else ""})
	for i in j.deck.size():
		var id := j.deck[i]
		var step := {"id": id, "state": "unknown", "label": "?", "note": "", "suit": ""}
		if j.home or i < j.known:
			step.merge({"state": "known", "label": _name(id, j), "suit": _suit(id)}, true)
		elif i == 0 and j.land_read == id and j.land_read_on == Run.day():
			step.merge({"state": "suit", "label": "a %s" % _suit(id), "suit": _suit(id)}, true)
		elif i == 0 and j.augury == id:
			step.merge({"state": "suit", "label": _name(id, j) if j.augury_named else Rituals.omen_of(id), "suit": _suit(id) if j.augury_named else ""}, true)
		out.append(step)
	return out


## How far along the road the wagon is, in steps: 0 at the start, a card's number plus how far through it.
static func wagon_at(j: Journey, card_level: JourneyLevel) -> float:
	var walked := float(j.behind.size())
	if card_level == null or not is_instance_valid(card_level) or j.behind.is_empty():
		return walked
	if card_level.card == "camp" or card_level.wagon == null or card_level.wagon.road.size() < 2:
		return walked  # camped at the end of the last card
	return walked - 1.0 + clampf(card_level.wagon.along / maxf(card_level.wagon.length(), 1.0), 0.0, 1.0)


static func _name(id: String, j: Journey = null) -> String:
	if j == null:
		j = Run.journey
	if JourneyCards.DATA.has(id) and j:
		return j.shown_name(id)  # a card not yet met goes by its land's name
	return str(JourneyCards.DATA[id].name) if JourneyCards.DATA.has(id) else id.capitalize()


static func _suit(id: String) -> String:
	return str(JourneyCards.DATA[id].suit) if JourneyCards.DATA.has(id) else ""


## The chart sits to the right of the choices, and the trip so far under it.
func _chart_rect() -> Rect2:
	var left := size.x * 0.12 + LIST_WIDTH + 70.0
	return Rect2(left, size.y * 0.14, maxf(size.x - left - 60.0, 300.0), size.y * 0.36)


func _process(delta: float) -> void:
	super(delta)
	var rect := _chart_rect()
	_text.size.x = LIST_WIDTH + 20.0
	var below := rect.end.y + 40.0 + LOG_LINES * 24.0
	_detail.position = Vector2(rect.position.x, below)
	_detail.size = Vector2(rect.size.x, maxf(size.y - below - 70.0, 80.0))


func _draw() -> void:
	super()
	if journey == null:
		return
	var rect := _chart_rect()
	draw_rect(rect.grow(16.0), Color(0.12, 0.1, 0.08, 0.85))
	draw_rect(rect.grow(16.0), Color(GOLD, 0.35), false, 2.0)
	var list := steps(journey, level != null and is_instance_valid(level) and not level.card in ["camp", "lost"])
	var count := list.size()
	var a := Vector2(rect.position.x + 40.0, rect.get_center().y)
	var b := Vector2(rect.end.x - 40.0, rect.get_center().y)
	# The road, a little crooked, from A to B.
	var points := PackedVector2Array()
	for k in 41:
		var t := k / 40.0
		points.append(_road_point(a, b, t, rect))
	draw_polyline(points, Color(INK, 0.5), 3.0, true)
	_place(a, journey.start, "A")
	_place(b, journey.goal, "B")
	for k in count:
		var t := float(k + 1) / float(count + 1)
		_step(_road_point(a, b, t, rect), list[k], k % 2 == 0)
	for detour: Dictionary in journey.detours:  # side paths taken: the card they went round, off the route
		_detour(a, b, rect, list, detour)
	if journey.can_take_side_path():
		_fork(a, b, rect, count, journey.behind.size())
	for at: int in journey.breaks:  # where the Caravan broke: a red cross on the road
		_broke(_road_point(a, b, (float(at) + 0.5) / float(count + 1), rect))
	var lost_at := Vector2.INF
	for k in journey.strays.size():
		var stray: Array = journey.strays[k]
		var end := _stray(_road_point(a, b, (float(stray[0]) + 0.5) / float(count + 1), rect), int(stray[1]), rect, k)
		if k == journey.strays.size() - 1 and journey.lost > 0:
			lost_at = end
	if lost_at != Vector2.INF:
		_wagon(lost_at)
	else:
		var t_wagon := (wagon_at(journey, level) + 0.5) / float(count + 1)
		_wagon(_road_point(a, b, clampf(t_wagon, 0.02, 0.98), rect))
	# The trip so far.
	var y := rect.end.y + 44.0
	Ui.text(self, Vector2(rect.position.x, y), "The trip so far", 18, GOLD)
	var shown := journey.log.slice(maxi(journey.log.size() - LOG_LINES + 1, 0))
	if shown.is_empty():
		shown = ["Nothing yet: the road is all ahead."]
	for line: String in shown:
		y += 24.0
		Ui.text(self, Vector2(rect.position.x, y), line, 16, Color(INK, 0.8))


func _road_point(a: Vector2, b: Vector2, t: float, rect: Rect2) -> Vector2:
	return a.lerp(b, t) + Vector2(0, sin(t * TAU * 1.5) * rect.size.y * 0.12)


func _place(at: Vector2, name: String, letter: String) -> void:
	draw_circle(at, 16.0, Color(0.2, 0.17, 0.13))
	draw_arc(at, 16.0, 0, TAU, 24, GOLD, 2.0, true)
	Ui.text(self, at + Vector2(0, 7), letter, 20, GOLD, Ui.CENTER)
	Ui.text(self, at + Vector2(0, 44), name, 17, INK, Ui.CENTER)


## A card: a small upright card on the road, its name above or below.
func _step(at: Vector2, step: Dictionary, above: bool) -> void:
	var card := Rect2(at - Vector2(15, 21), Vector2(30, 42))
	var state: String = step.state
	var face: Color = SUIT_COLOR.get(step.suit, FADED)
	match state:
		"walked":
			draw_rect(card, Color(face, 0.45))
		"here":
			draw_rect(card.grow(4.0), Color(GOLD, 0.6))
			draw_rect(card, face)
		"known", "suit":
			draw_rect(card, Color(face, 0.8))
		_:
			draw_rect(card, Color(0.18, 0.15, 0.12))
			Ui.text(self, at + Vector2(0, 8), "?", 22, FADED, Ui.CENTER)
	draw_rect(card, Color(INK, 0.7), false, 1.5)
	if state == "unknown":
		return  # a face-down card says nothing more
	var label: String = step.label
	var color := FADED if state == "unknown" else (GOLD if state == "here" else INK)
	var y := -34.0 if above else 44.0
	Ui.text(self, at + Vector2(0, y), label, 15, color, Ui.CENTER)
	if str(step.note) != "":
		Ui.text(self, at + Vector2(0, y + (-17.0 if above else 17.0)), str(step.note), 13, Color(INK, 0.55), Ui.CENTER)


## Where a side path leaves the road: off the next card, two ways into the trees.
func _fork(a: Vector2, b: Vector2, rect: Rect2, count: int, next: int) -> void:
	if next >= count:
		return
	var from := _road_point(a, b, float(next + 1) / float(count + 1), rect) - Vector2(0, 24)
	var offer: Array = journey.side_offer
	for i in 2:
		var to := from + Vector2(-60.0 + 120.0 * i, -rect.size.y * 0.32)
		draw_dashed_line(from, to, Color(INK, 0.45), 2.0, 6.0)
		var label := _name(str(offer[i])) if i < offer.size() else "?"
		Ui.text(self, to + Vector2(0, -6), label, 13, Color(INK, 0.7), Ui.CENTER)
	Ui.text(self, from + Vector2(0, -rect.size.y * 0.32 - 26.0), "side paths", 13, Color(GOLD, 0.7), Ui.CENTER)


## A side path taken: the card it skipped, greyed, below the two it took instead (the side paths' fork is above), with the old road dashed to it.
func _detour(a: Vector2, b: Vector2, rect: Rect2, list: Array[Dictionary], detour: Dictionary) -> void:
	var ids: Array = list.map(func(s: Dictionary) -> String: return str(s.id))
	var k1 := ids.find(detour.cards[0])
	var k2 := ids.find(detour.cards[1])
	if k1 < 0 or k2 < 0 or absi(k1 - k2) != 1:
		return
	var count := list.size()
	var lo := mini(k1, k2)
	var before := a if lo == 0 else _road_point(a, b, float(lo) / float(count + 1), rect)
	var after := b if lo + 2 >= count else _road_point(a, b, float(lo + 3) / float(count + 1), rect)
	var mid := _road_point(a, b, float(lo + 1.5) / float(count + 1), rect) + Vector2(0, rect.size.y * 0.3)
	draw_dashed_line(before, mid, Color(FADED, 0.7), 2.0, 6.0)
	draw_dashed_line(mid, after, Color(FADED, 0.7), 2.0, 6.0)
	var card := Rect2(mid - Vector2(12, 17), Vector2(24, 34))
	draw_rect(card, Color(0.18, 0.15, 0.12))
	draw_rect(card, Color(FADED, 0.8), false, 1.5)
	Ui.text(self, mid + Vector2(0, 34), "%s (gone round)" % _name(str(detour.skipped)), 13, FADED, Ui.CENTER)


## Where the Caravan wandered off the road: a dotted scrawl into the margin, a loop for each Lost area,
## and back. Returns where it ends (where the wagon is, while you're still lost).
func _stray(from: Vector2, areas: int, rect: Rect2, k: int) -> Vector2:
	var down := 1.0 if k % 2 == 0 else -1.0
	var reach := rect.size.y * 0.42
	var points := PackedVector2Array()
	var steps_in := 10 + areas * 8
	for s in steps_in + 1:
		var t := float(s) / float(steps_in)
		var loop := t * areas * TAU
		points.append(from + Vector2(sin(loop) * 16.0 + sin(t * 9.0 + k) * 5.0, down * (sin(t * PI) * reach * 0.5 + (1.0 - cos(loop)) * 7.0 + t * reach * 0.5)))
	for s in points.size() - 1:
		if s % 2 == 0:
			draw_line(points[s], points[s + 1], Color("c8a070", 0.85), 2.0, true)
	var end := points[-1]
	var label := "Lost" if areas == 1 else "Lost, %d areas" % areas
	Ui.text(self, end + Vector2(22.0, 5.0), label, 14, Color("c8a070"))
	return end


func _broke(at: Vector2) -> void:
	var red := Color("c2452d")
	draw_line(at + Vector2(-9, -9), at + Vector2(9, 9), red, 3.0, true)
	draw_line(at + Vector2(-9, 9), at + Vector2(9, -9), red, 3.0, true)
	Ui.text(self, at + Vector2(-50, 5), "broke", 13, red)


func _wagon(at: Vector2) -> void:
	if journey.wrecked:  # no wagon: a figure on foot, standing over the road
		var head := at + Vector2(0, -34)
		draw_circle(head, 4.0, Color("d8cfb8"))
		draw_line(head + Vector2(0, 4), head + Vector2(0, 16), Color("d8cfb8"), 2.5, true)
		Ui.text(self, head + Vector2(0, -10), "on foot", 13, Color("c2452d"), Ui.CENTER)
		return
	var body := Rect2(at + Vector2(-13, -10), Vector2(26, 13))
	draw_rect(body, Color("d8cfb8"))
	draw_rect(body, Color("6b4a2b"), false, 2.0)
	draw_circle(at + Vector2(-7, 5), 4.0, Color("3a2818"))
	draw_circle(at + Vector2(7, 5), 4.0, Color("3a2818"))
	if journey.limping:
		Ui.text(self, at + Vector2(0, 26), "torn up", 13, Color("c2452d"), Ui.CENTER)
