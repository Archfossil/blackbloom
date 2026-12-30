class_name CraftStation
extends Control
## A workbench played by hand: a list of steps, each a small job for the stick and one button, drawn flat
## over the world. Cozy, not a test of nerve: no step has a clock. The scored steps each give 0..1, and
## their average becomes a bonus on the roll, BONUS_MOST either way. Leave it to the dice at any point
## and the roll is made plain.
##
## The cauldron's steps are CAULDRON: put the material in, grind it to its fill line, keep the fire in
## its band with the bellows (past the top, the brew spoils), stir steadily, and decant. Another bench
## (the forge) can bring its own list: each step is a name with a `_feed_<name>` and a `_draw_<name>`.

## {"skipped", "spoiled", "score" (0..1), "bonus" (-BONUS_MOST..BONUS_MOST), "scores" by step}
signal finished(result: Dictionary)

const DESIGN := Vector2(1920, 1080)
const CHALK := Color("e8e2d6")
const FAINT := Color(0.91, 0.89, 0.84, 0.35)
const GOOD := Color("8ac06a")
const HOT := Color("c8442a")
const WOOD := Color("8a6a44")
const STONE := Color("6a6660")

const CAULDRON: Array[String] = ["put_in", "grind", "heat", "stir", "decant"]
const SCORED: Array[String] = ["grind", "heat", "stir"]
const STEP_NAME := {"put_in": "Put in", "grind": "Grind", "heat": "Heat", "stir": "Stir", "decant": "Decant"}
const BONUS_MOST := 3
## Each tier of the skill widens every band by a fifth.
const WIDEN := 0.2

# Grind: the rod follows the stick about a cutaway bowl. Moving it through the material wears it down.
const BOWL := Vector2(960, 470)
const BOWL_R := 300.0
const PILE_DEEP := 0.62        ## how far up the bowl a fully ground pile reaches, as a share of its radius
const GRIND_RATE := 0.00009    ## of the material, per design pixel the rod moves through it
const GRIND_FAST := 500.0      ## the rod must move this fast (px/s) to bite
const GRIND_HALF := 0.06       ## half the fill line's band
const GRIND_FALL := 0.3        ## how far past the band before the step scores nothing
const PARTICLES := 260

# Heat: hold to work the bellows; the needle climbs while held and sinks when not.
const HEAT_UP := 0.32
const HEAT_DOWN := 0.14
const HEAT_EASE := 2.5         ## how quickly the needle answers the bellows
const HEAT_AT := 0.55          ## the band's middle
const HEAT_HALF := 0.08
const HEAT_RED := 0.86         ## from here it's too hot, and at 1 the brew spoils
const HEAT_WORK := 5.0         ## seconds in the band to bring it on

# Stir: turn the stick round steadily.
const STIR_TURN := 0.9         ## turns a second, the steady pace
const STIR_HALF := 0.4         ## the pace's band, as a share of it
const STIR_TURNS := 6.0

var title := ""
var stuff := {}
var colour := Color("a8a8a8")
var form := ""
var tier := 0
var steps: Array[String] = CAULDRON.duplicate()
var step := 0
var scores := {}
var spoiled := false
var done := false

var target := 0.5              ## the material's fill line
var ground := 0.0
var _tip := BOWL
var _bit := 0.0                ## ground since the last crunch was heard
var _bits: Array[Vector2] = []
var _shape: Array[float] = []
var _rng := RandomNumberGenerator.new()

var heat := 0.0
var _heat_v := 0.0
var _heat_in := 0.0
var _heat_out := 0.0
var _heat_started := false
var _bubble := 0.0

var _angle := 0.0
var _had_angle := false
var stir_pace := 0.0           ## smoothed turns a second
var turned := 0.0
var _stir_in := 0.0
var _stir_all := 0.0
var _stir_heard := 0.0

var _fall := 0.0               ## put in: the material dropping into the bowl
var _pour := 0.0               ## decant: the vessel filling
var _seat: Seat
var _opened_frame := 0
var _scale := 1.0
var _offset := Vector2.ZERO


static func create(seat: Seat, p_title: String, p_material: Dictionary, p_colour: Color, p_tier: int, p_form := "",
		p_steps: Array[String] = CAULDRON) -> CraftStation:
	var s := CraftStation.new()
	s._seat = Seat.new(seat.device if seat else Controls.seats[0].device)
	s._seat.poll()
	s._seat.poll()  # whatever is held as it opens is old news
	s.title = p_title
	s.stuff = p_material
	s.colour = p_colour
	s.tier = p_tier
	s.form = p_form
	s.steps = p_steps.duplicate()
	s.target = grind_target(p_material)
	s._rng.seed = hash(String(p_material.get("name", p_title)))
	for k in 14:
		s._shape.append(s._rng.randf_range(0.78, 1.12))
	return s


## Where a material likes its fill line: some want only a gentle mash, some a fine powder. The same
## material always wants the same.
static func grind_target(item: Dictionary) -> float:
	var h := absi(hash(String(item.get("name", "")))) % 1000
	return 0.3 + 0.55 * h / 999.0


static func grind_word(t: float) -> String:
	return "a gentle mash" if t < 0.45 else "a coarse grind" if t < 0.65 else "a fine powder"


## How much wider each band is in this hand.
func widen() -> float:
	return 1.0 + WIDEN * tier


func current() -> String:
	return steps[step] if step < steps.size() else ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_opened_frame = Engine.get_process_frames()


func _process(delta: float) -> void:
	_seat.poll()
	if Engine.get_process_frames() == _opened_frame or done:
		return
	if _seat.just_pressed("case_close"):
		skip()
		return
	feed(_seat.move_vector(), _seat.pressed("case_grab"), _seat.just_pressed("case_grab"), delta)
	queue_redraw()


## One frame's input: the stick, the button held, the button just pressed. Tests drive it directly.
func feed(stick: Vector2, hold: bool, press: bool, delta: float) -> void:
	if done:
		return
	match current():
		"put_in": _feed_put_in(press, delta)
		"grind": _feed_grind(stick, press, delta)
		"heat": _feed_heat(hold, delta)
		"stir": _feed_stir(stick, delta)
		"decant": _feed_decant(press, delta)


func _next() -> void:
	step += 1
	if step >= steps.size():
		_finish()


func skip() -> void:
	if done:
		return
	done = true
	finished.emit({"skipped": true, "spoiled": false, "score": 0.5, "bonus": 0, "scores": {}})


func _finish() -> void:
	done = true
	var total := 0.0
	var n := 0
	for s: String in scores:
		total += float(scores[s])
		n += 1
	var score := total / n if n > 0 else 0.5
	finished.emit({"skipped": false, "spoiled": spoiled, "score": score, "bonus": bonus_for(score), "scores": scores.duplicate()})


## The average score, as a bonus on the roll: middling work is no help and no harm.
static func bonus_for(score: float) -> int:
	return clampi(roundi((score - 0.5) * 2.0 * BONUS_MOST), -BONUS_MOST, BONUS_MOST)


static func word_for(score: float) -> String:
	return "Fine work" if score >= 0.85 else "Good" if score >= 0.6 else "Fair" if score >= 0.35 else "Rough"


# --- Put in ---

func _feed_put_in(press: bool, delta: float) -> void:
	if _fall > 0.0:
		_fall += delta * 2.5
		if _fall >= 1.0:
			_next()
	elif press:
		_fall = 0.01
		Sfx.play("bubble", null, -14.0, false)


# --- Grind ---

func _bottom() -> float:
	return BOWL.y + BOWL_R


func pile_top() -> float:
	return _bottom() - ground * PILE_DEEP * BOWL_R


func line_y(share: float) -> float:
	return _bottom() - share * PILE_DEEP * BOWL_R


func lump_radius() -> float:
	return 26.0 + 84.0 * sqrt(maxf(1.0 - ground, 0.0))


func lump_centre() -> Vector2:
	return Vector2(BOWL.x, pile_top() - lump_radius() * 0.75)


func _feed_grind(stick: Vector2, press: bool, delta: float) -> void:
	var want := BOWL + Vector2(stick.x, maxf(stick.y, -0.15)) * BOWL_R * 0.92
	var was := _tip
	_tip = _tip.lerp(want, minf(1.0, delta * 14.0))
	if _tip.distance_to(BOWL) > BOWL_R - 14.0:
		_tip = BOWL + (_tip - BOWL).normalized() * (BOWL_R - 14.0)
	var moved := was.distance_to(_tip)
	if ground < 1.0 and delta > 0.0 and moved / delta >= GRIND_FAST and _tip.distance_to(lump_centre()) < lump_radius() + 16.0:
		grind_by(moved * GRIND_RATE)
	if press:
		scores["grind"] = grind_score()
		_next()


func grind_by(amount: float) -> void:
	var before := ground
	ground = minf(ground + amount, 1.0)
	_bit += ground - before
	if _bit >= 0.025:
		_bit = 0.0
		Sfx.play("grind", null, -12.0, false)
	while _bits.size() < int(ground * PARTICLES):
		var y := _rng.randf_range(pile_top(), _bottom() - 6.0)
		var half := sqrt(maxf(BOWL_R * BOWL_R - pow(y - BOWL.y, 2.0), 0.0)) - 12.0
		_bits.append(Vector2(BOWL.x + _rng.randf_range(-half, half), y))


## 1 inside the fill line's band, falling to 0 a little way past it either side.
func grind_score() -> float:
	var off := absf(ground - target) - GRIND_HALF * widen()
	return clampf(1.0 - off / GRIND_FALL, 0.0, 1.0) if off > 0.0 else 1.0


# --- Heat ---

func heat_band() -> Vector2:
	var half := HEAT_HALF * widen()
	return Vector2(HEAT_AT - half, minf(HEAT_AT + half, HEAT_RED - 0.01))


func _feed_heat(hold: bool, delta: float) -> void:
	var was_held := _heat_v > 0.0
	_heat_v = lerpf(_heat_v, HEAT_UP if hold else -HEAT_DOWN, minf(1.0, delta * HEAT_EASE))
	if hold and not was_held:
		Sfx.play("bellows", null, -12.0, false)
	heat = clampf(heat + _heat_v * delta, 0.0, 1.0)
	var band := heat_band()
	var inside := heat >= band.x and heat <= band.y
	_heat_started = _heat_started or inside
	if inside:
		_heat_in += delta
		_bubble -= delta
		if _bubble <= 0.0:
			_bubble = 0.7
			Sfx.play("bubble", null, -14.0, false)
	elif _heat_started:
		_heat_out += delta
	if heat >= 1.0:
		spoiled = true
		scores["heat"] = 0.0
		_finish()
	elif _heat_in >= HEAT_WORK:
		scores["heat"] = heat_score()
		_next()


## The share of the time since the brew first came up to heat that it stayed in the band.
func heat_score() -> float:
	return clampf(_heat_in / maxf(_heat_in + _heat_out * 0.6, 0.001), 0.0, 1.0)


# --- Stir ---

func _feed_stir(stick: Vector2, delta: float) -> void:
	if stick.length() < 0.5 or delta <= 0.0:
		_had_angle = false
		stir_pace = lerpf(stir_pace, 0.0, minf(1.0, delta * 3.0))
		return
	var a := stick.angle()
	if _had_angle:
		var turn := absf(wrapf(a - _angle, -PI, PI)) / TAU
		turned += turn
		stir_pace = lerpf(stir_pace, turn / delta, minf(1.0, delta * 4.0))
		_stir_all += delta
		if absf(stir_pace - STIR_TURN) <= STIR_TURN * STIR_HALF * widen():
			_stir_in += delta
		_stir_heard += turn
		if _stir_heard >= 0.5:
			_stir_heard = 0.0
			Sfx.play("stir", null, -14.0, false)
	_angle = a
	_had_angle = true
	if turned >= STIR_TURNS:
		scores["stir"] = stir_score()
		_next()


func stir_score() -> float:
	return clampf(_stir_in / maxf(_stir_all, 0.001) * 1.15, 0.0, 1.0)


# --- Decant ---

func _feed_decant(press: bool, delta: float) -> void:
	if _pour > 0.0:
		_pour += delta * 1.2
		if _pour >= 1.0:
			_next()
	elif press:
		_pour = 0.01
		Sfx.play("pour", null, -10.0, false)


# --- Drawing ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.04, 0.9))
	_scale = minf(size.x / DESIGN.x, size.y / DESIGN.y)
	_offset = (size - DESIGN * _scale) / 2.0
	draw_set_transform(_offset, 0.0, Vector2.ONE * _scale)
	Ui.text(self, Vector2(DESIGN.x / 2.0, 70), title, 30, CHALK, Ui.CENTER)
	_draw_steps()
	match current():
		"put_in": _draw_put_in()
		"grind": _draw_grind()
		"heat": _draw_heat()
		"stir": _draw_stir()
		"decant": _draw_decant()
	Ui.text(self, Vector2(DESIGN.x / 2.0, DESIGN.y - 40), "[%s]  Leave it to the dice" % _seat.label("case_close"), 18, FAINT, Ui.CENTER)


func _draw_steps() -> void:
	var x := DESIGN.x / 2.0 - (steps.size() - 1) * 120.0
	for k in steps.size():
		var s := steps[k]
		var col := CHALK if k == step else (FAINT if k > step else Color(CHALK, 0.6))
		Ui.text(self, Vector2(x, 120), String(STEP_NAME.get(s, s.capitalize())), 22 if k == step else 18, col, Ui.CENTER)
		if scores.has(s):
			Ui.text(self, Vector2(x, 146), word_for(float(scores[s])), 15, GOOD if float(scores[s]) >= 0.6 else FAINT, Ui.CENTER)
		x += 240.0


## The stick, or all four keys on a keyboard.
func _stick() -> String:
	return _seat.label("move_forward") if _seat.is_pad() else "WASD"


func _hint(text: String) -> void:
	Ui.text(self, Vector2(DESIGN.x / 2.0, 950), text, 20, CHALK, Ui.CENTER)


func _draw_bowl() -> void:
	var pts := PackedVector2Array()
	for k in 33:
		pts.append(BOWL + Vector2.from_angle(PI * k / 32.0) * (BOWL_R + 26.0))
	for k in 33:
		pts.append(BOWL + Vector2.from_angle(PI - PI * k / 32.0) * BOWL_R)
	draw_colored_polygon(pts, STONE)
	draw_arc(BOWL, BOWL_R, 0.0, PI, 48, Color(0, 0, 0, 0.5), 3.0)
	draw_line(BOWL + Vector2(-BOWL_R - 26, 0), BOWL + Vector2(BOWL_R + 26, 0), Color(STONE, 0.8).lightened(0.2), 4.0)


func _draw_lump(at: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for k in _shape.size():
		pts.append(at + Vector2.from_angle(TAU * k / _shape.size()) * r * _shape[k])
	draw_colored_polygon(pts, colour)
	pts.append(pts[0])
	draw_polyline(pts, colour.darkened(0.45), 3.0)
	draw_circle(at + Vector2(-r * 0.3, -r * 0.3), r * 0.18, Color(colour.lightened(0.4), 0.6))


func _draw_put_in() -> void:
	_draw_bowl()
	var at := Vector2(BOWL.x, lerpf(220.0, _bottom() - lump_radius() * 0.75, ease(_fall, 2.0)))
	_draw_lump(at, lump_radius())
	Ui.text(self, Vector2(DESIGN.x / 2.0, 880), String(stuff.get("name", "The materials")), 22, colour.lightened(0.3), Ui.CENTER)
	_hint("[%s]  Put it in the bowl" % _seat.label("case_grab"))


func _draw_grind() -> void:
	_draw_bowl()
	for b in _bits:
		draw_circle(b, 5.0, colour.darkened(_rng_shade(b)))
	if ground < 1.0:
		_draw_lump(lump_centre(), lump_radius())
	var band := GRIND_HALF * widen()
	var lo := line_y(clampf(target - band, 0.0, 1.0))
	var hi := line_y(clampf(target + band, 0.0, 1.0))
	draw_rect(Rect2(BOWL.x - BOWL_R - 60, hi, 30, lo - hi), Color(GOOD, 0.45))
	draw_dashed_line(Vector2(BOWL.x - BOWL_R - 60, line_y(target)), Vector2(BOWL.x + BOWL_R + 60, line_y(target)), Color(GOOD, 0.7), 2.0, 14.0)
	draw_rect(Rect2(BOWL.x - BOWL_R - 60, pile_top(), 30, _bottom() - pile_top()), Color(colour, 0.8))
	var handle := _tip + Vector2((_tip.x - BOWL.x) * 0.35, -340.0)
	draw_line(handle, _tip, WOOD, 26.0)
	draw_circle(_tip, 20.0, WOOD.lightened(0.15))
	draw_circle(handle, 13.0, WOOD)
	Ui.text(self, Vector2(DESIGN.x / 2.0, 880), "%s wants %s: grind it to the green line." % [String(stuff.get("name", "This")), grind_word(target)],
		20, CHALK, Ui.CENTER)
	_hint("[%s]  Work the rod      [%s]  That's enough" % [_stick(), _seat.label("case_grab")])


func _rng_shade(b: Vector2) -> float:
	return fmod(absf(b.x * 0.37 + b.y * 0.91), 1.0) * 0.35


func _draw_heat() -> void:
	# The pot over its fire, with the bellows beside it.
	var pot := Vector2(820, 560)
	var glow := clampf(heat, 0.0, 1.0)
	for k in 7:
		var x := pot.x - 120 + k * 40.0
		var tall := 40.0 + 110.0 * glow * (0.7 + 0.3 * sin(Time.get_ticks_msec() / 90.0 + k))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 18, 760), Vector2(x + 18, 760), Vector2(x, 760 - tall)]),
			Color(1.0, 0.45 + 0.3 * glow, 0.1, 0.55 + 0.4 * glow))
	draw_rect(Rect2(pot.x - 170, 520, 340, 200), Color("3a3a3c"))
	draw_rect(Rect2(pot.x - 160, 530, 320, 34), colour.darkened(0.2))
	var squeeze := clampf(_heat_v / HEAT_UP, 0.0, 1.0)
	var bel := Vector2(1130, 700)
	draw_colored_polygon(PackedVector2Array([bel, bel + Vector2(170, -60 + 40 * squeeze), bel + Vector2(170, 60 - 40 * squeeze)]), WOOD)
	draw_line(bel, bel + Vector2(-140, 20), STONE, 10.0)
	# The gauge.
	var g := Rect2(1420, 260, 60, 520)
	draw_rect(g, Color(0.08, 0.08, 0.08))
	var band := heat_band()
	draw_rect(Rect2(g.position.x, g.end.y - band.y * g.size.y, g.size.x, (band.y - band.x) * g.size.y), Color(GOOD, 0.6))
	draw_rect(Rect2(g.position.x, g.position.y, g.size.x, (1.0 - HEAT_RED) * g.size.y), Color(HOT, 0.7))
	draw_rect(g, CHALK, false, 2.0)
	var y := g.end.y - heat * g.size.y
	draw_line(Vector2(g.position.x - 20, y), Vector2(g.end.x + 20, y), CHALK, 4.0)
	Ui.bar(self, Rect2(620, 800, 400, 14), clampf(_heat_in / HEAT_WORK, 0.0, 1.0), GOOD)
	Ui.text(self, Vector2(820, 850), "Keep it in the green till it takes. Into the red and it spoils.", 20, CHALK, Ui.CENTER)
	_hint("Hold [%s]  Work the bellows" % _seat.label("case_grab"))


func _draw_stir() -> void:
	var c := Vector2(960, 520)
	draw_circle(c, 290.0, Color("3a3a3c"))
	draw_circle(c, 260.0, colour.darkened(0.25))
	var swirl := turned * TAU
	for k in 3:
		draw_arc(c, 70.0 + 60.0 * k, swirl + k, swirl + k + 2.2, 24, Color(colour.lightened(0.3), 0.45), 4.0)
	var spoon := c + Vector2.from_angle(_angle if _had_angle else -PI / 2) * 150.0
	draw_line(spoon, spoon + (spoon - c).normalized() * 220.0, WOOD, 18.0)
	draw_circle(spoon, 26.0, WOOD.lightened(0.1))
	# The pace, against its band.
	var m := Rect2(1360, 380, 40, 300)
	draw_rect(m, Color(0.08, 0.08, 0.08))
	var most := STIR_TURN * 2.0
	var half := STIR_TURN * STIR_HALF * widen()
	var lo := clampf((STIR_TURN - half) / most, 0.0, 1.0)
	var hi := clampf((STIR_TURN + half) / most, 0.0, 1.0)
	draw_rect(Rect2(m.position.x, m.end.y - hi * m.size.y, m.size.x, (hi - lo) * m.size.y), Color(GOOD, 0.6))
	draw_rect(m, CHALK, false, 2.0)
	var y := m.end.y - clampf(stir_pace / most, 0.0, 1.0) * m.size.y
	draw_line(Vector2(m.position.x - 16, y), Vector2(m.end.x + 16, y), CHALK, 4.0)
	Ui.bar(self, Rect2(760, 850, 400, 14), clampf(turned / STIR_TURNS, 0.0, 1.0), GOOD)
	_hint("Turn [%s] round, steady: keep the pace in the green" % _stick())


func _draw_decant() -> void:
	var what := {"": "the vial", "troche": "the tin", "syringe": "the syringes", "elixir": "the flask", "camp": "the vial"}.get(form, "the vial") as String
	var v := Rect2(900, 420, 120, 360)
	draw_rect(Rect2(v.position.x, v.end.y - v.size.y * clampf(_pour, 0.0, 1.0), v.size.x, v.size.y * clampf(_pour, 0.0, 1.0)), colour)
	draw_rect(v, CHALK, false, 3.0)
	draw_rect(Rect2(v.position.x + 30, v.position.y - 40, 60, 40), CHALK, false, 3.0)
	if _pour > 0.0 and _pour < 1.0:
		draw_line(Vector2(960, 200), Vector2(960, v.end.y - v.size.y * _pour), colour, 10.0)
	_hint("[%s]  Pour it into %s" % [_seat.label("case_grab"), what])
