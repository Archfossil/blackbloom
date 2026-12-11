class_name Hud
extends Control
## The whole in-node HUD, drawn in one pass. Reads the level; never changes it.

const SEGMENT := 34.0

var level: NodeLevel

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


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tension_shown = Tension.value
	Events.toast.connect(_on_toast)
	Events.words_learned.connect(_on_words)
	Events.hit_resolved.connect(_on_hit)
	Tension.changed.connect(_on_tension)
	level.phase_changed.connect(_on_phase)


func _process(delta: float) -> void:
	_t += delta
	_tension_shown = lerpf(_tension_shown, Tension.value, 1.0 - exp(-3.0 * delta))
	_tension_note_time -= delta
	_banner_time -= delta
	_result_time -= delta
	for toast in _toasts:
		toast.left -= delta
	_toasts = _toasts.filter(func(t: Dictionary) -> bool: return t.left > 0.0)
	queue_redraw()


func _draw() -> void:
	if level == null or not level.ready_to_play or level.player == null or not is_instance_valid(level.player.fighter):
		return
	if not level.player.enabled:
		_draw_toasts()  # a conversation has the screen
		return
	var me := level.player.fighter
	_draw_world(me)
	_draw_crosshair(me)
	_draw_tension()
	_draw_phase()
	_draw_party(me)
	_draw_abilities(me)
	_draw_prompt()
	_draw_toasts()


# --- Things pinned to the world ---

func _draw_world(me: Fighter) -> void:
	var cam := level.player.camera.camera
	for trap: Trap in get_tree().get_nodes_in_group("traps"):
		if trap.armed and trap.spotted and trap.global_position.distance_to(me.global_position) < 24.0:
			var at := _project(cam, trap.global_position + Vector3.UP * 0.4)
			if at != Vector2.INF:
				if absf(trap.global_position.distance_to(me.global_position) - 5.75) < 3.25:  # closer than that, the prompt names it
					Ui.text(self, at + Vector2(0, -16), trap.label(), 16, Trap.COLOR[trap.kind].lightened(0.2), Ui.CENTER)
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -9), at + Vector2(8, 6), at + Vector2(-8, 6)]), Color(Trap.COLOR[trap.kind], 0.85))
	for pack in level.packs:
		for foe in pack.active_members():
			_draw_foe(cam, me, foe, pack)
	if _result_time > 0.0:
		var spot := _project(cam, _result_at + Vector3.UP * (0.5 + (0.8 - _result_time) * 0.5))
		if spot != Vector2.INF:
			Ui.text(self, spot, _result, 26, Color(_result_color, clampf(_result_time * 2.5, 0, 1)), Ui.CENTER)


func _draw_crosshair(me: Fighter) -> void:
	if not me.ranged_mode or level.player.locked or not me.is_up():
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
	var marked := foe.has_effect("marked")
	var seen := distance < 22.0 and me.can_see(foe.chest())
	if not seen and not marked:
		return
	var head := _project(cam, foe.global_position + Vector3.UP * (2.15 * float(foe.data.look.scale) + 0.1))
	if head == Vector2.INF:
		return
	if foe == me.target:
		_draw_duel(cam, me, foe)
	elif foe.state == Fighter.State.WINDUP and foe.target == me:
		# Someone you aren't locked onto is swinging at you.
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
	var brain: EnemyBrain = foe.brain
	if foe.has_effect("sleep"):
		Ui.text(self, head + Vector2(0, -24), "asleep", 15, Color("7fb6c9"), Ui.CENTER)
	elif brain.mood == EnemyBrain.Mood.WARY and foe == pack.leader():
		_draw_clock(head + Vector2(0, -34), pack.standoff_share(), Color("c9a24b"), "!")
	elif brain.mood < EnemyBrain.Mood.WARY and brain.awareness > 0.03:
		_draw_clock(head + Vector2(0, -30), brain.awareness, Ui.BONE.lerp(Ui.BLOOD, brain.awareness), "?")


func _draw_clock(at: Vector2, share: float, color: Color, mark: String) -> void:
	draw_circle(at, 14, Color(0, 0, 0, 0.55))
	draw_arc(at, 14, -PI / 2, -PI / 2 + TAU * clampf(share, 0, 1), 28, color, 3.5, true)
	Ui.text(self, at + Vector2(0, 6), mark, 17, color, Ui.CENTER)


## The duel rose. Outer ring is them, inner ring is you, both as seen on YOUR screen:
## put your inner petal where their outer petal burns and you block.
func _draw_duel(cam: Camera3D, me: Fighter, foe: Fighter) -> void:
	var at := _project(cam, foe.global_position + Vector3.UP * 1.25 * float(foe.data.look.scale))
	if at == Vector2.INF:
		return
	var attacking := foe.state == Fighter.State.WINDUP
	var their_dir := Dir.mirror(foe.attack.dir if attacking else foe.guard)
	for dir in Dir.ALL:
		var v := Dir.to_screen(dir)
		_petal(at + v * 78.0, v, SEGMENT, Color(Ui.BONE, 0.14))
		_petal(at + v * 54.0, v, SEGMENT * 0.7, Color(Ui.BONE, 0.14))
		if dir == me.guard:
			_petal(at + v * 54.0, v, SEGMENT * 0.7, me.weapon.ranged.dirs[dir].color if me.ranged_mode else Color("9ec3dd"))
		if dir == their_dir and not attacking:
			_petal(at + v * 78.0, v, SEGMENT, Color(Ui.BONE, 0.6))
	if me.ranged_mode:
		var shot: Dictionary = me.weapon.ranged.dirs[me.guard]
		Ui.text(self, at + Vector2(0, 122), shot.name, 19, shot.color, Ui.CENTER)
	if attacking:
		_draw_threat(at, foe, 1.0)


func _draw_threat(at: Vector2, foe: Fighter, size_mult: float) -> void:
	var swing := foe.attack
	var color := Color("e8a33a") if not swing.heavy else Color("e0402c")
	var left := foe.time_to_impact()
	if left <= Fighter.PARRY_WINDOW:
		color = Color.WHITE  # parry now
	if swing.unblockable or swing.arc >= 360.0:
		draw_arc(at, 78.0 * size_mult, 0, TAU, 48, Color("e0402c"), 5.0, true)
		Ui.text(self, at + Vector2(0, -90 * size_mult), "DODGE", int(20 * size_mult), Color("e0402c"), Ui.CENTER)
		return
	var v := Dir.to_screen(Dir.mirror(swing.dir))
	# The petal closes in as the blow comes.
	var out := 78.0 + 30.0 * clampf(left / swing.windup, 0.0, 1.0)
	_petal(at + v * out * size_mult, v, SEGMENT * 1.15 * size_mult, color)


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

func _draw_tension() -> void:
	var w := 560.0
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
	if _tension_note_time > 0.0:
		Ui.text(self, Vector2(size.x / 2, 80), _tension_note, 17, Color(Ui.BONE, clampf(_tension_note_time, 0, 1)), Ui.CENTER)


func _draw_phase() -> void:
	var names := ["CASING", "LOUD", "SECURED"]
	var colors := [Color("7fa8c9"), Color("c2452d"), Color("9fc08a")]
	var at := Vector2(40, 48)
	Ui.text(self, at, names[level.phase], 28, colors[level.phase])
	Ui.text(self, at + Vector2(0, 26), str(level.info.name), 18, Color(Ui.BONE, 0.75))
	Ui.text(self, at + Vector2(0, 52), level.objective(), 17, Color(Ui.BONE, 0.9))
	Ui.text(self, Vector2(size.x - 40, 48), "%d coin   %d relic%s" % [Run.coins, Run.relics, "" if Run.relics == 1 else "s"], 20, Color("d8b65a"), Ui.RIGHT)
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
		elif hero.state == Fighter.State.DOWNED:
			title += " - bleeding out %ds" % int(hero.bleed_out)
		elif not mine and hero.brain.holding:
			title += " - holding"
		Ui.text(self, at + Vector2(0, -8), title, 20 if mine else 16, Ui.BONE)
		Ui.bar(self, Rect2(at, Vector2(w, 15 if mine else 9)), hero.hp / hero.max_hp, Ui.BLOOD)
		Ui.bar(self, Rect2(at + Vector2(0, 19 if mine else 12), Vector2(w, 7 if mine else 4)), hero.stamina / hero.max_stamina,
			Color("6f6f6f") if hero.exhausted else Color("b9a86a"))
		if mine:
			if level.phase == NodeLevel.Phase.CASING:
				var seen := me.visibility()
				Ui.text(self, at + Vector2(w + 18, 12), "hidden" if seen < 0.3 else ("dim" if seen < 0.6 else "lit"), 17, Color("7fa8c9").lerp(Color("e0913a"), seen))
			var status := me.effects.keys().filter(func(e: String) -> bool: return e in ["stalwart", "brace", "vanish", "smoked", "exposed", "camouflage", "hushed", "tongues"])
			if not status.is_empty():
				Ui.text(self, at + Vector2(0, 46), ", ".join(status), 16, Color("9ec3dd"))
		y -= 78.0 if mine else 56.0


func _draw_abilities(me: Fighter) -> void:
	var held := Input.is_action_pressed("modifier")
	var centre := Vector2(size.x - 250, size.y - 150)
	Ui.text(self, centre + Vector2(0, 6), Controls.label("modifier"), 18, Ui.BONE if held else Color(Ui.BONE, 0.4), Ui.CENTER)
	for i in 4:
		var v := Dir.to_screen([Dir.TOP, Dir.RIGHT, Dir.LOW, Dir.LEFT][i])
		_slot(centre + Vector2(v.x * 125.0, v.y * 58.0), me, me.abilities[i + (4 if held else 0)], Controls.label(Controls.ABILITY_ACTIONS[i]) if not Controls.using_pad else "")
	for i in me.specials.size():
		_slot(centre + Vector2(-340, -32 + 64 * i), me, me.specials[i], Controls.label("special_%d" % (i + 1)))


func _slot(at: Vector2, me: Fighter, id: String, key: String) -> void:
	var spec: Dictionary = Abilities.DATA[id]
	var left := me.cooldown_left(id)
	var ready_now := left <= 0.0
	var rect := Rect2(at - Vector2(68, 19), Vector2(136, 38))
	draw_rect(rect, Color(0, 0, 0, 0.55))
	if not ready_now:
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(1.0 - left / float(spec.cooldown), 0, 1), rect.size.y)), Color(Ui.BONE, 0.12))
	var useful_now: bool = level.phase == NodeLevel.Phase.CASING and spec.get("casing", false)
	draw_rect(rect, Color("7fa8c9") if useful_now else Color(Ui.BONE, 0.35), false, 2.0 if useful_now else 1.0)
	var title: String = spec.name
	if spec.get("stance", false):
		title = str(me.weapon.ranged.label) + " ready" if me.ranged_mode else "Melee"
		draw_rect(rect, Color("d8b65a"), false, 2.0)
	Ui.text(self, at + Vector2(0, 5), title, 15, Ui.BONE if ready_now else Color(Ui.BONE, 0.4), Ui.CENTER)
	if not key.is_empty():
		Ui.text(self, rect.position + Vector2(4, -4), key, 14, Color("d8b65a"))


func _draw_prompt() -> void:
	var text := level.player.prompt
	if text.is_empty():
		return
	var at := Vector2(size.x / 2, size.y * 0.74)
	var w := Ui.width(text, 22) + 40
	draw_rect(Rect2(at.x - w / 2, at.y - 26, w, 38), Color(0, 0, 0, 0.6))
	Ui.text(self, at, text, 22, Ui.BONE, Ui.CENTER)
	if level.player.hold_progress > 0.0:
		draw_rect(Rect2(at.x - w / 2, at.y + 12, w * level.player.hold_progress, 4), Color("d8b65a"))


func _draw_toasts() -> void:
	var y := size.y * 0.42
	for toast in _toasts:
		Ui.text(self, Vector2(40, y), toast.text, 19, Color(toast.color, clampf(toast.left, 0, 1)))
		y += 27.0


# --- Feeds ---

func _on_toast(text: String, color: Color) -> void:
	_toasts.append({"text": text, "color": color, "left": 4.5})
	if _toasts.size() > 7:
		_toasts.pop_front()


func _on_words(race: String, words: Array) -> void:
	var pairs := words.map(func(w: String) -> String: return "%s = %s" % [Lexicon.foreign(race, w), w])
	_on_toast("%s: %s" % [Lexicon.TONGUE[race], ", ".join(pairs)], Lexicon.COLOR[race])


func _on_tension(_value: float, delta: float, reason: String) -> void:
	if not reason.is_empty() and absf(delta) > 0.05:
		_tension_note = "%s  %+d" % [reason, roundi(delta)]
		_tension_note_time = 3.0


func _on_phase(phase: int) -> void:
	_banner = ["Case the node", "It goes loud", "Node secured"][phase]
	_banner_time = 2.6


func _on_hit(attacker: Node3D, victim: Node3D, result: int, at: Vector3) -> void:
	var me := level.player.fighter if level.player else null
	if victim == null or (attacker != me and victim != me):
		return
	match result:
		Fighter.Result.BLOCKED: _result = "blocked"; _result_color = Ui.BONE
		Fighter.Result.PARRIED: _result = "PARRY"; _result_color = Color.WHITE
		Fighter.Result.DODGED: _result = "dodged"; _result_color = Color("9ec3dd")
		Fighter.Result.GUARD_BROKEN: _result = "GUARD BROKEN"; _result_color = Ui.BLOOD.lightened(0.2)
		_: return
	_result_at = at
	_result_time = 0.8
