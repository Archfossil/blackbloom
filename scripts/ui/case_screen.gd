class_name CaseScreen
extends Control
## A hero's backpack laid open over the paused dungeon, drawn in chalk: the figure they wear
## things on, the grid of the pack, torch tubes, a lantern that holds oil, the coin pouch, and the
## ground beside them. Whatever is left on the ground when it closes becomes a pile at their feet.
## Spots the cursor can rest on: "c:x:y" a square of the pack, "g:x:y" of the ground,
## "s:slot" a place on the figure, "t:i" a torch tube, "o:i" a flask in the lantern.

signal closed

const CELL := 60.0         ## a square, smaller for a pack too wide for the page
const REACH := 4.0          ## to reach into a friend's pack
const PILE_REACH := 2.5     ## piles this close are laid out on the ground
const GROUND_COLS := 6
const GROUND_ROWS := 5
const CHALK := Color("e8e2d6")
const FAINT := Color(0.91, 0.89, 0.84, 0.35)
const BAD := Color("e0603a")
const REPEAT_FIRST := 0.3
const REPEAT := 0.09
const DESIGN := Vector2(1920, 1080)
const FIGURE := Vector2(330, 540)    ## centre of the figure
const BAG := Vector2(640, 300)       ## top-left square of the pack
const GROUND_AT := Vector2(1480, 300)
const SLOT_SIZE := 74.0
const SLOT_AT := {
	"head": Vector2(0, -260), "neck": Vector2(0, -175), "body": Vector2(0, -80), "shoulders": Vector2(-95, -232),
	"arms": Vector2(-160, -150), "hands": Vector2(160, -150),
	"main": Vector2(-190, -20), "off": Vector2(190, -20), "waist": Vector2(0, 15),
	"ring_1": Vector2(-120, 95), "ring_2": Vector2(120, 95), "feet": Vector2(0, 265),
	"holster_1": Vector2(-180, 200), "holster_2": Vector2(180, 200),
}
const MOVES := {"case_left": Vector2.LEFT, "case_right": Vector2.RIGHT, "case_up": Vector2.UP, "case_down": Vector2.DOWN}

var level: NodeLevel
## The hero being driven: the ground is at their feet, and they're the one reaching.
var me := 0
## Whose pack is open.
var who := 0
var ground := Backpack.grid(GROUND_COLS, GROUND_ROWS)
## The item in hand, how it's turned, and where it came from: {who, place, at, turns, slot}.
var held := {}
var held_turns := 0
var _from := {}
var _cursor := "c:0:0"
var _spots := {}
var _cell := CELL
var _note := ""
var _repeat := 0.0
var _opened_frame := 0
var _scale := 1.0
var _offset := Vector2.ZERO
## The controller of whoever opened it, read on its own.
var _seat: Seat
## Online, on a guest's screen: the host laid out the ground and keeps the piles.
## What would go into a pile waits here to go back with the packs.
var remote := false
var dropped: Array[Dictionary] = []
## The card for what's under the cursor, once it's rested there a moment (ItemCard.DELAY), or for what's in hand.
var card: ItemCard
var _resting := 0.0
var _rested_on := ""


static func create(p_level: NodeLevel, p_me: int, seat: Seat = null) -> CaseScreen:
	var s := CaseScreen.new()
	s._seat = Seat.new(seat.device if seat else Controls.seats[0].device)
	# Whatever is held as it opens is old news.
	s._seat.poll()
	s._seat.poll()
	s.level = p_level
	s.me = p_me
	s.who = p_me
	return s


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_opened_frame = Engine.get_process_frames()
	if not remote:
		lay_out_piles()
	_layout()
	card = ItemCard.new()
	add_child(card)


func lay_out_piles() -> void:
	gather(level, _me_hero().global_position, ground)


## Piles within reach are spread on the ground, as much as fits.
static func gather(p_level: NodeLevel, at: Vector3, into: Backpack) -> void:
	for pile in p_level.piles_near(at, PILE_REACH):
		var keep: Array[Dictionary] = []
		for piece in pile.pieces:
			if not into.stow_grid(piece):
				keep.append(piece)
		pile.pieces = keep
		if keep.is_empty():
			pile.enabled = false
			pile.visible = false


func _to_floor(pieces: Array[Dictionary]) -> void:
	if remote:
		dropped.append_array(pieces)
	else:
		level.drop_pile(pieces, _me_hero().global_position)


func _me_hero() -> Fighter:
	return level.heroes[me]


func _case() -> Backpack:
	return Run.party[who].case


## Can the driven hero get their hands into this pack?
func reaches(i: int) -> bool:
	if i == me:
		return true
	var h := level.heroes[i]
	return h.state != Fighter.State.DEAD and h.visible and not h.escaped and h.flat_distance(_me_hero()) < REACH


func _open_to() -> Array[int]:
	var out: Array[int] = []
	for i in level.heroes.size():
		if level.heroes[i].state != Fighter.State.DEAD and level.heroes[i].visible:
			out.append(i)
	return out


# --- Layout ---

func _layout() -> void:
	_spots.clear()
	var case := _case()
	_cell = minf(CELL, (GROUND_AT.x - BAG.x - 200.0) / case.cols)  # the torch tubes go between
	for y in case.rows:
		for x in case.cols:
			_spots["c:%d:%d" % [x, y]] = Rect2(BAG + Vector2(x, y) * _cell, Vector2.ONE * _cell)
	for y in GROUND_ROWS:
		for x in GROUND_COLS:
			_spots["g:%d:%d" % [x, y]] = Rect2(GROUND_AT + Vector2(x, y) * _cell, Vector2.ONE * _cell)
	for slot: String in Items.SLOTS:
		_spots["s:" + slot] = Rect2(FIGURE + SLOT_AT[slot] - Vector2.ONE * SLOT_SIZE / 2.0, Vector2.ONE * SLOT_SIZE)
	for i in Backpack.TORCH_ROOM:
		_spots["t:%d" % i] = Rect2(_tubes_at() + Vector2(i * 46.0, 0), Vector2(36, 140))
	for i in Backpack.OIL_ROOM if _case().lantern else 0:
		_spots["o:%d" % i] = Rect2(_lantern_at() + Vector2(-50 + i * 54.0, -22), Vector2(46, 46))
	if not _spots.has(_cursor):
		_cursor = "c:0:0"


func _tubes_at() -> Vector2:
	return BAG + Vector2(_case().cols * _cell + 50, 10)


func _lantern_at() -> Vector2:
	return BAG + Vector2(_case().cols * _cell * 0.5, Backpack.ROWS * _cell + 150)


func _pouch_at() -> Vector2:
	return _lantern_at() + Vector2(150, -10)


# --- Input ---

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _seat.owns_mouse():
		var p: Vector2 = (event.position - _offset) / _scale
		for id: String in _spots:
			if (_spots[id] as Rect2).has_point(p):
				_cursor = id
				queue_redraw()
				return


func _process(delta: float) -> void:
	_seat.poll()
	if Engine.get_process_frames() == _opened_frame:
		return  # the press that opened it
	var dir := Vector2.ZERO
	var fresh := false
	for action: String in MOVES:
		if _seat.pressed(action):
			dir = MOVES[action]
			fresh = fresh or _seat.just_pressed(action)
	if dir != Vector2.ZERO:
		_repeat -= delta
		if fresh or _repeat <= 0.0:
			move(dir)
			_repeat = REPEAT_FIRST if fresh else REPEAT
	if _seat.just_pressed("case_grab"):
		press()
	elif _seat.just_pressed("case_turn"):
		turn()
	elif _seat.just_pressed("case_drop"):
		drop()
	elif _seat.just_pressed("case_sort"):
		organise()
	elif _seat.just_pressed("case_prev"):
		switch(-1)
	elif _seat.just_pressed("case_next"):
		switch(1)
	elif _seat.just_pressed("case_close"):
		if held.is_empty():
			close()
		else:
			put_back()
	_update_card(delta)
	queue_redraw()


## Up after the cursor's rested a moment on something, at once for what's in hand; down when there's nothing.
func _update_card(delta: float) -> void:
	var item := held if not held.is_empty() else item_at(_cursor)
	var spot := "held" if not held.is_empty() else _cursor
	if spot != _rested_on:
		_rested_on = spot
		_resting = 0.0
	_resting += delta
	if item.is_empty():
		card.hide_card()
	elif not held.is_empty() or _resting >= ItemCard.DELAY:
		card.show_item(item, _case().proficiency, level.heroes[who] if who < level.heroes.size() else null, _against(item))


## What the item under the cursor or in hand would replace on the figure (ItemCards.worn_against): held over
## a place it fits, that place's piece. Nothing for a piece that's worn, or just taken off and not yet over a place.
func _against(item: Dictionary) -> Array:
	var over := _cursor.trim_prefix("s:") if _cursor.begins_with("s:") else ""
	if held.is_empty():
		return [] if over else ItemCards.worn_against(item, _case().worn)
	if over == "" and _from.get("place", "") == "s":
		return []
	return ItemCards.worn_against(held, _case().worn, over)


## To the nearest spot that way, preferring ones straight ahead.
func move(dir: Vector2) -> void:
	var from := (_spots[_cursor] as Rect2).get_center()
	var best := ""
	var best_score := INF
	for id: String in _spots:
		var d := (_spots[id] as Rect2).get_center() - from
		var along := d.dot(dir)
		if along < 1.0:
			continue
		var score := along + absf(d.cross(dir)) * 2.5
		if score < best_score:
			best_score = score
			best = id
	if best:
		_cursor = best
		Sfx.play("tick")


func switch(step: int) -> void:
	var open := _open_to()
	who = open[posmod(open.find(who) + step, open.size())]
	_note = "" if reaches(who) else "%s is too far away to reach into" % level.heroes[who].display_name
	_layout()


# --- Picking up and putting down ---

## What's under a spot: [item, the placement or slot it's in].
func item_at(id: String) -> Dictionary:
	var bits := id.split(":")
	match bits[0]:
		"c", "g":
			var p := (_case() if bits[0] == "c" else ground).occupant(Vector2i(int(bits[1]), int(bits[2])))
			return p.get("item", {})
		"s":
			return _case().worn.get(bits[1], {})
		"t":
			return {"kind": "torch"} if int(bits[1]) < _case().torches else {}
		"o":
			return {"kind": "oil"} if int(bits[1]) < _case().oil else {}
	return {}


func press() -> void:
	var kind := _cursor.get_slice(":", 0)
	if kind != "g" and not reaches(who):
		_note = "%s is too far away to reach into" % level.heroes[who].display_name
		return
	_note = ""
	if held.is_empty():
		lift(_cursor)
	else:
		put(_cursor)


func lift(id: String) -> void:
	var bits := id.split(":")
	var case := _case()
	match bits[0]:
		"c", "g":
			var grid := case if bits[0] == "c" else ground
			var p := grid.occupant(Vector2i(int(bits[1]), int(bits[2])))
			if p.is_empty():
				return
			grid.remove(p.item)
			_hold(p.item, p.turns, {"who": who if bits[0] == "c" else -1, "place": bits[0], "at": p.at, "turns": p.turns})
		"s":
			if not case.worn.has(bits[1]):
				return
			var item: Dictionary = case.worn[bits[1]]
			case.remove(item)
			_hold(item, 0, {"who": who, "place": "s", "slot": bits[1]})
		"t":
			if case.torches <= 0:
				return
			case.torches -= 1
			_hold({"kind": "torch"}, 1, {"who": who, "place": "t"})
		"o":
			if case.oil <= 0:
				return
			case.oil -= 1
			_hold({"kind": "oil"}, 0, {"who": who, "place": "o"})
	Sfx.play("tick")


func _hold(item: Dictionary, turns: int, from: Dictionary) -> void:
	held = item
	held_turns = turns
	_from = from


func put(id: String) -> void:
	var bits := id.split(":")
	var case := _case()
	match bits[0]:
		"c", "g":
			if bits[0] == "c" and held.kind in ["torch", "oil"]:
				_note = "Torches go in the tubes" if held.kind == "torch" else "Oil goes in the lantern"
				return
			if _pour_into(case if bits[0] == "c" else ground, Vector2i(int(bits[1]), int(bits[2]))):
				return
			_into_grid(case if bits[0] == "c" else ground, Vector2i(int(bits[1]), int(bits[2])), bits[0])
		"s":
			if held.kind == "material" and bits[1] == "main":
				_oil()
				return
			if held.kind == "potion" and bits[1] == Alchemy.coats_at(held):
				_coat()
				return
			if held.kind == "potion" and bits[1] == "head" and Alchemy.drinkable(held):
				_drink_held()
				return
			if held.kind == "material" and bits[1] == "waist":
				_ready_reagent()
				return
			if not Items.fits_slot(held, bits[1]):
				_note = "%s isn't worn there" % Items.name_of(held)
				return
			if not case.trained_for(held):
				_note = Catalog.refusal(held.name, case.proficiency)
				return
			var before := case.wear(held, bits[1])
			held = {}
			if not before.is_empty():
				_hold(before, 0, {"who": who, "place": "s", "slot": bits[1]})
		"t", "o":
			var want := "torch" if bits[0] == "t" else "oil"
			if held.kind != want:
				_note = "Only torches go in the tubes" if want == "torch" else "Only oil goes in the lantern"
			elif not case.stow(held):
				_note = "No room for another"
			else:
				held = {}
	Sfx.play("tick")


## A material laid on the weapon in hand: worked into an oil (Alchemy), and used up.
func _oil() -> void:
	var hero: Fighter = level.heroes[who]
	if remote:
		_note = "Oil a weapon on the host's screen for now"
		return
	if _case().in_slot("main").is_empty():
		_note = "There's no weapon in hand to oil"
		return
	var why := Alchemy.can_oil(hero, held)
	if why:
		_note = why
		return
	Alchemy.oil(hero, held)
	_note = "%s: the next hit carries it" % held.name
	held = {}
	Sfx.play("tick")


## A blade poison or a brewed oil on the weapon in hand, a tincture on the armour worn: anyone can, out of a fight.
func _coat() -> void:
	var hero: Fighter = level.heroes[who]
	if remote:
		_note = "Coat a weapon on the host's screen for now"
		return
	if _case().in_slot("main").is_empty() and Alchemy.coats_at(held) == "main":
		_note = "There's no weapon in hand to coat"
		return
	var why := Alchemy.can_coat(held, hero)
	if why:
		_note = why
		return
	Alchemy.coat(hero, held)
	var enchant := String(Alchemy.POTIONS[held.potion].get("enchant", ""))
	_note = "%s: %s until the place is made safe" % [held.name, Enchants.data(enchant).name] if enchant else \
		"%s: the next %d hits carry it" % [held.name, Alchemy.BLADE_HITS]
	held["doses"] = Alchemy.doses_in(held) - 1  # a dose a coat; the vial stays in hand while there's more
	if Alchemy.doses_in(held) <= 0:
		held = {}
	Sfx.play("tick")


## A vial put to the Head: drink a dose of it, out of a fight (in one, the Drink button). The way to an Elixir.
func _drink_held() -> void:
	var hero: Fighter = level.heroes[who]
	if remote:
		_note = "Drink from the pack on the host's screen for now"
		return
	if Tension.fighting:
		_note = "In a fight, the Drink button"
		return
	if Alchemy.spoiled(held):
		_note = "It's spoiled: it would do nothing"
		return
	if not hero.is_up():
		_note = "Not while they're down"
		return
	held["doses"] = Alchemy.doses_in(held) - 1
	Alchemy.quaff_item(hero, held)
	_note = "%s drinks a dose of %s" % [hero.display_name, held.name]
	if Alchemy.doses_in(held) <= 0:
		held = {}
	Sfx.play("tick")


## A vial held over another in the pack: pour it in (Alchemy.combine). The rest stays in hand.
func _pour_into(grid: Backpack, at: Vector2i) -> bool:
	if held.get("kind", "") == "rune_scroll":
		return _read_scroll(grid, at)
	if held.get("kind", "") != "potion":
		return false
	var p := grid.occupant(at)
	if p.is_empty() or p.item.get("kind", "") != "potion" or is_same(p.item, held):
		return false
	if remote:
		_note = "Pour vials together on the host's screen for now"
		return true
	_note = Alchemy.combine(level.heroes[who], held, p.item)
	if Alchemy.doses_in(held) <= 0:
		held = {}
	Sfx.play("tick")
	return true


## A Rune Scroll put on a Codex: read into it, and it crumbles.
func _read_scroll(grid: Backpack, at: Vector2i) -> bool:
	var p := grid.occupant(at)
	if p.is_empty() or p.item.get("kind", "") != "codex":
		return false
	if remote:
		_note = "Read a scroll into the Codex on the host's screen for now"
		return true
	_note = Enchants.read_into(held, p.item)
	held = {}
	Sfx.play("tick")
	return true


## A material tied at the belt: the Reagent for the next spell (Alchemy). One at a time; the last comes back to hand.
func _ready_reagent() -> void:
	var hero: Fighter = level.heroes[who]
	if remote:
		_note = "Ready a reagent on the host's screen for now"
		return
	var why := Alchemy.can_ready(hero, held)
	if why:
		_note = why
		return
	var name: String = held.name
	var had := Alchemy.ready_reagent(hero, held)
	held = {}
	if not had.is_empty():
		_hold(had, 0, {"who": who})
	_note = "%s at the belt: the next spell burns it" % name
	Sfx.play("tick")


## Placed with its top-left on the square. Over exactly one other thing, the two swap.
func _into_grid(grid: Backpack, at: Vector2i, place: String) -> void:
	if grid.place(held, at, held_turns):
		held = {}
		return
	var under: Array[Dictionary] = []
	for c in Items.cells(held, held_turns):
		var cell := at + c
		if cell.x < 0 or cell.y < 0 or cell.x >= grid.cols or cell.y >= grid.rows:
			_note = "It doesn't fit there"
			return
		var p := grid.occupant(cell)
		if not p.is_empty() and not under.any(func(u: Dictionary) -> bool: return is_same(u.item, p.item)):
			under.append(p)
	if under.size() != 1:
		_note = "It doesn't fit there"
		return
	var other := under[0]
	grid.remove(other.item)
	if grid.place(held, at, held_turns):
		_hold(other.item, other.turns, {"who": who if place == "c" else -1, "place": place, "at": other.at, "turns": other.turns})
	else:
		grid.place(other.item, other.at, other.turns)
		_note = "It doesn't fit there"


func turn() -> void:
	if not held.is_empty():
		held_turns = (held_turns + 1) % 4
		Sfx.play("tick")


## Onto the ground: what's in hand, or what's under the cursor.
func drop() -> void:
	if held.is_empty():
		if _cursor.begins_with("g") or not reaches(who) or item_at(_cursor).is_empty():
			return
		lift(_cursor)
	if not ground.stow_grid(held):
		_to_floor([held])
	held = {}


func organise() -> void:
	if not reaches(who):
		return
	_note = "" if _case().organise() else "It won't pack any tighter"


## Back where it came from, or anywhere it fits, or the ground.
func put_back() -> void:
	if held.is_empty():
		return
	var case: Backpack = Run.party[_from.who].case if _from.get("who", -1) >= 0 else ground
	var done := false
	match _from.get("place", ""):
		"c", "g":
			done = case.place(held, _from.at, _from.turns)
		"s":
			done = case.wear(held, _from.slot).is_empty()
	if not done and _from.get("who", -1) >= 0:
		done = case.stow(held)
	if not done:
		done = ground.stow_grid(held)
	if not done:
		_to_floor([held])
	held = {}


func close() -> void:
	put_back()
	var left := ground.items()
	if not left.is_empty():
		_to_floor(left)
	closed.emit()


# --- Drawing ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.04, 0.88))
	_scale = minf(size.x / DESIGN.x, size.y / DESIGN.y)
	_offset = (size - DESIGN * _scale) / 2.0
	draw_set_transform(_offset, 0.0, Vector2.ONE * _scale)
	_draw_header()
	_draw_figure()
	_draw_bag()
	_draw_ground()
	_draw_cursor()
	_draw_info()


func _draw_header() -> void:
	var open := _open_to()
	var x := DESIGN.x / 2.0 - (open.size() - 1) * 150.0
	for i in open:
		var case: Backpack = Run.party[i].case
		var col := CHALK if i == who else (FAINT if reaches(i) else Color(FAINT, 0.18))
		Ui.text(self, Vector2(x, 90), level.heroes[i].display_name, 26 if i == who else 22, col, Ui.CENTER)
		var standing := "Level %d, %d EXP, Limelight %d   " % [int(Run.party[i].data.get("level", 1)), int(Run.party[i].get("exp", 0)),
			Run.limelight_of(i)]
		Ui.text(self, Vector2(x, 118), "%s%d / %d%s" % [standing, case.used(), case.size(), "" if reaches(i) else "  far"], 16, col, Ui.CENTER)
		x += 300.0
	Ui.text(self, Vector2(DESIGN.x / 2.0, 50), "[%s]  %s  [%s]" % [_seat.label("case_prev"), "Backpacks", _seat.label("case_next")], 18, FAINT, Ui.CENTER)


func _draw_figure() -> void:
	var c := FIGURE
	draw_arc(c + Vector2(0, 20), 285.0, 0.0, TAU, 72, FAINT, 2.0)
	draw_rect(Rect2(c + Vector2(-245, -250), Vector2(490, 540)), FAINT, false, 2.0)
	var lines := [[Vector2(0, -215), Vector2(0, 120)], [Vector2(0, -150), Vector2(-230, -170)], [Vector2(0, -150), Vector2(230, -170)],
		[Vector2(0, -150), Vector2(-210, -60)], [Vector2(0, -150), Vector2(210, -60)], [Vector2(0, 120), Vector2(-110, 290)],
		[Vector2(0, 120), Vector2(110, 290)], [Vector2(0, 120), Vector2(-40, 300)], [Vector2(0, 120), Vector2(40, 300)]]
	for l: Array in lines:
		draw_line(c + l[0], c + l[1], Color(CHALK, 0.55), 3.0)
	draw_arc(c + Vector2(0, -255), 42.0, 0.0, TAU, 32, Color(CHALK, 0.55), 3.0)
	for slot: String in Items.SLOTS:
		var r: Rect2 = _spots["s:" + slot]
		draw_rect(r, Color(0.05, 0.06, 0.06, 0.85))
		draw_rect(r, CHALK, false, 2.0)
		var item: Dictionary = _case().worn.get(slot, {})
		if item.is_empty():
			Ui.text(self, r.get_center() + Vector2(0, 5), Items.SLOT_NAME[slot], 14, Color(CHALK, 0.55), Ui.CENTER)
		else:
			_draw_token(item, r.grow(-6))


func _draw_bag() -> void:
	var case := _case()
	var w := case.cols * _cell
	var h := case.rows * _cell
	var body := Rect2(BAG - Vector2(34, 40), Vector2(w + 68, h + 74))
	_chalk_round_rect(body, 26.0)
	# the flap, straps and handle
	var flap := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		flap.append(Vector2(body.position.x + 10 + t * (body.size.x - 20), body.position.y - sin(t * PI) * 46.0))
	draw_polyline(flap, CHALK, 3.0)
	for side in [0.22, 0.78]:
		var x: float = body.position.x + body.size.x * side
		draw_line(Vector2(x, body.position.y - 34), Vector2(x, body.position.y), Color(CHALK, 0.6), 3.0)
		draw_line(Vector2(x, body.end.y), Vector2(x, body.end.y + 18), Color(CHALK, 0.6), 3.0)
	draw_arc(Vector2(body.get_center().x, body.position.y - 52), 28.0, PI, TAU, 16, CHALK, 3.0)
	for y in case.rows:
		for x in case.cols:
			draw_rect(Rect2(BAG + Vector2(x, y) * _cell, Vector2.ONE * _cell).grow(-2), Color(1, 1, 1, 0.04))
	for p in case.placed:
		_draw_item(p.item, BAG + Vector2(p.at) * _cell, p.turns)
	# torch tubes, with a dashed line back to the pack
	var tubes := _tubes_at()
	draw_dashed_line(Vector2(body.end.x, tubes.y + 70), tubes + Vector2(-6, 70), FAINT, 2.0, 8.0)
	for i in Backpack.TORCH_ROOM:
		var r: Rect2 = _spots["t:%d" % i]
		_chalk_round_rect(r, 10.0)
		if i < case.torches:
			_draw_torch(r)
	Ui.text(self, tubes + Vector2(66, 172), "%d/%d torches" % [case.torches, Backpack.TORCH_ROOM], 15, FAINT, Ui.CENTER)
	# the lantern hangs under the pack
	var lan := _lantern_at()
	draw_line(Vector2(lan.x, body.end.y), lan + Vector2(0, -78), CHALK, 2.0)
	draw_arc(lan + Vector2(0, -66), 12.0, 0.0, TAU, 12, CHALK, 2.0)
	if not case.lantern:
		draw_dashed_line(lan + Vector2(-66, -54), lan + Vector2(66, -54), FAINT, 2.0, 8.0)
		draw_dashed_line(lan + Vector2(-66, 38), lan + Vector2(66, 38), FAINT, 2.0, 8.0)
		Ui.text(self, lan + Vector2(0, -2), "No lantern", 16, FAINT, Ui.CENTER)
		Ui.text(self, lan + Vector2(0, 70), "Buy one in town", 15, FAINT, Ui.CENTER)
	for i in Backpack.OIL_ROOM if case.lantern else 0:
		var r: Rect2 = _spots["o:%d" % i]
		draw_rect(r, FAINT, false, 1.5)
		if i < case.oil:
			_draw_flask(r)
	if case.lantern:
		_chalk_round_rect(Rect2(lan + Vector2(-66, -54), Vector2(132, 92)), 14.0)
		draw_line(lan + Vector2(-50, 38), lan + Vector2(50, 38), CHALK, 3.0)
		Ui.text(self, lan + Vector2(0, 70), "%d/%d oil" % [case.oil, Backpack.OIL_ROOM], 15, FAINT, Ui.CENTER)
	# the coin pouch: the party's purse
	var pouch := _pouch_at()
	draw_circle(pouch, 36.0, Color(0.35, 0.27, 0.12, 0.9))
	draw_arc(pouch, 36.0, 0.0, TAU, 32, CHALK, 2.0)
	draw_line(pouch + Vector2(-14, -34), pouch + Vector2(14, -34), CHALK, 3.0)
	Ui.text(self, pouch + Vector2(0, 7), str(Run.coins), 18, Color("e8c76a"), Ui.CENTER)
	Ui.text(self, pouch + Vector2(0, 58), "coin", 14, FAINT, Ui.CENTER)


func _draw_ground() -> void:
	Ui.text(self, GROUND_AT + Vector2(GROUND_COLS * _cell / 2.0, -46), "On the ground", 22, CHALK, Ui.CENTER)
	Ui.text(self, GROUND_AT + Vector2(GROUND_COLS * _cell / 2.0, -20), "left lying here when you close the pack", 14, FAINT, Ui.CENTER)
	for y in GROUND_ROWS:
		for x in GROUND_COLS:
			var r := Rect2(GROUND_AT + Vector2(x, y) * _cell, Vector2.ONE * _cell)
			draw_dashed_line(r.position, r.position + Vector2(_cell, 0), Color(FAINT, 0.4), 1.0, 5.0)
			draw_dashed_line(r.position, r.position + Vector2(0, _cell), Color(FAINT, 0.4), 1.0, 5.0)
	draw_rect(Rect2(GROUND_AT, Vector2(GROUND_COLS, GROUND_ROWS) * _cell), FAINT, false, 2.0)
	for p in ground.placed:
		_draw_item(p.item, GROUND_AT + Vector2(p.at) * _cell, p.turns)


func _draw_cursor() -> void:
	var r: Rect2 = _spots[_cursor]
	if held.is_empty():
		draw_rect(r.grow(3), CHALK, false, 4.0)
		return
	var kind := _cursor.get_slice(":", 0)
	if kind == "c" or kind == "g":
		var grid := _case() if kind == "c" else ground
		var ok: bool = grid.fits(held, Vector2i(int(_cursor.get_slice(":", 1)), int(_cursor.get_slice(":", 2))), held_turns) \
			and not (kind == "c" and held.kind in ["torch", "oil"])
		_draw_item(held, r.position, held_turns, 0.8, CHALK if ok else BAD)
	else:
		draw_rect(r.grow(3), CHALK, false, 4.0)
		_draw_token(held, Rect2(r.position + Vector2(24, -30), Vector2(56, 56)))


func _draw_info() -> void:
	var item := held if not held.is_empty() else item_at(_cursor)
	var y := 905.0
	if card and card.showing():
		_draw_card()
	elif not item.is_empty():
		Ui.text(self, Vector2(DESIGN.x / 2.0, y), Items.name_of(item), 26, CHALK, Ui.CENTER)
	elif _cursor.begins_with("s:"):
		Ui.text(self, Vector2(DESIGN.x / 2.0, y), Items.SLOT_NAME[_cursor.trim_prefix("s:")], 22, FAINT, Ui.CENTER)
	if _note:
		Ui.text(self, Vector2(DESIGN.x / 2.0, y + 62), _note, 18, BAD, Ui.CENTER)
	var hints := "[%s] %s   [%s] Turn   [%s] Drop   [%s] Pack it tight   [%s] %s" % [
		_seat.label("case_grab"), "Place" if not held.is_empty() else "Pick up", _seat.label("case_turn"),
		_seat.label("case_drop"), _seat.label("case_sort"), _seat.label("case_close"),
		"Put it back" if not held.is_empty() else "Close"]
	Ui.text(self, Vector2(DESIGN.x / 2.0, 1035), hints, 18, CHALK, Ui.CENTER)


## The card beside the grid, on the side away from the cursor: over the ground when you're in the pack or on
## the figure, over the figure when you're on the ground. Small screens get it without the picture.
func _draw_card() -> void:
	var compact := size.x < 1100.0
	var spot: Rect2 = _spots.get(_cursor, Rect2())
	var left := spot.position.x >= GROUND_AT.x - _cell
	var h := card.height(compact)
	var at := Vector2(40.0 if left else DESIGN.x - ItemCard.WIDTH - 40.0, clampf(150.0, 70.0, maxf(70.0, 1000.0 - h)))
	card.draw_on(self, at, compact)
	# What's worn now: under it if there's room, else beside it, else across the screen, wherever it won't
	# hide the cursor. Not on a small screen.
	if compact or not card.beside.showing():
		return
	var wide := ItemCard.WIDTH + 16.0
	var tall := card.beside.height(true)
	for place: Vector2 in [Vector2(at.x, at.y + h + 12.0), Vector2(at.x + wide if left else at.x - wide, at.y),
			Vector2(DESIGN.x - ItemCard.WIDTH - 40.0 if left else 40.0, at.y)]:
		var r := Rect2(place, Vector2(ItemCard.WIDTH, tall))
		if r.end.y <= DESIGN.y - 60.0 and not r.intersects(spot.grow(8.0)):
			card.beside.draw_on(self, place, true)
			return


## An item on a grid: its squares filled and joined, its name on the first.
func _draw_item(item: Dictionary, at: Vector2, turns: int, alpha := 1.0, edge := Color.TRANSPARENT) -> void:
	var cells := Items.cells(item, turns)
	var fill := Color(Items.color(item), alpha)
	var inset := 4.0
	for c in cells:
		var r := Rect2(at + Vector2(c) * _cell, Vector2.ONE * _cell).grow(-inset)
		draw_rect(r, fill)
		if Vector2i(c.x + 1, c.y) in cells:
			draw_rect(Rect2(r.end.x, r.position.y, inset * 2.0, r.size.y), fill)
		if Vector2i(c.x, c.y + 1) in cells:
			draw_rect(Rect2(r.position.x, r.end.y, r.size.x, inset * 2.0), fill)
		if Vector2i(c.x + 1, c.y) in cells and Vector2i(c.x, c.y + 1) in cells and Vector2i(c.x + 1, c.y + 1) in cells:
			draw_rect(Rect2(r.end, Vector2.ONE * inset * 2.0), fill)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 5)), Color(1, 1, 1, 0.12 * alpha))
		if edge.a > 0.0:
			draw_rect(r, edge, false, 2.0)
	var first := at + Vector2(cells[0]) * _cell
	var run := 1
	while Vector2i(cells[0].x + run, cells[0].y) in cells:
		run += 1
	Ui.text(self, first + Vector2(8, 21), _fit(_short(item), run * _cell - 14.0, 14), 14, Color(CHALK, alpha))
	if item.kind == "treasure":
		for i in Treasure.QUALITIES.find(item.quality) + 1:
			draw_circle(first + Vector2(_cell - 14 - i * 8, _cell - 13), 3.0, Color(1, 0.95, 0.7, alpha))


## An item shrunk into a box: on the figure, or in hand off the grid.
func _draw_token(item: Dictionary, r: Rect2) -> void:
	draw_rect(r, Items.color(item))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 5)), Color(1, 1, 1, 0.15))
	Ui.text(self, r.get_center() + Vector2(0, 5), _fit(_short(item), r.size.x - 6.0, 13), 13, CHALK, Ui.CENTER)


func _draw_torch(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(13, 40), Vector2(10, 92)), Color("7a4a26"))
	draw_rect(Rect2(r.position + Vector2(9, 26), Vector2(18, 18)), Color("4a3a2a"))
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(8, 26), r.position + Vector2(28, 26), r.position + Vector2(18, 4)]), Color("e0913a"))


func _draw_flask(r: Rect2) -> void:
	draw_circle(r.get_center() + Vector2(0, 5), 15.0, Color("d8a440"))
	draw_rect(Rect2(r.get_center() + Vector2(-5, -20), Vector2(10, 12)), Color("b0905a"))


func _chalk_round_rect(r: Rect2, radius: float) -> void:
	var pts := PackedVector2Array()
	var corners := [[r.position + Vector2(radius, radius), PI], [Vector2(r.end.x - radius, r.position.y + radius), PI * 1.5],
		[r.end - Vector2(radius, radius), 0.0], [Vector2(r.position.x + radius, r.end.y - radius), PI * 0.5]]
	for corner: Array in corners:
		for i in 7:
			var a: float = corner[1] + i / 6.0 * PI * 0.5
			pts.append(corner[0] + Vector2(cos(a), sin(a)) * radius)
	pts.append(pts[0])
	draw_polyline(pts, CHALK, 3.0)


## A few words: the item's own name for kit, its type for Treasure, a tin's or a Potent brew's draught.
func _short(item: Dictionary) -> String:
	if Alchemy.elixir(item):  # "Phoenix", "Life"
		return String(Alchemy.POTIONS[item.potion].name).trim_prefix("Elixir of ").trim_prefix("the ")
	if item.kind == "potion" and (Alchemy.form(item) or Alchemy.potent(item)) and not item.has("mix") and not Alchemy.spoiled(item):
		return Alchemy.short_name(String(item.potion), String(item.get("resists", "")))
	return item.type if item.kind == "treasure" else Items.name_of(item)


## Cut short, with a full stop, to fit the room there is.
func _fit(text: String, room: float, font_size: int) -> String:
	if Ui.width(text, font_size) <= room:
		return text
	while text.length() > 2 and Ui.width(text + ".", font_size) > room:
		text = text.substr(0, text.length() - 1)
	return text.strip_edges() + "."
