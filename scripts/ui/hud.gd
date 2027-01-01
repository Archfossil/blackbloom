class_name Hud
extends Control
## The whole in-node HUD, drawn in one pass. Reads the level; never changes it.

const SEGMENT := 34.0
const THEIR_RING := 78.0
const MY_RING := 62.0
const RINGS_APART := 200.0        ## pixels: walls can squeeze the camera, but the two never overlap
const ROSES_LEVEL := 65.0        ## pixels: nor does yours sink to your belt when the camera is close

var level: NodeLevel
## Whose HUD this is, sharing a screen. Alone, the host's.
var player: PlayerController

var _toasts: Array[Dictionary] = []
var _tension_shown := 0.0
var _tension_note := ""
var _tension_note_time := 0.0
var _banner := ""
var _banner_time := 0.0
var _result := ""
var _result_color := Color.WHITE
var _result_time := 0.0
var _result_at := Vector3.ZERO
var _t := 0.0
## The last mana roll for this pane's hero (Events.mana_rolled), and how long it stays up.
var _mana := {}
var _numbers: Array[Dictionary] = []  ## your own blows: {victim, amount, heavy, left}
var _mana_time := 0.0

const MANA_SHOWN := 3.5             ## seconds the dice stay at the top of the screen
const MANA_ROLLING := 0.45          ## seconds they tumble before they land
const DIE := 34.0                   ## pixels a side
const CORRUPT := Color("a24bd6")
const NUMBER_SHOWN := 0.9          ## seconds a hit's number rises and fades by the reticle
const NUMBER_RISE := 34.0          ## pixels it climbs meanwhile
const BURN := Color("e0402c")


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tension_shown = Tension.value
	Events.toast.connect(_on_toast)
	Events.words_learned.connect(_on_words)
	Events.feature_used.connect(_on_feature)
	Events.hit_resolved.connect(_on_hit)
	Events.damage_dealt.connect(_on_damage)
	Events.mana_rolled.connect(_on_mana)
	Events.hit_dice_rolled.connect(_on_hit_dice)
	Tension.changed.connect(_on_tension)
	level.phase_changed.connect(_on_phase)
	if level.has_signal("card_uncovered"):
		level.connect("card_uncovered", _on_phase.bind(0))


func _process(delta: float) -> void:
	_t += delta
	_tension_shown = lerpf(_tension_shown, Tension.value, 1.0 - exp(-3.0 * delta))
	_tension_note_time -= delta
	_banner_time -= delta
	_result_time -= delta
	_mana_time -= delta
	for toast in _toasts:
		toast.left -= delta
	for number in _numbers:
		number.left -= delta
	_numbers = _numbers.filter(func(n: Dictionary) -> bool: return n.left > 0.0)
	_toasts = _toasts.filter(func(t: Dictionary) -> bool: return t.left > 0.0)
	queue_redraw()


func _p() -> PlayerController:
	return player if player else level.player


func _draw() -> void:
	if level == null or not level.ready_to_play or level.player == null:
		return
	if player == null and level.players.size() > 1:
		return  # each pane has its own
	if _p().watching or _p().away:
		_draw_tension()
		_draw_phase()
		_draw_party(_p().watching if _p().watching else _p().fighter)
		_draw_prompt()
		_draw_toasts()
		return
	if not is_instance_valid(_p().fighter):
		return
	if not _p().enabled:
		_draw_toasts()  # a conversation has the screen
		return
	var me := _p().fighter
	_draw_world(me)
	_draw_crosshair(me)
	_draw_tension()
	_draw_phase()
	_draw_party(me)
	_draw_abilities(me)
	_draw_mana()
	_draw_prompt()
	_draw_toasts()


# --- Things pinned to the world ---

func _draw_world(me: Fighter) -> void:
	var cam := _p().camera.camera
	for trap: Trap in get_tree().get_nodes_in_group("traps"):
		if trap.armed and trap.spotted and trap.global_position.distance_to(me.global_position) < 24.0:
			var at := _project(cam, trap.global_position + Vector3.UP * 0.4)
			if at != Vector2.INF:
				if absf(trap.global_position.distance_to(me.global_position) - 5.75) < 3.25:  # closer than that, the prompt names it
					Ui.text(self, at + Vector2(0, -16), trap.label(), 16, Trap.COLOR[trap.kind].lightened(0.2), Ui.CENTER)
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -9), at + Vector2(8, 6), at + Vector2(-8, 6)]), Color(Trap.COLOR[trap.kind], 0.85))
	for friend: Fighter in _p().at_risk:
		var over := _project(cam, friend.global_position + Vector3.UP * (2.0 * float(friend.data.look.scale) + 0.1))
		if over != Vector2.INF:
			Ui.text(self, over, friend.display_name, 17, _risk_color(friend), Ui.CENTER)
	for hero in level.heroes:
		if hero != me and hero.body_left():
			var at := _project(cam, hero.global_position + Vector3.UP * 0.9)
			if at != Vector2.INF:
				Ui.text(self, at, "%s: dead, carry the body out" % hero.display_name, 17, Color(Ui.BONE, 0.8), Ui.CENTER)
		if hero != me and hero.needs_help():
			var at := _project(cam, hero.global_position + Vector3.UP * 0.9)
			if at != Vector2.INF:
				var word := "stable, carry them out" if hero.stable else "bleeding out %ds" % ceili(hero.bleed_out)
				Ui.text(self, at, "%s: %s" % [hero.display_name, word], 17, Color("9fc08a") if hero.stable else Color("ff5a40"), Ui.CENTER)
	if level.mirror:
		# Online, a guest has the host's fighters, without their packs or their brains.
		for id: int in Net.fighters:
			var foe := Net.fighter(id)
			if foe and foe.faction != me.faction and foe.is_up() and not foe.pacified and not foe.escaped:
				_draw_foe(cam, me, foe, null)
	for pack in level.packs:
		for foe in pack.active_members():
			_draw_foe(cam, me, foe, pack)
	if _result_time > 0.0:
		var spot := _project(cam, _result_at + Vector3.UP * (0.5 + (0.8 - _result_time) * 0.5))
		if spot != Vector2.INF:
			Ui.text(self, spot, _result, 26, Color(_result_color, clampf(_result_time * 2.5, 0, 1)), Ui.CENTER)
	_draw_numbers(cam, me)


## What your own blows took off: small numbers off the upper right of your reticle, or over
## whoever you hit when you aren't locked on. Nobody else's numbers show.
func _on_damage(attacker: Node3D, victim: Node3D, amount: float, heavy: bool) -> void:
	if level == null or _p() == null or attacker != _p().fighter or roundi(amount) < 1:
		return
	_numbers.append({"victim": victim, "amount": roundi(amount), "heavy": heavy, "left": NUMBER_SHOWN})
	if _numbers.size() > 6:
		_numbers.pop_front()


func _draw_numbers(cam: Camera3D, me: Fighter) -> void:
	for i in _numbers.size():
		var n: Dictionary = _numbers[i]
		var victim := n.victim as Fighter
		if not is_instance_valid(victim):
			continue
		var big := float(victim.data.look.scale)
		var at: Vector2
		if victim == me.target:
			at = _project(cam, victim.global_position + Vector3.UP * 1.25 * big)
			if at != Vector2.INF:
				at += Vector2(THEIR_RING * 0.8, -THEIR_RING * 0.8)
		else:
			at = _project(cam, victim.global_position + Vector3.UP * (2.15 * big + 0.5))
		if at == Vector2.INF:
			continue
		var gone := 1.0 - float(n.left) / NUMBER_SHOWN
		at += Vector2(10.0 * (i % 3), -NUMBER_RISE * gone)
		var color := Color("f0c060") if n.heavy else Ui.BONE
		Ui.text(self, at, str(n.amount), 24 if n.heavy else 19, Color(color, clampf(float(n.left) * 3.0, 0, 1)), Ui.CENTER)


func _draw_crosshair(me: Fighter) -> void:
	if not me.ranged_mode or _p().locked or not me.is_up():
		return
	var c := size / 2
	var gap := 9.0
	if me.state == Fighter.State.WINDUP and me.attack.ranged:
		gap = 4.0 + 12.0 * clampf(me.time_to_impact() / me.attack.windup, 0.0, 1.0)
	for dir in Dir.ALL:
		var v := Dir.to_screen(dir)
		draw_line(c + v * gap, c + v * (gap + 9.0), Color(0, 0, 0, 0.6), 4.0)
		draw_line(c + v * gap, c + v * (gap + 9.0), Ui.BONE, 2.0)


func _draw_foe(cam: Camera3D, me: Fighter, foe: Fighter, pack: Pack) -> void:
	var distance := me.flat_distance(foe)
	var marked := foe.has_effect("marked") or foe.has_effect("quarry")
	var seen := distance < 22.0 and me.can_see(foe.chest())
	if not seen and not marked:
		return
	var head := _project(cam, foe.global_position + Vector3.UP * (2.15 * float(foe.data.look.scale) + 0.1))
	if head == Vector2.INF:
		return
	if foe == me.target:
		_draw_duel(cam, me, foe)
	elif foe.state == Fighter.State.WINDUP and foe.target == me and not (me.in_stance() and me.flank_side(foe) >= 0):
		# Someone you aren't locked onto is swinging at you from the front. Flanks show on your own rose.
		_draw_threat(head + Vector2(0, -18), foe, 0.7)
	if foe == me.target or foe.hp < foe.max_hp:
		var width := 110.0 if foe == me.target else 60.0
		Ui.bar(self, Rect2(head + Vector2(-width / 2, -4), Vector2(width, 6)), foe.hp / foe.max_hp, Ui.BLOOD)
		if foe == me.target:
			Ui.bar(self, Rect2(head + Vector2(-width / 2, 4), Vector2(width, 3)), foe.stamina / foe.max_stamina, Ui.BONE.darkened(0.3))
			Ui.text(self, head + Vector2(0, -12), foe.display_name, 17, Ui.BONE, Ui.CENTER)
	if marked and foe != me.target:
		var d := head + Vector2(0, -14)
		draw_colored_polygon(PackedVector2Array([d + Vector2(0, -7), d + Vector2(6, 0), d + Vector2(0, 7), d + Vector2(-6, 0)]), Color(Ui.BLOOD.lightened(0.2), 0.9))
		if not seen:
			Ui.text(self, d + Vector2(0, -12), "%dm" % int(distance), 14, Color(Ui.BONE, 0.7), Ui.CENTER)
	var mood: int = foe.brain.mood if foe.brain is EnemyBrain else foe.net_mood
	var awareness: float = foe.brain.awareness if foe.brain is EnemyBrain else foe.net_awareness
	if foe.has_effect("sleep"):
		Ui.text(self, head + Vector2(0, -24), "asleep", 15, Color("7fb6c9"), Ui.CENTER)
	elif mood == EnemyBrain.Mood.WARY and pack and foe == pack.leader():
		_draw_clock(head + Vector2(0, -34), pack.standoff_share(), Color("c9a24b"), "!")
	elif mood < EnemyBrain.Mood.WARY and awareness > 0.03:
		_draw_clock(head + Vector2(0, -30), awareness, Ui.BONE.lerp(Ui.BLOOD, awareness), "?")


## Amber: a swing or shot from here would hit them. Red: one is on its way.
func _risk_color(friend: Fighter) -> Color:
	return Color("ff5a40") if _p().at_risk.get(friend, 0) == FriendlyFire.Risk.COMING else Color("e8a33a")


func _draw_clock(at: Vector2, share: float, color: Color, mark: String) -> void:
	draw_circle(at, 14, Color(0, 0, 0, 0.55))
	draw_arc(at, 14, -PI / 2, -PI / 2 + TAU * clampf(share, 0, 1), 28, color, 3.5, true)
	Ui.text(self, at + Vector2(0, 6), mark, 17, color, Ui.CENTER)


## Two roses, side by side: theirs on their body, yours on your own. Both are as seen on YOUR
## screen, so light the same side as theirs and you block.
func _draw_duel(cam: Camera3D, me: Fighter, foe: Fighter) -> void:
	var at := _project(cam, foe.global_position + Vector3.UP * 1.25 * float(foe.data.look.scale))
	if at == Vector2.INF:
		return
	var attacking := foe.state == Fighter.State.WINDUP
	var their_dir := Dir.mirror(foe.attack.dir if attacking else foe.guard)
	for dir in Dir.ALL:
		var v := Dir.to_screen(dir)
		_petal(at + v * THEIR_RING, v, SEGMENT, Color(Ui.BONE, 0.14))
		if dir == their_dir and not attacking:
			_petal(at + v * THEIR_RING, v, SEGMENT, Color(Ui.BONE, 0.6))
	if attacking:
		_draw_threat(at, foe, 1.0)
	_draw_own_guard(my_rose(cam, me, at), me)


## Where your rose goes: on your body, but always clear of theirs and on screen.
func my_rose(cam: Camera3D, me: Fighter, theirs: Vector2) -> Vector2:
	var at := _project(cam, me.global_position + Vector3.UP * 1.25 * float(me.data.look.scale))
	if at == Vector2.INF:
		at = theirs + Vector2(-RINGS_APART, 60.0)
	at.x = minf(at.x, theirs.x - RINGS_APART)
	at.y = clampf(at.y, theirs.y - ROSES_LEVEL, theirs.y + ROSES_LEVEL)
	return at.clamp(Vector2(130, 130), size - Vector2(130, 170))


func _draw_own_guard(at: Vector2, me: Fighter) -> void:
	var color: Color = me.weapon.ranged.dirs[me.guard].color if me.ranged_mode else Color("9ec3dd")
	for dir in Dir.ALL:
		var v := Dir.to_screen(dir)
		_petal(at + v * MY_RING, v, SEGMENT * 0.85, color if dir == me.guard else Color(Ui.BONE, 0.14))
	if me.ranged_mode:
		Ui.text(self, at + Vector2(0, MY_RING + 40), me.weapon.ranged.dirs[me.guard].name, 19, color, Ui.CENTER)
	# Anyone swinging from a flank shows on that side of you, on screen or not.
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other.state != Fighter.State.WINDUP or other.target != me or not me.is_hostile_to(other) \
				or me.flat_distance(other) > other.attack.reach + 2.0:
			continue
		var side := me.flank_side(other)
		if side < 0:
			continue
		var v := Dir.to_screen(side)
		var out := MY_RING + 18.0 + 30.0 * clampf(other.time_to_impact() / other.attack.windup, 0.0, 1.0)
		_petal(at + v * out, v, SEGMENT * 1.3, _threat_color(other))
		if other.attack.unblockable:
			Ui.text(self, at + v * (out + 14.0) + Vector2(0, -44), "DODGE", 17, Color("e0402c"), Ui.CENTER)


func _threat_color(foe: Fighter) -> Color:
	if foe.attack.unblockable:
		return Color("e0402c")
	if foe.time_to_impact() <= Fighter.PARRY_WINDOW:
		return Color.WHITE  # parry now
	return Color("e0402c") if foe.attack.heavy else Color("e8a33a")


func _draw_threat(at: Vector2, foe: Fighter, size_mult: float) -> void:
	var swing := foe.attack
	var left := foe.time_to_impact()
	if swing.unblockable or swing.arc >= 360.0:
		draw_arc(at, 78.0 * size_mult, 0, TAU, 48, Color("e0402c"), 5.0, true)
		Ui.text(self, at + Vector2(0, -90 * size_mult), "DODGE", int(20 * size_mult), Color("e0402c"), Ui.CENTER)
		return
	var v := Dir.to_screen(Dir.mirror(swing.dir))
	# The petal closes in as the blow comes.
	var out := 78.0 + 30.0 * clampf(left / swing.windup, 0.0, 1.0)
	_petal(at + v * out * size_mult, v, SEGMENT * 1.15 * size_mult, _threat_color(foe))


func _petal(at: Vector2, v: Vector2, length: float, color: Color) -> void:
	var side := v.orthogonal()
	draw_colored_polygon(PackedVector2Array([
		at + v * 9.0, at + side * length - v * 5.0, at + side * length * 0.85 - v * 11.0,
		at - v * 1.0, at - side * length * 0.85 - v * 11.0, at - side * length - v * 5.0]), color)


func _project(cam: Camera3D, point: Vector3) -> Vector2:
	if cam.is_position_behind(point):
		return Vector2.INF
	return cam.unproject_position(point)


# --- Fixed HUD ---

## On the road: the Profile Die as pips, and the time of day.
func _draw_profile() -> void:
	var j: Journey = Run.journey
	if level is TownLevel or j == null:
		Ui.text(self, Vector2(size.x / 2, 30), Calendar.long_date(Run.day()).to_upper(), 19, Color(Ui.BONE, 0.9), Ui.CENTER)
		if Run.deadline > 0 and Run.job == "taken":
			Ui.text(self, Vector2(size.x / 2, 54), "The job: %d day%s left" % [Run.days_left(), "" if Run.days_left() == 1 else "s"], 16, Color(Ui.BONE, 0.7), Ui.CENTER)
		return
	Ui.text(self, Vector2(size.x / 2, 30), "PROFILE   DAY %d   %s" % [j.now_day, Journey.TIME_NAME[j.now].to_upper()], 19, Color(Ui.BONE, 0.9), Ui.CENTER)
	for i in j.die:
		var at := Vector2(size.x / 2 + (i - (j.die - 1) / 2.0) * 30.0, 50)
		draw_circle(at, 9.0, Color(0, 0, 0, 0.7))
		draw_circle(at, 7.0, Color("d0a040") if i < j.profile else Color(Ui.BONE, 0.15))
		if i == j.low - 1:
			draw_line(at + Vector2(-10, 13), at + Vector2(10, 13), Color(Ui.BONE, 0.6), 2.0)


func _draw_tension() -> void:
	if level.outdoors():
		_draw_profile()
		return
	# Narrower in a shared pane, clear of the coin and light lines on the right.
	var w := clampf(size.x - 1040.0, 300.0, 560.0)
	var at := Vector2(size.x / 2 - w / 2, 42)
	var share := _tension_shown / 100.0
	var color := Tension.color()
	var throb := 0.75 + 0.25 * sin(_t * (1.5 + Tension.tier() * 1.8))
	Ui.text(self, Vector2(size.x / 2, 30), "TENSION   %s" % Tension.tier_name(), 19, color, Ui.CENTER)
	draw_rect(Rect2(at - Vector2(2, 2), Vector2(w + 4, 16)), Color(0, 0, 0, 0.7))
	for i in 4:
		var x0 := w * Tension.TIER_FLOOR[i] / 100.0
		draw_rect(Rect2(at + Vector2(x0, 0), Vector2(w * 0.25, 12)), Color(Tension.TIER_COLOR[i], 0.14))
	draw_rect(Rect2(at, Vector2(w * share, 12)), Color(color, throb))
	for i in range(1, 4):
		var x := w * Tension.TIER_FLOOR[i] / 100.0
		draw_line(at + Vector2(x, -3), at + Vector2(x, 15), Color(Ui.BONE, 0.6), 2.0)
	# A bloom opens at the leading edge as it wakes.
	var tip := at + Vector2(w * share, 6)
	var petals := 5
	for i in petals:
		var a := _t * 0.4 + TAU * i / petals
		draw_circle(tip + Vector2.from_angle(a) * (4.0 + share * 8.0), 3.0 + share * 5.0, Color(color.darkened(0.35), 0.8))
	draw_circle(tip, 3.5 + share * 3.0, color.lightened(0.3))
	if not Run.nemesis.is_empty():
		var hunter: Dictionary = Run.nemesis
		Ui.text(self, Vector2(size.x / 2, 104), "%s hunts you   Charge %d" % [Nemeses.SHAPES[hunter.shape].name, hunter.charge], 15, Color(Lexicon.COLOR.nemesis, 0.85), Ui.CENTER)
	if _tension_note_time > 0.0:
		Ui.text(self, Vector2(size.x / 2, 80), _tension_note, 17, Color(Ui.BONE, clampf(_tension_note_time, 0, 1)), Ui.CENTER)


func _draw_phase() -> void:
	var names := ["CASING", "LOUD", "SECURED"]
	var colors := [Color("7fa8c9"), Color("c2452d"), Color("9fc08a")]
	var at := Vector2(40, 48)
	if level.outdoors():
		Ui.text(self, at, ("AT HOME" if level is EstateLevel else "IN TOWN" if level is TownLevel else "ON THE ROAD") if not Tension.fighting else "FIGHT", 28, Color("d0a040") if not Tension.fighting else colors[1])
	else:
		Ui.text(self, at, names[level.phase], 28, colors[level.phase])
	Ui.text(self, at + Vector2(0, 26), str(level.info.name), 18, Color(Ui.BONE, 0.75))
	Ui.text(self, at + Vector2(0, 52), level.net_objective if level.mirror else level.objective(), 17, Color(Ui.BONE, 0.9))
	var y := 78.0
	for row: Array in [[level.info.boons, Boons.DATA, Color("9fc08a")], [level.info.omens, Omens.DATA, Color("b98ad9")]]:
		if not row[0].is_empty():
			Ui.text(self, at + Vector2(0, y), ", ".join(row[0].map(func(id: String) -> String: return row[1][id].name)), 16, row[2])
			y += 22.0
	var mine := level.heroes.find(_p().watching if _p().watching else _p().fighter)
	var case: Backpack = Run.party[mine if mine >= 0 else Run.lead].case
	Ui.text(self, Vector2(size.x - 40, 48), "%d coin   %d treasure%s   pack %d/%d [%s]" % [Run.coins, Run.finds.size(), "" if Run.finds.size() == 1 else "s",
		case.used(), case.size(), _p().seat.label("open_case")], 20, Color("d8b65a"), Ui.RIGHT)
	var kind := Run.light
	var fuel := "Darkness" if kind == Run.Light.DARK else "%s %d min" % [Run.LIGHT_NAME[kind], ceili(Run.light_left[kind] / 60.0)]
	if kind == Run.Light.TORCH and level.heroes[Run.bearer] != _p().fighter:
		fuel += ", held by %s" % level.heroes[Run.bearer].display_name
	Ui.text(self, Vector2(size.x - 40, 76), fuel, 18, Color("e0913a") if kind == Run.Light.DARK or Run.light_left[kind] < 60.0 else Color(Ui.BONE, 0.9), Ui.RIGHT)
	Ui.text(self, Vector2(size.x - 40, 100), "%d spare torch%s   %d oil   [%s] switch, hold to douse" % [Run.spare(Run.Light.TORCH), "" if Run.spare(Run.Light.TORCH) == 1 else "es",
		Run.spare(Run.Light.LANTERN), _p().seat.label("light_swap")], 16, Color(Ui.BONE, 0.6), Ui.RIGHT)
	if _banner_time > 0.0:
		var a := clampf(_banner_time, 0.0, 1.0)
		Ui.text(self, Vector2(size.x / 2, size.y * 0.3), _banner, 54, Color(colors[level.phase], a), Ui.CENTER)


func _draw_party(me: Fighter) -> void:
	var y := size.y - 70.0
	for hero: Fighter in [me] + level.heroes.filter(func(h: Fighter) -> bool: return h != me):
		var mine := hero == me
		var w := 320.0 if mine else 210.0
		var at := Vector2(40, y)
		var title := hero.display_name
		if hero.state == Fighter.State.DEAD:
			title += " - dead"
		elif hero.escaped and level.away(level.heroes.find(hero)):
			title += " - missing"
		elif hero.escaped and level is JourneyLevel and (level as JourneyLevel).broke:
			title += " - in the trees"
		elif hero.escaped:
			title += " - with the porters" if hero.state == Fighter.State.DOWNED else " - got out"
		elif hero.state == Fighter.State.DOWNED:
			title += " - carried" if hero.carried_by else (" - stable" if hero.stable else " - bleeding out %ds" % ceili(hero.bleed_out))
		elif hero.has_effect("last_stand"):
			title += " - LAST STAND %d" % ceili(hero.effects.last_stand)
		elif not mine and hero.brain and hero.brain.order != Squad.Order.FOLLOW:
			title += " - " + str(Squad.TEXT[hero.brain.order][int(hero.brain.firm)][1])
		var driver := level.driver(hero)
		if level.players.size() > 1 and driver:
			title = "P%d  %s" % [level.players.find(driver) + 1, title]
		# Gold: your orders go to this one alone.
		Ui.text(self, at + Vector2(0, -8), title, 20 if mine else 16, _risk_color(hero) if _p().at_risk.get(hero, 0) == FriendlyFire.Risk.COMING else (Color("d8b65a") if hero == level.squad.selected else Ui.BONE))
		Ui.bar(self, Rect2(at, Vector2(w, 15 if mine else 9)), hero.hp / hero.max_hp, Ui.BLOOD)
		Ui.bar(self, Rect2(at + Vector2(0, 19 if mine else 12), Vector2(w, 7 if mine else 4)), hero.stamina / hero.max_stamina,
			Color("6f6f6f") if hero.exhausted else Color("b9a86a"))
		# What's on you, under the stamina: a Weapon Oil and a Reagent, then harm in red and help in blue.
		if mine and hero.is_up():
			var x := 0.0
			if not (hero.oil.is_empty() and hero.reagent.is_empty()):
				var readied := Alchemy.readied(hero)
				Ui.text(self, at + Vector2(0, 42), readied, 13, Alchemy.COLOR)
				x = Ui.width(readied, 13) + 14.0
			for chip: Array in on_you(hero):
				Ui.text(self, at + Vector2(x, 42), chip[0], 13, chip[1])
				x += Ui.width(chip[0], 13) + 14.0
		# The Abjurer's Arcane Ward, over the health.
		if ArcanePaths.ward_left(hero) > 0.0 and hero.feature("arcane_ward") > 0.0:
			Ui.bar(self, Rect2(at + Vector2(0, -2), Vector2(w, 3 if mine else 2)), ArcanePaths.ward_left(hero) / hero.feature("arcane_ward"), ArcanePaths.WARD)
		# The shield's guard: chipped while it's up, back when it's down.
		if mine and not hero.shield.is_empty() and hero.is_up():
			Ui.bar(self, Rect2(at + Vector2(w + 18, 19), Vector2(90, 7)), hero.shield_guard / float(hero.shield.capacity),
				Color("c9d4dc") if hero.has_effect("shield_up") else Color("7d8a94"))
		# Mana: Ready bright, spent dim, Corrupt purple, Burned dark red.
		if mine and hero.mana_dice > 0 and hero.is_up():
			var corrupt := Spells.corrupt(hero)
			var burned := Spells.burned(hero)
			var ready_dice := Spells.ready_dice(hero)
			for k in hero.mana_dice:
				var color := Color("9fb4ff")
				if k >= ready_dice:
					color = Color("9fb4ff", 0.25)
				if k >= hero.mana_dice - corrupt - burned:
					color = Color("a24bd6")
				if k >= hero.mana_dice - burned:
					color = Color("6e1e1e")
				# Over the health bar's right end, clear of the name.
				draw_rect(Rect2(at + Vector2(w - (hero.mana_dice - k) * 14 + 4, -18), Vector2(10, 10)), color)
			Ui.text(self, at + Vector2(w - hero.mana_dice * 14 - 26, -8), "d%d" % hero.mana_sides, 14, Color("9fb4ff"))
		# Hit Dice: left bright, spent dim, under the health bar's right end.
		var hit_dice := HitDice.total(hero)
		if mine and hit_dice > 0 and hero.state != Fighter.State.DEAD:
			var hd_left := HitDice.left(hero)
			for k in hit_dice:
				draw_rect(Rect2(at + Vector2(w + 18 + k * 12, 2), Vector2(8, 8)), HitDice.COLOR if k < hd_left else Color(HitDice.COLOR, 0.25))
		# Luck: five gold marks, bright for each point held, above the Hit Dice.
		if mine and Luck.has_luck(hero) and hero.state != Fighter.State.DEAD:
			for k in Luck.MOST:
				draw_rect(Rect2(at + Vector2(w + 18 + k * 12, -12), Vector2(8, 8)), Luck.COLOR if k < Luck.points(hero) else Color(Luck.COLOR, 0.2))
		# Item Powers: activations left before the next camp, in the enchanter's violet, above the Luck.
		if mine and hero.is_up() and Enchants.has_powers(hero):
			var most := Enchants.activations(hero) + int(hero.spent.get("rallied", 0))
			var powers_left := Enchants.left(hero)
			for k in most:
				draw_rect(Rect2(at + Vector2(w + 18 + k * 12, -26), Vector2(8, 8)), Enchants.COLOR if k < powers_left else Color(Enchants.COLOR, 0.2))
		# Exploit Dice: left bright, spent dim, in the Rogue's red.
		var exploit_dice := int(hero.feature("exploit_dice"))
		if mine and exploit_dice > 0 and hero.is_up():
			var left := Exploits.dice_left(hero)
			for k in exploit_dice:
				draw_rect(Rect2(at + Vector2(w - (exploit_dice - k) * 14 + 4, -18), Vector2(10, 10)), Exploits.COLOR if k < left else Color(Exploits.COLOR, 0.25))
			Ui.text(self, at + Vector2(w - exploit_dice * 14 - 26, -8), "d%d" % Exploits.sides(hero), 14, Exploits.COLOR)
		# War Dice: the Warmonger's, left bright, spent dim.
		var war_dice := int(hero.feature("war_dice"))
		if mine and war_dice > 0 and hero.is_up():
			var war_left := WarPaths.war_left(hero)
			for k in war_dice:
				draw_rect(Rect2(at + Vector2(w - (war_dice - k) * 14 + 4, -18), Vector2(10, 10)), WarPaths.WAR if k < war_left else Color(WarPaths.WAR, 0.25))
		# Blade Techniques: the Oath of the Blade's, left bright, spent dim.
		var techniques := int(hero.feature("techniques"))
		if mine and techniques > 0 and hero.is_up():
			var techniques_left := Oaths.techniques_left(hero)
			for k in techniques:
				draw_rect(Rect2(at + Vector2(w - (techniques - k) * 14 + 4, -18), Vector2(10, 10)), Oaths.HOLY if k < techniques_left else Color(Oaths.HOLY, 0.25))
		# War Priest and Warding Flare: a War or Solar Cleric's uses a node; a Saboteur's charges.
		for key: String in ["war_priest", "warding_flare", "charges"]:
			var uses := int(hero.feature(key))
			if mine and uses > 0 and hero.is_up():
				var uses_left := RoguePaths.charges_left(hero) if key == "charges" else Domains.uses_left(hero, key)
				var tint := Domains.WAR if key == "war_priest" else Domains.SUN if key == "warding_flare" else RoguePaths.COLOR
				for k in uses:
					draw_rect(Rect2(at + Vector2(w - (uses - k) * 14 + 4, -18), Vector2(10, 10)), tint if k < uses_left else Color(tint, 0.25))
		# Dread: fills in the dark, empties in the light.
		if hero.dread_meter > 0.01 and not hero.escaped and hero.state != Fighter.State.DEAD:
			var filling := hero.brightness() < Fighter.HALF_LIGHT
			Ui.bar(self, Rect2(at + Vector2(0, 28 if mine else 18), Vector2(w, 5 if mine else 3)), hero.dread_meter,
				Color("a24bd6") if filling else Color("a24bd6", 0.45))
		var worn: Array[String] = []
		if hero.exhaustion >= 1.0:
			worn.append("Exhaustion %d" % int(hero.exhaustion))
		if hero.dread >= 1.0 or hero.dread_meter > 0.01 and not hero.escaped:
			worn.append("Dread %d" % int(hero.dread))
		if not hero.disease.is_empty():
			worn.append(Disease.name_of(hero.disease))
		if hero.corroded > 0:
			worn.append("Corroded -%d%%" % roundi(100.0 * MonsterMoves.CORRODE * hero.corroded))
		if not worn.is_empty() and hero.state != Fighter.State.DEAD:
			Ui.text(self, at + Vector2(w + 18, 30 if mine else 10), "   ".join(worn), 15, Color("b98ad9"))
		if mine:
			if level.phase == NodeLevel.Phase.CASING:
				var seen := me.visibility()
				Ui.text(self, at + Vector2(w + 18, 12), "hidden" if seen < 0.3 else ("dim" if seen < 0.6 else "lit"), 17, Color("7fa8c9").lerp(Color("e0913a"), seen))
			var status := me.effects.keys().filter(func(e: String) -> bool: return e in ["stalwart", "brace", "vanish", "smoked", "exposed", "camouflage", "hushed", "tongues", "surging", "crushing", "rain_of_steel", "riposte", "hobbled", "rooted",
				"blessed", "shield_of_faith", "sanctuary", "warded", "searing", "retribution", "daylight", "guardian_spirits", "hearthfire", "feinting", "blinded", "cheap_shot", "guidance", "glowmoss", "resilient",
				"charged", "warding", "mirrored", "muddled", "quickened", "shroud", "glimmer", "festering", "unparrying",
				"tide", "ascendant", "agile_parry", "frightened", "sacred_weapon", "guided_strike", "overheated", "imbued", "escaping", "hard_to_pin", "bladesong", "song_cast",
				"protected_cold", "protected_heat", "protected_shock", "protected_toxic"])
			if not status.is_empty():
				Ui.text(self, at + Vector2(0, 52), ", ".join(status), 16, Color("9ec3dd"))
		y -= 78.0 if mine else 56.0


## The effects worth knowing about, by the name a player would use: true for harm.
const SHOWN := {
	"poison": ["Poisoned", true], "burn": ["Burning", true], "bleed": ["Bleeding", true], "venom": ["Venom", true],
	"frightened": ["Frightened", true], "blinded": ["Blinded", true], "rooted": ["Rooted", true], "slowed": ["Slowed", true],
	"sleep": ["Asleep", true], "muddled": ["Muddled", true], "hobbled": ["Hobbled", true], "weakness": ["Weakened", true],
	"exposed": ["Exposed", true], "festering": ["Festering", true], "grabbed": ["Grabbed", true], "marked": ["Marked", true],
	"quickened": ["Hasted", false], "blessed": ["Blessed", false], "shield_of_faith": ["Shield of Faith", false],
	"sanctuary": ["Sanctuary", false], "guidance": ["Guidance", false], "warded": ["Warded", false],
	"guardian_spirits": ["Guardian Spirits", false], "sacred_weapon": ["Sacred Weapon", false], "night_eyes": ["Night Eyes", false],
	"spirit_ward": ["Spirit Ward", false], "vanish": ["Unseen", false], "camouflage": ["Camouflaged", false], "daylight": ["Daylight", false],
}
const HARM := Color("e06a5a")
const HELP := Color("9fb4ff")


## [text, colour] for each thing on this hero worth a glance: effects with their seconds, the Elixir, coats.
static func on_you(hero: Fighter) -> Array:
	var out: Array = []
	for id: String in hero.effects:
		var left := float(hero.effects[id])
		var shown: Array = SHOWN.get(id, [])
		if shown.is_empty() and id.begins_with("resist_"):
			shown = ["Resist " + id.trim_prefix("resist_").capitalize(), false]
		if shown.is_empty() or left <= 0.0:
			continue
		out.append([String(shown[0]) + (" %ds" % ceili(left) if left < 600.0 else ""), HARM if shown[1] else HELP])
	if Alchemy.elixir_of(hero) != "":
		out.append([String(Alchemy.POTIONS[Alchemy.elixir_of(hero)].name), Color("c9a04a")])
	for slot: String in hero.coats:
		out.append(["%s: %s" % ["Blade" if slot == "main" else "Worn", String(hero.coats[slot]).capitalize()], Alchemy.COLOR])
	return out


func _draw_abilities(me: Fighter) -> void:
	if not me.is_up():
		return
	var held := _p().seat.pressed("modifier")
	var centre := Vector2(size.x - 250, size.y - 150)
	Ui.text(self, centre + Vector2(0, 6), _p().seat.label("modifier"), 18, Ui.BONE if held else Color(Ui.BONE, 0.4), Ui.CENTER)
	if _p().ordering():
		_draw_orders(centre)
		return
	for i in 4:
		var v := Dir.to_screen([Dir.TOP, Dir.RIGHT, Dir.LOW, Dir.LEFT][i])
		var slot := i + (4 if held else 0)
		if slot < me.abilities.size():  # a hero may have fewer than eight
			_slot(centre + Vector2(v.x * 125.0, v.y * 58.0), me, me.abilities[slot], _p().seat.label(Controls.ABILITY_ACTIONS[i]) if not _p().seat.is_pad() else "")
	var specials := me.special_list()
	for i in specials.size():
		_slot(centre + Vector2(-340, -32 + 64 * i), me, specials[i], _p().seat.label("special_%d" % mini(i + 1, 2)))


## The D-Pad while B is held: who, with LB held too, otherwise what.
func _draw_orders(centre: Vector2) -> void:
	var squad := level.squad
	var picking := _p().picking()
	var heading := "WHO?" if picking else "ORDERS: %s" % (squad.selected.display_name if squad.selected else "Everyone")
	Ui.text(self, centre + Vector2(0, -112), heading, 18, Color("d8b65a"), Ui.CENTER)
	if not picking:
		Ui.text(self, centre + Vector2(0, 112), "[%s] choose who" % _p().seat.label("modifier"), 15, Color(Ui.BONE, 0.6), Ui.CENTER)
	var heroes := squad.slots()
	var able := squad.members()
	for i in 4:
		var label := ""
		var lit := false
		var color := Ui.BONE
		if picking:
			if heroes[i] == null and i != 2:
				continue
			label = heroes[i].display_name if heroes[i] else "Everyone"
			lit = heroes[i] == squad.selected
			if heroes[i] and not heroes[i] in able:
				color = Color(Ui.BONE, 0.35)
		else:
			var order := Squad.MENU[i]
			# The standing order shows its second phase, which is what you'd get.
			lit = squad.is_repeat(order)
			label = Squad.TEXT[order][int(lit)][0]
			if order == Squad.Order.RETREAT and lit:
				color = Color("e0402c")
				label = label if squad.selected else "Every man for himself"
		var v := Dir.to_screen([Dir.TOP, Dir.RIGHT, Dir.LOW, Dir.LEFT][i])
		var at := centre + Vector2(v.x * 125.0, v.y * 58.0)
		var rect := Rect2(at - Vector2(84, 19), Vector2(168, 38))
		draw_rect(rect, Color(0, 0, 0, 0.7))
		draw_rect(rect, Color("d8b65a") if lit else Color(Ui.BONE, 0.45), false, 2.0)
		Ui.text(self, at + Vector2(0, 5), label, 15, color, Ui.CENTER)
		if not _p().seat.is_pad():
			Ui.text(self, rect.position + Vector2(4, -4), _p().seat.label(Controls.ABILITY_ACTIONS[i]), 14, Color("d8b65a"))


func _slot(at: Vector2, me: Fighter, id: String, key: String) -> void:
	if id.is_empty():
		return  # a button left empty
	var spec: Dictionary = Abilities.DATA[id]
	var left := me.cooldown_left(id)
	var remains := ClassFeatures.has_left(me, id)
	var ready_now := left <= 0.0 and me.hands_free_for(id) and remains and Spells.affordable(me, id)
	var rect := Rect2(at - Vector2(68, 19), Vector2(136, 38))
	draw_rect(rect, Color(0, 0, 0, 0.55))
	if left > 0.0:
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(1.0 - left / float(spec.cooldown), 0, 1), rect.size.y)), Color(Ui.BONE, 0.12))
	var useful_now: bool = level.phase == NodeLevel.Phase.CASING and spec.get("casing", false)
	draw_rect(rect, Color("7fa8c9") if useful_now else Color(Ui.BONE, 0.3), false, 2.0)
	var title: String = spec.name
	if spec.get("stance", false):
		title = str(me.weapon.ranged.label) + " ready" if me.ranged_mode else "Melee"
		draw_rect(rect, Color("d8b65a"), false, 2.0)
	if id == "lay_on_hands" and remains:
		title = "Lay Hands %d" % ceili(ClassFeatures.pool(me))
	elif not remains:
		title += " (rest)" if id in Spells.CHANNELS or id == "channel_divinity" else " (camp)"
	elif id == "channel_divinity":
		title = Abilities.DATA[AbilityRunner.channel_pick(me)].name
	if not me.hands_free_for(id):
		title = "Hands full"
	Ui.text(self, at + Vector2(0, 5), title, 15, Ui.BONE if ready_now else Color(Ui.BONE, 0.4), Ui.CENTER)
	if not key.is_empty():
		Ui.text(self, rect.position + Vector2(4, -4), key, 14, Color("d8b65a"))


func _draw_prompt() -> void:
	var text := _p().prompt
	if text.is_empty():
		return
	var at := Vector2(size.x / 2, size.y * 0.74)
	var w := Ui.width(text, 22) + 40
	draw_rect(Rect2(at.x - w / 2, at.y - 26, w, 38), Color(0, 0, 0, 0.6))
	Ui.text(self, at, text, 22, Ui.BONE, Ui.CENTER)
	if _p().hold_progress > 0.0:
		draw_rect(Rect2(at.x - w / 2, at.y + 12, w * _p().hold_progress, 4), Color("d8b65a"))


## The last mana roll, at the top of the screen: the dice tumble, then land. A 1 turns Corrupt
## (purple); a Corrupt die that burned shows red.
func _draw_mana() -> void:
	if _mana_time <= 0.0 or _mana.is_empty():
		return
	var alpha := clampf(_mana_time / 0.6, 0.0, 1.0)
	var rolls: Array = _mana.get("rolls", [])
	var burns: Array = _mana.get("burns", [])
	var sides := int(_mana.get("sides", 4))
	var hit: bool = _mana.get("kind", "") == "hit"  # Hit Dice share the tray
	var tint := HitDice.COLOR if hit else Spells.MANA
	var count := rolls.size() + burns.size()
	var gap := 8.0
	var width := count * DIE + maxi(count - 1, 0) * gap
	var y := 150.0
	var x := size.x / 2.0 - width / 2.0
	var landed := MANA_SHOWN - _mana_time >= MANA_ROLLING
	var heading := "HIT DICE   d%d %+d each" % [sides, int(_mana.get("con", 0))] if hit else "%s   d%d" % [String(_mana.get("what", "Mana")).to_upper(), sides]
	Ui.text(self, Vector2(size.x / 2.0, y - 12.0), heading, 17, Color(tint, alpha), Ui.CENTER)
	draw_rect(Rect2(x - 12.0, y - 6.0, width + 24.0, DIE + 12.0), Color(0, 0, 0, 0.55 * alpha))
	for k in rolls.size():
		var face := int(rolls[k])
		var shown := face if landed else 1 + int(absi(hash([_t * 20.0, k])) % sides)
		var color := CORRUPT if landed and face == 1 and not hit else tint
		_die(Vector2(x, y), str(shown), color, alpha, hit or landed and face == 1)
		x += DIE + gap
	for k in burns.size():
		_die(Vector2(x, y), "BURN" if not landed else str(int(burns[k])), BURN, alpha, true)
		x += DIE + gap
	if landed and hit:
		var patched := int(_mana.get("rerolled", 0))
		Ui.text(self, Vector2(size.x / 2.0, y + DIE + 26.0), "Healed %d   %d left%s" % [int(_mana.get("healed", 0)), int(_mana.get("left", 0)),
			"   %d rerolled (Patchwork Frame)" % patched if patched else ""], 16, Color(Ui.BONE, 0.85 * alpha), Ui.CENTER)
	elif landed and not rolls.is_empty():
		Ui.text(self, Vector2(size.x / 2.0, y + DIE + 26.0), "Mana Roll %d   %d Ready   %d Corrupt" % [int(_mana.get("total", 0)), int(_mana.get("ready", 0)),
			int(_mana.get("corrupt", 0))], 16, Color(Ui.BONE, 0.85 * alpha), Ui.CENTER)


func _die(at: Vector2, face: String, color: Color, alpha: float, filled: bool) -> void:
	var rect := Rect2(at, Vector2(DIE, DIE))
	draw_rect(rect, Color(color, (0.85 if filled else 0.18) * alpha))
	draw_rect(rect, Color(color, alpha), false, 2.0)
	Ui.text(self, at + Vector2(DIE / 2.0, DIE * 0.72), face, 20 if face.length() < 3 else 12, Color(Ui.BONE if filled else color, alpha), Ui.CENTER)


func _draw_toasts() -> void:
	var y := size.y * 0.42
	for toast in _toasts:
		var alpha := clampf(toast.left, 0.0, 1.0)
		# 27 tall, the same as the line spacing, so several lines make one unbroken panel.
		draw_rect(Rect2(28, y - 20, Ui.width(toast.text, 19) + 24, 27), Color(0, 0, 0, 0.6 * alpha))
		Ui.text(self, Vector2(40, y), toast.text, 19, Color(toast.color, alpha))
		y += 27.0


# --- Feeds ---

func _on_toast(text: String, color: Color) -> void:
	_toasts.append({"text": text, "color": color, "left": 4.5})
	if _toasts.size() > 7:
		_toasts.pop_front()


## Mana spent, turned Corrupt or burned. This pane's hero: the dice at the top and a line each.
## A companion's: only Corrupt dice and burns, which are worth knowing.
func _on_mana(caster: Node3D, roll: Dictionary) -> void:
	var hero := caster as Fighter
	if hero == null or hero.faction != Fighter.Faction.PARTY:
		return
	var mine := _p() != null and hero == _p().fighter
	var soured := int(roll.get("soured", 0))
	var burns: Array = roll.get("burns", [])
	var rolls: Array = roll.get("rolls", [])
	if mine:
		_mana = roll
		_mana_time = MANA_SHOWN
		if not rolls.is_empty():
			_on_toast("%s: %d mana di%s spent, Mana Roll %d. %d Ready left." % [roll.get("what", "Mana"), rolls.size(), "e" if rolls.size() == 1 else "ce",
				int(roll.get("total", 0)), int(roll.get("ready", 0))], Spells.MANA)
	elif level.driver(hero) != null:
		return  # another player's: their own pane tells them
	var who := "" if mine else hero.display_name + ": "
	if soured > 0:
		_on_toast("%s%d mana di%s rolled a 1 and turned Corrupt (%d Corrupt). Each may burn when %s next cast." % [who, soured, "e" if soured == 1 else "ce",
			int(roll.get("corrupt", 0)), "you" if mine else "they"], CORRUPT)
	for hurt: Variant in burns:
		_on_toast("%sMana Burn! A Corrupt die burned for %d, and it's gone until camp." % [who, int(hurt)], BURN)


## Hit Dice spent at a short rest: this pane's hero gets the dice at the top and a line; a companion, a line.
func _on_hit_dice(who: Node3D, roll: Dictionary) -> void:
	var hero := who as Fighter
	if hero == null:
		return
	var mine := _p() != null and hero == _p().fighter
	if not mine and level.driver(hero) != null:
		return  # another player's: their own pane tells them
	var rolls: Array = roll.get("rolls", [])
	if mine:
		_mana = roll.duplicate()
		_mana["kind"] = "hit"
		_mana_time = MANA_SHOWN
	_on_toast("%s binds their wounds: %d Hit Di%s, %d health back, %d left." % [hero.display_name, rolls.size(), "e" if rolls.size() == 1 else "ce",
		int(roll.get("healed", 0)), int(roll.get("left", 0))], HitDice.COLOR)


func _on_words(race: String, words: Array) -> void:
	var pairs := words.map(func(w: String) -> String: return "%s = %s" % [Lexicon.foreign(race, w), w])
	_on_toast("%s: %s" % [Lexicon.TONGUE[race], ", ".join(pairs)], Lexicon.COLOR[race])


func _on_tension(_value: float, delta: float, reason: String) -> void:
	if not reason.is_empty() and absf(delta) > 0.05:
		_tension_note = "%s  %+d" % [reason, roundi(delta)]
		_tension_note_time = 3.0


func _on_phase(_phase: int) -> void:
	_banner = level.banner()
	_banner_time = 2.6


func _on_feature(user: Node3D, victim: Node3D, text: String, color: Color) -> void:
	var me := _p().fighter if _p() else null
	if user != me and victim != me:
		return
	_result = text
	_result_color = color
	_result_at = (victim as Fighter).chest()
	_result_time = 1.0


func _on_hit(attacker: Node3D, victim: Node3D, result: int, at: Vector3) -> void:
	var me := _p().fighter if _p() else null
	if victim == null or (attacker != me and victim != me):
		return
	if result == Fighter.Result.HIT and FriendlyFire.between(attacker, victim):
		_result = "you hit %s" % victim.display_name if attacker == me else "%s hits you" % attacker.display_name
		_result_color = Color("e8a33a")
		_result_at = at
		_result_time = 1.2
		return
	match result:
		Fighter.Result.BLOCKED: _result = "blocked"; _result_color = Ui.BONE
		Fighter.Result.PARRIED: _result = "PARRY"; _result_color = Color.WHITE
		Fighter.Result.DODGED: _result = "dodged"; _result_color = Color("9ec3dd")
		Fighter.Result.GUARD_BROKEN: _result = "GUARD BROKEN"; _result_color = Ui.BLOOD.lightened(0.2)
		_: return
	_result_at = at
	_result_time = 0.8
